Extension { #name : 'UndefinedObject' }

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfLogicalIn: anEvaluation [

	^ false
]

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfNormalized [
	"The form in which cells and arrays hold this value."

	^ self
]

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfNumberIn: anEvaluation [

	^ 0.0
]

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfOperandIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfScalarIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfTextIn: anEvaluation [

	^ ''
]

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfType [
	"What this value is for a formula."

	^ #empty
]
