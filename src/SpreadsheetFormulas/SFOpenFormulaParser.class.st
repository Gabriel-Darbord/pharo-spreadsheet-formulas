"
I read formulas of OpenDocument files, with references such as `[$Sales.A1:.B2]`.
"
Class {
	#name : 'SFOpenFormulaParser',
	#superclass : 'SFParser',
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'references' }
SFOpenFormulaParser >> areaOn: aPrefix from: first to: second [
	"`[$January.B2:$March.B2]` is one cell of several sheets."

	| extent |
	extent := first first.
	extent == #cells ifTrue: [
			| last |
			last := second ifNotNil: [ second at: 2 ].
			(aPrefix isNotNil and: [ aPrefix hasOneSheet not and: [ last = (first at: 2) ] ]) ifTrue: [ last := nil ].
			^ SFAreaNode
				  sheets: aPrefix
				  first: (first at: 2)
				  last: last
				  extent: #cells ].
	(second isNotNil and: [ second first == extent ]) ifFalse: [ self fail: 'This is no reference' ].
	^ extent == #columns
		  ifTrue: [ SFAreaNode columns: (first at: 2) to: (second at: 2) sheets: aPrefix ]
		  ifFalse: [ SFAreaNode rows: (first at: 2) to: (second at: 2) sheets: aPrefix ]
]

{ #category : 'arrays' }
SFOpenFormulaParser >> arrayElement [
	"A value may be missing between two separators."

	^ (self try: [
			   | space |
			   space := self spaces.
			   ({
				    $}.
				    syntax columnSeparator.
				    syntax rowSeparator } includes: self peek)
				   ifTrue: [ (SFLiteralNode value: nil text: '') space: space ]
				   ifFalse: [ nil ] ]) ifNil: [ super arrayElement ]
]

{ #category : 'references' }
SFOpenFormulaParser >> corner [
	"Read one end of a reference. Answer an array with the extent, the address (nil when it is #REF!), the sheet or nil, and whether a dollar is before the sheet."

	| isAbsolute sheet word |
	isAbsolute := self skip: $$.
	sheet := self peek == $'
		         ifTrue: [ self quoted: $' ]
		         ifFalse: [ (self upTo: $.) ifEmpty: [ nil ] ].
	self skip: $..
	(self isAt: '#REF!') ifTrue: [
			position := position + 5.
			^ {
				  #cells.
				  nil.
				  sheet.
				  isAbsolute } ].
	word := self word.
	(self addressFrom: word) ifNotNil: [ :address |
			^ {
				  #cells.
				  address.
				  sheet.
				  isAbsolute } ].
	(self wholeColumnFrom: word) ifNotNil: [ :address |
			^ {
				  #columns.
				  address.
				  sheet.
				  isAbsolute } ].
	(self wholeRowFrom: word) ifNotNil: [ :address |
			^ {
				  #rows.
				  address.
				  sheet.
				  isAbsolute } ].
	^ self fail: 'This is no address'
]

{ #category : 'operands' }
SFOpenFormulaParser >> errorLiteral [
	"LibreOffice also has errors with a number, such as `#ERR502!`."

	^ (self isAt: '#ERR')
		  ifTrue: [ self numberedErrorAfter: '#ERR' before: $! ]
		  ifFalse: [ super errorLiteral ]
]

{ #category : 'parsing' }
SFOpenFormulaParser >> nameFrom: aString [
	"`$Sales.Rate` is a name of one sheet. LibreOffice also reads an address without brackets."

	| dot |
	aString first == $$ ifFalse: [
			(self addressFrom: aString) ifNotNil: [ :address | ^ SFAreaNode sheets: nil first: address last: nil extent: #cells ].
			^ syntax nameOn: nil name: aString ].
	dot := aString indexOf: $. ifAbsent: [ ^ SFNameNode name: aString ].
	^ SFNameNode sheets: (SFSheetPrefix named: (aString copyFrom: 2 to: dot - 1)) name: (aString allButFirst: dot)
]

{ #category : 'references' }
SFOpenFormulaParser >> nameOnQuotedSheet [

	| prefix |
	position := position + 1.
	prefix := SFSheetPrefix named: (self quoted: $').
	self expect: $..
	^ SFNameNode sheets: prefix name: self word
]

{ #category : 'operands' }
SFOpenFormulaParser >> named [

	| word |
	self peek == $[ ifTrue: [
			^ ((self isAt: '[[') or: [ (self isAt: '[#') and: [ (self isAt: '[#REF!') not ] ])
				  ifTrue: [ self tableNamed: nil ]
				  ifFalse: [ self reference ] ].
	(self isAt: 'Err:') ifTrue: [ ^ self numberedErrorAfter: 'Err:' before: nil ].
	(self isAt: '$$''') ifTrue: [
			position := position + 2.
			^ SFNameNode name: (self quoted: $') ].
	(self isAt: '$''') ifTrue: [ ^ self nameOnQuotedSheet ].
	word := self word.
	word isEmpty ifTrue: [ self fail: 'A value is missing' ].
	self skipSpacesBeforeParenthesis.
	self peek == $( ifTrue: [ ^ self callOf: word ].
	self peek == $[ ifTrue: [ ^ self tableNamed: word ].
	^ self nameFrom: word
]

{ #category : 'operands' }
SFOpenFormulaParser >> numberedErrorAfter: aString before: aCharacter [

	| start number |
	start := position.
	position := position + aString size.
	number := self digits.
	aCharacter ifNotNil: [ self expect: aCharacter ].
	^ SFLiteralNode value: (SFLibreOfficeConventions errorNumbered: number asInteger) text: (text copyFrom: start to: position - 1)
]

{ #category : 'references' }
SFOpenFormulaParser >> prefixOf: book from: first to: second [

	(first at: 3) ifNil: [ ^ nil ].
	^ (SFSheetPrefix workbook: book first: (first at: 3) last: (second ifNotNil: [ second at: 3 ]))
		  isFirstAbsolute: (first at: 4)
		  isLastAbsolute: (second isNil or: [ second at: 4 ])
]

{ #category : 'references' }
SFOpenFormulaParser >> reference [
	"Read `[.A1]`, `[$Sales.A1:.B2]`, `['file:///Other.ods'#$Sales.A1]` and the like."

	| start end book first second |
	start := position.
	self expect: $[.
	book := self workbook.
	first := self corner.
	second := (self skip: $:) ifTrue: [ self corner ].
	self expect: $].
	((first at: 2) isNil or: [ second isNotNil and: [ (second at: 2) isNil ] ]) ifTrue: [
		^ SFLiteralNode value: SFError reference text: (text copyFrom: start to: position - 1) ].
	^ self areaOn: (self prefixOf: book from: first to: second) from: first to: second
]

{ #category : 'operators' }
SFOpenFormulaParser >> referenceOperatorAfter: aNode space: aString [

	(self skip: $:) ifTrue: [ ^ SFOperator for: ':' ].
	(self skip: $~) ifTrue: [ ^ SFOperator for: ',' ].
	(self skip: $!) ifTrue: [ ^ SFOperator for: ' ' ].
	^ nil
]

{ #category : 'private' }
SFOpenFormulaParser >> skipPrefix [
	"`of:=1` is a formula of OpenDocument. Without the equal sign it is an error value. LibreOffice also writes and reads `of:==1`."

	(self isAt: 'of:') ifFalse: [ ^ super skipPrefix ].
	position := position + 3.
	super skipPrefix.
	super skipPrefix
]

{ #category : 'references' }
SFOpenFormulaParser >> skipSpacesBeforeParenthesis [

	self try: [
			self spaces.
			self peek == $(
				ifTrue: [ true ]
				ifFalse: [ nil ] ]
]

{ #category : 'references' }
SFOpenFormulaParser >> upTo: aCharacter [
	"The characters before the next one of these, within the reference."

	| start |
	start := position.
	[ self peek isNil or: [ self peek == aCharacter or: [ '#]:' includes: self peek ] ] ] whileFalse: [ position := position + 1 ].
	^ text copyFrom: start to: position - 1
]

{ #category : 'references' }
SFOpenFormulaParser >> workbook [

	^ self try: [
			  | name |
			  self peek == $'
				  ifTrue: [
						  name := self quoted: $'.
						  (self skip: $#)
							  ifTrue: [ name ]
							  ifFalse: [ nil ] ]
				  ifFalse: [ nil ] ]
]
