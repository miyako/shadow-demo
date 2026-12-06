// ShadowDemo_Fields
// Preset options -> the five form fields that the rulers drive.
// `Value type($v)=Is number` is NOT a valid guard: `Is number` is not a Value
// type constant, so it evaluates to 0 and the test is silently always false
// (written as `#` it is silently always true). The compiler reports it, the
// interpreter and `check-syntax` do not — hence the explicit three-way test.
#DECLARE($options : Object)->$fields : Object

var $v : Variant
var $type : Integer
var $isNum : Boolean

$fields:=New object("blur"; 10; "opacityPct"; 40; "offset"; 8; "angle"; 45; "depth"; 20)

If ($options=Null)
	return $fields
End if 

$v:=OB Get($options; "blur")
$type:=Value type($v)
$isNum:=(($type=Is real) | ($type=Is longint) | ($type=Is integer))
If ($isNum)
	$fields.blur:=Num($v)
End if 

$v:=OB Get($options; "opacity")
$type:=Value type($v)
If (($type=Is real) | ($type=Is longint) | ($type=Is integer))
	$fields.opacityPct:=Round(Num($v)*100; 0)   // Round needs 2 parameters to compile in 21.x
End if 

$v:=OB Get($options; "offset-x")
$type:=Value type($v)
If (($type=Is real) | ($type=Is longint) | ($type=Is integer))
	$fields.offset:=Num($v)
End if 

$v:=OB Get($options; "angle")
$type:=Value type($v)
If (($type=Is real) | ($type=Is longint) | ($type=Is integer))
	$fields.angle:=Num($v)
End if 

$v:=OB Get($options; "curve-depth")
$type:=Value type($v)
If (($type=Is real) | ($type=Is longint) | ($type=Is integer))
	$fields.depth:=Num($v)
Else 
	$v:=OB Get($options; "light-z")
	$type:=Value type($v)
	If (($type=Is real) | ($type=Is longint) | ($type=Is integer))
		$fields.depth:=Num($v)
	End if 
End if 

$v:=OB Get($options; "color")
If (Value type($v)=Is text)
	$fields.colour:=$v
End if 

return $fields
