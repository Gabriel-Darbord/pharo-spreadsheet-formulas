"
I show Pharo objects as cells: one row for each object, one column for each selector or block. The first row has the names of the columns.

	SFObjectCells on: Collection allSubclasses columns: { #name. 'methods' -> [ :class | class methods size ] }

I read the objects each time somebody asks. When an object changes, send `changed` to the sheet.
"
Class {
	#name : 'SFObjectCells',
	#superclass : 'SFCells',
	#instVars : [
		'objects',
		'columns',
		'headers'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}

{ #category : 'instance creation' }
SFObjectCells class >> on: aCollection columns: someColumns [
	"A column is a selector, or an association of a name with a selector or a block."

	^ self new setObjects: aCollection columns: someColumns
]

{ #category : 'accessing' }
SFObjectCells >> columnCount [

	^ columns size
]

{ #category : 'accessing' }
SFObjectCells >> contentAtRow: row column: column [
	"An object that is no value of a cell is shown by its text."

	| value |
	((row between: 1 and: self rowCount) and: [ column between: 1 and: columns size ]) ifFalse: [ ^ nil ].
	row = 1 ifTrue: [ ^ headers at: column ].
	value := (columns at: column) value: (objects at: row - 1).
	^ (value respondsTo: #sfCellValueWith:)
		  ifTrue: [ value ]
		  ifFalse: [ value printString ]
]

{ #category : 'accessing' }
SFObjectCells >> rowCount [

	^ objects size + 1
]

{ #category : 'initialization' }
SFObjectCells >> setObjects: aCollection columns: someColumns [

	objects := aCollection.
	headers := someColumns collect: [ :each |
		           each isSymbol
			           ifTrue: [ each asString ]
			           ifFalse: [ each key ] ].
	columns := someColumns collect: [ :each |
		           each isSymbol
			           ifTrue: [ each ]
			           ifFalse: [ each value ] ]
]
