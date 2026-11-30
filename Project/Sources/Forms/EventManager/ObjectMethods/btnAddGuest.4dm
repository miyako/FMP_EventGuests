// btnAddGuest -- create a new guest for this event, then open the editor
var $guest : cs.GuestsEntity
$guest:=ds.Guests.new()
$guest.name:=""
$guest.eventID:=Form.event.ID
$guest.guestCode:=NewGuestCode
$guest.perEventNumber:=Form.guests.length+1
$guest.save()

Form.guests:=Form.event.guests.orderBy("perEventNumber")
Form.selectedGuest:=$guest

OpenGuestEditor($guest)
Form.guests:=Form.event.guests.orderBy("perEventNumber")
