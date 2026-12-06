// ShadowDemo_SelfTestRun
// tool4d startup method. Runs the self test, writes the result next to the
// project (output/selftest.json) and quits. See scripts/selftest.sh.
#DECLARE($params : Object)

var $result : Object
var $file : 4D.File

$result:=ShadowDemo_SelfTest()

$file:=File("/PACKAGE/output/selftest.json")
If (Not($file.parent.exists))
	$file.parent.create()
End if 
$file.setText(JSON Stringify($result; *))

QUIT 4D
