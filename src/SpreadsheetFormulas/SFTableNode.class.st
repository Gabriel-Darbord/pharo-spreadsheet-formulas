"
I am a structured reference to a table: `Sales[Amount]`, `Sales[[#Totals],[Amount]]`, `[@Amount]`.

My `rowItems` are among #All, #Data, #Headers, #Totals and #'This Row'. I keep the text between the brackets, to write it back.
"
Class {
	#name : 'SFTableNode',
	#superclass : 'SFNode',
	#instVars : [
		'table',
		'rowItems',
		'firstColumn',
		'lastColumn',
		'text',
		'separator'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFTableNode class >> optionalVariable: aString [
	"A parameter of LAMBDA that may stay without a value."

	^ self table: nil content: aString text: (String streamContents: [ :stream | stream << '[' << aString << ']' ])
]

{ #category : 'constants' }
SFTableNode class >> rowItemNames [
	"What a formula writes for each part of a table."

	^ {
		  (#all -> '#All').
		  (#data -> '#Data').
		  (#headers -> '#Headers').
		  (#totals -> '#Totals').
		  (#thisRow -> '#This Row') }
]

{ #category : 'instance creation' }
SFTableNode class >> table: aString content: content text: originalText [
	"The content is what is between the outer brackets."

	^ self new
		  setTable: aString text: originalText;
		  readContent: content trimBoth;
		  yourself
]

{ #category : 'private' }
SFTableNode >> addItem: aString after: aCharacter [

	| column |
	aString first == $# ifTrue: [
			| item |
			item := self class rowItemNames detect: [ :each | each value sameAs: aString ] ifNone: [
					        ^ SFSyntaxError new
						          formula: text;
						          position: 1;
						          signal: 'A table has no part ' , aString ].
			rowItems := rowItems copyWith: item key.
			^ self ].
	column := self withoutQuotes: aString.
	aCharacter == $:
		ifTrue: [ lastColumn := column ]
		ifFalse: [ firstColumn := column ]
]

{ #category : 'enumerating' }
SFTableNode >> areasIn: anEvaluation isNeeded: aBoolean do: aBlock [

	| area |
	area := self valueIn: anEvaluation.
	area sfType == #reference ifTrue: [ aBlock value: area value: aBoolean ]
]

{ #category : 'testing' }
SFTableNode >> canBeReference [

	^ true
]

{ #category : 'accessing' }
SFTableNode >> firstColumn [

	^ firstColumn
]

{ #category : 'testing' }
SFTableNode >> isOptionalVariable [

	^ true
]

{ #category : 'private' }
SFTableNode >> itemFrom: aStream [
	"What is before the next bracket that no quote protects. The quotes stay."

	^ String streamContents: [ :result |
			  | next |
			  [
				  next := aStream next.
				  next isNil or: [ next == $] ] ] whileFalse: [
					  result nextPut: next.
					  next == $' ifTrue: [ aStream next ifNotNil: [ :protected | result nextPut: protected ] ] ] ]
]

{ #category : 'accessing' }
SFTableNode >> lastColumn [

	^ lastColumn
]

{ #category : 'dependencies' }
SFTableNode >> mayAnswerArrayIn: anEvaluation [

	^ (rowItems includes: #thisRow) not or: [ lastColumn isNotNil or: [ firstColumn isNil ] ]
]

{ #category : 'private' }
SFTableNode >> readContent: aString [

	aString isEmpty ifTrue: [ ^ self ].
	aString first == $@ ifTrue: [
			rowItems := #( #thisRow ).
			^ self readContent: aString allButFirst trimBoth ].
	aString first == $[ ifFalse: [ ^ self addItem: aString after: nil ].
	self readItems: aString readStream
]

{ #category : 'private' }
SFTableNode >> readItems: aStream [
	"Read `[#Headers],[First]:[Last]`."

	| mark |
	[ aStream atEnd ] whileFalse: [
			aStream skipSeparators.
			aStream peek == $[
				ifTrue: [
						aStream next.
						self addItem: (self itemFrom: aStream) after: mark ]
				ifFalse: [
						mark := aStream next.
						mark == $: ifFalse: [ separator := mark ] ] ]
]

{ #category : 'accessing' }
SFTableNode >> rowItems [

	^ rowItems
]

{ #category : 'initialization' }
SFTableNode >> setTable: aString text: originalText [

	table := aString.
	text := originalText.
	rowItems := #(  )
]

{ #category : 'accessing' }
SFTableNode >> table [
	"The name, or nil for the table around the formula."

	^ table
]

{ #category : 'accessing' }
SFTableNode >> text [
	"The brackets and what is between them."

	^ text
]

{ #category : 'accessing' }
SFTableNode >> textIfSeparatedBy: aCharacter [
	"The original text, or nil when it has another character between its parts."

	^ (separator isNil or: [ separator == aCharacter ]) ifTrue: [ text ]
]

{ #category : 'accessing' }
SFTableNode >> textWithSeparator: aCharacter [
	"The brackets and what is between them, in the long form that files use."

	| items |
	items := OrderedCollection new.
	rowItems do: [ :item | items add: (self class rowItemNames detect: [ :each | each key == item ]) value ].
	firstColumn ifNotNil: [ items add: (self withQuotes: firstColumn) ].
	^ String streamContents: [ :stream |
			  stream nextPut: $[.
			  (items size = 1 and: [ lastColumn isNil ])
				  ifTrue: [ stream << items first ]
				  ifFalse: [
						  items
							  do: [ :item |
									  stream
										  nextPut: $[;
										  << item;
										  nextPut: $] ]
							  separatedBy: [ stream nextPut: aCharacter ].
						  lastColumn ifNotNil: [
								  stream
									  << ':[';
									  << (self withQuotes: lastColumn);
									  nextPut: $] ] ].
			  stream nextPut: $] ]
]

{ #category : 'evaluating' }
SFTableNode >> valueIn: anEvaluation [

	| found |
	found := table
		         ifNil: [ anEvaluation workbook tableAtRow: anEvaluation row column: anEvaluation column onSheet: anEvaluation sheet ]
		         ifNotNil: [ anEvaluation workbook tableNamed: table ].
	found ifNil: [
		^ SFError reference withDetail: (table ifNil: [ 'the formula is in no table' ] ifNotNil: [ 'there is no table ' , table ]) ].
	^ found
		  areaOfRows: rowItems
		  firstColumn: firstColumn
		  lastColumn: lastColumn
		  forRow: anEvaluation row
]

{ #category : 'accessing' }
SFTableNode >> variableName [
	"`[x]` among the parameters of a LAMBDA is a parameter that may stay without a value."

	^ (table isNil and: [ rowItems isEmpty and: [ lastColumn isNil ] ])
		  ifTrue: [ firstColumn ]
		  ifFalse: [ nil ]
]

{ #category : 'private' }
SFTableNode >> withQuotes: aString [

	^ String streamContents: [ :stream |
			  aString do: [ :character |
					  ('[]#''@' includes: character) ifTrue: [ stream nextPut: $' ].
					  stream nextPut: character ] ]
]

{ #category : 'private' }
SFTableNode >> withoutQuotes: aString [
	"The name of a column without the quotes that protect signs."

	| source |
	(aString includes: $') ifFalse: [ ^ aString ].
	source := aString readStream.
	^ String streamContents: [ :stream |
			  [ source atEnd ] whileFalse: [
					  | next |
					  next := source next.
					  stream nextPut: (next == $'
							   ifTrue: [ source next ifNil: [ $' ] ]
							   ifFalse: [ next ]) ] ]
]

{ #category : 'writing' }
SFTableNode >> writeOn: aWriter [

	aWriter writeTable: self
]
