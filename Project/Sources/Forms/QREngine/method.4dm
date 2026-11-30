// QREngine form method -- renders one QR code in the embedded web area
// The form data object (Form) carries: code (Text), signal (4D.Signal),
// qrPicture (Picture, written here).
var $event : Object
$event:=FORM Event

Case of 
	: ($event.code=On Load)
		var $html : Text
		$html:=File("/RESOURCES/qr/qr.html").getText()
		WA SET PAGE CONTENT(*; "webQR"; $html; "file://"+Folder("/RESOURCES/qr").platformPath)
	: ($event.code=On End URL Loading)
		var $js : Text
		var $dataURL : Text
		$js:="makeQR('"+Replace string(Form.code; "'"; "\\'")+"'; 'M'; 4; 8)"
		$dataURL:=WA Evaluate JavaScript(*; "webQR"; $js; Is text)
		If (Position("data:"; $dataURL)=1)
			var $b64 : Text
			var $blob : Blob
			var $pic : Picture
			$b64:=Substring($dataURL; Position(","; $dataURL)+1)
			BASE64 DECODE($b64; $blob)
			BLOB TO PICTURE($blob; $pic)
			Form.qrPicture:=$pic
		End if 
		Form.signal.release()
End case 
