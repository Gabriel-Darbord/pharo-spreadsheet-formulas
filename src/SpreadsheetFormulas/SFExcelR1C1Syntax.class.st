"
I write references with numbers: `R1C1` is the first cell, and `R[-1]C` is the cell above the formula.

	(SFFormula fromString: '=A1' at: 'B1') textIn: SFSyntax excelR1C1 ""'=RC[-1]'""
"
Class {
	#name : 'SFExcelR1C1Syntax',
	#superclass : 'SFExcelSyntax',
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
SFExcelR1C1Syntax >> parserClass [

	^ SFR1C1Parser
]

{ #category : 'writing' }
SFExcelR1C1Syntax >> textOfAddress: anAddress extent: aSymbol [

	| text |
	text := anAddress printString.
	aSymbol == #rows ifTrue: [ ^ text copyUpTo: $C ].
	aSymbol == #columns ifTrue: [ ^ text copyFrom: (text indexOf: $C) to: text size ].
	^ text
]

{ #category : 'writing' }
SFExcelR1C1Syntax >> textOfArea: aNode row: row column: column [
	"The base does not count, because the addresses are distances. `C1` is the whole first column."

	| first last |
	first := self textOfAddress: aNode first extent: aNode extent.
	aNode last ifNil: [ ^ first ].
	last := self textOfAddress: aNode last extent: aNode extent.
	^ (first = last and: [ aNode extent ~~ #cells ])
		  ifTrue: [ first ]
		  ifFalse: [ String streamContents: [ :stream | stream << first; nextPut: $:; << last ] ]
]
