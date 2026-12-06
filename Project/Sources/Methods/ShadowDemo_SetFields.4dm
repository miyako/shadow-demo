// ShadowDemo_SetFields
// Loads a preset into the form fields, so the rulers always describe what is
// on the stage. A preset may omit a parameter; the field then keeps its default.
#DECLARE($preset : Object)

var $fields : Object

$fields:=ShadowDemo_Fields($preset.options)

Form.type:=String($preset.type)
Form.subject:=String($preset.subject)
Form.blur:=$fields.blur
Form.opacityPct:=$fields.opacityPct
Form.offset:=$fields.offset
Form.angle:=$fields.angle
Form.depth:=$fields.depth

If (Value type($fields.colour)=Is text)
	Form.colour:=$fields.colour
End if 
