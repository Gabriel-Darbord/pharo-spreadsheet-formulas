"
I am a sheet of a workbook. I give the cells a place and a value.

	sheet := SFWorkbook new addSheet: 'Data'.
	sheet at: 'A1' put: 10.
	sheet at: 'A2' put: '=A1*2'.
	sheet valueAt: 'A2'. ""20.0""
	sheet at: 'A1' put: 11.
	sheet valueAt: 'A2'. ""22.0""

The contents come from an `SFCells`. I add the formula cells, their values, and who depends on which cell.
"
Class {
	#name : 'SFSheet',
	#superclass : 'Object',
	#instVars : [
		'workbook',
		'name',
		'cells',
		'position',
		'formulaCells',
		'dirtyCells',
		'dependents',
		'areaDependents',
		'wideAreaDependents',
		'spilledCells',
		'anchors',
		'blockedCells',
		'lastSpillRow',
		'lastSpillColumn'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}

{ #category : 'instance creation' }
SFSheet class >> workbook: aWorkbook name: aString position: anInteger cells: someCells [

	^ self new
		  setWorkbook: aWorkbook
		  name: aString
		  position: anInteger
		  cells: someCells
]

{ #category : 'private - dependencies' }
SFSheet >> addDependent: aFormulaCell to: anArea [
	"Areas of many cells are found by the tiles that they touch, and very large ones by going through all of them."

	anArea isSingleCell ifTrue: [
		^ (dependents at: (self keyOfRow: anArea top column: anArea left) ifAbsentPut: [ IdentitySet new ]) add: aFormulaCell ].
	(self isWide: anArea) ifTrue: [ ^ (wideAreaDependents at: anArea ifAbsentPut: [ IdentitySet new ]) add: aFormulaCell ].
	self tilesOf: anArea do: [ :tile |
		((areaDependents at: tile ifAbsentPut: [ Dictionary new ]) at: anArea ifAbsentPut: [ IdentitySet new ]) add: aFormulaCell ]
]

{ #category : 'private - dirty cells' }
SFSheet >> addDirty: aFormulaCell [

	aFormulaCell isDirty: true.
	(dirtyCells at: aFormulaCell column ifAbsentPut: [ Dictionary new ]) at: aFormulaCell row put: aFormulaCell
]

{ #category : 'private - dirty cells' }
SFSheet >> addDirtyCellsIn: anArea to: found [
	"Also the dirty cells that fill a part of the area with their array."

	dirtyCells isEmpty ifTrue: [ ^ self ].
	anArea columns > dirtyCells size
		ifTrue: [
				dirtyCells keys sorted do: [ :column |
					(column between: anArea left and: anArea right) ifTrue: [ self addDirtyCellsOf: (dirtyCells at: column) in: anArea to: found ] ] ]
		ifFalse: [
				anArea left to: anArea right do: [ :column |
				dirtyCells at: column ifPresent: [ :rows | self addDirtyCellsOf: rows in: anArea to: found ] ] ].
	anchors do: [ :cell |
			(cell isDirty and: [
				 (cell spillArea intersectionWith: anArea) isNotNil and: [ (anArea includesRow: cell row column: cell column) not ] ])
				ifTrue: [ found add: cell ] ]
]

{ #category : 'private - dirty cells' }
SFSheet >> addDirtyCellsOf: rows in: anArea to: found [

	anArea rows > rows size
		ifTrue: [ rows do: [ :cell | (cell row between: anArea top and: anArea bottom) ifTrue: [ found add: cell ] ] ]
		ifFalse: [ anArea top to: anArea bottom do: [ :row | rows at: row ifPresent: [ :cell | found add: cell ] ] ]
]

{ #category : 'private - spilling' }
SFSheet >> addSpill: anArea of: aFormulaCell [

	aFormulaCell spillArea: anArea.
	anchors add: aFormulaCell.
	lastSpillRow := lastSpillRow max: anArea bottom.
	lastSpillColumn := lastSpillColumn max: anArea right.
	self keysOf: anArea do: [ :key | spilledCells at: key put: aFormulaCell ]
]

{ #category : 'private - dirty cells' }
SFSheet >> allDirtyCells [
	"Along the rows, so that the random numbers of a test do not depend on anything else."

	^ (dirtyCells flatCollect: [ :rows | rows values ] as: Array) sort: [ :a :b | a comesBefore: b ]
]

{ #category : 'private - spilling' }
SFSheet >> anchors [
	"The formulas whose arrays fill other cells."

	^ anchors
]

{ #category : 'values' }
SFSheet >> areaNamed: anAddress [
	"The area for a text such as `B3` or `A1:B9`."

	| ends first last |
	ends := anAddress substrings: ':'.
	first := SFAddress pointFrom: ends first.
	last := SFAddress pointFrom: ends last.
	^ SFArea
		  sheet: self
		  top: first y
		  left: first x
		  bottom: last y
		  right: last x
]

{ #category : 'values' }
SFSheet >> areaOfRow: row column: column [

	^ SFArea
		  sheet: self
		  top: row
		  left: column
		  bottom: row
		  right: column
]

{ #category : 'accessing' }
SFSheet >> at: anAddress [
	"What somebody put into the cell: a value or a formula."

	| point |
	point := SFAddress pointFrom: anAddress.
	^ cells contentAtRow: point y column: point x
]

{ #category : 'accessing' }
SFSheet >> at: anAddress put: anObject [
	"Put a value into a cell. A text that begins with `=` is a formula, and nil makes the cell empty."

	| point |
	point := SFAddress pointFrom: anAddress.
	^ self row: point y column: point x put: anObject
]

{ #category : 'contents' }
SFSheet >> at: anArea putArrayFormula: aString [
	"An array formula as before there was spill: it fills this area, such as `C1:C3`, whatever the size of its array is."

	| area |
	area := self areaNamed: anArea.
	^ self
		  row: area top
		  column: area left
		  put: ((SFFormula fromString: aString at: (anArea substrings: ':') first) asArrayOverRows: area rows columns: area columns)
]

{ #category : 'private - spilling' }
SFSheet >> block: aFormulaCell from: anArea [

	aFormulaCell wantedArea ifNil: [ blockedCells add: aFormulaCell ].
	aFormulaCell wantedArea: anArea
]

{ #category : 'private - spilling' }
SFSheet >> blockedCells [
	"The formulas whose arrays have no space."

	^ blockedCells
]

{ #category : 'accessing' }
SFSheet >> cells [
	"Where my contents come from."

	^ cells
]

{ #category : 'contents' }
SFSheet >> changed [
	"All my contents may be others, as after an edit of the objects behind them."

	self readFormulas.
	workbook engine definitionsChanged
]

{ #category : 'contents' }
SFSheet >> changedRow: row column: column [
	"Somebody changed the content of a cell. Compute again what depends on it."

	| key content |
	key := self keyOfRow: row column: column.
	content := cells contentAtRow: row column: column.
	(formulaCells removeKey: key ifAbsent: [ nil ]) ifNotNil: [ :cell | workbook engine formulaRemoved: cell ].
	(content isKindOf: SFFormula) ifTrue: [
			| cell |
			cell := SFFormulaCell
				        sheet: self
				        row: row
				        column: column
				        formula: (content copiedToRow: row column: column).
			formulaCells at: key put: cell.
			workbook engine formulaAdded: cell ].
	spilledCells at: key ifPresent: [ :anchor | workbook engine makeDirty: anchor ].
	workbook engine changedArea: (self areaOfRow: row column: column)
]

{ #category : 'accessing' }
SFSheet >> columnCount [

	^ cells columnCount max: lastSpillColumn
]

{ #category : 'accessing' }
SFSheet >> comesBefore: aSheet [
	"The order of the sheets, also of those of workbooks that read each other."

	^ workbook == aSheet workbook
		  ifTrue: [ position < aSheet position ]
		  ifFalse: [ workbook engine is: workbook before: aSheet workbook ]
]

{ #category : 'private - dependencies' }
SFSheet >> dependentsOfArea: anArea do: aBlock [

	| each |
	anArea isSingleCell ifTrue: [ ^ self dependentsOfRow: anArea top column: anArea left do: aBlock ].
	each := [ :area :found | (area intersectionWith: anArea) ifNotNil: [ found do: aBlock ] ].
	anArea size > dependents size
		ifTrue: [
				dependents keysAndValuesDo: [ :key :found |
					(anArea includesRow: key - 1 // 16384 + 1 column: key - 1 \\ 16384 + 1) ifTrue: [ found do: aBlock ] ] ]
		ifFalse: [
				anArea top to: anArea bottom do: [ :row |
						anArea left to: anArea right do: [ :column |
						dependents at: (self keyOfRow: row column: column) ifPresent: [ :found | found do: aBlock ] ] ] ].
	(self isWide: anArea)
		ifTrue: [ areaDependents do: [ :areas | areas keysAndValuesDo: each ] ]
		ifFalse: [ self tilesOf: anArea do: [ :tile | areaDependents at: tile ifPresent: [ :areas | areas keysAndValuesDo: each ] ] ].
	wideAreaDependents keysAndValuesDo: each
]

{ #category : 'private - dependencies' }
SFSheet >> dependentsOfRow: row column: column do: aBlock [
	"A formula may come more than once."

	dependents at: (self keyOfRow: row column: column) ifPresent: [ :found | found do: aBlock ].
	areaDependents
		at: row - 1 // 128 * 2048 + (column - 1 // 8)
		ifPresent: [ :areas |
		areas keysAndValuesDo: [ :area :found | (area includesRow: row column: column) ifTrue: [ found do: aBlock ] ] ].
	wideAreaDependents keysAndValuesDo: [ :area :found | (area includesRow: row column: column) ifTrue: [ found do: aBlock ] ]
]

{ #category : 'private - dirty cells' }
SFSheet >> dirtyCellsIn: anArea [

	| found |
	found := OrderedCollection new.
	self addDirtyCellsIn: anArea to: found.
	^ found
]

{ #category : 'initialization' }
SFSheet >> forgetDependencies [

	dirtyCells := Dictionary new.
	dependents := Dictionary new.
	areaDependents := Dictionary new.
	wideAreaDependents := Dictionary new.
	spilledCells := Dictionary new.
	anchors := OrderedCollection new.
	blockedCells := OrderedCollection new.
	lastSpillRow := 0.
	lastSpillColumn := 0.
	formulaCells do: [ :cell | cell forgetDependencies ]
]

{ #category : 'contents' }
SFSheet >> formulaAt: anAddress [
	"The formula in a cell, or nil."

	| point |
	point := SFAddress pointFrom: anAddress.
	^ self formulaAtRow: point y column: point x
]

{ #category : 'contents' }
SFSheet >> formulaAtRow: row column: column [

	^ (self formulaCellAtRow: row column: column) ifNotNil: [ :cell | cell formula ]
]

{ #category : 'contents' }
SFSheet >> formulaCellAtRow: row column: column [

	^ formulaCells at: (self keyOfRow: row column: column) ifAbsent: [ nil ]
]

{ #category : 'accessing' }
SFSheet >> formulaCellsDo: aBlock [
	"Along the rows."

	formulaCells keys sorted do: [ :key | aBlock value: (formulaCells at: key) ]
]

{ #category : 'accessing' }
SFSheet >> formulaCount [

	^ formulaCells size
]

{ #category : 'private - spilling' }
SFSheet >> hasContentsIn: anArea besides: aFormulaCell [

	anArea top to: (anArea bottom min: cells rowCount) do: [ :row |
			anArea left to: (anArea right min: cells columnCount) do: [ :column |
					((row = aFormulaCell row and: [ column = aFormulaCell column ]) or: [ (cells contentAtRow: row column: column) isNil ])
						ifFalse: [ ^ true ] ] ].
	^ false
]

{ #category : 'private - dirty cells' }
SFSheet >> hasDirtyCells [

	^ dirtyCells isNotEmpty
]

{ #category : 'private - dependencies' }
SFSheet >> isWide: anArea [

	^ anArea bottom - 1 // 128 - (anArea top - 1 // 128) + 1 * (anArea right - 1 // 8 - (anArea left - 1 // 8) + 1) > 64
]

{ #category : 'private - dependencies' }
SFSheet >> keyOfRow: row column: column [

	^ row - 1 * 16384 + column
]

{ #category : 'private - spilling' }
SFSheet >> keysOf: anArea do: aBlock [

	anArea top to: anArea bottom do: [ :row |
	anArea left to: anArea right do: [ :column | aBlock value: (self keyOfRow: row column: column) ] ]
]

{ #category : 'accessing' }
SFSheet >> name [

	^ name
]

{ #category : 'accessing' }
SFSheet >> position [
	"The place among the sheets of the workbook, from 1."

	^ position
]

{ #category : 'printing' }
SFSheet >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ')'
]

{ #category : 'initialization' }
SFSheet >> readFormulas [
	"Look for the formulas among the contents."

	formulaCells := Dictionary new.
	self forgetDependencies.
	cells contentsDo: [ :row :column :content |
			(content isKindOf: SFFormula) ifTrue: [
					formulaCells at: (self keyOfRow: row column: column) put: (SFFormulaCell
							 sheet: self
							 row: row
							 column: column
							 formula: (content copiedToRow: row column: column)) ] ]
]

{ #category : 'private - dependencies' }
SFSheet >> remove: aFormulaCell from: key in: aDictionary [

	aDictionary at: key ifPresent: [ :found |
			found remove: aFormulaCell ifAbsent: [ ].
			found isEmpty ifTrue: [ aDictionary removeKey: key ] ]
]

{ #category : 'private - dependencies' }
SFSheet >> removeDependent: aFormulaCell from: anArea [

	anArea isSingleCell ifTrue: [ ^ self remove: aFormulaCell from: (self keyOfRow: anArea top column: anArea left) in: dependents ].
	(self isWide: anArea) ifTrue: [ ^ self remove: aFormulaCell from: anArea in: wideAreaDependents ].
	self
		tilesOf: anArea
		do: [ :tile | areaDependents at: tile ifPresent: [ :areas | self remove: aFormulaCell from: anArea in: areas ] ]
]

{ #category : 'private - dirty cells' }
SFSheet >> removeDirty: aFormulaCell [

	aFormulaCell isDirty: false.
	dirtyCells at: aFormulaCell column ifPresent: [ :rows |
			rows removeKey: aFormulaCell row ifAbsent: [ ].
			rows isEmpty ifTrue: [ dirtyCells removeKey: aFormulaCell column ] ]
]

{ #category : 'private - spilling' }
SFSheet >> removeSpillOf: aFormulaCell [

	self keysOf: aFormulaCell spillArea do: [ :key | spilledCells removeKey: key ifAbsent: [ ] ].
	anchors remove: aFormulaCell.
	aFormulaCell spillArea: nil
]

{ #category : 'contents' }
SFSheet >> row: row column: column put: anObject [

	| content |
	content := (anObject isString and: [ anObject size > 1 and: [ anObject first == $= ] ])
		           ifTrue: [
				           SFFormula
					           fromString: anObject
					           syntax: SFSyntax excel
					           row: row
					           column: column ]
		           ifFalse: [ anObject ].
	cells row: row column: column put: content.
	self changedRow: row column: column.
	^ anObject
]

{ #category : 'accessing' }
SFSheet >> rowCount [
	"The last row with something in it."

	^ cells rowCount max: lastSpillRow
]

{ #category : 'initialization' }
SFSheet >> setWorkbook: aWorkbook name: aString position: anInteger cells: someCells [

	workbook := aWorkbook.
	name := aString.
	position := anInteger.
	cells := someCells.
	self readFormulas
]

{ #category : 'private - spilling' }
SFSheet >> spillAnchorAtRow: row column: column [
	"The cell with the formula whose array fills this cell, or nil."

	^ spilledCells at: (self keyOfRow: row column: column) ifAbsent: [ nil ]
]

{ #category : 'private - spilling' }
SFSheet >> spillAreaAtRow: row column: column [
	"The cells that the formula in this cell fills, or nil."

	^ (self formulaCellAtRow: row column: column) ifNotNil: [ :cell |
			  (cell isDirty or: [ workbook engine isComputing not ]) ifTrue: [
				  workbook engine needArea: (self areaOfRow: row column: column) ].
			  cell spillArea ]
]

{ #category : 'private - dependencies' }
SFSheet >> tilesOf: anArea do: aBlock [
	"Tiles have 128 rows and 8 columns."

	anArea top - 1 // 128 to: anArea bottom - 1 // 128 do: [ :tileRow |
	anArea left - 1 // 8 to: anArea right - 1 // 8 do: [ :tileColumn | aBlock value: tileRow * 2048 + tileColumn ] ]
]

{ #category : 'private - spilling' }
SFSheet >> unblock: aFormulaCell [

	aFormulaCell wantedArea ifNil: [ ^ self ].
	blockedCells remove: aFormulaCell.
	aFormulaCell wantedArea: nil
]

{ #category : 'values' }
SFSheet >> valueAt: anAddress [
	"The value of a cell, or an SFArray for an area such as `A1:B9`."

	| area |
	area := self areaNamed: anAddress.
	area isSingleCell ifFalse: [ ^ area asSFArray ].
	^ self valueAtRow: area top column: area left
]

{ #category : 'values' }
SFSheet >> valueAtRow: row column: column [

	| key |
	key := row - 1 * 16384 + column.
	formulaCells at: key ifPresent: [ :cell |
			(cell isDirty or: [ workbook engine isComputing not ]) ifTrue: [
				workbook engine needArea: (self areaOfRow: row column: column) ].
			^ cell value ].
	workbook engine isComputing ifFalse: [ workbook engine prepare ].
	spilledCells at: key ifPresent: [ :anchor |
			anchor isDirty ifTrue: [ workbook engine needArea: (self areaOfRow: row column: column) ].
			^ anchor resultAtRow: row column: column ].
	^ (cells contentAtRow: row column: column) sfCellValueWith: workbook conventions
]

{ #category : 'accessing' }
SFSheet >> workbook [

	^ workbook
]
