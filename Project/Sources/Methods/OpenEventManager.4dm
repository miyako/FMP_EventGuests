// OpenEventManager -- open the management window for one event
#DECLARE($event : Object)

var $data : Object
$data:=New object
$data.event:=$event
$data.guests:=$event.guests.orderBy("perEventNumber")

var $title : Text
var $window : Integer
$title:="イベント管理 - "+$event.name
$window:=Open form window("EventManager"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("EventManager"; $data; *)
