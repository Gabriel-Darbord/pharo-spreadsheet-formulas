"
I am the calendar of LibreOffice. Day 0 is 30 December 1899, so that my numbers are those of Excel from March 1900 on. I also know the days before, whose numbers are negative.

	SFCalendar from1899 yearMonthDayOf: 60. ""#(1900 2 28)""
	SFCalendar from1899 yearMonthDayOf: -1 ""#(1899 12 29)""
"
Class {
	#name : 'SFCalendar1899',
	#superclass : 'SFCalendar',
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'accessing' }
SFCalendar1899 >> firstSerial [

	^ self serialForYear: 1 month: 1 day: 1
]

{ #category : 'accessing' }
SFCalendar1899 >> firstYear [

	^ 1
]
