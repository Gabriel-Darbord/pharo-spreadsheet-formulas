Extension { #name : 'String' }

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
