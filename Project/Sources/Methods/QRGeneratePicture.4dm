// QRGeneratePicture -- render a QR code picture for a text payload
// Uses the QREngine form (web area running the qrcode.js library extracted
// from the original FileMaker app's fmQRCode add-on) in a separate worker,
// because the calling process must stay idle for the form events to run.
#DECLARE($code : Text) -> $picture : Picture

var $job : Object
$job:=New object
$job.code:=$code
$job.signal:=4D.Signal.new()

CALL WORKER("qrWorker"; "QRWorkerMain"; $job)

If ($job.signal.wait(15))
	$picture:=$job.qrPicture
End if 
