"
I hold the functions for texts whose characters take one or two bytes: Japanese texts, and the functions that count bytes. BAHTTEXT is here too.

	SFLibrary default at: 'LENB'
"
Class {
	#name : 'SFWideTextFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFWideTextFunctions class >> category [

	^ 'Text counted in bytes'
]

{ #category : 'functions' }
SFWideTextFunctions >> baht: number [
	"The number as words in Thai, as an amount of baht and satang."

	<formula: 'BAHTTEXT(number:number)'>
	| satang |
	satang := (self conventions round: number abs * 100 toPlaces: 0) asInteger.
	^ String streamContents: [ :stream |
			  | baht rest |
			  baht := satang // 100.
			  rest := satang \\ 100.
			  (number < 0 and: [ satang > 0 ]) ifTrue: [ self write: #[ 37 26 ] on: stream ].
			  (baht > 0 or: [ rest = 0 ]) ifTrue: [
					  self writeThai: baht on: stream.
					  self write: #[ 26 50 23 ] on: stream ].
			  rest = 0
				  ifTrue: [ self write: #[ 22 73 39 25 ] on: stream ]
				  ifFalse: [
						  self writeThai: rest on: stream.
						  self write: #[ 42 21 50 7 4 76 ] on: stream ] ]
]

{ #category : 'functions' }
SFWideTextFunctions >> bytesOf: aString [
	"One place for each byte: the character, and nil for the second byte of a character."

	| bytes |
	bytes := OrderedCollection new: aString size * 2.
	aString do: [ :character |
			bytes add: character.
			(self conventions isWide: character) ifTrue: [ bytes add: nil ] ].
	^ bytes
]

{ #category : 'functions' }
SFWideTextFunctions >> find: part in: text from: start [
	"The place of a text in another one, counted in bytes. Upper and lower case are different."

	<formula: 'FINDB(part:text, text:text, start:integer?=1)'>
	^ self
		  place: part
		  in: text
		  from: start
		  calling: 'FIND'
]

{ #category : 'functions' }
SFWideTextFunctions >> isWhole: index in: bytes [

	| character |
	character := bytes at: index.
	character ifNil: [ ^ false ].
	^ (self conventions isWide: character) not or: [ index < bytes size and: [ (bytes at: index + 1) isNil ] ]
]

{ #category : 'functions' }
SFWideTextFunctions >> left: text count: count [
	"The characters in the first bytes."

	<formula: 'LEFTB(text:text, count:integer=1)'>
	| bytes |
	count < 0 ifTrue: [ self failValue ].
	bytes := self bytesOf: text.
	^ self textFrom: (bytes first: (count min: bytes size))
]

{ #category : 'functions' }
SFWideTextFunctions >> length: text [
	"How many bytes the text has."

	<formula: 'LENB(text:text)'>
	^ (self bytesOf: text) size
]

{ #category : 'functions' }
SFWideTextFunctions >> letter: code withMark: mark [
	"The letter that takes the place of a letter and the sound mark after it, or nil."

	| canBeVoiced isHa |
	isHa := #( 16r30CF 16r30D2 16r30D5 16r30D8 16r30DB ) includes: code.
	mark = 16rFF9F ifTrue: [
			^ isHa
				  ifTrue: [ code + 2 ]
				  ifFalse: [ nil ] ].
	mark = 16rFF9E ifFalse: [ ^ nil ].
	canBeVoiced := isHa or: [ (code between: 16r30AB and: 16r30C8) and: [ self letters includes: code ] ].
	^ canBeVoiced
		  ifTrue: [ code + 1 ]
		  ifFalse: [ nil ]
]

{ #category : 'functions' }
SFWideTextFunctions >> letters [
	"The Japanese letters of double width for the ones of single width, from the code point FF61 on."

	^ #( 16r3002 16r300C 16r300D 16r3001 16r30FB 16r30F2 16r30A1 16r30A3 16r30A5 16r30A7 16r30A9 16r30E3 16r30E5 16r30E7 16r30C3
	     16r30FC 16r30A2 16r30A4 16r30A6 16r30A8 16r30AA 16r30AB 16r30AD 16r30AF 16r30B1 16r30B3 16r30B5 16r30B7 16r30B9 16r30BB
	     16r30BD 16r30BF 16r30C1 16r30C4 16r30C6 16r30C8 16r30CA 16r30CB 16r30CC 16r30CD 16r30CE 16r30CF 16r30D2 16r30D5 16r30D8
	     16r30DB 16r30DE 16r30DF 16r30E0 16r30E1 16r30E2 16r30E4 16r30E6 16r30E8 16r30E9 16r30EA 16r30EB 16r30EC 16r30ED 16r30EF
	     16r30F3 16r309B 16r309C )
]

{ #category : 'functions' }
SFWideTextFunctions >> middle: text from: start count: count [
	"The characters in some bytes from a place on."

	<formula: 'MIDB(text:text, start:integer, count:integer)'>
	| bytes |
	(start < 1 or: [ count < 0 ]) ifTrue: [ self failValue ].
	bytes := self bytesOf: text.
	^ start > bytes size
		  ifTrue: [ '' ]
		  ifFalse: [ self textFrom: (bytes copyFrom: start to: (start + count - 1 min: bytes size)) ]
]

{ #category : 'functions' }
SFWideTextFunctions >> narrow: text [
	"The Japanese letters and the Latin signs of double width as letters and signs of single width."

	<formula: 'ASC(text:text)'>
	^ String streamContents: [ :stream | text do: [ :character | self writeNarrow: character codePoint on: stream ] ]
]

{ #category : 'functions' }
SFWideTextFunctions >> phonetic: reference [
	"The text of the cell. A sheet has no reading for it here."

	<formula: 'PHONETIC(reference:reference)'>
	^ (reference sfAtRow: 1 column: 1) sfTextIn: evaluation
]

{ #category : 'functions' }
SFWideTextFunctions >> place: part in: text from: start calling: aName [

	| bytes first found |
	bytes := self bytesOf: text.
	(start between: 1 and: bytes size + 1) ifFalse: [ self failValue ].
	first := ((bytes first: start - 1) count: [ :each | each isNotNil ]) + 1.
	found := (self call: aName with: {
			          part.
			          text.
			          first asFloat }) asInteger.
	^ (self bytesOf: (text first: found - 1)) size + 1
]

{ #category : 'functions' }
SFWideTextFunctions >> replace: text from: start count: count with: new [
	"Put another text in the place of some bytes."

	<formula: 'REPLACEB(text:text, start:integer, count:integer, new:text)'>
	| bytes first |
	(start < 1 or: [ count < 0 ]) ifTrue: [ self failValue ].
	bytes := self bytesOf: text.
	first := start - 1 min: bytes size.
	^ (self textFrom: (bytes first: first)) , new , (self textFrom: (bytes allButFirst: (first + count min: bytes size)))
]

{ #category : 'functions' }
SFWideTextFunctions >> right: text count: count [
	"The characters in the last bytes."

	<formula: 'RIGHTB(text:text, count:integer=1)'>
	| bytes |
	count < 0 ifTrue: [ self failValue ].
	bytes := self bytesOf: text.
	^ self textFrom: (bytes last: (count min: bytes size))
]

{ #category : 'functions' }
SFWideTextFunctions >> search: part in: text from: start [
	"The place of a text in another one, counted in bytes. Upper and lower case are the same, and `*` and `?` stand for other characters."

	<formula: 'SEARCHB(part:text, text:text, start:integer?=1)'>
	^ self
		  place: part
		  in: text
		  from: start
		  calling: 'SEARCH'
]

{ #category : 'functions' }
SFWideTextFunctions >> textFrom: bytes [
	"A half of a character becomes a space."

	^ String streamContents: [ :stream |
			  bytes withIndexDo: [ :each :index |
					  each ifNil: [ (index = 1 or: [ (self isWhole: index - 1 in: bytes) not ]) ifTrue: [ stream space ] ] ifNotNil: [
							  stream nextPut: ((self isWhole: index in: bytes)
									   ifTrue: [ each ]
									   ifFalse: [ $  ]) ] ] ]
]

{ #category : 'functions' }
SFWideTextFunctions >> wide: text [
	"The Japanese letters and the Latin signs of single width as letters and signs of double width."

	<formula: 'DBCS(text:text)'>
	<formula: 'JIS(text:text)'>
	| letters index |
	letters := self letters.
	index := 1.
	^ String streamContents: [ :stream |
			  [ index <= text size ] whileTrue: [
					  | code next place voiced |
					  code := (text at: index) codePoint.
					  next := (text at: index + 1 ifAbsent: [ $  ]) codePoint.
					  index := index + 1.
					  place := code - 16rFF60.
					  (place between: 1 and: letters size)
						  ifFalse: [ stream nextPut: (Character value: (self wideCodeOf: code)) ]
						  ifTrue: [
								  voiced := self letter: (letters at: place) withMark: next.
								  voiced ifNotNil: [ index := index + 1 ].
								  stream nextPut: (Character value: (voiced ifNil: [ letters at: place ])) ] ] ]
]

{ #category : 'functions' }
SFWideTextFunctions >> wideCodeOf: code [

	| index |
	code = 32 ifTrue: [ ^ 16r3000 ].
	index := #( 16r22 16r27 16r60 16r5C ) indexOf: code.
	index > 0 ifTrue: [ ^ #( 16r201D 16r2019 16r2018 16rFFE5 ) at: index ].
	^ (code between: 33 and: 126)
		  ifTrue: [ code + 16rFEE0 ]
		  ifFalse: [ code ]
]

{ #category : 'functions' }
SFWideTextFunctions >> wordFor: digit unit: unit hasMore: hasMore [
	"One ten is only the word for ten, two tens have a word of their own, and so has a one at the end."

	(unit = 10 and: [ digit = 1 ]) ifTrue: [ ^ #[  ] ].
	(unit = 10 and: [ digit = 2 ]) ifTrue: [ ^ #[ 34 53 72 ] ].
	(unit = 1 and: [ digit = 1 and: [ hasMore ] ]) ifTrue: [ ^ #[ 64 45 71 20 ] ].
	^ #( #[ 43 25 54 72 7 ] #[ 42 45 7 ] #[ 42 50 33 ] #[ 42 53 72 ] #[ 43 73 50 ] #[ 43 1 ] #[ 64 8 71 20 ] #[ 65 27 20 ]
	     #[ 64 1 73 50 ] ) at: digit
]

{ #category : 'functions' }
SFWideTextFunctions >> write: offsets on: aStream [
	"Write Thai letters, from their places after the code point 0E00."

	offsets do: [ :each | aStream nextPut: (Character value: 16r0E00 + each) ]
]

{ #category : 'functions' }
SFWideTextFunctions >> writeNarrow: code on: aStream [

	| index |
	index := #( 16r3000 16r201D 16r2019 16r2018 16rFFE5 ) indexOf: code.
	index > 0 ifTrue: [ ^ aStream nextPut: (Character value: (#( 16r20 16r22 16r27 16r60 16r5C ) at: index)) ].
	(code between: 16rFF01 and: 16rFF5E) ifTrue: [ ^ aStream nextPut: (Character value: code - 16rFEE0) ].
	index := self letters indexOf: code.
	index > 0 ifTrue: [ ^ aStream nextPut: (Character value: index + 16rFF60) ].
	#( 1 16rFF9E 2 16rFF9F ) pairsDo: [ :distance :mark |
			(self letter: code - distance withMark: mark) = code ifTrue: [
					^ aStream
						  nextPut: (Character value: (self letters indexOf: code - distance) + 16rFF60);
						  nextPut: (Character value: mark) ] ].
	aStream nextPut: (Character value: code)
]

{ #category : 'functions' }
SFWideTextFunctions >> writeThai: number on: aStream [
	"Write a whole number in Thai words. The words for the digits start again after a million."

	| rest hasMore |
	number = 0 ifTrue: [ ^ self write: #[ 40 57 25 34 76 ] on: aStream ].
	number >= 1000000 ifTrue: [
			self writeThai: number // 1000000 on: aStream.
			self write: #[ 37 73 50 25 ] on: aStream ].
	rest := number \\ 1000000.
	hasMore := number > 10.
	#( 100000 10000 1000 100 10 1 )
		with: #( #[ 65 42 25 ] #[ 43 33 55 72 25 ] #[ 30 49 25 ] #[ 35 73 45 34 ] #[ 42 52 26 ] #[  ] )
		do: [ :unit :word |
				| digit |
				digit := rest // unit.
				rest := rest \\ unit.
				digit > 0 ifTrue: [
						self write: (self wordFor: digit unit: unit hasMore: hasMore) on: aStream.
						self write: word on: aStream ] ]
]
