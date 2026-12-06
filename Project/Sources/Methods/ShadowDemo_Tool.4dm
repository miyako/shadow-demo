// ShadowDemo_Tool
// Returns a component instance for this platform.
// Not cached: Storage is a shared object and a class instance cannot be stored
// in one ("Not supported value type in a shared object"), so the demo builds a
// fresh instance per render. Constructing one only resolves the CLI path.
#DECLARE()->$tool : Object

var $target : Text

If (Is Windows)
	$target:="Windows-x64"
Else 
	$target:="macOS-universal"
End if 

return cs.Shadow.Generator.new($target)
