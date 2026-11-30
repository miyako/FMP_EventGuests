// btnReception -- open the check-in window
If (Form.selectedEvent#Null)
	OpenReception(Form.selectedEvent)
Else 
	ALERT("イベントを選択してください。")
End if 
