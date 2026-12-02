# Reproducing the mathematical verification

Install Python 3.10 or newer, Git and the Lean toolchain manager elan. Lean is 4.24.0, Mathlib is at commit `f897ebcf72cd16f89ab4577d0c826cd14afaafc7`, and every transitive Lake dependency has a fixed revision. [Lean installation](https://lean-lang.org/install/) · [Toolchain](../lean/lean-toolchain) · [Lake manifest](../lean/lake-manifest.json)

Clone the tagged research edition to reproduce its verification. If you already have the tag checked out, run the last two commands from its `lean` directory.

```sh
git clone --branch research-2026-12-02 https://github.com/hnt119/polynomial-image-compression.git
cd polynomial-image-compression/lean
elan toolchain install "$(cat lean-toolchain)"
scripts/reproduce.sh research-2026-12-02
```

The command obtains the public pinned dependency cache and builds `lean4checker` at `da26eb05e9959402afcb9bd6dfe5dc4f700f70d6`. It checks out the selected Git revision in a fresh directory, builds the aggregate from source, prints the types and transitive axioms of the registered results and definitions, and replays every project module using the Lean kernel. The directory printed at the end contains `result.json`, the raw logs, the exact commands and their exit statuses. A failed check stops verification. [Aggregate](../lean/SplitRigidity.lean) · [Checker source](https://github.com/leanprover/lean4checker/tree/da26eb05e9959402afcb9bd6dfe5dc4f700f70d6)

For offline use, set `LEAN_PACKAGES` to the absolute directory containing the pinned package checkouts and `LEAN_CHECKER` to the absolute path to the matching checker. Set `VERIFY_OUTPUT` to a fresh output directory and `REPLAY_JOBS` to the desired parallelism. The verifier rebuilds the project's own modules. To inspect hypotheses and constants, start with the [mathematical index](../research/results.md).

The allowed axioms are `propext`, `Classical.choice` and `Quot.sound`. The source check, compiler dependency inventory and transitive reports run automatically. The verifier checks that the kernel replay actually names each requested module. The test program exercises acceptance and deliberate failures in disposable Git checkouts. The checker uses the kernel from the pinned release. Mathlib and toolchain objects remain the trusted dependency base. [Verification script](../lean/scripts/verify.py) · [Acceptance controls](../lean/scripts/test_verification_controls.py) · [GitHub Actions workflow](../.github/workflows/lean-verification.yml)

## GitHub Actions

The workflow checks the exact head commit of each pull request that changes the Lean project or its workflow. It also checks matching pushes to `main` and can be run manually. A successful run records the checked commit, source hashes, transitive axiom lists, tool versions and checker digest in a downloadable artifact retained for 30 days. The job log records each module replay. For this edition, the permanent release asset also preserves the source hashes, both axiom reports, tool versions and verification summary. [Download the verification evidence](https://github.com/hnt119/polynomial-image-compression/releases/download/research-2026-12-02/research-2026-12-02-verification.zip) · [Lean verification workflow](../.github/workflows/lean-verification.yml)

The [mathematical results index](../research/results.md) identifies the conclusions represented by the declarations. In particular, the finite-ring hypotheses suffice for the split-quadratic theorems. The real square-plus-linear construction has an explicit premise giving the external supply of split primes in a growing tower of totally real fields.
