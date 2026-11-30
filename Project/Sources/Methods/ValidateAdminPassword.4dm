// ValidateAdminPassword -- compare against the stored admin password
#DECLARE($password : Text) -> $ok : Boolean

var $settings : cs.SettingsEntity
$settings:=GetSettings
$ok:=($password=$settings.adminPassword)
