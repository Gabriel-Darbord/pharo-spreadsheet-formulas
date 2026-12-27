"
I am a formula, and the cell for which it was read.

	formula := SFFormula fromString: '=A1*2' at: 'B1'.
	formula text. ""'=A1*2'""
	(formula copiedTo: 'B5') text. ""'=A5*2'""
	(formula movedTo: 'B5') text. ""'=A1*2'""
	(SFFormula fromString: '=1+1') value. ""2.0""

My `mode` says what happens when my value is an array:

- #dynamic: the values fill the cells below and to the right, as in Excel since 2019;
- #single: the cell takes one value of the array, as before, and as LibreOffice does;
- #array: the values fill the area that somebody chose, as with Ctrl+Shift+Enter.
"
Class {
	#name : 'SFFormula',
	#superclass : 'Object',
	#instVars : [
		'node',
		'syntax',
		'row',
		'column',
		'trailingSpace',
		'mode',
		'area'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFFormula class >> fromString: aString [
	"A formula as Excel shows it, in the cell A1."

	^ self fromString: aString syntax: SFSyntax excel
]

{ #category : 'instance creation' }
SFFormula class >> fromString: aString at: anAddress [
	"A formula of the cell with this address, such as 'B3'."

	^ self fromString: aString syntax: SFSyntax excel at: anAddress
]

{ #category : 'instance creation' }
SFFormula class >> fromString: aString syntax: aSyntax [

	^ self
		  fromString: aString
		  syntax: aSyntax
		  row: 1
		  column: 1
]

{ #category : 'instance creation' }
SFFormula class >> fromString: aString syntax: aSyntax at: anAddress [

	| point |
	point := SFAddress pointFrom: anAddress.
	^ self
		  fromString: aString
		  syntax: aSyntax
		  row: point y
		  column: point x
]

{ #category : 'instance creation' }
SFFormula class >> fromString: aString syntax: aSyntax row: row column: column [

	| parts |
	parts := aSyntax parserClass new
		         parse: aString
		         syntax: aSyntax
		         row: row
		         column: column.
	^ (self
		   node: parts first
		   syntax: aSyntax
		   row: row
		   column: column)
		  trailingSpace: parts last;
		  yourself
]

{ #category : 'instance creation' }
SFFormula class >> node: aNode syntax: aSyntax row: row column: column [

	^ self new
		  setNode: aNode
		  syntax: aSyntax
		  row: row
		  column: column
]

{ #category : 'comparing' }
SFFormula >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ row = anObject row and: [
		  column = anObject column and: [ mode = anObject mode and: [ area = anObject area and: [ self text = anObject text ] ] ] ]
]

{ #category : 'accessing' }
SFFormula >> area [
	"The number of rows and columns that an array formula fills, as a Point of columns @ rows, or nil."

	^ area
]

{ #category : 'converting' }
SFFormula >> asArrayOverRows: rowCount columns: columnCount [
	"The same formula, which fills this area whatever the size of its value."

	^ self copy setMode: #array area: columnCount @ rowCount
]

{ #category : 'converting' }
SFFormula >> asSingle [
	"The same formula, which gives one value: a reference to several cells means the one in the same row or column."

	^ self copy setMode: #single area: nil
]

{ #category : 'accessing' }
SFFormula >> column [

	^ column
]

{ #category : 'copying' }
SFFormula >> copiedTo: anAddress [
	"The formula that a copy to this cell gives: relative references change."

	| point |
	point := SFAddress pointFrom: anAddress.
	^ self copiedToRow: point y column: point x
]

{ #category : 'copying' }
SFFormula >> copiedToRow: rowNumber column: columnNumber [

	^ (rowNumber = row and: [ columnNumber = column ])
		  ifTrue: [ self ]
		  ifFalse: [ self copy setRow: rowNumber column: columnNumber ]
]

{ #category : 'comparing' }
SFFormula >> hash [

	^ self text hash
]

{ #category : 'accessing' }
SFFormula >> mode [
	"#dynamic, #single or #array."

	^ mode
]

{ #category : 'copying' }
SFFormula >> movedTo: anAddress [
	"The formula after somebody cut the cell and pasted it there: it refers to the same cells."

	| point |
	point := SFAddress pointFrom: anAddress.
	^ self movedToRow: point y column: point x
]

{ #category : 'copying' }
SFFormula >> movedToRow: rowNumber column: columnNumber [

	| rows columns |
	rows := rowNumber - row.
	columns := columnNumber - column.
	^ (self rewrittenBy: [ :each | each rebasedByRows: rows columns: columns ]) setRow: rowNumber column: columnNumber
]

{ #category : 'accessing' }
SFFormula >> node [
	"The tree."

	^ node
]

{ #category : 'printing' }
SFFormula >> printOn: aStream [

	aStream << self text
]

{ #category : 'copying' }
SFFormula >> rewrittenBy: aBlock [
	"The formula whose nodes went through the block, from the leaves to the root."

	^ self copy setNode: (node rewrittenBy: aBlock)
]

{ #category : 'accessing' }
SFFormula >> row [

	^ row
]

{ #category : 'initialization' }
SFFormula >> setMode: aSymbol area: aPoint [

	mode := aSymbol.
	area := aPoint
]

{ #category : 'initialization' }
SFFormula >> setNode: aNode [

	node := aNode
]

{ #category : 'initialization' }
SFFormula >> setNode: aNode syntax: aSyntax row: rowNumber column: columnNumber [

	node := aNode.
	syntax := aSyntax.
	row := rowNumber.
	column := columnNumber.
	trailingSpace := ''.
	mode := #dynamic
]

{ #category : 'initialization' }
SFFormula >> setRow: rowNumber column: columnNumber [

	row := rowNumber.
	column := columnNumber
]

{ #category : 'accessing' }
SFFormula >> syntax [

	^ syntax
]

{ #category : 'writing' }
SFFormula >> text [
	"The formula in the syntax in which it was read."

	^ self textIn: syntax
]

{ #category : 'writing' }
SFFormula >> textIn: aSyntax [

	^ self textIn: aSyntax row: row column: column
]

{ #category : 'writing' }
SFFormula >> textIn: aSyntax row: rowNumber column: columnNumber [
	"How the formula reads after a copy to another cell."

	^ String streamContents: [ :stream |
			  stream << aSyntax prefix << (SFWriter
				   textOf: (aSyntax nodeOf: self)
				   syntax: aSyntax
				   row: rowNumber
				   column: columnNumber) << trailingSpace ]
]

{ #category : 'initialization' }
SFFormula >> trailingSpace: aString [

	trailingSpace := aString
]

{ #category : 'evaluating' }
SFFormula >> value [
	"My value in an empty workbook, for a formula that needs no cells."

	^ self valueIn: SFWorkbook new
]

{ #category : 'evaluating' }
SFFormula >> valueIn: aWorkbook [
	"My value among the cells of the first sheet of the workbook."

	^ aWorkbook valueOfFormula: self
]
