"
I am an operator with two operands, such as `A1+1` or `A1&""!""`. My `operator` is an `SFOperator`.

	(SFFormula fromString: '=1+2*3') node right operator symbol ""'*'""
"
Class {
	#name : 'SFBinaryNode',
	#superclass : 'SFNode',
	#instVars : [
		'operator',
		'left',
		'right'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFBinaryNode class >> operator: anOperator left: aNode right: anotherNode [

	^ self new setOperator: anOperator left: aNode right: anotherNode
]

{ #category : 'enumerating' }
SFBinaryNode >> areasIn: anEvaluation isNeeded: aBoolean do: aBlock [
	"`A1:INDEX(B:B,3)` does not read A1."

	super areasIn: anEvaluation isNeeded: (aBoolean and: [ operator makesReferences not ]) do: aBlock
]

{ #category : 'testing' }
SFBinaryNode >> canBeReference [

	^ operator makesReferences
]

{ #category : 'accessing' }
SFBinaryNode >> children [

	^ {
		  left.
		  right }
]

{ #category : 'testing' }
SFBinaryNode >> hasOpenUnion [

	^ operator symbol = ',' or: [ left hasOpenUnion or: [ right hasOpenUnion ] ]
]

{ #category : 'accessing' }
SFBinaryNode >> left [

	^ left
]

{ #category : 'dependencies' }
SFBinaryNode >> mayAnswerArrayIn: anEvaluation [

	^ operator makesReferences or: [ super mayAnswerArrayIn: anEvaluation ]
]

{ #category : 'accessing' }
SFBinaryNode >> operator [

	^ operator
]

{ #category : 'copying' }
SFBinaryNode >> rewrittenBy: aBlock [

	^ aBlock value:
		  ((self class operator: operator left: (left rewrittenBy: aBlock) right: (right rewrittenBy: aBlock)) space: self space)
]

{ #category : 'accessing' }
SFBinaryNode >> right [

	^ right
]

{ #category : 'evaluating' }
SFBinaryNode >> rootValueIn: anEvaluation [

	^ self valueIn: anEvaluation isLast: true
]

{ #category : 'initialization' }
SFBinaryNode >> setOperator: anOperator left: aNode right: anotherNode [

	operator := anOperator.
	left := aNode.
	right := anotherNode
]

{ #category : 'evaluating' }
SFBinaryNode >> valueIn: anEvaluation [

	^ self valueIn: anEvaluation isLast: false
]

{ #category : 'private' }
SFBinaryNode >> valueIn: anEvaluation isLast: isLast [

	| first second |
	first := left valueIn: anEvaluation.
	second := right valueIn: anEvaluation.
	operator makesReferences ifTrue: [ ^ anEvaluation perform: operator selector with: first with: second ].
	anEvaluation conventions convertsLastArgumentFirst ifTrue: [ "An error that is not in a cell stops the formula at once."
			first sfType == #error ifTrue: [ ^ first ].
			second sfType == #error ifTrue: [ ^ second ] ].
	^ anEvaluation
		  compute: operator
		  with: (first sfOperandIn: anEvaluation)
		  with: (second sfOperandIn: anEvaluation)
		  isLast: isLast
]

{ #category : 'writing' }
SFBinaryNode >> writeOn: aWriter [

	aWriter writeBinary: self
]
