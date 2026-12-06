// On Clicked: apply the preset of the clicked thumbnail.
// One method for all six buttons: the object name carries the type.
var $type : Text
$type:=Lowercase(Replace string(FORM Event.objectName; "btnGal"; ""))
ShadowDemo_ApplyPreset($type)
