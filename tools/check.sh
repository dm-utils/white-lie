#!/bin/bash
# Local check, same steps as CI: import, game tests, translation sync tests, budgets. Fails on leak warnings too.
# Usage: bash tools/check.sh (from the repo root)
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
timeout 600 godot --headless --path . --import > /dev/null 2>&1 || { echo "import failed"; exit 1; }
out=$(timeout 300 godot --headless --path . res://tests/run_tests.tscn -- --no-crash-reports --no-network 2>&1)
rc=$?
echo "game: $(echo "$out" | grep -E '^tests:')"
[ $rc = 0 ] || { echo "$out" | grep -E 'FAIL'; fail=1; }
if echo "$out" | grep -q -i -E 'leaked|still in use'; then
	echo "$out" | grep -i -E 'leaked|still in use'
	fail=1
fi
python3 -I tools/test_i18n_sync.py > /dev/null 2>&1 || { echo "i18n sync tests failed"; fail=1; }
python3 -I tools/check_budgets.py > /dev/null 2>&1 || { echo "budgets failed"; fail=1; }
[ $fail = 0 ] && echo "check ok" || echo "check failed"
exit $fail
