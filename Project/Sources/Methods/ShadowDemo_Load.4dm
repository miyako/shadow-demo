// ShadowDemo_Load
// Form On Load: defaults, introspection, first render. The six thumbnails are
// left to On Timer so the window appears immediately.
#DECLARE()

var $presets : Collection
var $tool; $version : Object

Form.shadowOnly:=False
Form.tourOn:=False
Form.tourIndex:=0
Form.galleryPending:=True
Form.subjectPicture:=Null
Form.shadowPicture:=Null
Form.stagePicture:=Null
Form.statusText:="calling shadow-cli..."
Form.infoText:=""

$presets:=ShadowDemo_Presets()
ShadowDemo_SetFields($presets[0])

$tool:=ShadowDemo_Tool()
$version:=$tool.version()
If (Bool($version.ok))
	Form.versionText:="shadow-cli "+String($version.value.version)+" · protocol "+String($version.value.protocol)
Else 
	Form.versionText:="shadow component not available"
End if 

ShadowDemo_Apply()

SET TIMER(5)
