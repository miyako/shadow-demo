//%attributes = {"invisible":true}
// compileTest — whole-project compile, report to output/compile.json.
// `tool4d` cannot compile through a component's class store in every build, but
// with the component staged in Components/ this project compiles clean on
// 21.2 LTS (100694), and that is the pass that catches what the interpreter and
// `4dlsp check-syntax` both forgive. Run it with scripts/compile.sh.
MESSAGES OFF

var $r : Object

$r:=Compile project({targets: ["arm64_macOS_lib"; "x86_64_generic"]})

var $out : 4D.Folder
$out:=Folder("/PACKAGE/output")

var $made : Boolean
$made:=$out.create()

File("/PACKAGE/output/compile.json").setText(JSON Stringify($r; *))
QUIT 4D
