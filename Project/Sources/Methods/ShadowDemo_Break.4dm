// ShadowDemo_Break
// Sends a shadow type the CLI does not know. The point of the button is the
// envelope, not the error: nothing is raised, `ok` is false and the CLI's own
// E_ARGS code comes back in `error.code`.
#DECLARE()->$render : Object

var $options : Object

$options:=ShadowDemo_Options(Form)
$options["type"]:="glow"

$render:=ShadowDemo_Render(String(Form.subject); $options)
ShadowDemo_Present($render)

return $render
