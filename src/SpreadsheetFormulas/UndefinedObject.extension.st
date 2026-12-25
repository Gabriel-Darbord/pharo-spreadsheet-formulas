Extension { #name : 'UndefinedObject' }

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfAtRow: row column: column [
	"A single value is the same everywhere in an array."

	^ self
]

{ #category : '*SpreadsheetFormulas' }
UndefinedObject >> sfCellValueWith: someConventions [

	^ self
]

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
