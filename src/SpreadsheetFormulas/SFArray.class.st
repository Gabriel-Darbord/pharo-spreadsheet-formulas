"
I am a rectangle of values: the value of `{1,2;3,4}`, or of a formula that spills.

	array := SFArray withRows: #( #( 1 2 ) #( 3 4 ) ).
	array atRow: 2 column: 1. ""3""
	array transposed asRows. ""#( #( 1 3 ) #( 2 4 ) )""

I keep my values in one array, one row after the other. A reference to an area answers the same messages for reading, so that a function can search in either.
"
Class {
	#name : 'SFArray',
	#superclass : 'SFValue',
	#instVars : [
		'rows',
		'columns',
		'contents'
	],
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'instance creation' }
SFArray class >> column: aCollection [

	^ self rows: aCollection size columns: 1 contents: aCollection asArray
]

{ #category : 'instance creation' }
SFArray class >> row: aCollection [

	^ self rows: 1 columns: aCollection size contents: aCollection asArray
]

{ #category : 'instance creation' }
SFArray class >> rows: rowCount columns: columnCount collect: aBlock [
	"Ask the block for each value, along the rows."

	| contents index |
	contents := Array new: rowCount * columnCount.
	index := 0.
	1 to: rowCount do: [ :row |
	1 to: columnCount do: [ :column | contents at: (index := index + 1) put: (aBlock value: row value: column) ] ].
	^ self rows: rowCount columns: columnCount contents: contents
]

{ #category : 'instance creation' }
SFArray class >> rows: rowCount columns: columnCount contents: anArray [

	^ self new setRows: rowCount columns: columnCount contents: anArray
]

{ #category : 'instance creation' }
SFArray class >> withRows: anArray [
	"From an array of rows, each with the same number of values."

	| columnCount |
	columnCount := anArray first size.
	^ self rows: anArray size columns: columnCount collect: [ :row :column | (anArray at: row) at: column ]
]

{ #category : 'comparing' }
SFArray >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ rows = anObject rows and: [ columns = anObject columns and: [ contents = anObject contents ] ]
]

{ #category : 'converting' }
SFArray >> asRows [
	"An array of the rows, each an array."

	^ (1 to: rows) collect: [ :row | self rowAt: row ]
]

{ #category : 'converting' }
SFArray >> asSFArray [

	^ self
]

{ #category : 'accessing' }
SFArray >> at: index [
	"The value at an index that counts along the rows."

	^ contents at: index
]

{ #category : 'accessing' }
SFArray >> atRow: row column: column [

	^ contents at: row - 1 * columns + column
]

{ #category : 'accessing' }
SFArray >> atRow: row column: column put: aValue [

	^ contents at: row - 1 * columns + column put: aValue
]

{ #category : 'accessing' }
SFArray >> broadcastRow: row column: column [
	"The value for a computation with a larger array. One row or one column counts for all; outside of the others is #N/A."

	| ownRow ownColumn |
	ownRow := rows = 1
		          ifTrue: [ 1 ]
		          ifFalse: [ row ].
	ownColumn := columns = 1
		             ifTrue: [ 1 ]
		             ifFalse: [ column ].
	^ (ownRow <= rows and: [ ownColumn <= columns ])
		  ifTrue: [ contents at: ownRow - 1 * columns + ownColumn ]
		  ifFalse: [ SFError notAvailable ]
]

{ #category : 'enumerating' }
SFArray >> collect: aBlock [

	^ self class rows: rows columns: columns contents: (contents collect: aBlock)
]

{ #category : 'accessing' }
SFArray >> columnAt: column [

	^ (1 to: rows) collect: [ :row | self atRow: row column: column ]
]

{ #category : 'accessing' }
SFArray >> columns [

	^ columns
]

{ #category : 'accessing' }
SFArray >> contents [

	^ contents
]

{ #category : 'accessing' }
SFArray >> errorFor: conventions [
	"The error that wins when several of my values are one."

	conventions
		rows: rows
		columns: columns
		do: [ :row :column |
				| value |
				value := self atRow: row column: column.
				value sfType == #error ifTrue: [ ^ value ] ].
	^ nil
]

{ #category : 'accessing' }
SFArray >> firstRow: row column: column rows: rowCount columns: columnCount [
	"The part that begins at a place."

	^ self class rows: rowCount columns: columnCount collect: [ :r :c | self atRow: row + r - 1 column: column + c - 1 ]
]

{ #category : 'comparing' }
SFArray >> hash [

	^ rows hash bitXor: contents hash
]

{ #category : 'testing' }
SFArray >> isVector [

	^ rows = 1 or: [ columns = 1 ]
]

{ #category : 'printing' }
SFArray >> printOn: aStream [
	"As a formula writes an array."

	aStream nextPut: ${.
	1 to: rows do: [ :row |
			row > 1 ifTrue: [ aStream nextPut: $; ].
			(self rowAt: row) do: [ :value | value ifNotNil: [ aStream print: value ] ] separatedBy: [ aStream nextPut: $, ] ].
	aStream nextPut: $}
]

{ #category : 'accessing' }
SFArray >> rowAt: row [

	^ contents copyFrom: row - 1 * columns + 1 to: row * columns
]

{ #category : 'accessing' }
SFArray >> rows [

	^ rows
]

{ #category : 'enumerating' }
SFArray >> rowsDo: aBlock [

	1 to: rows do: [ :row | aBlock value: (self rowAt: row) ]
]

{ #category : 'accessing' }
SFArray >> selectColumns: indexes [

	^ self class rows: rows columns: indexes size collect: [ :row :column | self atRow: row column: (indexes at: column) ]
]

{ #category : 'accessing' }
SFArray >> selectRows: indexes [
	"An array with only these rows, in this order."

	^ self class rows: indexes size columns: columns collect: [ :row :column | self atRow: (indexes at: row) column: column ]
]

{ #category : 'initialization' }
SFArray >> setRows: rowCount columns: columnCount contents: anArray [

	rows := rowCount.
	columns := columnCount.
	contents := anArray
]

{ #category : 'converting' }
SFArray >> sfAtRow: row column: column [

	^ self broadcastRow: row column: column
]

{ #category : 'converting' }
SFArray >> sfNormalized [

	^ self class rows: rows columns: columns contents: (contents collect: [ :value | value sfNormalized ])
]

{ #category : 'converting' }
SFArray >> sfOperandIn: anEvaluation [
	"An array with one value is this value. A larger one stays an array, also in a formula that gives a single value."

	^ contents size = 1
		  ifTrue: [ contents first ]
		  ifFalse: [ self ]
]

{ #category : 'converting' }
SFArray >> sfScalarIn: anEvaluation [

	^ contents first
]

{ #category : 'converting' }
SFArray >> sfType [

	^ #array
]

{ #category : 'accessing' }
SFArray >> size [

	^ contents size
]

{ #category : 'converting' }
SFArray >> transposed [

	^ self class rows: columns columns: rows collect: [ :row :column | self atRow: column column: row ]
]

{ #category : 'accessing' }
SFArray >> usedColumns [

	^ columns
]

{ #category : 'accessing' }
SFArray >> usedRows [
	"The rows that may have values. An area has fewer of them than rows."

	^ rows
]

{ #category : 'enumerating' }
SFArray >> valuesDo: aBlock [
	"Give the values that are not empty, along the rows."

	contents do: [ :value | value ifNotNil: [ aBlock value: value ] ]
]
