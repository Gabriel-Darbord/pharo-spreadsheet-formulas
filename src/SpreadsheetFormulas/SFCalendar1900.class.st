"
I am the calendar of Excel that begins in 1900. For me 1900 was a leap year, as it was for Lotus 1-2-3: number 60 is 29 February 1900, a day that never was. Number 0 is ""0 January 1900"".

	SFCalendar from1900 yearMonthDayOf: 60 ""#(1900 2 29)""
"
Class {
	#name : 'SFCalendar1900',
	#superclass : 'SFCalendar',
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'converting' }
SFCalendar1900 >> dayOfWeek: serial [
	"Excel counts from serial 1, a Sunday for it, so the days before March 1900 are one off."

	^ serial - 1 \\ 7 + 1
]

{ #category : 'accessing' }
SFCalendar1900 >> daysInMonth: month year: year [

	^ (year = 1900 and: [ month = 2 ])
		  ifTrue: [ 29 ]
		  ifFalse: [ super daysInMonth: month year: year ]
]

{ #category : 'accessing' }
SFCalendar1900 >> firstYear [

	^ 1900
]

{ #category : 'accessing' }
SFCalendar1900 >> isLeapYear: year [

	^ year = 1900 or: [ super isLeapYear: year ]
]

{ #category : 'converting' }
SFCalendar1900 >> serialForYear: year month: month day: day [
	"The day is counted on from the first of its month, so that 1900 has its 29 February."

	| firstOfMonth |
	firstOfMonth := super serialForYear: year month: month day: 1.
	^ (firstOfMonth < 61
		   ifTrue: [ firstOfMonth - 1 ]
		   ifFalse: [ firstOfMonth ]) + day - 1
]

{ #category : 'converting' }
SFCalendar1900 >> yearMonthDayOf: serial [

	serial = 60 ifTrue: [ ^ #( 1900 2 29 ) ].
	serial = 0 ifTrue: [ ^ #( 1900 1 0 ) ].
	^ super yearMonthDayOf: (serial < 60
			   ifTrue: [ serial + 1 ]
			   ifFalse: [ serial ])
]
