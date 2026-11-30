// QRWorkerMain -- body of the qrWorker process: hosts the QREngine form
#DECLARE($job : Object)

var $window : Integer
$window:=Open form window("QREngine"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("QREngine"; $job; *)

// keep the process alive until the form method releases the signal,
// then close the offscreen window
$job.signal.wait(15)
CLOSE WINDOW($window)
