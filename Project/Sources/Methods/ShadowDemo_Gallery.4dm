// ShadowDemo_Gallery
// Renders the six thumbnails. This is the slowest thing the demo does
// (six styles × two CLI launches), so the form runs it from On Timer rather
// than from On Load: the window is already on screen when it happens.
#DECLARE()->$ms : Integer

var $presets : Collection
var $keys : Collection
var $p; $render : Object
var $options : Object
var $start : Integer
var $i : Integer
var $key : Text

$keys:=New collection("galDrop"; "galContact"; "galCurved"; "galLong"; "galPerspective"; "galInner")
$presets:=ShadowDemo_Presets()

$start:=Milliseconds
For ($i; 0; $presets.length-1)
	$p:=$presets[$i]
	// A thumbnail is judged next to five others, so it is rendered on a fixed
	// white plate instead of transparent: the form's chrome follows the system
	// appearance, but a near-black shadow needs a substrate that does not.
	$options:=OB Copy($p.options; True)
	$options["background"]:="#FFFFFF"
	$render:=ShadowDemo_Render(String($p.subject); $options)
	$key:=$keys[$i]
	Form[$key]:=$render.picture
End for 

return Milliseconds-$start
