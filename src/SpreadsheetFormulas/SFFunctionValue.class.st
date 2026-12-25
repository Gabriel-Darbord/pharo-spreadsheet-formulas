"
I am a function of the library that is used as a value, as SUM in `BYROW(A1:C9,SUM)`. I answer the messages of an SFLambda.
"
Class {
	#name : 'SFFunctionValue',
	#superclass : 'SFValue',
	#instVars : [
		'function'
	],
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'instance creation' }
SFFunctionValue class >> on: aFunction [

	^ self new setFunction: aFunction
]

{ #category : 'converting' }
SFFunctionValue >> asError [
	"What a cell shows in my place."

	^ SFError unknownName withDetail: 'a function is no value for a cell'
]

{ #category : 'initialization' }
SFFunctionValue >> setFunction: aFunction [

	function := aFunction
]

{ #category : 'converting' }
SFFunctionValue >> sfLogicalIn: anEvaluation [

	^ self asError signal
]

{ #category : 'converting' }
SFFunctionValue >> sfNumberIn: anEvaluation [

	^ self asError signal
]

{ #category : 'converting' }
SFFunctionValue >> sfTextIn: anEvaluation [

	^ self asError signal
]

{ #category : 'converting' }
SFFunctionValue >> sfType [

	^ #function
]

{ #category : 'computing' }
SFFunctionValue >> valueWithArguments: values in: anEvaluation [

	^ function valueWithArguments: values in: anEvaluation
]
