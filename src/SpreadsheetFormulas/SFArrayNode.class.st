"
I am an array that is written in a formula: `{1,2;3,4}`. I keep the text of each element.

My `array` has literal nodes. In my `value` they are values.
"
Class {
	#name : 'SFArrayNode',
	#superclass : 'SFNode',
	#instVars : [
		'array',
		'value',
		'closingSpace'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFArrayNode class >> array: anSFArray closingSpace: aString [

	^ self new setArray: anSFArray closingSpace: aString
]

{ #category : 'accessing' }
SFArrayNode >> array [

	^ array
]

{ #category : 'accessing' }
SFArrayNode >> closingSpace [

	^ closingSpace
]

{ #category : 'dependencies' }
SFArrayNode >> mayAnswerArrayIn: anEvaluation [

	^ array size > 1
]

{ #category : 'initialization' }
SFArrayNode >> setArray: anSFArray closingSpace: aString [

	array := anSFArray.
	value := anSFArray collect: [ :node | node valueIn: nil ].
	closingSpace := aString
]

{ #category : 'evaluating' }
SFArrayNode >> valueIn: anEvaluation [

	^ value
]

{ #category : 'writing' }
SFArrayNode >> writeOn: aWriter [

	aWriter writeArray: self
]
