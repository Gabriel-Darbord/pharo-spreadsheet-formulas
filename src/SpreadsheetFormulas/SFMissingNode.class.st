"
I am an argument that is not there: the second one of `IF(A1,,3)`. My value is empty.
"
Class {
	#name : 'SFMissingNode',
	#superclass : 'SFNode',
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'testing' }
SFMissingNode >> isMissing [

	^ true
]

{ #category : 'evaluating' }
SFMissingNode >> valueIn: anEvaluation [

	^ nil
]

{ #category : 'writing' }
SFMissingNode >> writeOn: aWriter [
	"The spaces are written with the comma that follows."

	
]
