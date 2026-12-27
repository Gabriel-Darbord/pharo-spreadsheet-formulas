"
I am the way in which LibreOffice shows formulas when its settings are English: `=SUM($Sales.A1:B2,""text"")`.
"
Class {
	#name : 'SFCalcSyntax',
	#superclass : 'SFExcelSyntax',
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'functions' }
SFCalcSyntax >> hasFunctionsOfExcel [

	^ false
]

{ #category : 'accessing' }
SFCalcSyntax >> hasWordOperators [

	^ true
]

{ #category : 'writing' }
SFCalcSyntax >> needsQuotesInName: aString [

	^ aString isEmpty or: [
			  (aString allSatisfy: [ :character | character isAlphaNumeric or: [ character == $_ ] ]) not or: [
				  aString allSatisfy: [ :character | character isDigit ] ] ]
]

{ #category : 'accessing' }
SFCalcSyntax >> parserClass [

	^ SFCalcParser
]

{ #category : 'accessing' }
SFCalcSyntax >> textOfOperator: anOperator [

	anOperator symbol = ',' ifTrue: [ ^ '~' ].
	anOperator symbol = ' ' ifTrue: [ ^ '!' ].
	^ anOperator symbol
]

{ #category : 'writing' }
SFCalcSyntax >> textOfSheet: aString isAbsolute: aBoolean [

	^ String streamContents: [ :stream |
			  aBoolean ifTrue: [ stream nextPut: $$ ].
			  stream
				  << ((self needsQuotesInName: aString)
						   ifTrue: [ self quote: aString ]
						   ifFalse: [ aString ]);
				  nextPut: $. ]
]

{ #category : 'writing' }
SFCalcSyntax >> textOfSheets: aPrefix [

	^ self textOfSheet: aPrefix first isAbsolute: aPrefix isFirstAbsolute
]

{ #category : 'writing' }
SFCalcSyntax >> textOfTable: aTableNode [

	^ aTableNode textWithSeparator: $,
]

{ #category : 'accessing' }
SFCalcSyntax >> unionNeedsParentheses [

	^ false
]

{ #category : 'writing' }
SFCalcSyntax >> writeArea: aNode on: aWriter [
	"`$Sales.A1:B2`, or `$January.A1:$March.B2` for several sheets."

	| sheets addresses parts |
	addresses := self textOfArea: aNode row: aWriter baseRow column: aWriter baseColumn.
	sheets := aNode sheets ifNil: [ ^ aWriter write: addresses ].
	sheets workbook ifNotNil: [ :book |
			aWriter
				write: (self quote: book);
				write: '#' ].
	aWriter write: (self textOfSheet: sheets first isAbsolute: sheets isFirstAbsolute).
	sheets hasOneSheet ifTrue: [ ^ aWriter write: addresses ].
	parts := addresses splitOn: $:.
	aWriter
		write: parts first;
		write: ':';
		write: (self textOfSheet: sheets last isAbsolute: sheets isLastAbsolute);
		write: parts last
]
