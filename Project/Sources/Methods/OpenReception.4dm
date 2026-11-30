// OpenReception -- open the 受付 (check-in) window for one event
#DECLARE($event : Object)

var $data : Object
$data:=New object
$data.event:=$event
$data.codeInput:=""
$data.checked:=New collection

var $title : Text
var $window : Integer
$title:="受付画面 - "+$event.name
$window:=Open form window("Reception"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("Reception"; $data; *)
