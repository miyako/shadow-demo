// ShadowDemo_SelfTest
// Headless acceptance run: every preset in file mode, a shadow-only pass, one
// rejection, introspection, and a picture-mode probe whose verdict depends on
// whether the host can decode PNG at all.
// Drive it with scripts/selftest.sh.
#DECLARE()->$result : Object

var $presets : Collection
var $p; $render; $check : Object
var $cases : Collection
var $tool : Object
var $start : Integer
var $decodePng : Boolean
var $probe : Picture
var $expected : Collection
var $fails : Collection
var $got : Object
var $i : Integer
var $key : Text

$presets:=ShadowDemo_Presets()
$cases:=[]
$start:=Milliseconds

// Can this host decode a PNG into a picture? On a host without picture codecs
// the picture-mode case is reported as skipped instead of failed.
READ PICTURE FILE(Folder("/RESOURCES/demo").file("card.png").platformPath; $probe)
$decodePng:=(Value type($probe)=Is picture) & (Picture size($probe)>0)

For each ($p; $presets)
	$check:=ShadowDemo_FileCheck(String($p.subject); $p.options; False)
	$cases.push(New object( \
	"case"; "generate/"+String($p.type); \
	"subject"; String($p.subject); \
	"ok"; Bool($check.ok); \
	"png"; Bool($check.png); \
	"bytes"; $check.bytes; \
	"width"; $check.width; \
	"height"; $check.height; \
	"ms"; $check.ms; \
	"error"; $check.error))
End for each 

$check:=ShadowDemo_FileCheck("card"; (ShadowDemo_Presets()[0]).options; True)
$cases.push(New object( \
"case"; "shadowOnly/drop"; \
"subject"; "card"; \
"ok"; Bool($check.ok); \
"png"; Bool($check.png); \
"bytes"; $check.bytes; \
"ms"; $check.ms; \
"error"; $check.error))

// a rejection must be an envelope, not an exception
$check:=ShadowDemo_FileCheck("card"; New object("type"; "glow"; "opacity"; 0.4); False)
$cases.push(New object( \
"case"; "reject/glow"; \
"ok"; (Not(Bool($check.ok))) & (String($check.error.code)="E_ARGS"); \
"error"; $check.error))

// picture mode: in-process render without touching the disk
$render:=ShadowDemo_Render("card"; (ShadowDemo_Presets()[0]).options)
$cases.push(New object( \
"case"; "generatePicture/drop"; \
"ok"; (Bool($render.ok) & $decodePng); \
"skipped"; (Bool($render.ok) & (Not($decodePng))); \
"note"; Choose($decodePng; ""; "host cannot decode PNG into a picture (no picture codecs)"); \
"width"; $render.width; \
"height"; $render.height; \
"ms"; $render.ms; \
"error"; $render.error))

// Preset -> form fields. This is the one place a silent wrong-answer bug
// lived: `Value type($v)=Is number` is always false, so every field kept its
// default and the rulers disagreed with the picture. Only the compiler reported
// it (Documentation/findings.md, finding 9), so the acceptance run asserts the
// numbers literally instead of mirroring the implementation.
$expected:=New collection( \
New object("type"; "drop"; "blur"; 18; "opacityPct"; 35; "offset"; 12; "angle"; 45; "depth"; 20); \
New object("type"; "contact"; "blur"; 8; "opacityPct"; 55; "offset"; 8; "angle"; 45; "depth"; 20); \
New object("type"; "curved"; "blur"; 6; "opacityPct"; 45; "offset"; 8; "angle"; 45; "depth"; 28); \
New object("type"; "long"; "blur"; 10; "opacityPct"; 30; "offset"; 8; "angle"; 45; "depth"; 20); \
New object("type"; "perspective"; "blur"; 8; "opacityPct"; 45; "offset"; 8; "angle"; 45; "depth"; 28); \
New object("type"; "inner"; "blur"; 14; "opacityPct"; 65; "offset"; 6; "angle"; 45; "depth"; 20))

$fails:=[]
For ($i; 0; $expected.length-1)
	$got:=ShadowDemo_Fields($presets[$i].options)
	For each ($key; New collection("blur"; "opacityPct"; "offset"; "angle"; "depth"))
		If (Num($got[$key])#Num($expected[$i][$key]))
			$fails.push(String($expected[$i].type)+"."+$key+" got "+String($got[$key])+" want "+String($expected[$i][$key]))
		End if 
	End for each 
End for 

$cases.push(New object( \
"case"; "fields/presets"; \
"ok"; ($fails.length=0); \
"error"; Choose(($fails.length=0); Null; $fails.join("; "))))

$tool:=ShadowDemo_Tool()

$result:=New object( \
"totalMs"; Milliseconds-$start; \
"pictureDecode"; $decodePng; \
"cases"; $cases; \
"version"; $tool.version(); \
"capabilities"; $tool.capabilities())

var $c : Object
var $failed : Integer

$failed:=0
For each ($c; $cases)
	If ((Not(Bool($c.ok))) & (Not(Bool($c.skipped))))
		$failed:=$failed+1
	End if 
End for each 

$result["failed"]:=$failed
$result["passed"]:=($failed=0)
