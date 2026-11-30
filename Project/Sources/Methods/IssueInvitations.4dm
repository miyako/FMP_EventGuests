// IssueInvitations -- generate the QR code and invitation PDF for every
// guest of an event, mirroring the original app's 招待状発行 feature.
// PDFs are printed from the Invitation print form and stored in the
// invitationPDF BLOB field (the original Fo_案内PDF container).
#DECLARE($event : Object; $reveal : Boolean)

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
$eventFolder:=$out.folder(String($event.ID))
$eventFolder.create()

For each ($guest; $guests)
	$pic:=QRGeneratePicture($guest.guestCode)
	If (Picture size($pic)>0)
		$guest.qrImage:=$pic

		  // print one PDF per guest
		$path:=$eventFolder.file("invitation_"+String($guest.perEventNumber)+".pdf").platformPath
		$path:=Convert path system to POSIX($path)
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

		  // the PDF is written asynchronously after the job closes (20 R4+):
		  // wait until the file exists AND its size has stabilized above a
		  // real-content threshold, otherwise quitting early truncates it
		$file:=File($path; fk posix path)
		var $waited : Integer
		var $lastSize : Integer
		var $done : Boolean
		$lastSize:=-1
		While (($waited<200) && (Not($done)))
			If ($file.exists)
				If (($file.size>1000) && ($file.size=$lastSize))
					$done:=True
				Else 
					$lastSize:=$file.size
				End if 
			End if 
			If (Not($done))
				DELAY PROCESS(Current process; 3)
				$waited+=1
			End if 
		End while 
		If ($file.exists) && ($file.size>1000)
			$blob:=$file.getContent()
			$guest.invitationPDF:=$blob
			$guest.invitationCreated:=True
			$guest.save()
		End if 
	End if 
End for each 

If ($reveal)
	SHOW ON DISK($eventFolder.platformPath; *)
End if 
