"
I am the value of `LAMBDA(x, x+1)`: a function that a formula made. I keep the variables that were known where I was made.

A cell cannot show me: a formula whose value I am gives `#CALC!`.
"
Class {
	#name : 'SFLambda',
	#superclass : 'SFValue',
	#instVars : [
		'parameters',
		'body',
		'variables',
		'requiredCount'
	],
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'instance creation' }
SFLambda class >> parameters: names required: count body: aNode variables: aDictionary [
	"The parameters after the required ones may stay without a value."

	^ self new
		  setParameters: names
		  required: count
		  body: aNode
		  variables: aDictionary
]

{ #category : 'converting' }
SFLambda >> asError [
	"What a cell shows in my place."

	^ SFError calculation withDetail: 'a function is no value for a cell'
]

{ #category : 'accessing' }
SFLambda >> parameterCount [

	^ parameters size
]

{ #category : 'initialization' }
SFLambda >> setParameters: names required: count body: aNode variables: aDictionary [

	parameters := names.
	requiredCount := count.
	body := aNode.
	variables := aDictionary
]

{ #category : 'converting' }
SFLambda >> sfLogicalIn: anEvaluation [

	^ self asError signal
]

{ #category : 'converting' }
SFLambda >> sfNumberIn: anEvaluation [

	^ self asError signal
]

{ #category : 'converting' }
SFLambda >> sfTextIn: anEvaluation [

	^ self asError signal
]

{ #category : 'converting' }
SFLambda >> sfType [

	^ #function
]

{ #category : 'evaluating' }
SFLambda >> valueWithArguments: values in: anEvaluation [
	"Compute my body. A parameter without a value is empty, which ISOMITTED can ask."

	(values size between: requiredCount and: parameters size) ifFalse: [
		^ SFError value withDetail: 'this LAMBDA takes another number of values' ].
	^ anEvaluation withVariables: (self variablesWith: values) do: [ body valueIn: anEvaluation ]
]

{ #category : 'private' }
SFLambda >> variablesWith: values [

	| known |
	known := variables copy.
	parameters withIndexDo: [ :name :index | known at: name put: (values at: index ifAbsent: [ nil ]) ].
	^ known
]
