Extension { #name : 'String' }

{ #category : '*SpreadsheetFormulas' }
String >> sfAtRow: row column: column [
	"A single value is the same everywhere in an array."

	^ self
]

{ #category : '*SpreadsheetFormulas' }
String >> sfCellValueWith: someConventions [
	"The value for a formula when I am the content of a cell."

	^ self asString
]

{ #category : '*SpreadsheetFormulas' }
String >> sfLogicalIn: anEvaluation [

	^ (anEvaluation conventions logicalFromText: self) ifNil: [
		  SFError value signal: self printString , ' is neither TRUE nor FALSE' ]
]

{ #category : '*SpreadsheetFormulas' }
String >> sfNormalized [
	"The form in which cells and arrays hold this value."

	^ self
]

{ #category : '*SpreadsheetFormulas' }
String >> sfNumberIn: anEvaluation [

	^ (anEvaluation conventions numberFromText: self) ifNil: [
		  SFError value signal: self printString , ' is not a number' ]
]

{ #category : '*SpreadsheetFormulas' }
String >> sfOperandIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
String >> sfScalarIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
String >> sfTextIn: anEvaluation [

	^ self
]

{ #category : '*SpreadsheetFormulas' }
String >> sfType [
	"What this value is for a formula."

	^ #text
]
