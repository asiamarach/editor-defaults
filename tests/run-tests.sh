#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
HELPER="$ROOT_DIR/bin/editor-defaults"
EDITORCONFIG="$ROOT_DIR/.editorconfig"
DEFAULTS_JSON="$ROOT_DIR/config/defaults.json"

fail() {
  printf 'not ok: %s\n' "$1" >&2
  exit 1
}

ok() {
  printf 'ok: %s\n' "$1"
}

[ -x "$HELPER" ] || fail "helper is not executable"
[ -f "$EDITORCONFIG" ] || fail "missing .editorconfig"
[ -f "$DEFAULTS_JSON" ] || fail "missing defaults json"

python3 - "$DEFAULTS_JSON" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as fh:
    data = json.load(fh)

assert data["default"]["indent_size"] == 2
assert data["languages"]["python"]["indent_size"] == 4
assert data["languages"]["go"]["indent_style"] == "tab"
assert data["languages"]["ssh_config"]["indent_size"] == 4
PY
ok "defaults json parses"

sections=$("$HELPER" list)
printf '%s\n' "$sections" | grep -Fqx 'ssh_config' || fail "ssh_config section missing"
printf '%s\n' "$sections" | grep -Fqx '*.py' || fail "python section missing"
ok "section list"

show=$("$HELPER" show '*.py')
printf '%s\n' "$show" | grep -Fq 'indent_size = 4' || fail "python indent override missing"
show_ssh=$("$HELPER" show 'ssh_config')
printf '%s\n' "$show_ssh" | grep -Fq 'indent_size = 4' || fail "ssh config indent missing"
ok "section lookup"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
printf 'clean\n' > "$tmp/clean.txt"
printf 'bad \n' > "$tmp/bad.txt"
"$HELPER" check "$tmp/clean.txt" >/dev/null
if "$HELPER" check "$tmp/bad.txt" >/dev/null 2>&1; then
  fail "trailing whitespace was accepted"
fi
ok "whitespace check"

for test_file in "$ROOT_DIR"/tests/test-*.sh; do
  [ -e "$test_file" ] || continue
  bash "$test_file"
done
ok "all tests"
