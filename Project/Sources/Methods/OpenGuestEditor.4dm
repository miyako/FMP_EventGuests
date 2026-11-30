// OpenGuestEditor -- open the guest editor for one guest entity
#DECLARE($guest : Object)

var $data : Object
$data:=New object
$data.guest:=$guest

var $window : Integer
$window:=Open form window("GuestEdit"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("GuestEdit"; $data)
$guest.save()
CLOSE WINDOW($window)
