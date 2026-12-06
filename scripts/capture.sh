#!/usr/bin/env bash
# Regenerate Documentation/images/shadowlab-runtime.png with the full 4D app.
#
# tool4d cannot run a form (DIALOG is dismissed before a screenshot can be
# taken), so this uses the GUI binary and the three startup methods that ship
# with the 4dcli skill. They are copied in for the run and removed again: the
# demo project itself has no capture code.
#
# Usage: ./scripts/capture.sh [output.png]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${1:-$ROOT/Documentation/images/shadowlab-runtime.png}"
SKILL="$ROOT/.agents/skills/4dcli/assets"
METHODS="$ROOT/Project/Sources/Methods"
ADDED=()

if [[ ! -x "$ROOT/Components/shadow.4dbase/Resources/bin/macOS/shadow-cli" ]]; then
	echo "==> staging the component first"
	"$ROOT/scripts/stage_component.sh"
fi

FOURD="${FOURD:-$(/usr/bin/find /Applications -maxdepth 3 -name '4D.app' -type d | sort | tail -1)}"
if [[ -z "${FOURD}" || ! -x "$FOURD/Contents/MacOS/4D" ]]; then
	echo "no 4D.app found; set FOURD=/Applications/4D 21.2 LTS (100694)/4D.app" >&2
	exit 1
fi

cleanup() {
	local f
	for f in "${ADDED[@]:-}"; do
		[[ -n "$f" ]] && rm -f "$METHODS/$f"
	done
}
trap cleanup EXIT

for name in dialog_screenshot goto_page_then_screenshot screenshot_and_accept; do
	cp "$SKILL/$name.4dm" "$METHODS/$name.4dm"
	ADDED+=("$name.4dm")
done

# The form fills its six gallery thumbnails from On Timer. CALL FORM runs in
# the form's own process, so DELAY PROCESS there does not let that timer run:
# the capture would always show six empty cells. Render the gallery directly
# instead, then give the window a moment to repaint.
python3 - <<'PYCAP' "$METHODS/screenshot_and_accept.4dm"
import pathlib, sys
p = pathlib.Path(sys.argv[1])
s = p.read_text()
trigger = """	var $galleryMs : Integer
	If (Form#Null)
		If (Form.galleryPending=True)
			Form.galleryPending:=False
			$galleryMs:=ShadowDemo_Gallery()
		End if 
	End if 
	DELAY PROCESS(Current process; 300)
"""
s = s.replace("\tvar $screenshot : Picture\n", trigger + "\tvar $screenshot : Picture\n", 1)
p.write_text(s)
PYCAP

mkdir -p "$(dirname "$OUT")"
rm -f "$OUT"

echo "==> capturing Shadow Lab to $OUT"
"$FOURD/Contents/MacOS/4D" \
	--project "$ROOT/Project/ShadowDemo.4DProject" \
	--startup-method=dialog_screenshot \
	--user-param "ShadowLab:1:$OUT" \
	--skip-onstartup >/dev/null 2>&1 || true

if [[ -f "$OUT" ]]; then
	echo "==> wrote $OUT ($(wc -c <"$OUT" | tr -d ' ') bytes)"
else
	echo "capture failed: $OUT missing" >&2
	exit 1
fi
