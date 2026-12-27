"
I count the days between two dates the way of a basis, as the functions for securities need it: 0 for 30 days a month and 360 a year (US), 1 for the real days, 2 for real days and 360 a year, 3 for real days and 365 a year, 4 for 30 and 360 the European way.

	(SFDayCount basis: 0 calendar: SFCalendar from1900) daysFrom: 40209 to: 40237
"
Class {
	#name : 'SFDayCount',
	#superclass : 'Object',
	#instVars : [
		'basis',
		'calendar'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFDayCount class >> basis: anInteger calendar: aCalendar [

	^ self new setBasis: anInteger calendar: aCalendar
]

{ #category : 'counting' }
SFDayCount >> americanDaysFrom: start to: end [

	| first last startDay endDay |
	first := calendar yearMonthDayOf: start.
	last := calendar yearMonthDayOf: end.
	startDay := first third.
	endDay := last third.
	(self isLastOfFebruary: first) ifTrue: [
			(self isLastOfFebruary: last) ifTrue: [ endDay := 30 ].
			startDay := 30 ].
	(endDay = 31 and: [ startDay >= 30 ]) ifTrue: [ endDay := 30 ].
	startDay = 31 ifTrue: [ startDay := 30 ].
	^ last first - first first * 360 + (last second - first second * 30) + endDay - startDay
]

{ #category : 'counting' }
SFDayCount >> basis [

	^ basis
]

{ #category : 'accessing' }
SFDayCount >> calendar [

	^ calendar
]

{ #category : 'counting' }
SFDayCount >> daysFrom: start to: end [
	"The days between two dates. 30 days a month count as the basis says."

	basis = 0 ifTrue: [ ^ self americanDaysFrom: start to: end ].
	basis = 4 ifTrue: [ ^ self europeanDaysFrom: start to: end ].
	^ end - start
]

{ #category : 'counting' }
SFDayCount >> daysInYearFrom: start to: end [
	"How many days a year has, for a time between two dates."

	basis = 1 ifTrue: [ ^ self realDaysInYearFrom: start to: end ].
	^ basis = 3
		  ifTrue: [ 365 ]
		  ifFalse: [ 360 ]
]

{ #category : 'counting' }
SFDayCount >> europeanDaysFrom: start to: end [

	| first last |
	first := calendar yearMonthDayOf: start.
	last := calendar yearMonthDayOf: end.
	^ last first - first first * 360 + (last second - first second * 30) + (last third min: 30) - (first third min: 30)
]

{ #category : 'counting' }
SFDayCount >> hasLeapDayFrom: first to: last [

	first first = last first ifTrue: [ ^ calendar isLeapYear: first first ].
	((calendar isLeapYear: first first) and: [ first second <= 2 ]) ifTrue: [ ^ true ].
	^ (calendar isLeapYear: last first) and: [ last second > 2 or: [ last second = 2 and: [ last third = 29 ] ] ]
]

{ #category : 'counting' }
SFDayCount >> is: last withinAYearOf: first [

	last first = first first ifTrue: [ ^ true ].
	last first = (first first + 1) ifFalse: [ ^ false ].
	^ last second < first second or: [ last second = first second and: [ last third <= first third ] ]
]

{ #category : 'counting' }
SFDayCount >> isLastOfFebruary: parts [

	^ parts second = 2 and: [ parts third = (calendar daysInMonth: 2 year: parts first) ]
]

{ #category : 'counting' }
SFDayCount >> isThirtyDays [
	"Whether each month has 30 days for me."

	^ basis = 0 or: [ basis = 4 ]
]

{ #category : 'counting' }
SFDayCount >> realDaysInYearFrom: start to: end [
	"Up to one year apart, 366 when a 29 February counts. Otherwise the mean of the years."

	| first last years |
	first := calendar yearMonthDayOf: start.
	last := calendar yearMonthDayOf: end.
	(self is: last withinAYearOf: first) ifTrue: [
			^ (self hasLeapDayFrom: first to: last)
				  ifTrue: [ 366 ]
				  ifFalse: [ 365 ] ].
	years := last first - first first + 1.
	^ (calendar serialForYear: last first + 1 month: 1 day: 1) - (calendar serialForYear: first first month: 1 day: 1) / years
]

{ #category : 'counting' }
SFDayCount >> setBasis: anInteger calendar: aCalendar [

	basis := anInteger.
	calendar := aCalendar
]

{ #category : 'counting' }
SFDayCount >> yearsFrom: start to: end [
	"The time between two dates in years."

	start = end ifTrue: [ ^ 0.0 ].
	start > end ifTrue: [ ^ self yearsFrom: end to: start ].
	^ (self daysFrom: start to: end) asFloat / (self daysInYearFrom: start to: end)
]
