"
I hold the functions that call functions, with LET and LAMBDA.

	SFLibrary default at: 'REDUCE'
"
Class {
	#name : 'SFLambdaFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFLambdaFunctions class >> category [

	^ 'LET and LAMBDA'
]

{ #category : 'functions' }
SFLambdaFunctions >> columnsOf: array do: function [
	"Call the function with each column."

	<formula: 'BYCOL(array:matrix, function:function) -> array'>
	^ SFArray row: ((1 to: array columns) collect: [ :column |
				   self valueOf: function with: { (array
						    firstRow: 1
						    column: column
						    rows: array rows
						    columns: 1) } ])
]

{ #category : 'functions' }
SFLambdaFunctions >> isOmitted: argument [
	"Whether a LAMBDA was called without this optional parameter."

	<formula: 'ISOMITTED(argument:lazy)'>
	^ (evaluation variables at: (self nameOf: argument) ifAbsent: [ self failValue ]) isNil
]

{ #category : 'functions' }
SFLambdaFunctions >> lambda: parts [
	"A function: its parameters, and the formula that it computes. A name that is a LAMBDA is a function of the workbook."

	<formula: 'LAMBDA(parametersAndFormula:lazy...) -> array'>
	| names optional required |
	names := parts allButLast collect: [ :each | self nameOf: each ] as: Array.
	names asSet size = names size ifFalse: [ self failValue ].
	optional := parts allButLast collect: [ :each | each node isOptionalVariable ] as: Array.
	required := optional size - (optional reversed detectIndex: [ :each | each not ] ifNone: [ optional size + 1 ]) + 1.
	^ SFLambda
		  parameters: names
		  required: required
		  body: parts last node
		  variables: evaluation variables copy
]

{ #category : 'functions' }
SFLambdaFunctions >> let: parts [
	"Give names to values, and compute the last argument with them: LET(x, A1*2, x + x)."

	<formula: 'LET(namesAndValues:lazy...) -> array'>
	| variables |
	(parts size >= 3 and: [ parts size odd ]) ifFalse: [ self failValue ].
	variables := evaluation variables copy.
	1 to: parts size - 1 by: 2 do: [ :index |
			| name value |
			name := self nameOf: (parts at: index).
			value := evaluation withVariables: variables do: [ (parts at: index + 1) value ].
			variables := variables copy.
			variables at: name put: value ].
	^ evaluation withVariables: variables do: [ parts last value ]
]

{ #category : 'functions' }
SFLambdaFunctions >> map: arraysAndFunction [
	"Call the function with the values at the same place of one or more arrays."

	<formula: 'MAP(arraysAndFunction:lazy...) -> array'>
	| arrays function rows columns |
	arraysAndFunction size < 2 ifTrue: [ self failValue ].
	^ evaluation inArrayMode: true do: [
			  arrays := arraysAndFunction allButLast collect: [ :each | self matrixFrom: each value ] as: Array.
			  function := evaluation functionFrom: arraysAndFunction last value.
			  function sfType == #error ifTrue: [ function signal ].
			  rows := arrays inject: 0 into: [ :most :each | most max: each rows ].
			  columns := arrays inject: 0 into: [ :most :each | most max: each columns ].
			  SFArray
				  rows: rows
				  columns: columns
				  collect: [ :row :column |
				  self valueOf: function with: (arrays collect: [ :each | self valueOf: each row: row column: column ]) ] ]
]

{ #category : 'functions' }
SFLambdaFunctions >> matrixFrom: aValue [

	| type |
	type := aValue sfType.
	type == #error ifTrue: [ aValue signal ].
	type == #reference ifTrue: [
			aValue areas size = 1 ifFalse: [ self failValue: 'several areas are no array' ].
			^ aValue ].
	^ type == #array
		  ifTrue: [ aValue ]
		  ifFalse: [ SFArray row: { aValue } ]
]

{ #category : 'private' }
SFLambdaFunctions >> nameOf: anArgument [
	"The name of a variable, in upper case."

	^ (anArgument node variableName ifNil: [ self failValue: 'a variable needs a name' ]) asUppercase
]

{ #category : 'functions' }
SFLambdaFunctions >> placesOf: aMatrix do: aBlock [

	1 to: aMatrix rows do: [ :row | 1 to: aMatrix columns do: [ :column | aBlock value: row value: column ] ]
]

{ #category : 'functions' }
SFLambdaFunctions >> reduce: initial over: array with: function [
	"Call the function with the result until now and the next value."

	<formula: 'REDUCE(initial:lazy?, array:matrix, function:function) -> array'>
	| result |
	result := (initial isNil or: [ initial isMissing ])
		          ifTrue: [ nil ]
		          ifFalse: [ initial value ].
	self placesOf: array do: [ :row :column |
			result := (result isNil and: [ row = 1 and: [ column = 1 and: [ initial isNil or: [ initial isMissing ] ] ] ])
				          ifTrue: [ self valueOf: array row: row column: column ]
				          ifFalse: [
						          function
							          valueWithArguments: {
									          result.
									          (self valueOf: array row: row column: column) }
							          in: evaluation ] ].
	^ result
]

{ #category : 'functions' }
SFLambdaFunctions >> rows: rows columns: columns make: function [
	"Call the function with the row and the column of each value."

	<formula: 'MAKEARRAY(rows:integer, columns:integer, function:function) -> array'>
	self checkSize: rows by: columns.
	^ SFArray rows: rows columns: columns collect: [ :row :column |
			  self valueOf: function with: {
					  row asFloat.
					  column asFloat } ]
]

{ #category : 'functions' }
SFLambdaFunctions >> rowsOf: array do: function [
	"Call the function with each row."

	<formula: 'BYROW(array:matrix, function:function) -> array'>
	^ SFArray column: ((1 to: array rows) collect: [ :row |
				   self valueOf: function with: { (array
						    firstRow: row
						    column: 1
						    rows: 1
						    columns: array columns) } ])
]

{ #category : 'functions' }
SFLambdaFunctions >> scan: initial over: array with: function [
	"As REDUCE, with an array of all results."

	<formula: 'SCAN(initial:lazy?, array:matrix, function:function) -> array'>
	| result |
	result := (initial isNil or: [ initial isMissing ])
		          ifTrue: [ nil ]
		          ifFalse: [ initial scalar ].
	^ SFArray rows: array rows columns: array columns collect: [ :row :column |
			  result := (result isNil and: [ row = 1 and: [ column = 1 ] ])
				            ifTrue: [ (self valueOf: array row: row column: column) sfScalarIn: evaluation ]
				            ifFalse: [
						            self valueOf: function with: {
								            result.
								            (self valueOf: array row: row column: column) } ] ]
]

{ #category : 'functions' }
SFLambdaFunctions >> valueOf: aMatrix row: row column: column [
	"A cell stays a reference, so that the function can ask for it."

	| type |
	type := aMatrix sfType.
	(row > aMatrix rows or: [ column > aMatrix columns ]) ifTrue: [ ^ SFError notAvailable ].
	^ type == #reference
		  ifTrue: [
				  aMatrix
					  firstRow: row
					  column: column
					  rows: 1
					  columns: 1 ]
		  ifFalse: [ aMatrix atRow: row column: column ]
]

{ #category : 'functions' }
SFLambdaFunctions >> valueOf: aFunction with: arguments [
	"One value. A LAMBDA that gives an array cannot fill one place of an array."

	| value |
	value := (aFunction valueWithArguments: arguments in: evaluation) sfOperandIn: evaluation.
	(value sfType == #array and: [ value size > 1 ]) ifTrue: [ ^ SFError calculation withDetail: 'an array cannot contain an array' ].
	value := value sfScalarIn: evaluation.
	^ value sfType == #function
		  ifTrue: [ value asError ]
		  ifFalse: [ value ]
]
