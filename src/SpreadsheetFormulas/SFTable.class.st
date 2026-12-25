"
I am a table of a workbook: an area with a name and a name for each column, for references such as `Sales[Amount]`.

	book defineTable: 'Sales' area: 'Data!A1:C10'
"
Class {
	#name : 'SFTable',
	#superclass : 'Object',
	#instVars : [
		'name',
		'area',
		'columnNames',
		'hasHeaders',
		'hasTotals'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}

{ #category : 'instance creation' }
SFTable class >> name: aString area: anArea hasHeaders: aBoolean hasTotals: anotherBoolean [

	^ self new
		  setName: aString
		  area: anArea
		  hasHeaders: aBoolean
		  hasTotals: anotherBoolean
]

{ #category : 'accessing' }
SFTable >> area [
	"All my cells, the headers and the totals too."

	^ area
]

{ #category : 'areas' }
SFTable >> areaFrom: firstRow to: lastRow [

	^ SFArea
		  sheet: area sheet
		  top: firstRow
		  left: area left
		  bottom: lastRow
		  right: area right
]

{ #category : 'areas' }
SFTable >> areaOfRows: items firstColumn: first lastColumn: last forRow: row [
	"The area for a reference such as Sales[[#Headers],[Amount]], or an error value."

	| top bottom left right |
	top := bottom := nil.
	(items ifEmpty: [ #( #data ) ]) do: [ :item |
			| rows |
			rows := self rowsOf: item forRow: row.
			rows isArray ifFalse: [ ^ rows ].
			top := (top ifNil: [ rows first ]) min: rows first.
			bottom := (bottom ifNil: [ rows last ]) max: rows last ].
	left := area left.
	right := area right.
	first ifNotNil: [
			| firstIndex lastIndex |
			firstIndex := self indexOfColumn: first.
			lastIndex := last
				             ifNil: [ firstIndex ]
				             ifNotNil: [ self indexOfColumn: last ].
			(firstIndex = 0 or: [ lastIndex = 0 ]) ifTrue: [ ^ SFError reference withDetail: 'the table has no such column' ].
			left := area left + firstIndex - 1.
			right := area left + lastIndex - 1 ].
	^ SFArea
		  sheet: area sheet
		  top: top
		  left: left
		  bottom: bottom
		  right: right
]

{ #category : 'accessing' }
SFTable >> columnNames [
	"The texts of the headers, unless somebody gave the names."

	columnNames ifNotNil: [ ^ columnNames ].
	^ (area left to: area right) collect: [ :column |
		  hasHeaders
			  ifTrue: [ ((area sheet cells contentAtRow: area top column: column) ifNil: [ '' ]) asString ]
			  ifFalse: [ 'Column' , (column - area left + 1) printString ] ]
]

{ #category : 'accessing' }
SFTable >> columnNames: aCollection [

	columnNames := aCollection asArray
]

{ #category : 'areas' }
SFTable >> dataArea [

	^ self areaFrom: self firstDataRow to: self lastDataRow
]

{ #category : 'areas' }
SFTable >> firstDataRow [

	^ hasHeaders
		  ifTrue: [ area top + 1 ]
		  ifFalse: [ area top ]
]

{ #category : 'areas' }
SFTable >> indexOfColumn: aString [
	"0 when there is no such column."

	^ self columnNames findFirst: [ :each | each sameAs: aString ]
]

{ #category : 'areas' }
SFTable >> lastDataRow [

	^ hasTotals
		  ifTrue: [ area bottom - 1 ]
		  ifFalse: [ area bottom ]
]

{ #category : 'accessing' }
SFTable >> name [

	^ name
]

{ #category : 'areas' }
SFTable >> rowsOf: item forRow: row [
	"The first and the last row of a part of me, or an error value."

	item == #all ifTrue: [ ^ { area top. area bottom } ].
	item == #data ifTrue: [ ^ { self firstDataRow. self lastDataRow } ].
	item == #headers ifTrue: [
		^ hasHeaders
			  ifTrue: [ { area top. area top } ]
			  ifFalse: [ SFError reference withDetail: 'the table has no headers' ] ].
	item == #totals ifTrue: [
		^ hasTotals
			  ifTrue: [ { area bottom. area bottom } ]
			  ifFalse: [ SFError reference withDetail: 'the table has no totals' ] ].
	^ (row between: self firstDataRow and: self lastDataRow)
		  ifTrue: [ { row. row } ]
		  ifFalse: [ SFError value withDetail: 'the formula is in no row of the table' ]
]

{ #category : 'initialization' }
SFTable >> setName: aString area: anArea hasHeaders: aBoolean hasTotals: anotherBoolean [

	name := aString.
	area := anArea.
	hasHeaders := aBoolean.
	hasTotals := anotherBoolean
]
