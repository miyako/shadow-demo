// ShadowDemo_Presets
// The six shadow styles, each with the options that show it at its best.
// Index order is the gallery order in the form.
#DECLARE()->$presets : Collection

var $p : Object

$presets:=[]

$p:=New object()
$p["type"]:="drop"
$p["subject"]:="card"
$p["caption"]:="classic elevation, lit from the top left"
$p["options"]:=New object("type"; "drop"; "blur"; 18; "opacity"; 0.35; \
"offset-x"; 12; "offset-y"; 16; "color"; "#111827"; "canvas-expand"; 40)
$presets.push($p)

$p:=New object()
$p["type"]:="contact"
$p["subject"]:="badge"
$p["caption"]:="tight shadow under something resting on a surface"
$p["options"]:=New object("type"; "contact"; "blur"; 8; "opacity"; 0.55; \
"scale"; 0.98; "color"; "#111827"; "canvas-expand"; 30)
$presets.push($p)

$p:=New object()
$p["type"]:="curved"
$p["subject"]:="card"
$p["caption"]:="the card lifts away along its bottom edge"
$p["options"]:=New object("type"; "curved"; "edge"; "bottom"; "curve-depth"; 28; \
"blur"; 6; "opacity"; 0.45; "color"; "#111827"; "canvas-expand"; 40)
$presets.push($p)

$p:=New object()
$p["type"]:="long"
$p["subject"]:="wordmark"
$p["caption"]:="dramatic 45° sweep, the flat-design favourite"
$p["options"]:=New object("type"; "long"; "angle"; 45; "fade"; "linear"; \
"opacity"; 0.3; "color"; "#111827"; "canvas-expand"; 30)
$presets.push($p)

$p:=New object()
$p["type"]:="perspective"
$p["subject"]:="eyebrow"
$p["caption"]:="projected onto a ground plane from a virtual light"
// Positive light coordinates only: the CLI parses "--light-x -1" as an option
// named "-1", so negative numeric values cannot be passed through the
// component (see Documentation/findings.md).
$p["options"]:=New object("type"; "perspective"; "light-x"; 1; "light-y"; 1; \
"light-z"; 28; "blur"; 8; "opacity"; 0.45; "color"; "#111827"; "canvas-expand"; 50)
$presets.push($p)

$p:=New object()
$p["type"]:="inner"
$p["subject"]:="star"
$p["caption"]:="inset shadow: the pressed-button look"
$p["options"]:=New object("type"; "inner"; "blur"; 14; "opacity"; 0.65; \
"offset-x"; 6; "offset-y"; 6; "color"; "#000000"; "canvas-expand"; 20)
$presets.push($p)

return $presets
