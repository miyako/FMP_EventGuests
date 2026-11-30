// TestInvitations -- GUI-only: run the QR + PDF invitation flow for one event
// and write a report to /PACKAGE/output/invitations.json
ON ERR CALL("dump_on_err"; ek local)
LOG EVENT(Into system standard outputs; "invitations t01 seed")
SeedDatabase

var $event : cs.EventsEntity
$event:=ds.Events.query("name = :1"; "梅まつりin奈良駅").first()
ASSERT($event#Null; "event exists")

IssueInvitations($event; False)

var $report : Object
$report:=New object
$report.eventName:=$event.name
$report.guests:=$event.guests.length
var $withPdf : Integer
var $g : cs.GuestsEntity
For each ($g; $event.guests)
	If ($g.invitationCreated=True)
		$withPdf+=1
	End if 
End for each 
$report.withPdf:=$withPdf
File("/PACKAGE/output/invitations.json").setText(JSON Stringify($report; *))
LOG EVENT(Into system standard outputs; "PASS")
QUIT 4D
