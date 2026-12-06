// ShadowDemo_Apply
// Renders whatever the form currently holds and shows it. Every control in the
// form ends up here, so the UI has exactly one path to the component.
#DECLARE()->$render : Object

var $options : Object

$options:=ShadowDemo_Options(Form)
$render:=ShadowDemo_Render(String(Form.subject); $options)
ShadowDemo_Present($render)

return $render
