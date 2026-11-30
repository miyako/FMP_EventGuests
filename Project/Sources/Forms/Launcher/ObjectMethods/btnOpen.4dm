// btnOpen -- open the event management window
If (Form.selectedEvent#Null)
	OpenEventManager(Form.selectedEvent)
Else 
	ALERT("イベントを選択してください。")
End if 
