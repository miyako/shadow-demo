// ShadowDemo_Fields
// Preset options -> the five form fields that the rulers drive.
#DECLARE($options : Object)->$fields : Object

var $v : Variant

$fields:=New object("blur"; 10; "opacityPct"; 40; "offset"; 8; "angle"; 45; "depth"; 20)

If ($options=Null)
	return $fields
End if 

$v:=OB Get($options; "blur")
If (Value type($v)=Is number)
	$fields.blur:=Num($v)
End if 

$v:=OB Get($options; "opacity")
If (Value type($v)=Is number)
	$fields.opacityPct:=Round(Num($v)*100)
End if 

$v:=OB Get($options; "offset-x")
If (Value type($v)=Is number)
	$fields.offset:=Num($v)
End if 

$v:=OB Get($options; "angle")
If (Value type($v)=Is number)
	$fields.angle:=Num($v)
End if 

$v:=OB Get($options; "curve-depth")
If (Value type($v)=Is number)
	$fields.depth:=Num($v)
Else 
	$v:=OB Get($options; "light-z")
	If (Value type($v)=Is number)
		$fields.depth:=Num($v)
	End if 
End if 

$v:=OB Get($options; "color")
If (Value type($v)=Is text)
	$fields.colour:=$v
End if 

return $fields
