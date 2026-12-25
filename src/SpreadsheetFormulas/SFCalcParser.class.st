"
I read formulas as LibreOffice shows them, with references such as `$Sales.A1:B2`. INDIRECT needs me.
"
Class {
	#name : 'SFCalcParser',
	#superclass : 'SFExcelParser',
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'references' }
SFCalcParser >> cellsFrom: anAddress on: aPrefix [
	"`$January.B2:$March.B2` is one cell of several sheets."

	^ (super cellsFrom: anAddress on: aPrefix) ifNotNil: [ :node |
			  (aPrefix isNil or: [ node last isNotNil ])
				  ifTrue: [ node ]
				  ifFalse: [ (self try: [ self lastSheetOf: node ]) ifNil: [ node ] ] ]
]

{ #category : 'references' }
SFCalcParser >> isAddress: aString [
	"Whether the text is a cell, or the first of two rows or columns."

	^ (self addressFrom: aString) isNotNil or: [
		  self peek == $: and: [ ((self wholeColumnFrom: aString) ifNil: [ self wholeRowFrom: aString ]) isNotNil ] ]
]

{ #category : 'operators' }
SFCalcParser >> isPrefix: aCharacter [

	^ aCharacter == $- or: [ aCharacter == $+ ]
]

{ #category : 'references' }
SFCalcParser >> lastSheetOf: aNode [

	| prefix address sheets |
	(self skip: $:) ifFalse: [ ^ nil ].
	prefix := self sheetPrefix ifNil: [ ^ nil ].
	address := self addressFrom: self word.
	address ifNil: [ ^ nil ].
	sheets := (SFSheetPrefix workbook: aNode sheets workbook first: aNode sheets first last: prefix first)
		          isFirstAbsolute: aNode sheets isFirstAbsolute isLastAbsolute: prefix isFirstAbsolute;
		          yourself.
	^ SFAreaNode
		  sheets: sheets
		  first: aNode first
		  last: (address = aNode first
				   ifTrue: [ nil ]
				   ifFalse: [ address ])
		  extent: #cells
]

{ #category : 'operators' }
SFCalcParser >> referenceOperatorAfter: aNode space: aString [

	(self skip: $:) ifTrue: [ ^ SFOperator for: ':' ].
	(self skip: $~) ifTrue: [ ^ SFOperator for: ',' ].
	(self skip: $!) ifTrue: [ ^ SFOperator for: ' ' ].
	^ nil
]

{ #category : 'references' }
SFCalcParser >> sheetName [
	"The name of a sheet and the point after it. Without quotes, the first point ends the name."

	| start word dot |
	self peek == $' ifTrue: [
			| name |
			name := self quoted: $'.
			^ (self skip: $.)
				  ifTrue: [ name ]
				  ifFalse: [ nil ] ].
	start := position.
	word := self word.
	dot := word indexOf: $..
	(dot > 1 and: [ self isAddress: (word allButFirst: dot) ]) ifFalse: [ ^ nil ].
	position := start + dot.
	^ word first: dot - 1
]

{ #category : 'references' }
SFCalcParser >> sheetPrefix [
	"Read `$Sales.`, `$'My sheet'.` or `'Other.ods'#$Sales.`, or answer nil."

	| book isAbsolute |
	book := self try: [
			        | name |
			        name := self peek == $' ifTrue: [ self quoted: $' ].
			        (name isNotNil and: [ self skip: $# ])
				        ifTrue: [ name ]
				        ifFalse: [ nil ] ].
	isAbsolute := self skip: $$.
	^ (self sheetName ifNotNil: [ :name | SFSheetPrefix workbook: book first: name last: nil ]) ifNotNil: [ :prefix |
			  prefix
				  isFirstAbsolute: isAbsolute isLastAbsolute: isAbsolute;
				  yourself ]
]
