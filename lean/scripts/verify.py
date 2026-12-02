#!/usr/bin/env python3
"""Build a named local Git revision, check its theorem types/axioms, then optionally replay its modules."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import os
import json
from pathlib import Path
import re
import subprocess
import tempfile
import threading

ALLOW = {"propext", "Classical.choice", "Quot.sound"}
ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--revision", required=True)
parser.add_argument("--output", type=Path, required=True)
parser.add_argument("--packages", type=Path, required=True, help="materialized dependencies at the manifest revisions")
parser.add_argument("--checker", type=Path)
parser.add_argument("--replay-jobs", type=int, default=1, help="simultaneous read-only project-module replays")
args = parser.parse_args()
if args.replay_jobs < 1:
    parser.error("--replay-jobs must be positive")
output = args.output.resolve()
output.mkdir(mode=0o700, parents=True, exist_ok=False)
records = []
log_lock = threading.Lock()

def run(name, argv, cwd):
    command = list(map(str, argv))
    try:
        proc = subprocess.run(command, cwd=cwd, text=True, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT)
    except OSError as error:
        # Preserve the failed command and its reason when it could not start.
        proc = subprocess.CompletedProcess(command, 127, str(error) + "\n")
    (output / (name + ".log")).write_text(proc.stdout)
    with log_lock:
        records.append(dict(step=name, argv=list(map(str, argv)), cwd=str(cwd), exit=proc.returncode))
        (output / "commands.json").write_text(json.dumps(records, indent=2) + "\n")
        print(name, proc.returncode, flush=True)
    if proc.returncode:
        raise SystemExit(proc.stdout)
    return proc.stdout.strip()

def axiom_report(raw, names):
    results = {}
    for name in names:
        q = re.escape(name)
        used_reports = re.findall(r"^'" + q + r"' depends on axioms:\s*\[([^\]]*)\]$", raw, re.MULTILINE)
        empty_reports = re.findall(r"^'" + q + r"' does not depend on any axioms$", raw, re.MULTILINE)
        if len(used_reports) + len(empty_reports) != 1:
            raise SystemExit("missing or ambiguous axiom report: " + name)
        used = {a.strip() for a in used_reports[0].split(",") if a.strip()} if used_reports else set()
        if used - ALLOW:
            raise SystemExit(f"unapproved axioms for {name}: {sorted(used - ALLOW)}")
        results[name] = sorted(used)
    return results


with tempfile.TemporaryDirectory(prefix="split-rigidity-private-") as temp:
    checkout = Path(temp) / "checkout"
    gitroot = Path(run("repository", ["git","rev-parse","--show-toplevel"], ROOT))
    fresh = checkout / ROOT.relative_to(gitroot)
    rev = run("revision", ["git","rev-parse",args.revision+"^{commit}"],ROOT)
    run("clone", ["git","clone","--no-local",gitroot,checkout],Path(temp))
    run("checkout", ["git","checkout","--detach",rev],checkout)
    if (fresh / ".lake").exists():
        raise SystemExit("expected a fresh project without a build directory")
    (fresh / ".lake").mkdir()
    (fresh / ".lake/packages").symlink_to(args.packages.resolve(), target_is_directory=True)
    manifest = json.loads((fresh/"lake-manifest.json").read_text())
    for dep in manifest["packages"]:
        repo = fresh/".lake/packages"/dep["name"]
        actual = run("pin-"+dep["name"],["git","rev-parse","HEAD"],repo)
        if actual != dep["rev"]:
            raise SystemExit(f"wrong dependency revision for {repo}")
        # Generated cache files are untracked. Tracked Lean sources must match the pin.
        run("dependency-source-"+dep["name"],["git","diff","--exit-code","HEAD","--"],repo)
        extra_sources = run("dependency-untracked-" + dep["name"],
                            ["git", "ls-files", "--others", "--exclude-standard", "--", "*.lean"], repo)
        if extra_sources:
            raise SystemExit("untracked Lean dependency source in " + dep["name"] + ": " + extra_sources)
    versions = run("lean-version", ["lean","--version"],fresh)
    expected = (fresh/"lean-toolchain").read_text().strip().split(":v")[-1]
    if "version " + expected + "," not in versions:
        raise SystemExit("Lean version disagrees with toolchain pin")
    run("lake-version", ["lake","--version"],fresh)
    spec = json.loads((fresh/"scripts/accepted.json").read_text())
    modules = spec["modules"]
    decls = spec["declarations"]
    definitions = spec.get("definitions", [])
    for group in (modules, decls, definitions):
        if len(group) != len(set(group)) or any(
                not re.fullmatch(r"(?:[A-Za-z_]\w*'*)(?:\.[A-Za-z_]\w*'*)*", name) for name in group):
            raise SystemExit("duplicate or malformed name in acceptance inventory")
    if not modules or not decls:
        raise SystemExit("empty module or declaration inventory")
    sources = {".".join(p.relative_to(fresh).with_suffix("").parts): p
               for p in (fresh / "SplitRigidity").rglob("*.lean")}
    if set(modules) != sources.keys():
        raise SystemExit("first-party source inventory differs from replay list: " +
                         str(sorted(set(modules) ^ sources.keys())))
    sources = {"SplitRigidity": fresh / "SplitRigidity.lean", **sources}
    audited = list(sources.values())
    # Use the pinned compiler's header parser, including comments and qualified imports.
    parsed = json.loads(run("import-headers", ["lean", "--deps-json", *audited], fresh))["imports"]
    if len(parsed) != len(sources):
        raise SystemExit("incomplete Lean import-header report")
    graph = {}
    for module, header in zip(sources, parsed):
        if header["errors"] or not header.get("result"):
            raise SystemExit(f"invalid import header in {module}: {header['errors']}")
        local = []
        for dependency in header["result"]["imports"]:
            name = dependency["module"]
            if name in sources:
                local.append(name)
            elif name.startswith("SplitRigidity.") or (fresh / (name.replace(".", "/") + ".lean")).exists():
                raise SystemExit(f"unregistered first-party import in {module}: {name}")
        graph[module] = local
    reached = set()
    pending = ["SplitRigidity"]
    while pending:
        module = pending.pop()
        if module not in reached:
            reached.add(module)
            pending.extend(graph[module])
    if reached != sources.keys():
        raise SystemExit("first-party modules unreachable from umbrella: " + str(sorted(sources.keys() - reached)))
    bad = re.compile(r"\b(sorry|admit|axiom|native_decide|unsafe|implemented_by|extern|ofReduceBool|ofReduceNat)\b")
    for src in audited:
        if bad.search(src.read_text()):
            raise SystemExit(f"disallowed source token in {src}")
    (output/"source-hashes.json").write_text(json.dumps({str(p.relative_to(fresh)):hashlib.sha256(p.read_bytes()).hexdigest() for p in audited},indent=2)+"\n")
    run("build", ["lake","build","SplitRigidity"],fresh)
    for m in modules:
        if not (fresh / ".lake/build/lib/lean" / (m.replace(".","/") + ".olean")).is_file():
            raise SystemExit("missing project module " + m)
    audit=fresh/"CheckDeclarations.lean"
    audit.write_text("import SplitRigidity\n" + "".join(f"#check @{name}\n#print axioms {name}\n" for name in decls))
    (output/"CheckDeclarations.lean").write_text(audit.read_text())
    raw = run("types-and-axioms",["lake","env","lean",audit.name],fresh)
    results = axiom_report(raw, decls)
    (output / "axioms.json").write_text(json.dumps(results, indent=2) + "\n")
    if definitions:
        check_definitions = fresh / "CheckDefinitions.lean"
        check_definitions.write_text("import SplitRigidity\n" + "".join(
            f"#print {name}\n#print axioms {name}\n" for name in definitions))
        (output / check_definitions.name).write_text(check_definitions.read_text())
        raw = run("definitions", ["lake", "env", "lean", check_definitions.name], fresh)
        definition_results = axiom_report(raw, definitions)
        (output / "definition-axioms.json").write_text(json.dumps(definition_results, indent=2) + "\n")
    replayed = []
    if args.checker:
        binary = args.checker.resolve()
        if not binary.is_file() or not os.access(binary, os.X_OK):
            raise SystemExit(f"missing executable checker: {binary}")
        (output/"checker-sha256.txt").write_text(hashlib.sha256(binary.read_bytes()).hexdigest()+"\n")
        # The checker interprets a module argument as a prefix. Rechecking the root
        # would replay every child again. An empty root adds no kernel declarations.
        inspect_root = fresh / "ListUmbrellaDeclarations.lean"
        inspect_root.write_text(
            'import Lean.Environment\nopen Lean\n\ndef main : IO Unit := do\n'
            '  let (data, _) ← readModuleData ".lake/build/lib/lean/SplitRigidity.olean"\n'
            '  IO.println (toJson (data.constNames.map Name.toString)).compress\n')
        root_names = json.loads(run("umbrella-declarations", ["lean", "--run", inspect_root.name], fresh))
        (output / "umbrella-declarations.json").write_text(json.dumps(root_names, indent=2) + "\n")
        replayed = modules + (["SplitRigidity"] if root_names else [])
        def replay(module):
            report = run("replay-" + module, ["lake", "env", binary, "--verbose", module], fresh)
            if "replaying " + module not in report.splitlines():
                raise SystemExit("checker did not report replaying " + module)
        with ThreadPoolExecutor(max_workers=args.replay_jobs) as pool:
            list(pool.map(replay, replayed))
    (output / "result.json").write_text(json.dumps({
        "revision": rev, "fresh_project_build": True, "pinned_package_caches_reused": True,
        "verifier_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        "checker_ran": bool(args.checker), "modules_replayed": len(replayed),
        "source_files": len(audited), "declarations_audited": len(results),
        "definitions_audited": len(definitions)
    }, indent=2) + "\n")
