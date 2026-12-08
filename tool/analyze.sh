#!/usr/bin/env bash
set -euo pipefail

log_file="$(mktemp)"
trap 'rm -f "$log_file"' EXIT

set +e
dart analyze >"$log_file" 2>&1
analyzer_status=$?
set -e

if grep -Eq '^[[:space:]]*(error|warning) - ' "$log_file"; then
  cat "$log_file"
  echo "Static analysis failed: errors or warnings were reported." >&2
  exit 1
fi

if grep -Eq '^[0-9]+ issues found\.' "$log_file"; then
  info_count="$(grep -c '^[[:space:]]*info - ' "$log_file" || true)"
  echo "Static analysis passed: no errors or warnings; $info_count informational notices."
  exit 0
fi

if [[ "$analyzer_status" -ne 0 ]]; then
  cat "$log_file"
  exit "$analyzer_status"
fi

echo "Static analysis passed: no issues found."
