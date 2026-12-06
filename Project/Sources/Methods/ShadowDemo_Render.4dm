// ShadowDemo_Render
// One subject + one option set -> two CLI calls (composite and shadow layer).
// The component writes PNG files; the demo reads them back as pictures.
//   * file mode is the only mode a headless 4D can verify (see Documentation/findings.md)
//   * READ PICTURE FILE needs a platform path, so the demo passes .platformPath
// Never raises: every outcome is reported in the returned object, so the same
// method can drive the form and the headless acceptance run.
#DECLARE($subject : Text; $options : Object)->$render : Object

var $tool : Object
var $input; $outComposite; $outShadow : 4D.File
var $composite; $shadow : Object
var $pic; $shadowPic : Picture
var $start : Integer

$render:=New object("ok"; False; "error"; New object("code"; ""; "message"; ""))

$input:=Folder("/RESOURCES/demo").file($subject+".png")
If (Not($input.exists))
	$render.error:=New object("code"; "missing_subject"; "message"; "No such subject: "+$input.path)
	return $render
End if 

$tool:=ShadowDemo_Tool()
$outComposite:=Folder(Temporary folder; fk platform path).file("shadowdemo-"+Generate UUID+".png")
$outShadow:=Folder(Temporary folder; fk platform path).file("shadowdemo-"+Generate UUID+"-shadow.png")

$start:=Milliseconds
$composite:=$tool.generate($input; $outComposite; $options)
$shadow:=$tool.shadowOnly($input; $outShadow; $options)
$render["ms"]:=Milliseconds-$start

$render["subject"]:=$subject
$render["options"]:=$options
If (Value type($composite.value)=Is object)
	$render["width"]:=$composite.value.width
	$render["height"]:=$composite.value.height
End if 

If (Bool($composite.ok) & $outComposite.exists)
	READ PICTURE FILE($outComposite.platformPath; $pic)
	$render["ok"]:=(Value type($pic)=Is picture)
	If ($render.ok)
		$render["picture"]:=$pic
	End if 
	If (Bool($shadow.ok) & $outShadow.exists)
		READ PICTURE FILE($outShadow.platformPath; $shadowPic)
		$render["shadowPicture"]:=$shadowPic
	End if 
Else 
	$render["error"]:=$composite.error
End if 

$outComposite.delete()
$outShadow.delete()

return $render
