// EventsEntity -- computed attribute for the event list box
Class extends Entity

// number of expected guests (the original Cn_来場予定者数 calculated field)
Function get expectedGuestCount() -> $count : Integer

	$count:=This.guests.length
