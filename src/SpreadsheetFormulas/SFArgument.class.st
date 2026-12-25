"
I am an argument that is not computed yet. IF gets me, and computes only the branch that it takes.
"
Class {
	#name : 'SFArgument',
	#superclass : 'Object',
	#instVars : [
		'node',
		'evaluation'
	],
	#classVars : [
		'Missing'
	],
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFArgument class >> missing [
	"What stands for an argument that is empty between its commas."

	^ Missing ifNil: [ Missing := self new ]
]

{ #category : 'instance creation' }
SFArgument class >> node: aNode evaluation: anEvaluation [

	^ self new setNode: aNode evaluation: anEvaluation
]

{ #category : 'testing' }
SFArgument >> isMissing [
	"Whether nothing is between the commas."

	^ node isNil or: [ node isMissing ]
]

{ #category : 'accessing' }
SFArgument >> node [

	^ node
]

{ #category : 'computing' }
SFArgument >> operand [
	"Compute me, with the values in the place of a reference."

	^ self value sfOperandIn: evaluation
]

{ #category : 'printing' }
SFArgument >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	node ifNotNil: [ aStream print: node ].
	aStream nextPut: $)
]

{ #category : 'computing' }
SFArgument >> scalar [

	^ self value sfScalarIn: evaluation
]

{ #category : 'initialization' }
SFArgument >> setNode: aNode evaluation: anEvaluation [

	node := aNode.
	evaluation := anEvaluation
]

{ #category : 'accessing' }
SFArgument >> sfType [
	"The type of an argument that is left out."

	^ #missing
]

{ #category : 'evaluating' }
SFArgument >> value [
	"Compute me: a single value, an array or a reference. An error is a value too."

	^ node valueIn: evaluation
]
