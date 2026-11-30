// Test_DataLayer -- headless data-layer test suite
// run: tool4d --dataless --skip-onstartup --startup-method=Test_DataLayer --project=...
// gate on the PASS marker, not on the exit code (a failed ASSERT still exits 0)
ON ERR CALL("dump_on_err"; ek local)

LOG EVENT(Into system standard outputs; "test t01 seed")
SeedDatabase

ASSERT(ds.Settings.all().length=1; "settings count")
ASSERT(ds.Events.all().length=9; "events count")
ASSERT(ds.Guests.all().length=73; "guests count")

LOG EVENT(Into system standard outputs; "test t02 sample event")
var $event : cs.EventsEntity
$event:=ds.Events.query("name = :1"; "梅まつりin奈良駅").first()
ASSERT($event#Null; "sample event exists")
ASSERT($event.venue="奈良駅前広場"; "sample event venue")
ASSERT($event.eventDate=!2024-02-29!; "sample event date")
ASSERT($event.expectedGuestCount>0; "expectedGuestCount computed attribute")

LOG EVENT(Into system standard outputs; "test t03 guest codes unique")
var $codes : Collection
$codes:=ds.Guests.all().toCollection("guestCode").extract("guestCode")
ASSERT($codes.length=$codes.distinct().length; "guest codes are unique")

LOG EVENT(Into system standard outputs; "test t04 check-in guards")
var $r : Object
$r:=CheckInGuest("")
ASSERT($r.found=False; "empty code not found")
ASSERT($r.message="来場者コードを入力してください。"; "empty code message")

$r:=CheckInGuest("no-such-code-1234")
ASSERT($r.found=False; "unknown code not found")
ASSERT($r.message="該当する来場者コードが見つかりません。"; "unknown code message")

LOG EVENT(Into system standard outputs; "test t05 check-in flow")
var $guest : cs.GuestsEntity
$guest:=ds.Guests.query("attended = :1"; False).first()
ASSERT($guest#Null; "an unattended guest exists")
ASSERT($guest.guestCode#""; "guest has a code")

$r:=CheckInGuest($guest.guestCode)
ASSERT($r.found=True; "check-in found")
ASSERT($r.already=False; "first check-in is new")
ASSERT($r.message="受付を完了しました。"; "check-in message")
ASSERT($r.name=$guest.name; "check-in name")

$guest.reload()
ASSERT($guest.attended=True; "guest marked attended")

$r:=CheckInGuest($guest.guestCode)
ASSERT($r.found=True; "second check-in found")
ASSERT($r.already=True; "second check-in is a duplicate")
ASSERT($r.message="すでに受付済みです。"; "duplicate message")

LOG EVENT(Into system standard outputs; "test t06 settings and password")
var $settings : cs.SettingsEntity
$settings:=GetSettings
ASSERT($settings#Null; "settings exist")
ASSERT(ValidateAdminPassword("1"); "default password accepted")
ASSERT(Not(ValidateAdminPassword("wrong")); "wrong password rejected")

LOG EVENT(Into system standard outputs; "PASS")
QUIT 4D
