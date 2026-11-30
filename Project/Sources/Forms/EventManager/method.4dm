// EventManager form method
var $event : Object
$event:=FORM Event

Case of 
	: ($event.code=On Unload)
		  // persist edits made directly in the event fields
		Form.event.save()
End case 
