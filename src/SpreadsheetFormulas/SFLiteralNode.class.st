"
I am a number, a text, a logical value or an error that is written in a formula. I keep the text, because `1E3` and `1000` are the same number.

	(SFFormula fromString: '=1E3') node value ""1000.0""
"
Class {
	#name : 'SFLiteralNode',
	#superclass : 'SFNode',
	#instVars : [
		'value',
		'text'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFLiteralNode class >> value: aValue [

	^ self value: aValue text: nil
]

{ #category : 'instance creation' }
SFLiteralNode class >> value: aValue text: aString [

	^ self new setValue: aValue text: aString
]

{ #category : 'initialization' }
SFLiteralNode >> setValue: aValue text: aString [

	value := aValue.
	text := aString
]

{ #category : 'accessing' }
SFLiteralNode >> text [
	"As the formula has it, or nil to let the writer decide."

	^ text
]

{ #category : 'evaluating' }
SFLiteralNode >> value [

	^ value
]

{ #category : 'evaluating' }
SFLiteralNode >> valueIn: anEvaluation [

	^ value
]

{ #category : 'writing' }
SFLiteralNode >> writeOn: aWriter [

	aWriter writeLiteral: self
]
