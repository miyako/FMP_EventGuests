// QRGeneratePicture -- render a QR code picture for a text payload
// Uses the QREngine form (web area running the qrcode.js library extracted
// from the original FileMaker app's fmQRCode add-on) in a separate worker,
// because the calling process must stay idle for the form events to run.
//
// Handshake: the signal is passed DIRECTLY as the CALL WORKER parameter
// (signals are shared objects and therefore pass by reference; a signal
// wrapped inside a plain object would be copied and never trigger).
// The worker returns the GIF data URL payload as base64 text through the
// shared signal; decoding happens here in the caller.
#DECLARE($code : Text) -> $picture : Picture

var $signal : 4D.Signal
$signal:=New signal

CALL WORKER("qrWorker"; "QRWorkerMain"; $signal; $code)

If ($signal.wait(15))
	var $b64 : Text
	$b64:=$signal.qrB64
	If ($b64#"")
		var $blob : Blob
		var $pic : Picture
		BASE64 DECODE($b64; $blob)
		BLOB TO PICTURE($blob; $pic)
		$picture:=$pic
	End if 
End if 
