// ShadowLab_Open
// Opens the Shadow Lab window. Called without parameters from On Startup or a
// menu item; it hops to worker 1, which owns the window, and reuses an
// already-open window instead of opening a second one.
#DECLARE($params : Object)

var $title : Text
var $window; $left; $top; $right; $bottom : Integer
var $i : Integer

If (Count parameters=0)
	CALL WORKER(1; Current method name; {})
	return 
End if 

SET MENU BAR(1)

$title:="Shadow Lab"

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If ((Window process($window)=Current process) && (Get window title($window)=$title))
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return 
	End if 
End for 

$window:=Open form window("ShadowLab"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("ShadowLab"; {}; *)
