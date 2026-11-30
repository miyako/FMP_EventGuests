// btnSave -- store the company name and the new admin password
If (Form.password1#Form.password2)
	ALERT("パスワードが一致しません。")
Else 
	Form.settings.companyName:=Form.companyName
	If (Length(Form.password1)>0)
		Form.settings.adminPassword:=Form.password1
	End if 
	Form.settings.save()
	ALERT("設定を保存しました。")
	CANCEL
End if 
