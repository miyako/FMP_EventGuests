// OpenSettings -- open the 設定 (settings) window
var $settings : cs.SettingsEntity
$settings:=GetSettings

var $data : Object
$data:=New object
$data.settings:=$settings
$data.companyName:=$settings.companyName
$data.password1:=""
$data.password2:=""

var $window : Integer
$window:=Open form window("Settings"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Settings"; $data; *)
