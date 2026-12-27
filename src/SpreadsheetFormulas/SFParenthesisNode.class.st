"
I am an expression between parentheses. I keep them, because the writer must put them back, and because Excel computes `=(1.1-1-0.1)` and `=1.1-1-0.1` differently.
"
Class {
	#name : 'SFParenthesisNode',
	#superclass : 'SFNode',
	#instVars : [
		'expression',
		'closingSpace'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFParenthesisNode class >> expression: aNode closingSpace: aString [

	^ self new setExpression: aNode closingSpace: aString
]

{ #category : 'testing' }
SFParenthesisNode >> canBeReference [

	^ true
]

{ #category : 'accessing' }
SFParenthesisNode >> children [

	^ { expression }
]

{ #category : 'accessing' }
SFParenthesisNode >> closingSpace [

	^ closingSpace
]

{ #category : 'accessing' }
SFParenthesisNode >> expression [

	^ expression
]

{ #category : 'testing' }
SFParenthesisNode >> isCallable [

	^ true
]

{ #category : 'copying' }
SFParenthesisNode >> rewrittenBy: aBlock [

	^ aBlock value: ((self class expression: (expression rewrittenBy: aBlock) closingSpace: closingSpace) space: self space)
]

{ #category : 'initialization' }
SFParenthesisNode >> setExpression: aNode closingSpace: aString [

	expression := aNode.
	closingSpace := aString
]

{ #category : 'evaluating' }
SFParenthesisNode >> valueIn: anEvaluation [

	^ expression valueIn: anEvaluation
]

{ #category : 'writing' }
SFParenthesisNode >> writeOn: aWriter [

	aWriter writeParenthesis: self
]
