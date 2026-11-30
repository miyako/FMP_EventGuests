// QRWorkerMain -- body of the qrWorker process: hosts the QREngine form
// The signal and the payload code arrive as direct parameters (objects
// passed through CALL WORKER are copied unless they are shared, and a
// Signal is shared). The rendered QR comes back as base64 text through
// the shared signal.
// The form is displayed with DIALOG...* (non-blocking) and closes itself
// with ACCEPT once the render finished; 4D manages the window cleanup,
// so the worker never calls CLOSE WINDOW.
#DECLARE($signal : 4D.Signal; $code : Text)

var $form : Object
$form:=New object
$form.code:=$code
$form.qrDone:=False
$form.qrB64:=""

var $window : Integer
$window:=Open form window("QREngine"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("QREngine"; $form; *)

  // the form renders during event processing; yield until it is done
var $i : Integer
While (($i<100) && ($form.qrDone=False))
	DELAY PROCESS(Current process; 3)
	$i+=1
End while 

Use($signal)
	$signal.qrB64:=$form.qrB64
End use 
$signal.trigger()
