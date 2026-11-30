// QRWorkerMain -- body of the qrWorker process: renders one QR code in an
// offscreen web area (WA Run offscreen area). The area lives only for the
// duration of the call, needs no window and no form, and the rendered GIF
// comes back as a base64 data URL in the area result.
// The signal and the payload code arrive as direct parameters (a Signal
// passed through CALL WORKER is shared, not copied).
#DECLARE($signal : 4D.Signal; $code : Text)

var $config : Object
$config:=New object
$config.area:="qrOffscreen"
$config.url:=File("/RESOURCES/qr/qr.html")
$config.code:=$code
$config.timeout:=20
$config.onEvent:=Formula(QROffscreenEvent)

var $qrB64 : Text
$qrB64:=WA Run offscreen area($config)

Use($signal)
	$signal.qrB64:=$qrB64
End use 
$signal.trigger()
