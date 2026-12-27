"
I am what the engine asks for the cells of a sheet. Whoever has cells makes a subclass of me, or answers the same messages: a file of Excel, a CSV file, a list of objects.

A subclass must answer:

- `contentAtRow:column:` with a number, a text, `true`, `false`, a date, an `SFError`, an `SFFormula`, or nil for an empty cell;
- `rowCount` and `columnCount`, the last row and the last column that have something.

A subclass may answer:

- `row:column:put:`, when somebody can change a cell;
- `isRowHidden:` and `isRowFiltered:`, which SUBTOTAL and AGGREGATE ask;
- `contentsDo:`, when there is a faster way to go through the cells.

	book addSheet: 'Data' cells: (SFCSVCells fromString: 'a,1')
"
Class {
	#name : 'SFCells',
	#superclass : 'Object',
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}

{ #category : 'accessing' }
SFCells >> columnCount [
	"The last column that has something, 0 for an empty sheet."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
SFCells >> contentAtRow: row column: column [
	"The content of a cell, or nil when it is empty. A formula is an SFFormula."

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
SFCells >> contentsDo: aBlock [
	"Give the row, the column and the content of each cell that is not empty."

	1 to: self rowCount do: [ :row |
			1 to: self columnCount do: [ :column |
			(self contentAtRow: row column: column) ifNotNil: [ :content | aBlock value: row value: column value: content ] ] ]
]

{ #category : 'testing' }
SFCells >> isRowFiltered: row [
	"Whether a filter hides the row. SUBTOTAL always leaves it out."

	^ false
]

{ #category : 'testing' }
SFCells >> isRowHidden: row [
	"Whether somebody hid the row. SUBTOTAL with 101 to 111 leaves it out."

	^ false
]

{ #category : 'accessing' }
SFCells >> row: row column: column put: anObject [
	"Change a cell. By default nobody can."

	^ self error: 'These cells cannot be changed'
]

{ #category : 'accessing' }
SFCells >> rowCount [
	"The last row that has something, 0 for an empty sheet."

	^ self subclassResponsibility
]
