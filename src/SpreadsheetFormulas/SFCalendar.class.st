"
I turn dates into numbers and back. A date is the number of days since my origin, and the time is the fraction.

	SFCalendar from1900 serialForYear: 2024 month: 2 day: 29. ""45351""
	SFCalendar from1900 yearMonthDayOf: 45351. ""#(2024 2 29)""
	SFCalendar from1904 serialForYear: 1904 month: 1 day: 1. ""0""

Excel on Windows counts from 1900, and Excel for Mac once counted from 1904: a file says which. LibreOffice begins on 30 December 1899.
"
Class {
	#name : 'SFCalendar',
	#superclass : 'Object',
	#instVars : [
		'origin'
	],
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'instance creation' }
SFCalendar class >> from1899 [
	"The calendar of LibreOffice, without the mistake about 1900."

	^ SFCalendar1899 origin: 2415019
]

{ #category : 'instance creation' }
SFCalendar class >> from1900 [
	"The calendar of Excel."

	^ SFCalendar1900 origin: 2415019
]

{ #category : 'instance creation' }
SFCalendar class >> from1904 [

	^ self origin: 2416481
]

{ #category : 'instance creation' }
SFCalendar class >> fromDate: aDate [
	"The calendar of a document that says its own first day."

	^ SFCalendar1899 origin: (self julianDayNumberForYear: aDate year month: aDate monthIndex day: aDate dayOfMonth)
]

{ #category : 'computing' }
SFCalendar class >> julianDayNumberForYear: year month: month day: day [
	"The number of days since 1 January 4713 before Christ, in the Gregorian calendar."

	| months shiftedYear shiftedMonth |
	months := year * 12 + month - 1.
	shiftedYear := months - 2 // 12 + 4800.
	shiftedMonth := months - 2 \\ 12.
	^ day + (153 * shiftedMonth + 2 // 5) + (365 * shiftedYear) + (shiftedYear // 4) - (shiftedYear // 100) + (shiftedYear // 400)
	  - 32045
]

{ #category : 'instance creation' }
SFCalendar class >> origin: anInteger [

	^ self new setOrigin: anInteger
]

{ #category : 'computing' }
SFCalendar class >> yearMonthDayOfJulianDayNumber: number [

	| days centuries years shiftedYear rest shiftedMonth |
	days := number + 32044.
	centuries := 4 * days + 3 // 146097.
	rest := days - (146097 * centuries // 4).
	years := 4 * rest + 3 // 1461.
	rest := rest - (1461 * years // 4).
	shiftedMonth := 5 * rest + 2 // 153.
	shiftedYear := 100 * centuries + years - 4800.
	^ {
		  (shiftedYear + (shiftedMonth // 10)).
		  (shiftedMonth + 3 - (12 * (shiftedMonth // 10))).
		  (rest - (153 * shiftedMonth + 2 // 5) + 1) }
]

{ #category : 'converting' }
SFCalendar >> dateAndTimeFor: aNumber [

	^ (self dateFor: aNumber) asDateAndTime + (aNumber fractionPart * 86400) rounded seconds
]

{ #category : 'converting' }
SFCalendar >> dateFor: serial [

	| parts |
	parts := self yearMonthDayOf: serial floor.
	^ Date year: parts first month: parts second day: parts third
]

{ #category : 'converting' }
SFCalendar >> dayOfWeek: serial [
	"1 is Sunday, 7 is Saturday."

	^ serial + origin + 1 \\ 7 + 1
]

{ #category : 'accessing' }
SFCalendar >> daysInMonth: month year: year [

	^ (self class julianDayNumberForYear: year month: month + 1 day: 1)
	  - (self class julianDayNumberForYear: year month: month day: 1)
]

{ #category : 'accessing' }
SFCalendar >> firstSerial [
	"The number of the first day that I know."

	^ 0
]

{ #category : 'accessing' }
SFCalendar >> firstYear [

	^ 1904
]

{ #category : 'accessing' }
SFCalendar >> isLeapYear: year [

	^ (year \\ 4 = 0 and: [ year \\ 100 ~= 0 ]) or: [ year \\ 400 = 0 ]
]

{ #category : 'accessing' }
SFCalendar >> lastSerial [
	"The number of 31 December 9999."

	^ 5373484 - origin
]

{ #category : 'accessing' }
SFCalendar >> origin [
	"The Julian day number of day 0."

	^ origin
]

{ #category : 'converting' }
SFCalendar >> serialForDate: aDate [

	^ self serialForYear: aDate year month: aDate monthIndex day: aDate dayOfMonth
]

{ #category : 'converting' }
SFCalendar >> serialForDateAndTime: aDateAndTime [

	^ (self serialForYear: aDateAndTime year month: aDateAndTime month day: aDateAndTime dayOfMonth)
	  + (aDateAndTime asSeconds - aDateAndTime midnight asSeconds / 86400.0)
]

{ #category : 'converting' }
SFCalendar >> serialForYear: year month: month day: day [
	"The number of a day. A month or a day that does not exist is counted on from the start of the year or month."

	^ (self class julianDayNumberForYear: year month: month day: day) - origin
]

{ #category : 'initialization' }
SFCalendar >> setOrigin: anInteger [

	origin := anInteger
]

{ #category : 'converting' }
SFCalendar >> yearMonthDayOf: serial [

	^ self class yearMonthDayOfJulianDayNumber: serial + origin
]
