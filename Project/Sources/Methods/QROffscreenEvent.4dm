// QROffscreenEvent -- onEvent callback of the QR offscreen web area.
// This is the configuration object built by QRWorkerMain.
//
// A class-based configuration (Function onEvent on a class instance)
// fails here when the area runs in a worker process: the callback fires
// but WA Evaluate JavaScript returns nothing, so the plain object +
// Formula(project method) form is used instead.
//
// The page is qr.html from Resources: the qrcode.js library extracted
// from the original FileMaker app's fmQRCode add-on. The offscreen area
// uses the embedded engine (CEF), which loads file:// subresources, so
// the template needs no library inlining.
//
// On End URL Loading the page is fully loaded: makeQR() is callable and
// synchronous; it returns the GIF as a data URL. dotSize 8 / margin 16
// render at 2x for crisp printing. JS argument separators are COMMAS.
Case of 

	: (FORM Event.code=On End URL Loading)
		This.result:=WA Evaluate JavaScript(*; This.area; \
			"makeQR("+JSON Stringify(This.code)+", 'M', 8, 16)"; Is text)
	: (FORM Event.code=On URL Loading Error)
		This.result:=""
End case
