// ShadowDemo_Gallery
// Renders the six thumbnails. This is the slowest thing the demo does
// (six styles × two CLI launches), so the form runs it from On Timer rather
// than from On Load: the window is already on screen when it happens.
#DECLARE()->$ms : Integer

var $presets : Collection
var $keys : Collection
var $p; $render : Object
var $start : Integer
var $i : Integer
var $key : Text

$keys:=New collection("galDrop"; "galContact"; "galCurved"; "galLong"; "galPerspective"; "galInner")
$presets:=ShadowDemo_Presets()

$start:=Milliseconds
For ($i; 0; $presets.length-1)
	$p:=$presets[$i]
	$render:=ShadowDemo_Render(String($p.subject); $p.options)
	$key:=$keys[$i]
	Form[$key]:=$render.picture
End for 

return Milliseconds-$start
