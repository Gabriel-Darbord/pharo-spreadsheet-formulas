"
I am a set of sheets whose formulas refer to each other.

	book := SFWorkbook new.
	sheet := book addSheet: 'Loan'.
	sheet at: 'A1' put: 200000; at: 'A2' put: 0.03; at: 'A3' put: '=PMT(A2/12,240,-A1)'.
	sheet valueAt: 'A3'. ""1109.19...""

A value is computed when somebody asks for it. After a change, only what depends on the change is computed again.

I also have the names (`define:as:`), the tables (`defineTable:area:`), the conventions of the spreadsheet that I follow, and the functions that formulas can call (`library`).
"
Class {
	#name : 'SFWorkbook',
	#superclass : 'Object',
	#instVars : [
		'sheets',
		'sheetsByName',
		'names',
		'tables',
		'linkedWorkbooks',
		'conventions',
		'host',
		'library',
		'engine',
		'isIterative',
		'maximumIterations',
		'maximumChange'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}

{ #category : 'sheets' }
SFWorkbook >> addSheet: aString [

	^ self addSheet: aString cells: SFMemoryCells new
]

{ #category : 'sheets' }
SFWorkbook >> addSheet: aString cells: someCells [
	"Add a sheet whose contents come from an SFCells. Answer the sheet."

	| sheet |
	(sheetsByName includesKey: aString asLowercase) ifTrue: [
		^ self error: (String streamContents: [ :stream | stream << 'There is a sheet ' << aString << ' already' ]) ].
	sheet := SFSheet
		         workbook: self
		         name: aString
		         position: sheets size + 1
		         cells: someCells.
	sheets add: sheet.
	sheetsByName at: aString asLowercase put: sheet.
	engine definitionsChanged.
	^ sheet
]

{ #category : 'accessing' }
SFWorkbook >> at: anAddress put: anObject [
	"The address is as in a formula: `B3` in the first sheet, or `Data!B3`."

	^ self sheetAndAddress: anAddress do: [ :sheet :address | sheet at: address put: anObject ]
]

{ #category : 'computing' }
SFWorkbook >> compute [
	"Compute all cells that need it. Without this message, a cell is computed when somebody reads it."

	engine computeAll
]

{ #category : 'accessing' }
SFWorkbook >> conventions [

	^ conventions
]

{ #category : 'accessing' }
SFWorkbook >> conventions: someConventions [

	conventions := someConventions.
	engine definitionsChanged
]

{ #category : 'definitions' }
SFWorkbook >> define: aString as: aFormulaText [
	"Give a name to a formula, a value or a reference: `=Data!$B$1`."

	^ self define: aString asFormula: (SFFormula fromString: aFormulaText) onSheet: nil
]

{ #category : 'definitions' }
SFWorkbook >> define: aString asFormula: aFormula onSheet: aSheet [
	"A name of a sheet is seen by that sheet only, and comes before one of the workbook. The sheet is nil for the whole workbook."

	| definition |
	definition := SFName name: aString formula: aFormula scope: aSheet.
	names at: (self keyFor: aString onSheet: aSheet) put: definition.
	engine definitionsChanged.
	^ definition
]

{ #category : 'definitions' }
SFWorkbook >> defineTable: aString area: anAddress [
	"A table has its headers in the first row: `book defineTable: 'Sales' area: 'Data!A1:C10'`."

	^ self
		  defineTable: aString
		  area: (self sheetAndAddress: anAddress do: [ :sheet :address | sheet areaNamed: address ])
		  hasHeaders: true
		  hasTotals: false
]

{ #category : 'definitions' }
SFWorkbook >> defineTable: aString area: anArea hasHeaders: aBoolean hasTotals: anotherBoolean [

	| table |
	table := SFTable
		         name: aString
		         area: anArea
		         hasHeaders: aBoolean
		         hasTotals: anotherBoolean.
	tables at: aString asLowercase put: table.
	engine definitionsChanged.
	^ table
]

{ #category : 'definitions' }
SFWorkbook >> definitionNamed: aString onSheet: aSheet [
	"The SFName, or nil."

	names isEmpty ifTrue: [ ^ nil ].
	aSheet ifNotNil: [ names at: (self keyFor: aString onSheet: aSheet) ifPresent: [ :found | ^ found ] ].
	^ names at: aString asLowercase ifAbsent: [ nil ]
]

{ #category : 'accessing' }
SFWorkbook >> engine [

	^ engine
]

{ #category : 'private' }
SFWorkbook >> engine: anEngine [
	"Workbooks that read each other have the same one."

	engine := anEngine
]

{ #category : 'sheets' }
SFWorkbook >> firstSheet [
	"A workbook without sheets makes one."

	^ sheets isEmpty
		  ifTrue: [ self addSheet: 'Sheet1' ]
		  ifFalse: [ sheets first ]
]

{ #category : 'accessing' }
SFWorkbook >> host [

	^ host
]

{ #category : 'accessing' }
SFWorkbook >> host: aHost [

	host := aHost.
	engine definitionsChanged
]

{ #category : 'initialization' }
SFWorkbook >> initialize [

	super initialize.
	sheets := OrderedCollection new.
	sheetsByName := Dictionary new.
	names := Dictionary new.
	tables := Dictionary new.
	linkedWorkbooks := Dictionary new.
	conventions := SFConventions excel.
	host := SFHost new.
	isIterative := false.
	maximumIterations := 100.
	maximumChange := 0.001.
	engine := SFEngine on: self
]

{ #category : 'accessing' }
SFWorkbook >> isIterative [
	"Whether cells that need themselves are computed again and again, and not errors."

	^ isIterative
]

{ #category : 'accessing' }
SFWorkbook >> isIterative: aBoolean [

	isIterative := aBoolean.
	engine definitionsChanged
]

{ #category : 'definitions' }
SFWorkbook >> keyFor: aString onSheet: aSheet [

	^ aSheet
		  ifNil: [ aString asLowercase ]
		  ifNotNil: [ String streamContents: [ :stream | stream << aSheet name asLowercase << '!' << aString asLowercase ] ]
]

{ #category : 'accessing' }
SFWorkbook >> library [

	^ library ifNil: [ library := SFLibrary default ]
]

{ #category : 'accessing' }
SFWorkbook >> library: aLibrary [

	library := aLibrary.
	engine definitionsChanged
]

{ #category : 'definitions' }
SFWorkbook >> link: aString to: aWorkbook [
	"Another workbook, for references such as `[Prices.xlsx]Data!A1`."

	linkedWorkbooks at: aString asLowercase put: aWorkbook.
	engine linksChanged
]

{ #category : 'definitions' }
SFWorkbook >> linkedWorkbookNamed: aString [
	"The workbook, or nil."

	^ linkedWorkbooks at: aString asLowercase ifAbsent: [ nil ]
]

{ #category : 'definitions' }
SFWorkbook >> linkedWorkbooks [
	"In the order of their names, so that two equal lists are the same workbooks."

	^ linkedWorkbooks keys sorted collect: [ :key | linkedWorkbooks at: key ]
]

{ #category : 'accessing' }
SFWorkbook >> maximumChange [
	"An iteration ends when no value changes more than this."

	^ maximumChange
]

{ #category : 'accessing' }
SFWorkbook >> maximumChange: aNumber [

	maximumChange := aNumber.
	engine definitionsChanged
]

{ #category : 'accessing' }
SFWorkbook >> maximumIterations [

	^ maximumIterations
]

{ #category : 'accessing' }
SFWorkbook >> maximumIterations: anInteger [

	maximumIterations := anInteger.
	engine definitionsChanged
]

{ #category : 'definitions' }
SFWorkbook >> names [

	^ names values
]

{ #category : 'private' }
SFWorkbook >> reachableWorkbooks [
	"I, the workbooks that I read, those that they read, and so on."

	| found position |
	found := OrderedCollection with: self.
	position := 1.
	[ position <= found size ] whileTrue: [
			(found at: position) linkedWorkbooks do: [ :book | (found includes: book) ifFalse: [ found add: book ] ].
			position := position + 1 ].
	^ found
]

{ #category : 'computing' }
SFWorkbook >> recalculate [
	"Compute again what depends on the time or on random numbers."

	engine makeVolatileCellsDirty
]

{ #category : 'computing' }
SFWorkbook >> recalculateAll [
	"Forget all values."

	engine definitionsChanged
]

{ #category : 'definitions' }
SFWorkbook >> removeName: aString [

	names removeKey: aString asLowercase ifAbsent: [ ].
	engine definitionsChanged
]

{ #category : 'cells' }
SFWorkbook >> sheetAndAddress: aString do: aBlock [

	| index name |
	index := aString lastIndexOf: $!.
	index = 0 ifTrue: [ ^ aBlock value: self firstSheet value: aString ].
	name := aString first: index - 1.
	(name size > 1 and: [ name first == $' ]) ifTrue: [
		name := (name copyFrom: 2 to: name size - 1) copyReplaceAll: '''''' with: '''' ].
	^ aBlock value: (self sheetNamed: name) value: (aString allButFirst: index)
]

{ #category : 'sheets' }
SFWorkbook >> sheetNamed: aString [

	^ self sheetNamed: aString ifAbsent: [ self error: 'There is no sheet ' , aString ]
]

{ #category : 'sheets' }
SFWorkbook >> sheetNamed: aString ifAbsent: aBlock [
	"Upper and lower case are the same."

	^ sheetsByName at: aString asLowercase ifAbsent: aBlock
]

{ #category : 'sheets' }
SFWorkbook >> sheets [

	^ sheets
]

{ #category : 'definitions' }
SFWorkbook >> tableAtRow: row column: column onSheet: aSheet [

	^ tables detect: [ :table | table area sheet == aSheet and: [ table area includesRow: row column: column ] ] ifNone: [ nil ]
]

{ #category : 'definitions' }
SFWorkbook >> tableNamed: aString [
	"The SFTable, or nil."

	^ tables at: aString asLowercase ifAbsent: [ nil ]
]

{ #category : 'definitions' }
SFWorkbook >> tables [

	^ tables values
]

{ #category : 'cells' }
SFWorkbook >> valueAt: anAddress [

	^ self sheetAndAddress: anAddress do: [ :sheet :address | sheet valueAt: address ]
]

{ #category : 'computing' }
SFWorkbook >> valueOf: aString [
	"The value of a formula that is in no cell, as if it were in the first cell of the first sheet: `book valueOf: '=SUM(A1:A9)'`."

	^ self valueOfFormula: (SFFormula fromString: aString)
]

{ #category : 'computing' }
SFWorkbook >> valueOfFormula: aFormula [

	^ engine valueOfFormula: aFormula in: (SFEvaluation formula: aFormula sheet: self firstSheet)
]

{ #category : 'private' }
SFWorkbook >> workbooksInCircle [
	"I, and the workbooks that I read and that read me, directly or not."

	^ self reachableWorkbooks select: [ :book | book == self or: [ book reachableWorkbooks includes: self ] ]
]
