// ShadowDemo_ApplyPreset
// Applies a preset by its shadow type: "drop", "contact", "curved",
// "long", "perspective" or "inner".
#DECLARE($type : Text)->$render : Object

var $presets : Collection
var $i : Integer

$render:=New object("ok"; False)
$presets:=ShadowDemo_Presets()

For ($i; 0; $presets.length-1)
	If (String($presets[$i].type)=$type)
		return ShadowDemo_ApplyAt($i)
	End if 
End for 

return $render
