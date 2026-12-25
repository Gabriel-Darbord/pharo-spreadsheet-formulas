"
I am an operator with one operand: `-A1`, `+A1`, `50%`, `@A1:A3` or `A1#`.

`@` takes the one value that is in the row or the column of the formula. `#` is the whole area that the formula of a cell fills.
"
Class {
	#name : 'SFUnaryNode',
	#superclass : 'SFNode',
	#instVars : [
		'operator',
		'operand'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFUnaryNode class >> operator: aCharacter operand: aNode [

	^ self new setOperator: aCharacter operand: aNode
]

{ #category : 'enumerating' }
SFUnaryNode >> areasIn: anEvaluation isNeeded: aBoolean do: aBlock [
	"`A1:A9@` reads one of the cells only."

	operand areasIn: anEvaluation isNeeded: (aBoolean and: [ operator ~= $@ ]) do: aBlock
]

{ #category : 'testing' }
SFUnaryNode >> canBeReference [

	^ operator = $#
]

{ #category : 'accessing' }
SFUnaryNode >> children [

	^ { operand }
]

{ #category : 'testing' }
SFUnaryNode >> hasOpenUnion [

	^ operand hasOpenUnion
]

{ #category : 'testing' }
SFUnaryNode >> isPostfix [
	"Whether the operator is written after the operand. Then my space is between them."

	^ operator = $% or: [ operator = $# ]
]

{ #category : 'dependencies' }
SFUnaryNode >> mayAnswerArrayIn: anEvaluation [

	operator = $# ifTrue: [ ^ true ].
	operator = $@ ifTrue: [ ^ false ].
	^ operand mayAnswerArrayIn: anEvaluation
]

{ #category : 'accessing' }
SFUnaryNode >> operand [

	^ operand
]

{ #category : 'accessing' }
SFUnaryNode >> operator [

	^ operator
]

{ #category : 'copying' }
SFUnaryNode >> rewrittenBy: aBlock [

	^ aBlock value: ((self class operator: operator operand: (operand rewrittenBy: aBlock)) space: self space)
]

{ #category : 'initialization' }
SFUnaryNode >> setOperator: aCharacter operand: aNode [

	operator := aCharacter.
	operand := aNode
]

{ #category : 'evaluating' }
SFUnaryNode >> valueIn: anEvaluation [

	| value |
	value := operand valueIn: anEvaluation.
	operator = $@ ifTrue: [ ^ anEvaluation singleValueOf: value ].
	operator = $# ifTrue: [ ^ anEvaluation spillAreaOf: value ].
	(operator = $+ and: [ anEvaluation conventions plusKeepsReferences ]) ifTrue: [ ^ value ].
	^ anEvaluation apply: operator to: (value sfOperandIn: anEvaluation)
]

{ #category : 'writing' }
SFUnaryNode >> writeOn: aWriter [

	aWriter writeUnary: self
]
