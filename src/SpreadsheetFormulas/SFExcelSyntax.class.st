"
I am the way in which Excel shows formulas: `=SUM(Sales!A1:B2,""text"")`.
"
Class {
	#name : 'SFExcelSyntax',
	#superclass : 'SFSyntax',
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'writing' }
SFExcelSyntax >> isPlainSheetName: aString [
	"Whether the name of a sheet needs no quotes: it has only letters, digits and the like, and does not look like a number or an address."

	(aString isNotEmpty and: [
		 aString first isDigit not and: [
			 aString allSatisfy: [ :character | character isAlphaNumeric or: [ '._' includes: character ] ] ] ]) ifFalse: [ ^ false ].
	^ (self looksLikeAddress: aString) not
]

{ #category : 'writing' }
SFExcelSyntax >> looksLikeAddress: aString [

	| letters rest |
	letters := aString copyUpTo:
		           ((aString detect: [ :character | character isDigit ] ifNone: [ nil ]) ifNil: [
			            ^ #( 'R' 'C' 'RC' ) includes: aString asUppercase ]).
	rest := aString allButFirst: letters size.
	^ (letters size <= 3 and: [ rest allSatisfy: [ :character | character isDigit ] ]) or: [
		  letters asUppercase = 'R' and: [ rest allSatisfy: [ :character | character isDigit or: [ character asUppercase == $C ] ] ] ]
]

{ #category : 'functions' }
SFExcelSyntax >> nameOfFunction: aString [
	"`CHISQDIST` is a function of OpenFormula only. Excel has the same distribution under another name."

	^ aString = 'CHISQDIST'
		  ifTrue: [ 'CHISQ.DIST' ]
		  ifFalse: [ aString ]
]

{ #category : 'writing' }
SFExcelSyntax >> needsQuotes: aPrefix [

	^ (aPrefix first isNotNil and: [ self isPlainSheetName: aPrefix first ]) not or: [
			  (aPrefix hasOneSheet or: [ self isPlainSheetName: aPrefix last ]) not or: [
					  aPrefix workbook isNotNil and: [
						  (aPrefix workbook allSatisfy: [ :character | character isAlphaNumeric or: [ '._' includes: character ] ]) not ] ] ]
]

{ #category : 'accessing' }
SFExcelSyntax >> parserClass [

	^ SFExcelParser
]

{ #category : 'writing' }
SFExcelSyntax >> textOfArea: aNode row: row column: column [

	(aNode isValidFromRow: row column: column) ifFalse: [ ^ '#REF!' ].
	^ aNode textWithPoint: '' row: row column: column
]

{ #category : 'writing' }
SFExcelSyntax >> textOfSheets: aPrefix [
	"`Sales!`, `'My sheet'!`, `January:March!` or `[Other.xlsx]Sales!`."

	| name |
	name := String streamContents: [ :stream |
			        aPrefix workbook ifNotNil: [ :book | self writeWorkbook: book on: stream ].
			        aPrefix first ifNotNil: [ :first | stream << first ].
			        aPrefix hasOneSheet ifFalse: [
					        stream
						        nextPut: $:;
						        << aPrefix last ] ].
	^ ((self needsQuotes: aPrefix)
		   ifTrue: [ self quote: name ]
		   ifFalse: [ name ]) , '!'
]

{ #category : 'writing' }
SFExcelSyntax >> textOfTable: aTableNode [
	"As it was written, unless it comes from OpenFormula, which has semicolons."

	^ (aTableNode textIfSeparatedBy: $,) ifNil: [ super textOfTable: aTableNode ]
]

{ #category : 'accessing' }
SFExcelSyntax >> unionNeedsParentheses [

	^ true
]

{ #category : 'writing' }
SFExcelSyntax >> writeArea: aNode on: aWriter [

	aNode sheets ifNotNil: [ :sheets | aWriter write: (self textOfSheets: sheets) ].
	aWriter write: (self textOfArea: aNode row: aWriter baseRow column: aWriter baseColumn)
]

{ #category : 'writing' }
SFExcelSyntax >> writeWorkbook: aString on: aStream [
	"The brackets are around the name of the file, and the folder is before them."

	| folderSize |
	folderSize := (aString lastIndexOf: $\) max: (aString lastIndexOf: $/).
	aStream
		<< (aString first: folderSize);
		nextPut: $[;
		<< (aString allButFirst: folderSize);
		nextPut: $]
]
