// Start -- application entry point (On Startup, menu item)
// Non-blocking startup window pattern (4dstartup skill):
// re-runs in worker 1 so the "already open?" check sees the first window.
#DECLARE($params : Object)

var $title : Text
var $window; $left; $top; $right; $bottom : Integer

If (Count parameters=0)
	SeedDatabase
	CALL WORKER(1; Current method name; {})
	return 
End if 

$title:="イベント来場者管理"
ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
var $i : Integer
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)=$title)
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return 
	End if 
End for 

SET MENU BAR(1)
$window:=Open form window("Launcher"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("Launcher"; $params; *)
