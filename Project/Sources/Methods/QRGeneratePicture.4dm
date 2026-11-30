// QRGeneratePicture -- render a QR code picture for a text payload
// Delegates to the qrWorker process, which renders the code in an
// offscreen web area (WA Run offscreen area + QROffscreenEvent) running
// the qrcode.js library extracted from the original FileMaker app's
// fmQRCode add-on. The worker keeps the UI responsive while each area
// loads.
//
// Handshake: the signal is passed DIRECTLY as the CALL WORKER parameter
// (signals are shared objects and therefore pass by reference; a signal
// wrapped inside a plain object would be copied and never trigger).
// The worker returns the GIF as a full data URL through the shared
// signal; the base64 payload is extracted and decoded here.
#DECLARE($code : Text) -> $picture : Picture

var $signal : 4D.Signal
$signal:=New signal

CALL WORKER("qrWorker"; "QRWorkerMain"; $signal; $code)

If ($signal.wait(15))
	var $dataURL : Text
	$dataURL:=$signal.qrB64
	If (Position("data:"; $dataURL)=1)
		var $b64 : Text
		$b64:=Substring($dataURL; Position(","; $dataURL)+1)
		var $blob : Blob
		var $pic : Picture
		BASE64 DECODE($b64; $blob)
		BLOB TO PICTURE($blob; $pic)
		$picture:=$pic
	End if 
End if 
