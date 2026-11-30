// IssueInvitations -- generate the QR code and invitation PDF for every
// guest of an event, mirroring the original app's 招待状発行 feature.
// PDFs are printed from the Invitation print form and stored in the
// invitationPDF BLOB field (the original Fo_案内PDF container).
#DECLARE($event : Object)

var invGuestName; invGuestCode; invEventName; invEventVenue; invEventDate; invEventTime; invCompanyName : Text
var invQRImage : Picture

var $guests : cs.GuestsSelection
$guests:=$event.guests

var $guest : cs.GuestsEntity
var $pic : Picture
var $path : Text
var $blob : Blob
var $file : 4D.File
var $eventFolder : 4D.Folder

var $out : 4D.Folder
$out:=Folder(fk database folder).folder("invitations")
$out.create()

For each ($guest; $guests)
	$pic:=QRGeneratePicture($guest.guestCode)
	If (Picture size($pic)>0)
		$guest.qrImage:=$pic

		  // print one PDF per guest
		$eventFolder:=$out.folder(String($event.ID))
		$eventFolder.create()
		$path:=$eventFolder.file("invitation_"+String($guest.perEventNumber)+".pdf").platformPath
		invGuestName:=$guest.name
		invGuestCode:=$guest.guestCode
		invEventName:=$event.name
		invEventVenue:=$event.venue
		invEventDate:=String($event.eventDate)
		invEventTime:=String($event.eventTime)
		invCompanyName:=GetSettings.companyName
		invQRImage:=$pic

		SET PRINT OPTION(Destination option; 3; $path)
		OPEN PRINTING JOB
		PRINT FORM("Invitation")
		CLOSE PRINTING JOB

		$file:=File($path; fk posix path)
		If ($file.exists)
			$blob:=$file.getContent()
			$guest.invitationPDF:=$blob
			$guest.invitationCreated:=True
			$guest.save()
		End if 
	End if 
End for each 
