"
I stop the computation of a function, and carry the error value that the function answers.

Code that computes a function signals me through the error itself:

	SFError value signal: 'the text is not a number'

`SFFunction` catches me, so I never leave the computation of a cell.
"
Class {
	#name : 'SFFailure',
	#superclass : 'Error',
	#instVars : [
		'spreadsheetError'
	],
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'accessing' }
SFFailure >> spreadsheetError [

	^ spreadsheetError
]

{ #category : 'accessing' }
SFFailure >> spreadsheetError: anSFError [

	spreadsheetError := anSFError
]
