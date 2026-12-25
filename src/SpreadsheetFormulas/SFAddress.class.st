"
I am one corner of a reference as a formula writes it: `A1`, `$A1`, `A$1` or `$A$1`.

A row or a column without a dollar is relative: I keep the distance from the cell of the formula, and not the number that is written. So a formula that is copied to another cell stays the same object, and only its text changes.

	address := SFAddress row: 0 isRelative: true column: 2 isRelative: false.
	address rowFrom: 7. ""7""
	address columnFrom: 7. ""2""
"
Class {
	#name : 'SFAddress',
	#superclass : 'Object',
	#instVars : [
		'row',
		'column',
		'isRowRelative',
		'isColumnRelative'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'converting' }
SFAddress class >> columnOf: aString [
	"The number of a column from its letters, whatever their case."

	^ aString inject: 0 into: [ :sum :letter | sum * 26 + letter asUppercase asInteger - 64 ]
]

{ #category : 'testing' }
SFAddress class >> isValidRow: row column: column [

	^ (row between: 1 and: self lastRow) and: [ column between: 1 and: self lastColumn ]
]

{ #category : 'accessing' }
SFAddress class >> lastColumn [

	^ 16384
]

{ #category : 'accessing' }
SFAddress class >> lastRow [
	"The last row of a sheet of Excel."

	^ 1048576
]

{ #category : 'converting' }
SFAddress class >> lettersOf: column [
	"1 is A, 27 is AA."

	| rest |
	rest := column.
	^ (String streamContents: [ :stream |
			   [ rest > 0 ] whileTrue: [
					   stream nextPut: (Character value: rest - 1 \\ 26 + 65).
					   rest := rest - 1 // 26 ] ]) reversed
]

{ #category : 'converting' }
SFAddress class >> pointFrom: aString [
	"The column and the row, as a Point, of a text such as B3 or $B$3."

	| text letters digits |
	text := aString copyWithout: $$.
	letters := text select: [ :character | character isLetter ].
	digits := text allButFirst: letters size.
	(letters isNotEmpty and: [ digits isNotEmpty and: [ digits allSatisfy: [ :character | character isDigit ] ] ]) ifFalse: [
			^ SFSyntaxError new
				  formula: aString;
				  position: 1;
				  signal: 'This is no address of a cell' ].
	^ (self columnOf: letters) @ digits asInteger
]

{ #category : 'instance creation' }
SFAddress class >> row: row isRelative: isRowRelative column: column isRelative: isColumnRelative [

	^ self new
		  setRow: row
		  isRelative: isRowRelative
		  column: column
		  isRelative: isColumnRelative
]

{ #category : 'converting' }
SFAddress class >> textForRow: row column: column [

	^ (self lettersOf: column) , row printString
]

{ #category : 'comparing' }
SFAddress >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ row = anObject row and: [
		  column = anObject column and: [ isRowRelative = anObject isRowRelative and: [ isColumnRelative = anObject isColumnRelative ] ] ]
]

{ #category : 'accessing' }
SFAddress >> column [

	^ column
]

{ #category : 'accessing' }
SFAddress >> columnFrom: baseColumn [

	^ isColumnRelative
		  ifTrue: [ baseColumn + column ]
		  ifFalse: [ column ]
]

{ #category : 'comparing' }
SFAddress >> hash [

	^ row hash bitXor: column * 257
]

{ #category : 'testing' }
SFAddress >> isColumnRelative [

	^ isColumnRelative
]

{ #category : 'testing' }
SFAddress >> isRowRelative [

	^ isRowRelative
]

{ #category : 'testing' }
SFAddress >> isValidFromRow: baseRow column: baseColumn [
	"Whether I am inside the sheet when the formula is there."

	^ ((self rowFrom: baseRow) between: 1 and: self class lastRow) and: [
		  (self columnFrom: baseColumn) between: 1 and: self class lastColumn ]
]

{ #category : 'converting' }
SFAddress >> movedByRows: rowCount columns: columnCount [
	"The address that means a cell so far from mine, for a formula that stays."

	^ self class
		  row: row + rowCount
		  isRelative: isRowRelative
		  column: column + columnCount
		  isRelative: isColumnRelative
]

{ #category : 'printing' }
SFAddress >> print: anInteger isRelative: isRelative on: aStream [

	isRelative ifFalse: [ ^ aStream print: anInteger ].
	anInteger = 0 ifFalse: [
			aStream
				nextPut: $[;
				print: anInteger;
				nextPut: $] ]
]

{ #category : 'printing' }
SFAddress >> printOn: aStream [
	"In the form R[1]C1, which needs no base."

	aStream nextPut: $R.
	self print: row isRelative: isRowRelative on: aStream.
	aStream nextPut: $C.
	self print: column isRelative: isColumnRelative on: aStream
]

{ #category : 'converting' }
SFAddress >> rebasedByRows: rowCount columns: columnCount [
	"The address that means the same cell, for a formula that moved so far."

	^ self class
		  row: (isRowRelative
				   ifTrue: [ row - rowCount ]
				   ifFalse: [ row ])
		  isRelative: isRowRelative
		  column: (isColumnRelative
				   ifTrue: [ column - columnCount ]
				   ifFalse: [ column ])
		  isRelative: isColumnRelative
]

{ #category : 'accessing' }
SFAddress >> row [

	^ row
]

{ #category : 'accessing' }
SFAddress >> rowFrom: baseRow [
	"The row that I mean in a formula of this row."

	^ isRowRelative
		  ifTrue: [ baseRow + row ]
		  ifFalse: [ row ]
]

{ #category : 'initialization' }
SFAddress >> setRow: rowNumber isRelative: isRow column: columnNumber isRelative: isColumn [

	row := rowNumber.
	isRowRelative := isRow.
	column := columnNumber.
	isColumnRelative := isColumn
]
