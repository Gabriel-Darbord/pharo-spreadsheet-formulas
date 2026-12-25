"
I keep cells in the image. A sheet that a program makes has me.

	SFMemoryCells new row: 1 column: 2 put: 5
"
Class {
	#name : 'SFMemoryCells',
	#superclass : 'SFCells',
	#instVars : [
		'contents',
		'rowCount',
		'columnCount',
		'hiddenRows',
		'filteredRows'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}

{ #category : 'accessing' }
SFMemoryCells >> columnCount [

	^ columnCount
]

{ #category : 'accessing' }
SFMemoryCells >> contentAtRow: row column: column [

	^ contents at: row - 1 * 16384 + column ifAbsent: [ nil ]
]

{ #category : 'enumerating' }
SFMemoryCells >> contentsDo: aBlock [

	contents keys sorted do: [ :key | aBlock value: key - 1 // 16384 + 1 value: key - 1 \\ 16384 + 1 value: (contents at: key) ]
]

{ #category : 'accessing' }
SFMemoryCells >> filterRow: row [
	"Hide a row as a filter does."

	filteredRows add: row
]

{ #category : 'accessing' }
SFMemoryCells >> hideRow: row [

	hiddenRows add: row
]

{ #category : 'initialization' }
SFMemoryCells >> initialize [

	super initialize.
	contents := Dictionary new.
	rowCount := 0.
	columnCount := 0.
	hiddenRows := Set new.
	filteredRows := Set new
]

{ #category : 'testing' }
SFMemoryCells >> isRowFiltered: row [

	^ filteredRows includes: row
]

{ #category : 'testing' }
SFMemoryCells >> isRowHidden: row [

	^ (hiddenRows includes: row) or: [ filteredRows includes: row ]
]

{ #category : 'accessing' }
SFMemoryCells >> row: row column: column put: anObject [
	"Nil makes the cell empty."

	| key |
	key := row - 1 * 16384 + column.
	anObject ifNil: [ ^ contents removeKey: key ifAbsent: [ nil ] ].
	rowCount := rowCount max: row.
	columnCount := columnCount max: column.
	^ contents at: key put: anObject
]

{ #category : 'accessing' }
SFMemoryCells >> rowCount [

	^ rowCount
]
