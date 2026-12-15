#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

# shellcheck source=../lib/lint.sh
. "$REPO_ROOT/lib/lint.sh"

fail() {
  printf 'not ok: %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'ok: %s\n' "$1"
}

"$REPO_ROOT/bin/prompts-init" --root "$TMP_DIR/one" --name demo >/dev/null
[ -f "$TMP_DIR/one/prompts/manifest.json" ] || fail 'manifest created'
[ -f "$TMP_DIR/one/prompts/welcome.md" ] || fail 'starter created'
lint_manifest "$TMP_DIR/one/prompts/manifest.json" || fail 'manifest valid'
pass 'creates manifest and starter'

before=$(cksum < "$TMP_DIR/one/prompts/manifest.json")
"$REPO_ROOT/bin/prompts-init" --root "$TMP_DIR/one" --name demo >/dev/null
after=$(cksum < "$TMP_DIR/one/prompts/manifest.json")
[ "$before" = "$after" ] || fail 'manifest unchanged'
pass 'rerun leaves manifest unchanged'

"$REPO_ROOT/bin/prompts-init" --root "$TMP_DIR/one" --name demo --force >/dev/null
[ -f "$TMP_DIR/one/prompts/manifest.json" ] || fail 'forced manifest'
pass 'force rewrites manifest'

if "$REPO_ROOT/bin/prompts-init" --root "$TMP_DIR/two" --name 'bad name' >/dev/null 2>&1; then
  fail 'invalid name rejected'
fi
pass 'rejects invalid name'

mkdir -p "$TMP_DIR/three/prompts"
cp "$REPO_ROOT/prompts/manifest.json" "$TMP_DIR/three/prompts/manifest.json"
if lint_prompts "$TMP_DIR/three/prompts" >/dev/null 2>&1; then
  fail 'missing prompt detected'
fi
pass 'detects missing prompt file'

if ! "$REPO_ROOT/bin/prompts-init" --help >/dev/null 2>&1; then
  fail 'help exits cleanly'
fi
pass 'help exits cleanly'

printf 'all tests passed\n'
