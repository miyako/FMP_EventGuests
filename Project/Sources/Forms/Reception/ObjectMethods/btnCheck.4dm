// btnCheck -- verify the entered guest code and record the check-in
var $result : Object
$result:=CheckInGuest(Form.codeInput)
Form.resultText:=$result.message

If ($result.found) && (Not($result.already))
	Form.checked.push(New object("time"; Current time; "name"; $result.name; "eventName"; $result.eventName))
End if 

Form.codeInput:=""
