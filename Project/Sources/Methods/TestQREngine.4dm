// TestQREngine -- GUI-only: exercise the real QR path (worker + signal)
ON ERR CALL("dump_on_err"; ek local)
LOG EVENT(Into system standard outputs; "qr t01 generate")

var $pic : Picture
$pic:=QRGeneratePicture("HELLO-QR-TEST")

var $out : Text
$out:="picSize="+String(Picture size($pic))
File("/PACKAGE/output/qrprobe.json").setText($out)
LOG EVENT(Into system standard outputs; "PASS")
QUIT 4D
