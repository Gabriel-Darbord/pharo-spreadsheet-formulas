"
I know the days on which a security pays interest: the day of its maturity, and the same day some months before, again and again. A security that ends on the last day of a month pays on last days.

	(SFCoupons settlement: 39107 maturity: 39767 frequency: 2 dayCount: (SFDayCount basis: 1 calendar: SFCalendar from1900)) count
"
Class {
	#name : 'SFCoupons',
	#superclass : 'Object',
	#instVars : [
		'settlement',
		'maturity',
		'frequency',
		'dayCount',
		'calendar'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFCoupons class >> settlement: aDay maturity: anotherDay frequency: anInteger dayCount: aDayCount [
	"The frequency is how many times a year interest is paid: 1, 2 or 4."

	^ self new
		  setSettlement: aDay
		  maturity: anotherDay
		  frequency: anInteger
		  dayCount: aDayCount
]

{ #category : 'accessing' }
SFCoupons >> count [
	"How many payments are still to come."

	| count |
	count := 1.
	[ (self dayAt: count) > settlement ] whileTrue: [ count := count + 1 ].
	^ count
]

{ #category : 'accessing' }
SFCoupons >> dayAt: anInteger [
	"The day of payment so many payments before the maturity, or after it for a negative number."

	| parts months year month last |
	parts := calendar yearMonthDayOf: maturity.
	months := parts first * 12 + parts second - 1 - (anInteger * 12 // frequency).
	year := months // 12.
	month := months \\ 12 + 1.
	last := calendar daysInMonth: month year: year.
	^ calendar serialForYear: year month: month day: (parts third = (calendar daysInMonth: parts second year: parts first)
			   ifTrue: [ last ]
			   ifFalse: [ parts third min: last ])
]

{ #category : 'accessing' }
SFCoupons >> days [
	"The days of the period with the settlement."

	dayCount basis = 1 ifTrue: [ ^ self nextDay - self previousDay ].
	^ (dayCount basis = 3
		   ifTrue: [ 365 ]
		   ifFalse: [ 360 ]) / frequency
]

{ #category : 'accessing' }
SFCoupons >> daysAfter [
	"The days from the settlement to the next payment. With months of 30 days, both parts together are the whole period."

	^ dayCount isThirtyDays
		  ifTrue: [ self days - self daysBefore ]
		  ifFalse: [ self nextDay - settlement ]
]

{ #category : 'accessing' }
SFCoupons >> daysBefore [
	"The days from the last payment to the settlement."

	^ dayCount daysFrom: self previousDay to: settlement
]

{ #category : 'accessing' }
SFCoupons >> frequency [

	^ frequency
]

{ #category : 'accessing' }
SFCoupons >> nextDay [

	^ self dayAt: self count - 1
]

{ #category : 'accessing' }
SFCoupons >> previousDay [
	"The last payment, which may be on the settlement day itself."

	^ self dayAt: self count
]

{ #category : 'accessing' }
SFCoupons >> setSettlement: aDay maturity: anotherDay frequency: anInteger dayCount: aDayCount [

	settlement := aDay.
	maturity := anotherDay.
	frequency := anInteger.
	dayCount := aDayCount.
	calendar := aDayCount calendar
]

{ #category : 'accessing' }
SFCoupons >> shareFrom: start to: end of: periodStart to: periodEnd [
	"Which part of a period of interest is between two days."

	(start = periodStart and: [ end = periodEnd ]) ifTrue: [ ^ 1.0 ].
	^ (dayCount daysFrom: start to: end) asFloat / (dayCount basis = 1
		   ifTrue: [ periodEnd - periodStart ]
		   ifFalse: [
				   (dayCount basis = 3
					    ifTrue: [ 365 ]
					    ifFalse: [ 360 ]) / frequency ])
]
