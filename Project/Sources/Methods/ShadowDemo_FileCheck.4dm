// ShadowDemo_FileCheck
// File-mode pass used by the headless acceptance run: the component writes a PNG
// to the temporary folder and the demo checks the bytes on disk.
// Picture mode is not usable here because a headless 4D cannot decode PNG
// (READ PICTURE FILE returns an empty picture), so the byte check is what the
// CI run can actually assert.
#DECLARE($subject : Text; $options : Object; $pngOnly : Boolean)->$check : Object

var $tool : Object
var $input; $out : 4D.File
var $composite : Object
var $start : Integer

$check:=New object("ok"; False; "error"; New object("code"; ""; "message"; ""))

$input:=Folder("/RESOURCES/demo").file($subject+".png")
If (Not($input.exists))
	$check.error:=New object("code"; "missing_subject"; "message"; "No such subject: "+$input.path)
	return $check
End if 

$out:=Folder(Temporary folder; fk platform path).file("shadowdemo-"+Generate UUID+".png")

$tool:=ShadowDemo_Tool()
$start:=Milliseconds
If ($pngOnly)
	$composite:=$tool.shadowOnly($input; $out; $options)
Else 
	$composite:=$tool.generate($input; $out; $options)
End if 
$check["ms"]:=Milliseconds-$start

If (Not(Bool($composite.ok)))
	$check.error:=$composite.error
Else 
	$check["ok"]:=True
	If (Value type($composite.value)=Is object)
		$check["width"]:=$composite.value.width
		$check["height"]:=$composite.value.height
	End if 
	$check["exists"]:=$out.exists
	If ($out.exists)
		$check["bytes"]:=$out.size
		// A decodable PNG is far larger than 100 bytes; the envelope already
		// reported the dimensions the CLI produced.
		$check["png"]:=((Value type($out.size)=Is real) & ($out.size>100))
		$out.delete()
	End if 
End if 

return $check
