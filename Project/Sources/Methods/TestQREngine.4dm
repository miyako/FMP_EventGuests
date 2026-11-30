// TestQREngine -- GUI-only: exercise the real QR path (worker + offscreen
// web area) and fail loudly when no picture comes back
ON ERR CALL("dump_on_err"; ek local)
LOG EVENT(Into system standard outputs; "qr t01 generate")

var $pic : Picture
$pic:=QRGeneratePicture("HELLO-QR-TEST")
ASSERT(Picture size($pic)>0; "QRGeneratePicture returned an empty picture")

File("/PACKAGE/output/qrprobe.json").setText("picSize="+String(Picture size($pic)))
LOG EVENT(Into system standard outputs; "PASS picSize="+String(Picture size($pic)))
QUIT 4D
