"
I am the condition of SUMIF and COUNTIFS for one value, such as `"">=10""`, `""Ly*""` or `5`.

	(SFCriterion from: '>=10' conventions: SFConventions excel) matches: 12.0
"
Class {
	#name : 'SFCriterion',
	#superclass : 'Object',
	#instVars : [
		'operator',
		'operand',
		'pattern',
		'conventions',
		'text'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFCriterion class >> from: aValue conventions: someConventions [

	^ self new
		  setValue: aValue conventions: someConventions;
		  yourself
]

{ #category : 'private' }
SFCriterion >> isOrder: anInteger [

	operator = '<' ifTrue: [ ^ anInteger < 0 ].
	operator = '<=' ifTrue: [ ^ anInteger <= 0 ].
	operator = '>' ifTrue: [ ^ anInteger > 0 ].
	^ anInteger >= 0
]

{ #category : 'private' }
SFCriterion >> isSame: aValue [

	| type |
	operand ifNil: [ ^ aValue isNil ].
	type := aValue sfType.
	pattern ifNotNil: [ ^ type == #text and: [ conventions does: pattern match: aValue ] ].
	type == #error ifTrue: [ ^ aValue = operand ].
	type == operand sfType ifTrue: [ ^ conventions is: aValue equalTo: operand ].
	operand = '' ifTrue: [ ^ aValue isNil ].
	(type == #text and: [ operand isNumber ]) ifFalse: [ ^ false ].
	(text isNotNil and: [ conventions matchesWholeCells not ]) ifTrue: [ ^ aValue includesSubstring: text ].
	^ (conventions numberFromText: aValue) = operand
]

{ #category : 'testing' }
SFCriterion >> matches: aValue [

	operator = '=' ifTrue: [ ^ self isSame: aValue ].
	operator = '<>' ifTrue: [ ^ (self isSame: aValue) not ].
	(operand isNil or: [ aValue sfType ~~ operand sfType or: [ aValue sfType == #error ] ]) ifTrue: [ ^ false ].
	^ self isOrder: (conventions compare: aValue with: operand)
]

{ #category : 'testing' }
SFCriterion >> matchesEmpty [

	^ self matches: nil
]

{ #category : 'initialization' }
SFCriterion >> setValue: aValue conventions: someConventions [

	conventions := someConventions.
	operator := '='.
	operand := aValue ifNil: [ 0.0 ].
	operand isString ifFalse: [ ^ self ].
	text := operand.
	#( '<>' '<=' '>=' '=' '<' '>' ) detect: [ :each | text beginsWith: each ] ifFound: [ :found |
			operator := found.
			text := text allButFirst: found size.
			text isEmpty ifTrue: [ ^ operand := conventions operandOfBareOperator: operator ] ].
	operand := self valueFrom: text.
	((operand isString and: [ operand isNotEmpty ]) and: [ #( '=' '<>' ) includes: operator ]) ifTrue: [
		pattern := conventions patternFrom: operand ]
]

{ #category : 'private' }
SFCriterion >> valueFrom: aString [
	"What is after the operator: a number, a logical value, an error, or a text."

	(conventions numberFromCriterion: aString) ifNotNil: [ :number | ^ number ].
	(conventions logicalFromText: aString) ifNotNil: [ :logical | ^ logical ].
	^ SFError known at: aString asUppercase ifAbsent: [ aString ]
]
