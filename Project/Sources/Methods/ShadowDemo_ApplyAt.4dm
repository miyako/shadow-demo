// ShadowDemo_ApplyAt
// Applies one preset by index (0-based) and renders it.
#DECLARE($index : Integer)->$render : Object

var $presets : Collection

$render:=New object("ok"; False)
$presets:=ShadowDemo_Presets()

If (($index<0) || ($index>($presets.length-1)))
	return $render
End if 

ShadowDemo_SetFields($presets[$index])

return ShadowDemo_Apply()
