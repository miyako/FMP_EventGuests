// QREngine form method -- renders one QR code in the embedded web area
// The form data object (Form) carries: code (Text), qrB64 (Text, the
// base64 payload of the rendered GIF, written here) and qrDone (Boolean).
//
// The whole render happens in On Load: the page (qrcode.js extracted from
// the original FileMaker app's fmQRCode add-on) is pushed with
// WA SET PAGE CONTENT, we poll until the library is ready, then evaluate
// makeQR() and decode the returned GIF data URL into a picture.
//
// Notes:
// - The web area MUST use the system web engine (webEngine: "system"):
//   the embedded CEF engine of this 4D install never loads a page nor
//   answers WA Evaluate JavaScript.
// - WA commands only reach the area from inside the form context (a form
//   method); calling them from the process that opened the dialog fails
//   silently (OBJECT Get pointer returns Null there).
// - File.path returns path tokens unresolved (/PACKAGE, /RESOURCES...);
//   build real URLs via Convert path system to POSIX(File.platformPath).
var $event : Object
$event:=FORM Event

Case of 
	: ($event.code=On Load)
		  // WKWebView refuses file:// subresources for pages set with
		  // WA SET PAGE CONTENT, so the qrcode.js libraries are inlined
		  // into the page instead of being referenced as script src
		var $html : Text
		$html:=File("/RESOURCES/qr/qr.html").getText()
		$html:=Replace string($html; "<script src='qrcode.js'></script>"; "<script>"+File("/RESOURCES/qr/qrcode.js").getText()+"</script>")
		$html:=Replace string($html; "<script src='qrcode_UTF8.js'></script>"; "<script>"+File("/RESOURCES/qr/qrcode_UTF8.js").getText()+"</script>")
		var $qrFolder : Text
		$qrFolder:="file://"+Convert path system to POSIX(File("/RESOURCES/qr/qr.html").parent.platformPath)
		WA SET PAGE CONTENT(*; "webQR"; $html; $qrFolder)
		
		  // wait until qrcode.js is loaded and makeQR is callable
		var $i : Integer
		var $ready : Text
		Repeat 
			DELAY PROCESS(Current process; 3)
			$i+=1
			$ready:=WA Evaluate JavaScript(*; "webQR"; "typeof makeQR"; Is text)
		Until (($ready="function") | ($i>100))
		
		If ($ready="function")
			var $js : Text
			var $dataURL : Text
			$js:="makeQR('"+Replace string(Form.code; "'"; "\\'")+"', 'M', 4, 8)"
			$dataURL:=WA Evaluate JavaScript(*; "webQR"; $js; Is text)
			If (Position("data:"; $dataURL)=1)
				var $b64 : Text
				var $blob : Blob
				var $pic : Picture
				$b64:=Substring($dataURL; Position(","; $dataURL)+1)
				BASE64 DECODE($b64; $blob)
				BLOB TO PICTURE($blob; $pic)
				Form.qrB64:=$b64
			End if 
		End if 
		Form.qrDone:=True
		ACCEPT  // close the DIALOG...* form; 4D cleans up the window
End case 
