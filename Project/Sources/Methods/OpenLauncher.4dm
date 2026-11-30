// OpenLauncher -- open the launcher window in the current process
var $window : Integer
$window:=Open form window("Launcher"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE("イベント来場者管理"; $window)
DIALOG("Launcher"; New object; *)
