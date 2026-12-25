"
I am a call of a function that is computed: `LAMBDA(x,x+1)(5)`.
"
Class {
	#name : 'SFInvocationNode',
	#superclass : 'SFNode',
	#instVars : [
		'function',
		'arguments',
		'separatorSpaces'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFInvocationNode class >> function: aNode arguments: aCollection separatorSpaces: spaces [

	^ self new setFunction: aNode arguments: aCollection separatorSpaces: spaces
]

{ #category : 'enumerating' }
SFInvocationNode >> areasIn: anEvaluation isNeeded: aBoolean do: aBlock [
	"Nobody knows what the function reads before it runs."

	super areasIn: anEvaluation isNeeded: false do: aBlock
]

{ #category : 'accessing' }
SFInvocationNode >> arguments [

	^ arguments
]

{ #category : 'testing' }
SFInvocationNode >> canBeReference [

	^ true
]

{ #category : 'accessing' }
SFInvocationNode >> children [

	^ { function } , arguments
]

{ #category : 'accessing' }
SFInvocationNode >> function [

	^ function
]

{ #category : 'testing' }
SFInvocationNode >> isCallable [

	^ true
]

{ #category : 'dependencies' }
SFInvocationNode >> mayAnswerArrayIn: anEvaluation [

	^ true
]

{ #category : 'copying' }
SFInvocationNode >> rewrittenBy: aBlock [

	^ aBlock value: ((self class
			    function: (function rewrittenBy: aBlock)
			    arguments: (arguments collect: [ :node | node rewrittenBy: aBlock ])
			    separatorSpaces: separatorSpaces) space: self space)
]

{ #category : 'accessing' }
SFInvocationNode >> separatorSpaces [

	^ separatorSpaces
]

{ #category : 'initialization' }
SFInvocationNode >> setFunction: aNode arguments: aCollection separatorSpaces: spaces [

	function := aNode.
	arguments := aCollection.
	separatorSpaces := spaces
]

{ #category : 'evaluating' }
SFInvocationNode >> valueIn: anEvaluation [

	^ anEvaluation invoke: (function valueIn: anEvaluation) withNodes: arguments
]

{ #category : 'writing' }
SFInvocationNode >> writeOn: aWriter [

	aWriter writeInvocation: self
]
