"
I give a workbook what comes from outside: the time and the random numbers. NOW, TODAY, RAND and the like ask me.

	SFWorkbook new host: (SFFixedHost now: (DateAndTime fromString: '2024-02-29T12:00:00') seed: 42)

A test gives a workbook my subclass, which always answers the same.
"
Class {
	#name : 'SFHost',
	#superclass : 'Object',
	#instVars : [
		'random'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}

{ #category : 'accessing' }
SFHost >> nextRandom [
	"A number from 0, and smaller than 1."

	random ifNil: [ random := Random new ].
	^ random next
]

{ #category : 'accessing' }
SFHost >> now [
	"The time on the clock of the place, as a DateAndTime."

	^ DateAndTime now
]
