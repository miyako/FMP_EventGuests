// btnDeleteGuest -- delete the selected guest after confirmation
If (Form.selectedGuest#Null)
	CONFIRM("「"+Form.selectedGuest.name+"」を削除しますか？")
	If (OK=1)
		Form.selectedGuest.drop()
		Form.guests:=Form.event.guests.orderBy("perEventNumber")
		Form.selectedGuest:=Null
	End if 
Else 
	ALERT("来場者を選択してください。")
End if 
