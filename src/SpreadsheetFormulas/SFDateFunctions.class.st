"
I hold the functions on dates and times. A date is the number of its day.

	SFLibrary default at: 'EDATE'
"
Class {
	#name : 'SFDateFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFDateFunctions class >> category [

	^ 'Dates and times'
]

{ #category : 'functions' }
SFDateFunctions >> dateValue: text [
	"The number of the day that a text stands for."

	<formula: 'DATEVALUE(text:text)'>
	^ (self numberFromDate: text) floor
]

{ #category : 'functions' }
SFDateFunctions >> day: start after: count without: weekend and: holidays [

	| day step rest |
	(weekend includes: false) ifFalse: [ self failValue ].
	day := start.
	step := count sign.
	rest := count abs.
	[ rest > 0 ] whileTrue: [
			day := self serial: day + step.
			(self is: day workdayWithout: weekend and: holidays) ifTrue: [ rest := rest - 1 ] ].
	^ day
]

{ #category : 'functions' }
SFDateFunctions >> dayOf: date [
	"The day of a date in its month, from 1 to 31."

	<formula: 'DAY(date:date)'>
	^ (self calendar yearMonthDayOf: date) third
]

{ #category : 'functions' }
SFDateFunctions >> days360From: start to: end isEuropean: isEuropean [
	"The number of days between two dates, when each month has 30 days."

	<formula: 'DAYS360(start:date, end:date, european:logical?=FALSE)'>
	isEuropean ifTrue: [ ^ (SFDayCount basis: 4 calendar: self calendar) daysFrom: start to: end ].
	^ self conventions americanDaysFrom: start to: end
]

{ #category : 'functions' }
SFDateFunctions >> days: end from: start [
	"The number of days between two dates."

	<formula: 'DAYS(end:number, start:number)'>
	^ self conventions daysFrom: start to: end
]

{ #category : 'functions' }
SFDateFunctions >> endOfMonth: date months: months [
	"The last day of the month some months later."

	<formula: 'EOMONTH(date:date, months:integer)'>
	^ self move: date months: months day: [ :year :month | self calendar daysInMonth: month year: year ]
]

{ #category : 'functions' }
SFDateFunctions >> from: start to: end unit: unit [
	"The time between two dates in whole years (`y`), months (`m`) or days (`d`), or what is left of it: days without months (`md`), months without years (`ym`), days without years (`yd`)."

	<formula: 'DATEDIF(start:date, end:date, unit:text)'>
	| first last months days |
	start > end ifTrue: [ self failNumber ].
	unit asLowercase = 'd' ifTrue: [ ^ end - start ].
	first := self calendar yearMonthDayOf: start.
	last := self calendar yearMonthDayOf: end.
	days := last third - first third.
	months := last first - first first * 12 + last second - first second.
	days < 0 ifTrue: [ months := months - 1 ].
	unit asLowercase = 'm' ifTrue: [ ^ months ].
	unit asLowercase = 'y' ifTrue: [ ^ months // 12 ].
	unit asLowercase = 'ym' ifTrue: [ ^ months \\ 12 ].
	unit asLowercase = 'md' ifTrue: [
			^ end - (self calendar
				   serialForYear: last first
				   month: last second - (days < 0
						    ifTrue: [ 1 ]
						    ifFalse: [ 0 ])
				   day: first third) ].
	unit asLowercase = 'yd' ifTrue: [
		^ end - (self calendar serialForYear: first first + (months // 12) month: first second day: first third) ].
	^ self failNumber
]

{ #category : 'functions' }
SFDateFunctions >> holidaysFrom: aValue [

	| holidays |
	aValue ifNil: [ ^ #(  ) ].
	holidays := Set new.
	aValue valuesDo: [ :each |
			each sfType == #error ifTrue: [ each signal ].
			each ifNotNil: [ holidays add: (each sfNumberIn: evaluation) floor ] ].
	^ holidays
]

{ #category : 'functions' }
SFDateFunctions >> hourOf: time [
	"The hour of a time, from 0 to 23."

	<formula: 'HOUR(time:number)'>
	^ (self millisecondsOf: time) // 3600000
]

{ #category : 'functions' }
SFDateFunctions >> hours: hours minutes: minutes seconds: seconds [
	"A time as a part of a day. Whole days are left out."

	<formula: 'TIME(hours:integer, minutes:integer, seconds:integer)'>
	| total |
	total := hours * 3600 + (minutes * 60) + seconds.
	total < 0 ifTrue: [ self failNumber ].
	^ total \\ 86400 / 86400.0
]

{ #category : 'functions' }
SFDateFunctions >> is: day workdayWithout: weekend and: holidays [

	^ ((weekend at: (self calendar dayOfWeek: day) - 2 \\ 7 + 1) or: [ holidays includes: day ]) not
]

{ #category : 'functions' }
SFDateFunctions >> isoWeek: date [
	"The number of the week in the year as ISO 8601 has it: weeks start on Monday, and week 1 has the first Thursday."

	<formula: 'ISOWEEKNUM(date:date)'>
	| thursday first |
	thursday := date - (self calendar dayOfWeek: date) + 5.
	(self calendar dayOfWeek: date) = 1 ifTrue: [ thursday := thursday - 7 ].
	first := self calendar
		         serialForYear: (self calendar yearMonthDayOf: (thursday max: self calendar firstSerial)) first
		         month: 1
		         day: 1.
	^ thursday < first
		  ifTrue: [ 52 ]
		  ifFalse: [ thursday - first // 7 + 1 ]
]

{ #category : 'functions' }
SFDateFunctions >> millisecondsOf: number [
	"The milliseconds since midnight."

	(self conventions isValidDay: number floor) ifFalse: [ self failNumber ].
	^ (number - number floor * 86400000) rounded \\ 86400000
]

{ #category : 'functions' }
SFDateFunctions >> minuteOf: time [
	"The minute of a time, from 0 to 59."

	<formula: 'MINUTE(time:number)'>
	^ (self millisecondsOf: time) // 60000 \\ 60
]

{ #category : 'functions' }
SFDateFunctions >> monthOf: date [
	"The month of a date, from 1 to 12."

	<formula: 'MONTH(date:date)'>
	^ (self calendar yearMonthDayOf: date) second
]

{ #category : 'functions' }
SFDateFunctions >> move: date months: months [
	"The same day some months later, or earlier for a negative number. The last day of the month when it has no such day."

	<formula: 'EDATE(date:date, months:integer)'>
	| day |
	day := (self calendar yearMonthDayOf: date) third.
	^ self move: date months: months day: [ :year :month | day min: (self calendar daysInMonth: month year: year) ]
]

{ #category : 'functions' }
SFDateFunctions >> move: date months: months day: aBlock [
	"The block gets the year and the month, and gives the day."

	| parts total |
	parts := self calendar yearMonthDayOf: date.
	total := parts first * 12 + parts second - 1 + months.
	(total // 12 between: self calendar firstYear and: 9999) ifFalse: [ self failNumber: 'there is no such day' ].
	^ self serial:
		  (self calendar serialForYear: total // 12 month: total \\ 12 + 1 day: (aBlock value: total // 12 value: total \\ 12 + 1))
]

{ #category : 'functions' }
SFDateFunctions >> now [
	"The date and the time of the computation."

	<formula: 'NOW()'>
	<volatile>
	^ self calendar serialForDateAndTime: evaluation host now
]

{ #category : 'functions' }
SFDateFunctions >> numberFromDate: text [

	^ ((SFTextNumberReader calendar: self calendar) dateAndTimeFrom: text trimBoth) ifNil: [ self failValue ]
]

{ #category : 'functions' }
SFDateFunctions >> secondOf: time [
	"The second of a time, from 0 to 59. A part of a second is rounded."

	<formula: 'SECOND(time:number)'>
	^ ((self millisecondsOf: time) / 1000) rounded \\ 60
]

{ #category : 'functions' }
SFDateFunctions >> secondsOf: number [

	(self conventions isValidDay: number floor) ifFalse: [ self failNumber ].
	^ self conventions secondsOfDayIn: number
]

{ #category : 'functions' }
SFDateFunctions >> serial: aNumber [
	"The number of a day, when the calendar has it."

	(self conventions isValidDay: aNumber) ifFalse: [ self failNumber: 'there is no such day' ].
	^ aNumber
]

{ #category : 'functions' }
SFDateFunctions >> timeValue: text [
	"The part of a day that the time in a text stands for."

	<formula: 'TIMEVALUE(text:text)'>
	| number |
	number := self numberFromDate: text.
	^ (number - number floor * 86400000) rounded \\ 86400000 / 86400000.0
]

{ #category : 'functions' }
SFDateFunctions >> today [
	"The date of the computation."

	<formula: 'TODAY()'>
	<volatile>
	^ (self calendar serialForDateAndTime: evaluation host now) floor
]

{ #category : 'functions' }
SFDateFunctions >> week: date type: type [
	"The number of the week in the year. Week 1 is the one with 1 January. The type says on which day a week starts, as for WEEKDAY; 21 counts as ISOWEEKNUM."

	<formula: 'WEEKNUM(date:date, type:integer?=1)'>
	| kind first firstDay |
	kind := self conventions weekTypeFrom: type.
	kind = 21 ifTrue: [ ^ self isoWeek: date ].
	(#( 1 2 11 12 13 14 15 16 17 ) includes: kind) ifFalse: [ self failNumber ].
	first := self calendar serialForYear: (self calendar yearMonthDayOf: date) first month: 1 day: 1.
	firstDay := self weekday: first type: kind.
	^ date - first + firstDay - 1 // 7 + 1
]

{ #category : 'functions' }
SFDateFunctions >> weekday: date type: type [
	"The number of the day in its week. The type says which day is 1: 1 for Sunday, 2 for Monday, 3 for Monday as 0, and 11 to 17 for Monday to Sunday."

	<formula: 'WEEKDAY(date:date, type:integer=1)'>
	| day |
	day := self calendar dayOfWeek: date.
	type = 1 ifTrue: [ ^ day ].
	type = 2 ifTrue: [ ^ day - 2 \\ 7 + 1 ].
	type = 3 ifTrue: [ ^ day - 2 \\ 7 ].
	(type between: 11 and: 17) ifTrue: [ ^ day - 2 - (type - 11) \\ 7 + 1 ].
	^ self failNumber
]

{ #category : 'private' }
SFDateFunctions >> weekendFrom: aValue [
	"Seven logical values, for Monday to Sunday: whether nobody works on the day."

	| value |
	(aValue isNil or: [ aValue == SFArgument missing ]) ifTrue: [ ^ self weekendNumbered: 1 ].
	value := aValue sfType == #array
		         ifTrue: [ aValue sfAtRow: 1 column: 1 ]
		         ifFalse: [ aValue sfScalarIn: evaluation ].
	value isString ifFalse: [ ^ self weekendNumbered: (value sfNumberIn: evaluation) truncated ].
	(value size = 7 and: [ value allSatisfy: [ :each | '01' includes: each ] ]) ifFalse: [ self failValue ].
	^ value asArray collect: [ :each | each = $1 ]
]

{ #category : 'functions' }
SFDateFunctions >> weekendNumbered: number [

	| weekend |
	weekend := Array new: 7 withAll: false.
	(number between: 1 and: 7) ifTrue: [
			weekend
				at: number + 4 \\ 7 + 1 put: true;
				at: number + 5 \\ 7 + 1 put: true.
			^ weekend ].
	(number between: 11 and: 17) ifFalse: [ self failNumber ].
	^ weekend
		  at: number + 2 \\ 7 + 1 put: true;
		  yourself
]

{ #category : 'functions' }
SFDateFunctions >> workday: start after: count holidays: holidays workdays: workdays [
	"The day that is so many workdays later. A negative number goes back."

	<formula: 'WORKDAY(start:date, count:integer, holidays:matrix?, workdays:matrix?)'>
	^ self
		  day: start
		  after: count
		  without: (self conventions weekendFromSunday: workdays)
		  and: (self holidaysFrom: holidays)
]

{ #category : 'functions' }
SFDateFunctions >> workday: start after: count weekend: weekend holidays: holidays [
	"The day that is so many workdays later, with a weekend as in NETWORKDAYS.INTL."

	<formula: 'WORKDAY.INTL(start:date, count:integer, weekend:raw?, holidays:matrix?)'>
	^ self
		  day: start
		  after: count
		  without: (self weekendFrom: weekend)
		  and: (self holidaysFrom: holidays)
]

{ #category : 'functions' }
SFDateFunctions >> workdaysFrom: start to: end holidays: holidays workdays: workdays [
	"How many days from Monday to Friday are between two dates, both counted, without the holidays. LibreOffice takes seven values as a fourth argument: 1 for each day from Sunday on when nobody works."

	<formula: 'NETWORKDAYS(start:date, end:date, holidays:matrix?, workdays:matrix?)'>
	^ self
		  workdaysFrom: start
		  to: end
		  without: (self conventions weekendFromSunday: workdays)
		  and: (self holidaysFrom: holidays)
]

{ #category : 'functions' }
SFDateFunctions >> workdaysFrom: start to: end weekend: weekend holidays: holidays [
	"How many workdays are between two dates, both counted. The weekend is a number (1 for Saturday and Sunday, 11 for Sunday only) or a text with seven signs from Monday on, such as `0000011`."

	<formula: 'NETWORKDAYS.INTL(start:date, end:date, weekend:raw?, holidays:matrix?)'>
	^ self
		  workdaysFrom: start
		  to: end
		  without: (self weekendFrom: weekend)
		  and: (self holidaysFrom: holidays)
]

{ #category : 'functions' }
SFDateFunctions >> workdaysFrom: start to: end without: weekend and: holidays [

	| count |
	start > end ifTrue: [
			^ (self
				   workdaysFrom: end
				   to: start
				   without: weekend
				   and: holidays) negated ].
	count := 0.
	start to: end do: [ :day | (self is: day workdayWithout: weekend and: holidays) ifTrue: [ count := count + 1 ] ].
	^ count
]

{ #category : 'functions' }
SFDateFunctions >> year: year month: month day: day [
	"The number of a day. A month above 12 and a day above the end of the month count on."

	<formula: 'DATE(year:integer, month:integer, day:integer)'>
	^ self serial: (self calendar serialForYear: (self conventions yearFrom: year) month: month day: day)
]

{ #category : 'functions' }
SFDateFunctions >> yearOf: date [
	"The year of a date."

	<formula: 'YEAR(date:date)'>
	^ (self calendar yearMonthDayOf: date) first
]

{ #category : 'functions' }
SFDateFunctions >> yearsFrom: start to: end basis: basis [
	"The time between two dates in years. The basis says how days are counted."

	<formula: 'YEARFRAC(start:date, end:date, basis:integer?=0)'>
	(basis between: 0 and: 4) ifFalse: [ self failNumber ].
	^ (SFDayCount basis: basis calendar: self calendar) yearsFrom: start to: end
]
