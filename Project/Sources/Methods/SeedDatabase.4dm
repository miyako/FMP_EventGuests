// SeedDatabase -- rebuild the sample data from Resources/seed.json
// The seed was extracted verbatim from the original FileMaker file with
// fmp2json (see docs/PORTING.md); run only when the database is empty.
var $settings : cs.SettingsEntity

$settings:=ds.Settings.all().first()
If ($settings=Null)
	var $seed : Object
	$seed:=JSON Parse(File("/RESOURCES/seed.json").getText())

	$settings:=ds.Settings.new()
	$settings.companyName:=$seed.settings.companyName
	$settings.adminPassword:=$seed.settings.adminPassword
	$settings.save()

	var $events : Object
	var $event : cs.EventsEntity
	For each ($events; $seed.events)
		$event:=ds.Events.new()
		$event.name:=$events.name
		$event.venue:=$events.venue
		$event.eventDate:=Date($events.date)
		$event.eventTime:=Time($events.time)
		$event.save()
		$events.ID:=$event.ID
	End for each 

	var $guests : Object
	var $guest : cs.GuestsEntity
	For each ($guests; $seed.guests)
		$guest:=ds.Guests.new()
		$guest.name:=$guests.name
		$guest.eventID:=$guests.eventNo
		$guest.attended:=$guests.attended
		$guest.invitationCreated:=$guests.invitationCreated
		$guest.guestCode:=$guests.guestCode
		$guest.email:=$guests.email
		$guest.uuid:=$guests.guestCode
		$guest.perEventNumber:=$guests.perEventNumber
		$guest.mailSent:=$guests.mailSent
		$guest.save()
	End for each 
End if 
