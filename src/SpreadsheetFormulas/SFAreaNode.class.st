"
I am a reference to a cell or to a rectangle of cells: `A1`, `$A1:B$2`, `Sales!A:C`, `3:4`.

My `extent` says how I was written: #cells, #columns or #rows. `last` is nil when I am one cell.

	(SFFormula fromString: '=A1:B2') node
"
Class {
	#name : 'SFAreaNode',
	#superclass : 'SFNode',
	#instVars : [
		'sheets',
		'first',
		'last',
		'extent'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFAreaNode class >> columns: anAddress to: anotherAddress sheets: aPrefix [
	"Whole columns. The rows of the addresses do not count."

	^ self
		  sheets: aPrefix
		  first: (SFAddress
				   row: 1
				   isRelative: false
				   column: anAddress column
				   isRelative: anAddress isColumnRelative)
		  last: (SFAddress
				   row: SFAddress lastRow
				   isRelative: false
				   column: anotherAddress column
				   isRelative: anotherAddress isColumnRelative)
		  extent: #columns
]

{ #category : 'instance creation' }
SFAreaNode class >> rows: anAddress to: anotherAddress sheets: aPrefix [

	^ self
		  sheets: aPrefix
		  first: (SFAddress
				   row: anAddress row
				   isRelative: anAddress isRowRelative
				   column: 1
				   isRelative: false)
		  last: (SFAddress
				   row: anotherAddress row
				   isRelative: anotherAddress isRowRelative
				   column: SFAddress lastColumn
				   isRelative: false)
		  extent: #rows
]

{ #category : 'instance creation' }
SFAreaNode class >> sheets: aPrefix first: anAddress last: anotherAddress extent: aSymbol [

	^ self new
		  setSheets: aPrefix
		  first: anAddress
		  last: anotherAddress
		  extent: aSymbol
]

{ #category : 'private' }
SFAreaNode >> areaOf: aSheet in: anEvaluation [

	| row column other |
	row := anEvaluation row.
	column := anEvaluation column.
	other := last ifNil: [ first ].
	^ SFArea
		  sheet: aSheet
		  top: (first rowFrom: row)
		  left: (first columnFrom: column)
		  bottom: (other rowFrom: row)
		  right: (other columnFrom: column)
]

{ #category : 'enumerating' }
SFAreaNode >> areasIn: anEvaluation isNeeded: aBoolean do: aBlock [

	| value |
	value := self valueIn: anEvaluation.
	value sfType == #reference ifTrue: [ value areas do: [ :area | aBlock value: area value: aBoolean ] ]
]

{ #category : 'testing' }
SFAreaNode >> canBeReference [

	^ true
]

{ #category : 'accessing' }
SFAreaNode >> extent [

	^ extent
]

{ #category : 'accessing' }
SFAreaNode >> first [

	^ first
]

{ #category : 'testing' }
SFAreaNode >> isCallable [
	"The value of a cell may be a function."

	^ true
]

{ #category : 'testing' }
SFAreaNode >> isValidFromRow: row column: column [
	"Whether I am inside the sheet for a formula there."

	^ (first isValidFromRow: row column: column) and: [ last isNil or: [ last isValidFromRow: row column: column ] ]
]

{ #category : 'accessing' }
SFAreaNode >> last [

	^ last
]

{ #category : 'dependencies' }
SFAreaNode >> mayAnswerArrayIn: anEvaluation [
	"A cell may hold a function too, but not an array."

	^ (extent == #cells and: [ last isNil or: [ last = first ] ]) not
]

{ #category : 'copying' }
SFAreaNode >> movedBy: aReferenceMove row: row column: column [

	^ aReferenceMove nodeFor: self row: row column: column
]

{ #category : 'copying' }
SFAreaNode >> rebasedByRows: rowCount columns: columnCount [

	^ self
		  withFirst: (first rebasedByRows: rowCount columns: columnCount)
		  last: (last ifNotNil: [ last rebasedByRows: rowCount columns: columnCount ])
]

{ #category : 'initialization' }
SFAreaNode >> setSheets: aPrefix first: anAddress last: anotherAddress extent: aSymbol [

	sheets := aPrefix.
	first := anAddress.
	last := anotherAddress.
	extent := aSymbol
]

{ #category : 'accessing' }
SFAreaNode >> sheets [

	^ sheets
]

{ #category : 'writing' }
SFAreaNode >> textWithPoint: aString row: row column: column [
	"The addresses in the form A1. The text goes before each of them, which OpenDocument needs."

	^ String streamContents: [ :stream |
			  stream << aString.
			  self
				  writeAddress: first
				  row: row
				  column: column
				  on: stream.
			  (last ifNil: [
					   extent == #cells
						   ifTrue: [ nil ]
						   ifFalse: [ first ] ]) ifNotNil: [ :other |
					  stream
						  nextPut: $:;
						  << aString.
					  self
						  writeAddress: other
						  row: row
						  column: column
						  on: stream ] ]
]

{ #category : 'evaluating' }
SFAreaNode >> valueIn: anEvaluation [

	| found |
	(self isValidFromRow: anEvaluation row column: anEvaluation column) ifFalse: [
		^ SFError reference withDetail: 'the reference leaves the sheet' ].
	sheets ifNil: [ ^ self areaOf: anEvaluation sheet in: anEvaluation ].
	found := sheets sheetsIn: anEvaluation ifAbsent: [ :error | ^ error ].
	found size = 1 ifTrue: [ ^ self areaOf: found first in: anEvaluation ].
	^ SFAreas withAll: (found collect: [ :sheet | self areaOf: sheet in: anEvaluation ])
]

{ #category : 'copying' }
SFAreaNode >> withFirst: anAddress last: anotherAddress [

	^ (self class
		   sheets: sheets
		   first: anAddress
		   last: anotherAddress
		   extent: extent) space: self space
]

{ #category : 'copying' }
SFAreaNode >> withSheets: aPrefix [

	^ (self class
		   sheets: aPrefix
		   first: first
		   last: last
		   extent: extent) space: self space
]

{ #category : 'writing' }
SFAreaNode >> writeAddress: anAddress row: row column: column on: aStream [

	extent == #rows ifFalse: [
			anAddress isColumnRelative ifFalse: [ aStream nextPut: $$ ].
			aStream << (SFAddress lettersOf: (anAddress columnFrom: column)) ].
	extent == #columns ifFalse: [
			anAddress isRowRelative ifFalse: [ aStream nextPut: $$ ].
			aStream print: (anAddress rowFrom: row) ]
]

{ #category : 'writing' }
SFAreaNode >> writeOn: aWriter [

	aWriter writeArea: self
]
