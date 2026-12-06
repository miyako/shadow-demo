#!/usr/bin/env bash
# Headless acceptance run for the Shadow Lab demo.
#
#   scripts/selftest.sh                 # first tool4d found in /Applications
#   TOOL4D=/path/to/tool4d scripts/selftest.sh
#
# Runs the whole-project compile first (scripts/compile.sh -- the pass that finds
# what the interpreter and `4dlsp check-syntax` forgive), then ShadowDemo_SelfTest
# through tool4d (no window, no data file), and prints the JSON report written to
# output/selftest.json. Set SKIP_COMPILE=1 to run the runtime cases only.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -z "${TOOL4D:-}" ]]; then
	TOOL4D="$(/usr/bin/find /Applications -maxdepth 5 -name tool4d -type f -path '*/Contents/MacOS/*' 2>/dev/null | sort | tail -1 || true)"
fi
if [[ -z "${TOOL4D}" || ! -x "${TOOL4D}" ]]; then
	echo "tool4d not found; install 4D or set TOOL4D=/path/to/tool4d" >&2
	exit 1
fi

if [[ ! -f "$ROOT/Components/shadow.4dbase/Project/Sources/Classes/Generator.4dm" ]]; then
	echo "==> component not staged, running scripts/stage_component.sh"
	"$ROOT/scripts/stage_component.sh"
fi

if [[ "${SKIP_COMPILE:-0}" != "1" ]]; then
	if ! TOOL4D="$TOOL4D" "$ROOT/scripts/compile.sh"; then
		echo "compile check failed: fix the reported errors before the runtime run" >&2
		exit 1
	fi
fi

echo "==> tool4d: $TOOL4D"
rm -f "$ROOT/output/selftest.json"

"$TOOL4D" \
	--project "$ROOT/Project/ShadowDemo.4DProject" \
	--startup-method=ShadowDemo_SelfTestRun \
	--skip-onstartup \
	--dataless 2>&1 | grep -v '^PackageManager ' || true

if [[ ! -f "$ROOT/output/selftest.json" ]]; then
	echo "FAILED: no output/selftest.json (the run aborted before reporting)" >&2
	exit 1
fi

python3 - "$ROOT/output/selftest.json" <<'PY'
import json
import sys

report = json.load(open(sys.argv[1]))
for case in report["cases"]:
    status = "ok  " if case.get("ok") else ("skip" if case.get("skipped") else "FAIL")
    detail = case.get("bytes") or ""
    err = case.get("error")
    # `error` is an envelope object for component failures and a plain string
    # for the wiring checks, so read both shapes.
    error = err.get("message", "") if isinstance(err, dict) else (err or "")
    print(f"  {status} {case['case']:<28} {detail:>8} {error}")
print(f"\n{report['version']['value']['version']} | {len(report['cases'])} cases | "
      f"failed {report['failed']} | {report['totalMs']} ms")
sys.exit(0 if report["passed"] else 1)
PY
