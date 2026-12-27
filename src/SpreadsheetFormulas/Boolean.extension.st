Extension { #name : 'Boolean' }

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfAtRow: row column: column [
	"A single value is the same everywhere in an array."

	^ self
]

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfCellValueWith: someConventions [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfLogicalIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfNormalized [
	"The form in which cells and arrays hold this value."

	^ self
]

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfNumberIn: anEvaluation [

	^ self ifTrue: [ 1.0 ] ifFalse: [ 0.0 ]
]

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfOperandIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfScalarIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfTextIn: anEvaluation [

	^ anEvaluation conventions textFromLogical: self
]

{ #category : '*SpreadsheetFormulas' }
Boolean >> sfType [
	"What this value is for a formula."

	^ #logical
]
