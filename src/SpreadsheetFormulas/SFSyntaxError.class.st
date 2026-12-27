"
I say why a text is not a formula, and where.

	[ SFFormula fromString: '=1+' ] on: SFSyntaxError do: [ :error | error position ]
"
Class {
	#name : 'SFSyntaxError',
	#superclass : 'Error',
	#instVars : [
		'formula',
		'position'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
SFSyntaxError >> description [

	^ String streamContents: [ :stream |
			  stream
				  << (messageText ifNil: [ 'This is not a formula' ]);
				  << ' at ';
				  print: position;
				  << ' in ';
				  << (formula ifNil: [ '' ]) ]
]

{ #category : 'accessing' }
SFSyntaxError >> formula [
	"The text that is not a formula."

	^ formula
]

{ #category : 'accessing' }
SFSyntaxError >> formula: aString [

	formula := aString
]

{ #category : 'accessing' }
SFSyntaxError >> position [
	"The index of the character where the reading stopped."

	^ position
]

{ #category : 'accessing' }
SFSyntaxError >> position: anInteger [

	position := anInteger
]
