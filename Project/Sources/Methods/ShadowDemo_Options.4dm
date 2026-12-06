// ShadowDemo_Options
// Form fields -> shadow-cli options. Only the parameters that matter for the
// selected style are sent: the component rejects unknown keys before launch,
// and the CLI rejects out-of-range values with E_ARGS.
#DECLARE($fields : Object)->$options : Object

var $type : Text

$type:=String($fields.type)

$options:=New object()
$options["type"]:=$type
$options["blur"]:=Num($fields.blur)
$options["opacity"]:=(Num($fields.opacityPct))/100
$options["color"]:=String($fields.colour)
$options["background"]:="transparent"
$options["canvas-expand"]:=40

Case of 
	: ($type="drop")
		$options["offset-x"]:=Num($fields.offset)
		$options["offset-y"]:=Num($fields.offset)
	: ($type="contact")
		$options["scale"]:=0.98
	: ($type="curved")
		$options["edge"]:="bottom"
		$options["curve-depth"]:=Num($fields.depth)
	: ($type="long")
		$options["angle"]:=Num($fields.angle)
		$options["fade"]:="linear"
	: ($type="perspective")
		$options["light-x"]:=-1
		$options["light-y"]:=-1
		$options["light-z"]:=Num($fields.depth)
	: ($type="inner")
		$options["offset-x"]:=Num($fields.offset)
		$options["offset-y"]:=Num($fields.offset)
End case 

return $options
