// CheckInGuest -- validate a guest code and mark the guest as attended
// $result.found / .already / .name / .eventName / .message
#DECLARE($code : Text) -> $result : Object

$result:=New object
$result.found:=False
$result.already:=False
$result.name:=""
$result.eventName:=""
$result.message:=""

$code:=Trim($code)
If (Length($code)=0)
	$result.message:="来場者コードを入力してください。"
	return 
End if 

var $guest : cs.GuestsEntity
$guest:=ds.Guests.query("guestCode = :1"; $code).first()
If ($guest=Null)
	$result.message:="該当する来場者コードが見つかりません。"
	return 
End if 

$result.found:=True
$result.name:=$guest.name
$result.eventName:=$guest.event.name

If ($guest.attended)
	$result.already:=True
	$result.message:="すでに受付済みです。"
Else 
	$guest.attended:=True
	$guest.save()
	$result.message:="受付を完了しました。"
End if 
