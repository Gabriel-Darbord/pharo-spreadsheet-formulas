"
I am an example of functions that a program adds.

	(SFLibrary default copy)
		addFunctionsOf: SFTestFunctions;
		yourself
"
Class {
	#name : 'SFTestFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'functions' }
SFTestFunctions >> divide: number by: divisor [
	"A quotient, which can fail."

	<formula: 'TEST.DIVIDE(number:number, divisor:number?=1)'>
	divisor = 13 ifTrue: [ self failNumber: 'not by 13' ].
	^ number / divisor
]

{ #category : 'functions' }
SFTestFunctions >> twice: number [
	"Twice the number."

	<formula: 'TEST.TWICE(number:number)'>
	^ number * 2
]
