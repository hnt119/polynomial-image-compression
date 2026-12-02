#!/usr/bin/env bash
# Build committed sources, check the axiom allowlist and replay every accepted module.
set -euo pipefail
project_dir=$(cd "$(dirname "$0")/.." && pwd)
cd "$project_dir"
proof_rev=${1:-HEAD}
tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/quadratic-verification.XXXXXX")
trap 'rm -rf -- "$tmp_dir"' EXIT
log_dir=${VERIFY_OUTPUT:-"$project_dir/.lake/verification/$(date -u +%Y%m%dT%H%M%SZ)-$$"}
package_dir=${LEAN_PACKAGES:-"$tmp_dir/deps/.lake/packages"}
checker_rev=da26eb05e9959402afcb9bd6dfe5dc4f700f70d6
# Materialize and cache pinned dependencies when no local packages were supplied.
# The validator also checks each package checkout against the selected revision.
if [[ -z "${LEAN_PACKAGES:-}" ]]; then
  mkdir "$tmp_dir/deps"
  prefix=$(git rev-parse --show-prefix)
  for file in lean-toolchain lakefile.toml lake-manifest.json; do
    git show "$proof_rev:$prefix$file" > "$tmp_dir/deps/$file"
  done
  cp "$tmp_dir/deps/lake-manifest.json" "$tmp_dir/manifest"
  (cd "$tmp_dir/deps" && lake exe cache get)
  cmp "$tmp_dir/deps/lake-manifest.json" "$tmp_dir/manifest"
fi
if [[ -n "${LEAN_CHECKER:-}" ]]; then
  checker_bin=$LEAN_CHECKER
else
  git init --quiet "$tmp_dir/checker"
  git -C "$tmp_dir/checker" fetch --quiet --depth=1 https://github.com/leanprover/lean4checker.git "$checker_rev"
  git -C "$tmp_dir/checker" checkout --quiet --detach FETCH_HEAD
  test "$(git -C "$tmp_dir/checker" rev-parse HEAD)" = "$checker_rev"
  (cd "$tmp_dir/checker" && lake build lean4checker)
  checker_bin="$tmp_dir/checker/.lake/build/bin/lean4checker"
fi
python3 scripts/verify.py --revision "$proof_rev" --output "$log_dir" \
  --packages "$package_dir" --checker "$checker_bin" --replay-jobs "${REPLAY_JOBS:-3}"
printf 'Verification record: %s\n' "$log_dir"
