// btnBack -- leaving the reception screen requires the admin password
// (the original app blocks reception staff from browsing other events)
var $data : Object
$data:=New object
$data.password:=""

DIALOG("AdminPassword"; $data)

If (ValidateAdminPassword($data.password))
	CANCEL
	OpenLauncher
Else 
	ALERT("管理者パスワードが違います。")
End if 
