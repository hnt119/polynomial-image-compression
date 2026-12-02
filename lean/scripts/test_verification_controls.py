#!/usr/bin/env python3
"""Exercise the proof verifier on small, local, nested Git projects using real Lean."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

parser = argparse.ArgumentParser()
parser.add_argument("--checker", type=Path, required=True)
parser.add_argument("--output", type=Path, required=True)
parser.add_argument("--previous-verifier", type=Path, help="optionally compare the archived earlier verifier")
args = parser.parse_args()
checker = args.checker.resolve()
if not checker.is_file():
    parser.error("missing checker")
scripts = Path(__file__).resolve().parent
output = args.output.resolve()
output.mkdir(parents=True, exist_ok=False)
env = dict(os.environ, GIT_ALLOW_PROTOCOL="file", GIT_TERMINAL_PROMPT="0",
           GIT_AUTHOR_NAME="fixture", GIT_AUTHOR_EMAIL="fixture@localhost",
           GIT_COMMITTER_NAME="fixture", GIT_COMMITTER_EMAIL="fixture@localhost")
toolchain = (scripts.parent / "lean-toolchain").read_text()

def run(cwd, *args, checked=True, extra=None):
    proc = subprocess.run(args, cwd=cwd, text=True, capture_output=True,
                          env={**env, **(extra or {})})
    if checked and proc.returncode:
        raise RuntimeError(f"{args}: {proc.stdout}{proc.stderr}")
    return proc

def require(condition, diagnostic):
    if not condition:
        raise RuntimeError(str(diagnostic))

def commit(repo, msg):
    run(repo, "git", "add", ".")
    run(repo, "git", "-c", "commit.gpgsign=false", "commit", "-qm", msg)
    return run(repo, "git", "rev-parse", "HEAD").stdout.strip()

def project(path, name, extra=""):
    path.mkdir(parents=True, exist_ok=True)
    (path / "lean-toolchain").write_text(toolchain)
    (path / "lakefile.toml").write_text(
        f'name = "{name}"\nversion = "0.1.0"\n[[lean_lib]]\nname = "{name}"\n' + extra)

with tempfile.TemporaryDirectory(prefix="proof-replay-fixtures-") as tmp:
    base = Path(tmp)
    package = base / "FixtureDependency"
    project(package, "FixtureDependency")
    run(package, "git", "init", "-q")
    (package / "FixtureDependency.lean").write_text("axiom FixtureDependency.unproved : False\n")
    (package / ".gitignore").write_text(".lake/\n")
    run(package, "lake", "update")
    dep_revision = commit(package, "Fixture dependency with one out-of-policy postulate")
    repo = base / "fixture repository"
    nested = repo / "packaged proofs"
    project(nested, "SplitRigidity", '\n[[require]]\nname = "FixtureDependency"\n'
            f'git = "{package.as_uri()}"\nrev = "{dep_revision}"\n')
    run(repo, "git", "init", "-q")
    (repo / ".gitignore").write_text(".lake/\n")
    (nested / "scripts").mkdir()
    for filename in ("verify.py", "reproduce.sh"):
        shutil.copy2(scripts / filename, nested / "scripts" / filename)
    modules = nested / "SplitRigidity"
    modules.mkdir()
    (modules / "Side.lean").write_text("theorem Fixture.side : True := True.intro\n")
    base_entry = ("import SplitRigidity.Side -- ordinary inline comment in an import\n"
                  "import FixtureDependency\ntheorem Fixture.entry : True := Fixture.side\n")
    (nested / "SplitRigidity.lean").write_text(
        "import SplitRigidity.Entry\ntheorem Fixture.umbrella : True := Fixture.entry\n")
    run(nested, "lake", "update")
    run(nested, "lake", "build", "FixtureDependency")
    mod = ["SplitRigidity.Entry", "SplitRigidity.Side"]
    decl = ["Fixture.umbrella", "Fixture.entry", "Fixture.side"]
    def case(name, *, entry=base_entry, listed=mod, names=decl, defs=()):
        (modules / "Entry.lean").write_text(entry)
        (nested / "scripts/accepted.json").write_text(json.dumps({
            "modules": listed, "declarations": names, "definitions": defs}))
        return commit(repo, name)
    ok = case("healthy")
    missing = case("missing helper with a valid commented import", listed=mod[:1], names=decl[:2])
    unreachable = case("orphaned registered module", entry=base_entry.replace(
        "import SplitRigidity.Side -- ordinary inline comment in an import\n", "").replace(":= Fixture.side", ":= True.intro"))
    bad_thm = case("unapproved theorem axiom", entry=base_entry.replace(":= Fixture.side",
        ":= False.elim FixtureDependency.unproved"))
    bad_def = case("unapproved definition axiom", entry=base_entry.replace(
        " -- ordinary inline comment in an import", "")+
        "def Fixture.answer : Nat := False.elim FixtureDependency.unproved\n", defs=["Fixture.answer"])
    bad_proof = case("ill-typed proof", entry=base_entry+"theorem Fixture.bad : False := True.intro\n")
    token = case("placeholder source", entry=base_entry+"theorem Fixture.bad : False := by sorry\n")
    outside = nested / "Other.lean"
    outside.write_text("theorem Fixture.other : True := True.intro\n")
    extra = case("first-party import outside the audited namespace", entry="import Other\n"+base_entry)
    outside.unlink()
    (nested / "SplitRigidity.lean").write_text("import SplitRigidity.Entry\n")
    root_empty = case("empty umbrella", names=decl[1:])
    fail = base / "fail-checker"
    fail.write_text("#!/bin/sh\nexit 17\n")
    fail.chmod(0o755)
    noop = base / "silent-checker"
    noop.write_text("#!/bin/sh\nexit 0\n")
    noop.chmod(0o755)
    cases = [
        ("healthy-nested", ok, checker, None),
        ("healthy-empty-umbrella", root_empty, checker, None),
        ("unlisted-helper", missing, checker, "first-party source inventory differs"),
        ("unreachable-module", unreachable, checker, "first-party modules unreachable"),
        ("unregistered-local-import", extra, checker, "unregistered first-party import"),
        ("forbidden-theorem-axiom", bad_thm, checker, "unapproved axioms for Fixture."),
        ("forbidden-definition-axiom", bad_def, checker, "unapproved axioms for Fixture.answer"),
        ("ill-typed-proof", bad_proof, checker, "Type mismatch"),
        ("placeholder-source", token, checker, "disallowed source token"),
        ("failing-checker", ok, fail, "replay-SplitRigidity."),
        ("silent-checker", ok, noop, "checker did not report replaying"),
    ]
    def exercise(item):
        name, rev, binary, reason = item
        logs = base / ("result-"+name)
        proc = run(base, "bash", nested / "scripts/reproduce.sh", rev, checked=False, extra={
            "LEAN_CHECKER": str(binary), "LEAN_PACKAGES": str(nested / ".lake/packages"),
            "VERIFY_OUTPUT": str(logs), "REPLAY_JOBS": "1"})
        text = proc.stdout+proc.stderr
        result_file = logs / "result.json"
        result = json.loads(result_file.read_text()) if result_file.exists() else None
        record = {"case": name, "exit": proc.returncode, "result_written": bool(result)}
        if reason is None:
            require(proc.returncode == 0 and result is not None and result["revision"] == rev, text)
            require(result["checker_ran"] and result["modules_replayed"] == (3 if name == "healthy-nested" else 2), result)
            commands = json.loads((logs / "commands.json").read_text())
            require(any(cmd["step"] == "build" and Path(cmd["cwd"]).name == nested.name for cmd in commands), commands)
            record["modules_replayed"] = result["modules_replayed"]
            record["umbrella_declarations"] = json.loads((logs / "umbrella-declarations.json").read_text())
        else:
            require(proc.returncode and not result_file.exists() and reason.lower() in text.lower(), text)
            record["diagnostic"] = next(line.strip() for line in text.splitlines() if reason.lower() in line.lower())
            if name == "failing-checker":
                cmds = json.loads((logs / "commands.json").read_text())
                require(any(c["step"].startswith("replay-") and c["exit"] == 17 for c in cmds), cmds)
        return record
    with ThreadPoolExecutor(max_workers=2) as pool:
        records = list(pool.map(exercise, cases))
    summary = {"network": "local file protocol only", "lean": run(base, "lean", "--version").stdout.strip(),
               "checker_sha256": hashlib.sha256(checker.read_bytes()).hexdigest(),
               "verify_sha256": hashlib.sha256((scripts / "verify.py").read_bytes()).hexdigest(),
               "reproduce_sha256": hashlib.sha256((scripts / "reproduce.sh").read_bytes()).hexdigest(),
               "cases": records}
    if args.previous_verifier:
        old = nested / "scripts/previous-verifier.py"
        shutil.copyfile(args.previous_verifier, old)
        comparisons = []
        for name, rev in (("unlisted-helper", missing), ("forbidden-definition-axiom", bad_def)):
            old_logs = base / ("previous-" + name)
            proc = run(nested, "python3", old, "--revision", rev, "--packages", nested / ".lake/packages",
                       "--output", old_logs, "--checker", checker, checked=False)
            require(proc.returncode == 0 and (old_logs / "result.json").is_file(), proc.stdout+proc.stderr)
            comparisons.append({"case": name, "exit": proc.returncode, "result_written": True})
        summary["previous_verifier_sha256"] = hashlib.sha256(old.read_bytes()).hexdigest()
        summary["previous_false_passes"] = comparisons
    (output / "summary.json").write_text(json.dumps(summary, indent=2)+"\n")
    print(f"{len(records)} fixture controls passed")
