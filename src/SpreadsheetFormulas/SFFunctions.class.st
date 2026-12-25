"
I am the superclass of the classes that hold functions. A method with the pragma `formula:` is a function:

	twice: number
		""Twice the number.""
		<formula: 'TWICE(number:number)'>
		^ number * 2

The pragma has the signature that `SFFunction` describes, and the comment is the documentation. To add your own functions, make a subclass of me. A new library finds it: `SFLibrary new addAll; yourself`.

A method stops with an error value by `self failNumber`, `self failValue`, and the others of the protocol ""failing"". It knows the evaluation, for what is not in its arguments.
"
Class {
	#name : 'SFFunctions',
	#superclass : 'Object',
	#instVars : [
		'evaluation'
	],
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFFunctions class >> category [
	"The title of my functions in the documentation."

	^ (self name asString withoutPrefix: 'SF') withoutSuffix: 'Functions'
]

{ #category : 'accessing' }
SFFunctions class >> functions [
	"The functions that my methods define."

	^ (self methods sorted: #selector ascending) flatCollect: [ :method |
			  method pragmas select: [ :pragma | pragma selector == #formula: ] thenCollect: [ :pragma |
					  SFFunction
						  signature: pragma arguments first
						  receiver: self
						  selector: method selector
						  documentation: (method comment ifNil: [ '' ])
						  isVolatile: (method hasPragmaNamed: #volatile) ] ]
]

{ #category : 'instance creation' }
SFFunctions class >> on: anEvaluation [

	^ self new setEvaluation: anEvaluation
]

{ #category : 'accessing' }
SFFunctions >> calendar [

	^ evaluation conventions calendar
]

{ #category : 'arrays' }
SFFunctions >> call: aString with: arguments [
	"The value of another function of the library."

	| value |
	value := (evaluation workbook library at: aString) valueWithArguments: arguments in: evaluation.
	^ value sfType == #error
		  ifTrue: [ value signal ]
		  ifFalse: [ value ]
]

{ #category : 'private' }
SFFunctions >> checkSize: rows by: columns [
	"An array is not larger than a sheet, and has room in the memory."

	(SFAddress isValidRow: rows column: columns) ifFalse: [ self failValue: 'the array is larger than a sheet' ].
	rows * columns > 20000000 ifTrue: [ self failCalculation: 'the array is too large' ]
]

{ #category : 'accessing' }
SFFunctions >> conventions [

	^ evaluation conventions
]

{ #category : 'failing' }
SFFunctions >> failCalculation: aString [
	"Stop with #CALC!."

	^ SFError calculation signal: aString
]

{ #category : 'failing' }
SFFunctions >> failDivision [
	"Stop with #DIV/0!."

	^ SFError divisionByZero signal
]

{ #category : 'failing' }
SFFunctions >> failNotAvailable [
	"Stop with #N/A."

	^ SFError notAvailable signal
]

{ #category : 'failing' }
SFFunctions >> failNumber [
	"Stop with #NUM!."

	^ SFError number signal
]

{ #category : 'failing' }
SFFunctions >> failNumber: aString [

	^ SFError number signal: aString
]

{ #category : 'failing' }
SFFunctions >> failReference [
	"Stop with #REF!."

	^ SFError reference signal
]

{ #category : 'failing' }
SFFunctions >> failValue [
	"Stop with #VALUE!."

	^ SFError value signal
]

{ #category : 'failing' }
SFFunctions >> failValue: aString [

	^ SFError value signal: aString
]

{ #category : 'arrays' }
SFFunctions >> mapAll: values do: aBlock [
	"Compute the block for each place of the arrays among the values, or once when none is an array."

	| rows columns |
	(values anySatisfy: [ :value | value sfType == #array ]) ifFalse: [ ^ self protected: [ aBlock valueWithArguments: values ] ].
	rows := columns := 1.
	values do: [ :value |
			value sfType == #array ifTrue: [
					rows := rows max: value rows.
					columns := columns max: value columns ] ].
	^ SFArray rows: rows columns: columns collect: [ :row :column |
			  ((self protected: [ aBlock valueWithArguments: (values collect: [ :value | value sfAtRow: row column: column ]) ])
				   sfScalarIn: evaluation) sfNormalized ]
]

{ #category : 'private' }
SFFunctions >> mapFirstOf: aValue do: aBlock [
	"The value of the block for the first cell of a reference, for each element of an array, or for a single value."

	self conventions takesFirstCellOfArea ifFalse: [ ^ self mapAll: { (aValue sfOperandIn: evaluation) } do: aBlock ].
	aValue sfType == #reference ifTrue: [
			| first |
			first := aValue areas first
				         firstRow: 1
				         column: 1
				         rows: 1
				         columns: 1.
			first demand.
			^ aBlock value: (first atRow: 1 column: 1) ].
	^ self mapAll: { aValue } do: aBlock
]

{ #category : 'arrays' }
SFFunctions >> protected: aBlock [
	"The value of the block, or the error value that stopped it."

	^ aBlock
		  on: SFFailure
		  do: [ :failure | failure return: failure spreadsheetError ]
]

{ #category : 'errors' }
SFFunctions >> require: aBoolean [
	"Stop with #NUM! when an argument is outside of what the function is defined for."

	aBoolean ifFalse: [ self failNumber ]
]

{ #category : 'initialization' }
SFFunctions >> setEvaluation: anEvaluation [

	evaluation := anEvaluation
]

{ #category : 'errors' }
SFFunctions >> stopAtErrorsOf: arguments [
	"An error that is an argument itself, and is not in a cell, comes before the errors in cells."

	arguments do: [ :argument | argument sfType == #error ifTrue: [ argument signal ] ]
]
