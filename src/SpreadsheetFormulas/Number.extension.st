Extension { #name : 'Number' }

{ #category : '*SpreadsheetFormulas' }
Number >> sfLogicalIn: anEvaluation [

	^ self ~= 0
]

{ #category : '*SpreadsheetFormulas' }
Number >> sfNormalized [
	"A number of a formula is a float. What no float can hold is an error."

	| float |
	float := self asFloat.
	^ float isFinite
		  ifTrue: [ float ]
		  ifFalse: [ SFError number withDetail: 'the number is too large' ]
]

{ #category : '*SpreadsheetFormulas' }
Number >> sfNumberIn: anEvaluation [

	^ self asFloat
]

{ #category : '*SpreadsheetFormulas' }
Number >> sfOperandIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
Number >> sfScalarIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
Number >> sfTextIn: anEvaluation [

	^ anEvaluation conventions textFromNumber: self asFloat
]

{ #category : '*SpreadsheetFormulas' }
Number >> sfType [
	"What this value is for a formula."

	^ #number
]
