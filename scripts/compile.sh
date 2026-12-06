#!/usr/bin/env bash
# Whole-project compile check: the interpreter and `4dlsp check-syntax` both
# forgive defects this pass reports (undeclared variables such as `Is number`,
# `Round` called with one parameter, form variables missing a Compiler method).
#
# Usage: ./scripts/compile.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ ! -x "$ROOT/Components/shadow.4dbase/Resources/bin/macOS/shadow-cli" ]]; then
	echo "==> staging the component first"
	"$ROOT/scripts/stage_component.sh"
fi

TOOL4D="${TOOL4D:-$(/usr/bin/find /Applications -maxdepth 5 -name tool4d -type f -path '*/Contents/MacOS/*' | sort | tail -1)}"
if [[ -z "${TOOL4D}" || ! -x "${TOOL4D}" ]]; then
	echo "no tool4d found; set TOOL4D=/path/to/tool4d" >&2
	exit 1
fi

REPORT="$ROOT/output/compile.json"
rm -f "$REPORT"

echo "==> compiling with $TOOL4D"
"$TOOL4D" --project "$ROOT/Project/ShadowDemo.4DProject" \
	--startup-method=compileTest --dataless --skip-onstartup >/dev/null 2>&1 || true

if [[ ! -f "$REPORT" ]]; then
	echo "compiler produced no report; the run never reached Compile project" >&2
	exit 1
fi

python3 - "$REPORT" <<'PY'
import json
import sys

report = json.load(open(sys.argv[1]))
errors = report.get("errors") or []
warnings = report.get("warnings") or []
for e in errors:
    where = e.get("code", {}).get("methodName", "?")
    print(f"  error {where}:{e.get('line')} {e.get('message')}")
for w in warnings:
    where = w.get("code", {}).get("methodName", "?")
    print(f"  warn  {where}:{w.get('line')} {w.get('message')}")
print(f"\ncompile success={report.get('success')} errors={len(errors)} warnings={len(warnings)}")
sys.exit(0 if (report.get("success") and not errors) else 1)
PY
