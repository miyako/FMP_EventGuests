// lbEvents -- double click opens the event manager
var $event : Object
$event:=FORM Event

Case of 
	: ($event.code=On Double Clicked)
		If (Form.selectedEvent#Null)
			OpenEventManager(Form.selectedEvent)
		End if 
End case 
