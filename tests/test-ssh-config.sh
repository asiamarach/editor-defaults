#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
HELPER="$ROOT_DIR/bin/editor-defaults"

show=$("$HELPER" show 'ssh_config')
printf '%s\n' "$show" | grep -Fq 'indent_size = 4' || {
  printf 'ssh_config indent_size missing\n' >&2
  exit 1
}
printf 'ok: ssh_config override\n'
