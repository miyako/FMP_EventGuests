// btnEditGuest -- edit the selected guest
If (Form.selectedGuest#Null)
	OpenGuestEditor(Form.selectedGuest)
	Form.guests:=Form.event.guests.orderBy("perEventNumber")
Else 
	ALERT("来場者を選択してください。")
End if 
