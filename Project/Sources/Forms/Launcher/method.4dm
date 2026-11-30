// Launcher form method
var $event : Object
$event:=FORM Event

Case of 
	: ($event.code=On Load)
		Form.events:=ds.Events.all().orderBy("eventDate asc")
		Form.selectedEvent:=Form.events.first()
End case 
