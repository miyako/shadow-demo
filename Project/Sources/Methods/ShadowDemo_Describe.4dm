// ShadowDemo_Describe
// Turns a render result into the two text blocks shown in the form:
// `info` explains the envelope, `status` reports the outcome.
#DECLARE($render : Object)->$texts : Object

var $info; $status; $code; $message : Text
var $error : Variant

$info:=""
$status:=""

If (Bool($render.ok))
	$status:="OK  ·  "+String($render.width)+" × "+String($render.height)+" px  ·  "+String($render.ms)+" ms"+Char(13)
	$status:=$status+"two shadow-cli process launches"
	$info:="options sent to shadow-cli"+Char(13)+JSON Stringify($render.options)+Char(13)+Char(13)
	$info:=$info+"value returned by the component"+Char(13)
	$info:=$info+"ok:true · width:"+String($render.width)+" · height:"+String($render.height)+Char(13)
	$info:=$info+"picture:4D.Picture (PNG, alpha preserved)"
Else 
	$error:=$render.error
	$code:="unknown"
	$message:=""
	If (Value type($error)=Is object)
		$code:=String($error.code)
		$message:=String($error.message)
	End if 
	$status:="REJECTED  ·  "+$code+Char(13)+$message
	$info:="options sent to shadow-cli"+Char(13)
	If (Value type($render.options)=Is object)
		$info:=$info+JSON Stringify($render.options)
	End if 
	$info:=$info+Char(13)+Char(13)+"error envelope"+Char(13)+"ok:false · code:"+$code+Char(13)+"message:"+$message
End if 

return New object("info"; $info; "status"; $status)
