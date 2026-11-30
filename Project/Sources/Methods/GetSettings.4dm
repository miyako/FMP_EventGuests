// GetSettings -- return the single Settings entity, creating it if needed
#DECLARE -> $settings : cs.SettingsEntity

$settings:=ds.Settings.all().first()
If ($settings=Null)
	$settings:=ds.Settings.new()
	$settings.companyName:=""
	$settings.adminPassword:="1"
	$settings.save()
End if 
