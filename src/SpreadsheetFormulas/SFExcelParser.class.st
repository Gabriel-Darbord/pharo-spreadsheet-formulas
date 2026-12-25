"
I read formulas as Excel writes them, with references such as `Sales!$A$1:B2`, `Table[Column]` and `[Other.xlsx]Sales!A1`.
"
Class {
	#name : 'SFExcelParser',
	#superclass : 'SFParser',
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'references' }
SFExcelParser >> areaOn: aPrefix [
	"Read an address or two of them. Answer nil when none comes now."

	^ self try: [
			  | word first |
			  word := self word.
			  first := self addressFrom: word.
			  first ifNotNil: [ self cellsFrom: first on: aPrefix ] ifNil: [
					  (self
						   rangeWith: word
						   reader: [ :each | self wholeColumnFrom: each ]
						   do: [ :from :to | SFAreaNode columns: from to: to sheets: aPrefix ]) ifNil: [
						  self
							  rangeWith: word
							  reader: [ :each | self wholeRowFrom: each ]
							  do: [ :from :to | SFAreaNode rows: from to: to sheets: aPrefix ] ] ] ]
]

{ #category : 'references' }
SFExcelParser >> cellsFrom: anAddress on: aPrefix [

	| last |
	(self peek isNotNil and: [ '(!' includes: self peek ]) ifTrue: [ ^ nil ].
	last := self try: [
			        (self skip: $:)
				        ifTrue: [
						        | second |
						        second := self addressFrom: self word.
						        (self peek isNotNil and: [ '(!' includes: self peek ])
							        ifTrue: [ nil ]
							        ifFalse: [ second ] ]
				        ifFalse: [ nil ] ].
	^ SFAreaNode
		  sheets: aPrefix
		  first: anAddress
		  last: last
		  extent: #cells
]

{ #category : 'operators' }
SFExcelParser >> isPrefix: aCharacter [

	^ aCharacter == $@ or: [ super isPrefix: aCharacter ]
]

{ #category : 'references' }
SFExcelParser >> named [

	^ self referenceOn: (self try: [ self sheetPrefix ])
]

{ #category : 'operands' }
SFExcelParser >> number [
	"`3:4` are two rows."

	^ (self areaOn: nil) ifNil: [ super number ]
]

{ #category : 'operands' }
SFExcelParser >> operand [
	"A number sign right after a reference means the cells that its formula fills."

	| node |
	node := super operand.
	^ (node canBeReference and: [ self skip: $# ])
		  ifTrue: [ SFUnaryNode operator: $# operand: node ]
		  ifFalse: [ node ]
]

{ #category : 'references' }
SFExcelParser >> prefixFrom: aString [
	"The sheets of `'C:\Data\[Sales.xlsx]January:March'!`. The name of the workbook keeps its folder."

	| closing names book |
	closing := aString lastIndexOf: $].
	closing > 0 ifTrue: [ book := (aString first: closing - 1) copyWithout: $[ ].
	names := (aString allButFirst: closing) splitOn: $:.
	^ SFSheetPrefix workbook: book first: names first last: (names size = 2 ifTrue: [ names second ])
]

{ #category : 'references' }
SFExcelParser >> rangeWith: aString reader: readBlock do: aBlock [
	"Read the second of two rows or columns. The text is the first one."

	^ (readBlock value: aString) ifNotNil: [ :first |
			  (self skip: $:)
				  ifTrue: [
						  (readBlock value: self word) ifNotNil: [ :last |
								  (self peek isNotNil and: [ '(![' includes: self peek ])
									  ifTrue: [ nil ]
									  ifFalse: [ aBlock value: first value: last ] ] ]
				  ifFalse: [ nil ] ]
]

{ #category : 'references' }
SFExcelParser >> referenceOn: aPrefix [

	| word |
	(aPrefix isNotNil and: [ self peek == $# ]) ifTrue: [
			| node |
			node := self errorLiteral.
			^ SFLiteralNode value: node value text: (syntax textOfSheets: aPrefix) , node text ].
	(self areaOn: aPrefix) ifNotNil: [ :area | ^ area ].
	self peek == $[ ifTrue: [ ^ self tableNamed: nil ].
	word := self word.
	word isEmpty ifTrue: [ self fail: 'A value is missing' ].
	self peek == $( ifTrue: [ ^ self callOf: word ].
	self peek == $[ ifTrue: [ ^ self tableNamed: word ].
	aPrefix ifNil: [
			(word sameAs: 'TRUE') ifTrue: [ ^ SFLiteralNode value: true text: word ].
			(word sameAs: 'FALSE') ifTrue: [ ^ SFLiteralNode value: false text: word ] ].
	word first isDigit ifTrue: [ self fail: 'A name does not begin with a digit' ].
	^ syntax nameOn: aPrefix name: word
]

{ #category : 'operators' }
SFExcelParser >> referenceOperatorAfter: aNode space: aString [
	"A space is an operator when references are on both sides."

	| next |
	next := self peek ifNil: [ ^ nil ].
	next == $: ifTrue: [
			position := position + 1.
			^ SFOperator for: ':' ].
	(isUnionAllowed and: [ next == $, and: [ syntax argumentSeparator == $, ] ]) ifTrue: [
			position := position + 1.
			^ SFOperator for: ',' ].
	^ (aString isEmpty not and: [ aNode canBeReference and: [ (self isWordCharacter: next) or: [ '(''[#' includes: next ] ] ])
		  ifTrue: [ SFOperator for: ' ' ]
		  ifFalse: [ nil ]
]

{ #category : 'references' }
SFExcelParser >> sheetPrefix [
	"Read what is before an exclamation mark: one sheet or two, perhaps of another workbook. Answer nil when there is no mark."

	| book first last |
	self peek == $' ifTrue: [
			first := self quoted: $'.
			^ (self skip: $!)
				  ifTrue: [ self prefixFrom: first ]
				  ifFalse: [ nil ] ].
	(self skip: $[) ifTrue: [ book := self upToBracket ifNil: [ ^ nil ] ].
	first := self word.
	(self skip: $:) ifTrue: [
			(book isNil and: [ (self addressFrom: first) isNotNil ]) ifTrue: [ ^ nil ].
			last := self word.
			last isEmpty ifTrue: [ ^ nil ] ].
	(first isEmpty and: [ book isNil ]) ifTrue: [ ^ nil ].
	^ (self skip: $!)
		  ifTrue: [ SFSheetPrefix workbook: book first: (first ifEmpty: [ nil ]) last: last ]
		  ifFalse: [ nil ]
]

{ #category : 'references' }
SFExcelParser >> upToBracket [

	| end found |
	end := text indexOf: $] startingAt: position.
	end = 0 ifTrue: [ ^ nil ].
	found := text copyFrom: position to: end - 1.
	position := end + 1.
	^ found
]
