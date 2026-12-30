"
I hold the functions on texts.

	SFLibrary default at: 'TEXTJOIN'
"
Class {
	#name : 'SFTextFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFTextFunctions class >> category [

	^ 'Text'
]

{ #category : 'functions' }
SFTextFunctions >> arrayText: array kind: kind [
	"The values of an array as one text. The kind 1 writes it as in a formula."

	<formula: 'ARRAYTOTEXT(array:matrix, kind:integer?=0)'>
	| rows |
	(#( 0 1 ) includes: kind) ifFalse: [ self failValue ].
	rows := array asSFArray asRows collect: [ :row | row collect: [ :each | self elementTextOf: each isStrict: kind = 1 ] ].
	^ kind = 0
		  ifTrue: [ ', ' join: (rows collect: [ :row | ', ' join: row ]) ]
		  ifFalse: [ String streamContents: [ :stream | stream << '{' << (';' join: (rows collect: [ :row | ',' join: row ])) << '}' ] ]
]

{ #category : 'functions' }
SFTextFunctions >> character: number [
	"The character with this number, from 1 to 255, in the character set Windows-1252."

	<formula: 'CHAR(number:integer)'>
	| code |
	(number between: 1 and: 255) ifFalse: [ self failValue ].
	code := (number between: 128 and: 159)
		        ifTrue: [ self upperCodes at: number - 127 ]
		        ifFalse: [ number ].
	^ (Character value: code) asString
]

{ #category : 'functions' }
SFTextFunctions >> checked: aString [
	"A cell holds up to 32767 characters."

	aString size > 32767 ifTrue: [ self failValue: 'the text is too long' ].
	^ aString
]

{ #category : 'functions' }
SFTextFunctions >> clean: text [
	"The text without the characters that control a printer: those with a number below 32."

	<formula: 'CLEAN(text:text)'>
	^ text reject: [ :character | self conventions isControlCharacter: character ]
]

{ #category : 'functions' }
SFTextFunctions >> code: text [
	"The number of the first character in the character set Windows-1252. 63, a question mark, when it has none."

	<formula: 'CODE(text:text)'>
	| code index |
	text isEmpty ifTrue: [ ^ self conventions codeOfNoCharacter ].
	code := text first codePoint.
	index := self upperCodes indexOf: code.
	index > 0 ifTrue: [ ^ index + 127 ].
	^ code < 256
		  ifTrue: [ code ]
		  ifFalse: [ 63 ]
]

{ #category : 'functions' }
SFTextFunctions >> concatenate: texts [
	"The texts behind each other."

	<formula: 'CONCATENATE(texts:text...)'>
	^ self checked: (String new join: texts)
]

{ #category : 'functions' }
SFTextFunctions >> concatenateAll: values [
	"The texts of all values, of areas too, behind each other."

	<formula: 'CONCAT(values:values...)'>
	^ self checked: (String new join: (values collect: [ :each | each sfTextIn: evaluation ]))
]

{ #category : 'functions' }
SFTextFunctions >> decimalPlaces: places [

	^ places > 0
		  ifTrue: [ '.' , (String new: places withAll: $0) ]
		  ifFalse: [ '' ]
]

{ #category : 'functions' }
SFTextFunctions >> does: text match: expression mode: mode [
	"Whether a part of the text is as the regular expression says. The mode 1 makes upper and lower case the same."

	<formula: 'REGEXTEST(text:text, expression:text, mode:integer?=0)'>
	^ ((self finderFor: expression mode: mode) placesIn: text) isNotEmpty
]

{ #category : 'functions' }
SFTextFunctions >> dollar: number places: places [
	"A number as an amount of dollars. A negative one is in parentheses."

	<formula: 'DOLLAR(number:number, places:integer?=2)'>
	| format |
	places > 127 ifTrue: [ self failValue ].
	format := '$#,##0' , (self decimalPlaces: places).
	^ (SFNumberFormat fromString:
		   (String streamContents: [ :stream | stream << format << ';' << (self conventions negativeCurrencyFormat: format) ]))
		  textOf: (self conventions round: number toPlaces: places)
		  calendar: self calendar
]

{ #category : 'private' }
SFTextFunctions >> elementTextOf: aValue isStrict: aBoolean [
	"An error in an array stays readable."

	^ aValue sfType == #error
		  ifTrue: [ aValue code ]
		  ifFalse: [ self textOf: aValue isStrict: aBoolean ]
]

{ #category : 'functions' }
SFTextFunctions >> encode: text [
	"The text as a part of an address on the web."

	<formula: 'ENCODEURL(text:text)'>
	^ String streamContents: [ :stream |
			  text utf8Encoded do: [ :byte |
					  | character |
					  character := Character value: byte.
					  (byte < 128 and: [ character isAlphaNumeric or: [ self conventions signsInAddresses includes: character ] ])
						  ifTrue: [ stream nextPut: character ]
						  ifFalse: [
								  stream
									  nextPut: $%;
									  << (byte printPaddedWith: $0 to: 2 base: 16) ] ] ]
]

{ #category : 'functions' }
SFTextFunctions >> extractFrom: text expression: expression kind: kind mode: mode [
	"The part of the text that a regular expression describes. The kind 1 gives all parts, and 2 the groups of the first part."

	<formula: 'REGEXEXTRACT(text:text, expression:text, kind:integer?=0, mode:integer?=0) -> array'>
	| finder places groups |
	(kind between: 0 and: 2) ifFalse: [ self failValue ].
	finder := self finderFor: expression mode: mode.
	places := finder placesIn: text.
	places isEmpty ifTrue: [ self failNotAvailable ].
	kind = 0 ifTrue: [ ^ finder group: 0 of: places first in: text ].
	kind = 1 ifTrue: [
		^ SFArray rows: places size columns: 1 contents: (places collect: [ :each | finder group: 0 of: each in: text ] as: Array) ].
	groups := finder groupsOf: places first in: text.
	groups isEmpty ifTrue: [ self failValue ].
	^ SFArray rows: 1 columns: groups size contents: groups asArray
]

{ #category : 'functions' }
SFTextFunctions >> find: part in: text from: start [
	"The place of a text in another one. Upper and lower case are different."

	<formula: 'FIND(part:text, text:text, start:integer?=1)'>
	| found |
	(start between: 1 and: text size + 1) ifFalse: [ self failValue ].
	part isEmpty ifTrue: [ ^ start ].
	found := text indexOfSubCollection: part startingAt: start.
	found = 0 ifTrue: [ self failValue ].
	^ found
]

{ #category : 'functions' }
SFTextFunctions >> finderFor: expression mode: mode [

	(#( 0 1 ) includes: mode) ifFalse: [ self failValue ].
	^ (SFRegularExpression from: expression ignoringCase: mode = 1) ifNil: [ self failValue: 'the regular expression is wrong' ]
]

{ #category : 'functions' }
SFTextFunctions >> fixed: number places: places noCommas: noCommas [
	"A number as a text with so many places after the point, and commas between the thousands."

	<formula: 'FIXED(number:number, places:integer?=2, noCommas:logical?=FALSE)'>
	places > 127 ifTrue: [ self failValue ].
	^ (SFNumberFormat fromString: (noCommas
			    ifTrue: [ '0' ]
			    ifFalse: [ '#,##0' ]) , (self decimalPlaces: places))
		  textOf: (self conventions round: number toPlaces: places)
		  calendar: self calendar
]

{ #category : 'functions' }
SFTextFunctions >> is: first exactly: second [
	"Whether two texts are the same, with the same upper and lower case."

	<formula: 'EXACT(first:text, second:text)'>
	^ first = second
]

{ #category : 'functions' }
SFTextFunctions >> join: delimiters ignoreEmpty: ignoreEmpty values: values [
	"The texts of all values with a delimiter between them. Several delimiters take turns."

	<formula: 'TEXTJOIN(delimiters:raw, ignoreEmpty:logical?=TRUE, values:raw...)'>
	| texts signs |
	signs := self textsOf: delimiters.
	texts := OrderedCollection new.
	values do: [ :value | (self textsOf: value) do: [ :text | (ignoreEmpty and: [ text isEmpty ]) ifFalse: [ texts add: text ] ] ].
	^ self checked: (String streamContents: [ :stream |
				   texts withIndexDo: [ :text :index |
						   index > 1 ifTrue: [ stream << (signs at: index - 2 \\ signs size + 1) ].
						   stream << text ] ])
]

{ #category : 'functions' }
SFTextFunctions >> left: text count: count [
	"The first characters."

	<formula: 'LEFT(text:text, count:integer=1)'>
	count < 0 ifTrue: [ self failValue ].
	^ text first: (count min: text size)
]

{ #category : 'functions' }
SFTextFunctions >> length: text [
	"How many characters the text has."

	<formula: 'LEN(text:text)'>
	^ text size
]

{ #category : 'functions' }
SFTextFunctions >> lowercase: text [
	"All letters in lower case."

	<formula: 'LOWER(text:text)'>
	^ text asLowercase
]

{ #category : 'functions' }
SFTextFunctions >> middle: text from: start count: count [
	"Some characters from a place on. The first place is 1."

	<formula: 'MID(text:text, start:integer, count:integer)'>
	(start < 1 or: [ count < 0 ]) ifTrue: [ self failValue ].
	^ start > text size
		  ifTrue: [ '' ]
		  ifFalse: [ text copyFrom: start to: (start + count - 1 min: text size) ]
]

{ #category : 'functions' }
SFTextFunctions >> number: text decimal: decimal group: group [
	"The number that a text stands for, with your own signs for the point and between the thousands."

	<formula: 'NUMBERVALUE(text:text, decimal:text?=".", group:text?=",")'>
	| sign separators point whole rest percents number |
	(decimal isEmpty or: [ decimal size > 1 and: [ self conventions acceptsLongSeparators not ] ]) ifTrue: [ self failValue ].
	sign := decimal first.
	separators := group isEmpty
		              ifTrue: [ '' ]
		              ifFalse: [
				              self conventions acceptsLongSeparators
					              ifTrue: [ group first: 1 ]
					              ifFalse: [ group ] ].
	(separators includes: sign) ifTrue: [ self failValue ].
	whole := text reject: [ :each | each isSeparator ].
	whole isEmpty ifTrue: [ ^ 0.0 ].
	percents := whole size - (whole findLast: [ :each | each ~= $% ]).
	whole := whole allButLast: percents.
	point := whole indexOf: sign ifAbsent: [ whole size + 1 ].
	rest := whole allButFirst: (point min: whole size).
	(rest anySatisfy: [ :each | (separators includes: each) or: [ each = sign ] ]) ifTrue: [ self failValue ].
	whole := (whole first: point - 1) reject: [ :each | separators includes: each ].
	number := (SFTextNumberReader calendar: self calendar) plainNumberFrom: (rest isEmpty
			           ifTrue: [ whole ]
			           ifFalse: [ String streamContents: [ :stream | stream << whole << '.' << rest ] ]).
	^ (number ifNil: [ self failValue ]) / (100.0 raisedTo: percents)
]

{ #category : 'functions' }
SFTextFunctions >> part: text delimiters: delimiters instance: instance mode: mode end: matchEnd otherwise: otherwise do: aBlock [
	"The block gets the start and the end of the delimiter that is asked for."

	| signs found index place |
	instance = 0 ifTrue: [ self failValue ].
	(#( 0 1 ) includes: mode) ifFalse: [ self failValue ].
	signs := self textsOf: delimiters.
	(signs anySatisfy: [ :each | each isEmpty ])
		ifTrue: [
				found := OrderedCollection with: (instance > 0
						          ifTrue: [ 1 @ 0 ]
						          ifFalse: [ text size + 1 @ text size ]) ]
		ifFalse: [
				found := self partsAround: signs in: text ignoringCase: mode = 1.
				matchEnd = 1 ifTrue: [
						instance > 0
							ifTrue: [ found add: text size + 1 @ text size ]
							ifFalse: [ found addFirst: 1 @ 0 ] ] ].
	index := instance > 0
		         ifTrue: [ instance ]
		         ifFalse: [ found size + instance + 1 ].
	place := found at: index ifAbsent: [
			         ^ (otherwise isNil or: [ otherwise isMissing ])
				           ifTrue: [ self failNotAvailable ]
				           ifFalse: [ otherwise scalar ] ].
	^ aBlock value: place x value: place y
]

{ #category : 'functions' }
SFTextFunctions >> partsAround: delimiters in: aString ignoringCase: aBoolean [
	"The start and the end of each delimiter in the text."

	| found position place |
	found := OrderedCollection new.
	position := 1.
	[
		position <= aString size and: [
				(place := self
					          placesOf: delimiters
					          in: aString
					          from: position
					          ignoringCase: aBoolean) isNotNil ] ] whileTrue: [
			found add: place first @ (place first + place second - 1).
			position := place first + (place second max: 1) ].
	^ found
]

{ #category : 'functions' }
SFTextFunctions >> placesOf: delimiters in: aString from: start ignoringCase: aBoolean [
	"The first place of any of the delimiters, with its size, or nil. Of two at the same place, the longer one."

	| best |
	delimiters do: [ :delimiter |
			| found |
			found := delimiter isEmpty
				         ifTrue: [ start ]
				         ifFalse: [
						         aBoolean
							         ifTrue: [ aString asLowercase indexOfSubCollection: delimiter asLowercase startingAt: start ]
							         ifFalse: [ aString indexOfSubCollection: delimiter startingAt: start ] ].
			(found > 0 and: [ best isNil or: [ found < best first or: [ found = best first and: [ delimiter size > best second ] ] ] ])
				ifTrue: [
						best := {
							        found.
							        delimiter size } ] ].
	^ best
]

{ #category : 'functions' }
SFTextFunctions >> proper: text [
	"The first letter of each word in upper case, and the others in lower case."

	<formula: 'PROPER(text:text)'>
	| isInWord |
	isInWord := false.
	^ text collect: [ :character |
			  | written |
			  written := isInWord
				             ifTrue: [ character asLowercase ]
				             ifFalse: [ character asUppercase ].
			  isInWord := character isLetter.
			  written ]
]

{ #category : 'functions' }
SFTextFunctions >> repeat: text count: count [
	"The text so many times."

	<formula: 'REPT(text:text, count:integer)'>
	count < 0 ifTrue: [ self failValue ].
	text size * count > 32767 ifTrue: [ self failValue: 'the text is too long' ].
	^ String streamContents: [ :stream | count timesRepeat: [ stream << text ] ]
]

{ #category : 'functions' }
SFTextFunctions >> replace: text from: start count: count with: new [
	"Put another text in the place of some characters."

	<formula: 'REPLACE(text:text, start:integer, count:integer, new:text)'>
	| first |
	(start < 1 or: [ count < 0 ]) ifTrue: [ self failValue ].
	first := start - 1 min: text size.
	^ self checked: (text first: first) , new , (text allButFirst: (first + count min: text size))
]

{ #category : 'functions' }
SFTextFunctions >> replaceIn: text expression: expression with: replacement occurrence: occurrence mode: mode [
	"The text with the parts that a regular expression describes replaced: all of them, or only the n-th. A negative number counts from the end."

	<formula: 'REGEXREPLACE(text:text, expression:text, replacement:text, occurrence:integer?=0, mode:integer?=0)'>
	| finder places index |
	finder := self finderFor: expression mode: mode.
	places := finder placesIn: text.
	occurrence = 0 ifFalse: [
			index := occurrence > 0
				         ifTrue: [ occurrence ]
				         ifFalse: [ places size + occurrence + 1 ].
			places := (index between: 1 and: places size)
				          ifTrue: [ { (places at: index) } ]
				          ifFalse: [ #(  ) ] ].
	^ finder replace: places in: text with: replacement
]

{ #category : 'functions' }
SFTextFunctions >> right: text count: count [
	"The last characters."

	<formula: 'RIGHT(text:text, count:integer=1)'>
	count < 0 ifTrue: [ self failValue ].
	^ text last: (count min: text size)
]

{ #category : 'functions' }
SFTextFunctions >> search: part in: text from: start [
	"The place of a text in another one. Upper and lower case are the same, and `*` and `?` stand for other characters."

	<formula: 'SEARCH(part:text, text:text, start:integer?=1)'>
	| found |
	(start between: 1 and: text size + 1) ifFalse: [ self failValue ].
	part isEmpty ifTrue: [ ^ start ].
	found := (self conventions patternFrom: part) indexIn: text from: start.
	found = 0 ifTrue: [ self failValue ].
	^ found
]

{ #category : 'functions' }
SFTextFunctions >> signsFrom: aValue [

	| signs |
	aValue ifNil: [ ^ nil ].
	signs := self textsOf: aValue.
	(signs anySatisfy: [ :each | each isEmpty ]) ifTrue: [ self failValue ].
	^ signs
]

{ #category : 'functions' }
SFTextFunctions >> split: aString at: delimiters ignoreEmpty: ignoreEmpty mode: mode [

	| parts position |
	delimiters ifNil: [ ^ OrderedCollection with: aString ].
	parts := OrderedCollection new.
	position := 1.
	(self partsAround: delimiters in: aString ignoringCase: mode = 1) do: [ :place |
			parts add: (aString copyFrom: position to: place x - 1).
			position := place y + 1 ].
	parts add: (aString allButFirst: position - 1).
	^ ignoreEmpty
		  ifTrue: [ parts reject: [ :each | each isEmpty ] ]
		  ifFalse: [ parts ]
]

{ #category : 'functions' }
SFTextFunctions >> split: text columns: columnDelimiter rows: rowDelimiter ignoreEmpty: ignoreEmpty mode: mode pad: pad [
	"Cut a text into columns, and into rows. Missing places are #N/A, or another value."

	<formula:
	'TEXTSPLIT(text:text, columnDelimiter:raw?, rowDelimiter:raw?, ignoreEmpty:logical?=FALSE, mode:integer?=0, pad:any?) -> array'>
	| columnSigns rowSigns rows count filling |
	(#( 0 1 ) includes: mode) ifFalse: [ self failValue ].
	columnSigns := self signsFrom: columnDelimiter.
	rowSigns := self signsFrom: rowDelimiter.
	(columnSigns isNil and: [ rowSigns isNil ]) ifTrue: [ self failValue ].
	text isEmpty ifTrue: [ self failCalculation: 'there is no text' ].
	filling := pad ifNil: [ SFError notAvailable ].
	rows := (self
		         split: text
		         at: rowSigns
		         ignoreEmpty: ignoreEmpty
		         mode: mode) collect: [ :row |
			        self
				        split: row
				        at: columnSigns
				        ignoreEmpty: ignoreEmpty
				        mode: mode ].
	count := rows inject: 0 into: [ :most :row | most max: row size ].
	(rows isEmpty or: [ count = 0 ]) ifTrue: [ self failCalculation: 'there is no text' ].
	^ SFArray withRows: (rows collect: [ :row | row asArray , (Array new: count - row size withAll: filling) ] as: Array)
]

{ #category : 'functions' }
SFTextFunctions >> substitute: text old: old new: new instance: instance [
	"Put a text in the place of another one, everywhere or only where it comes for the n-th time."

	<formula: 'SUBSTITUTE(text:text, old:text, new:text, instance:integer?)'>
	| count position |
	(instance isNotNil and: [ instance < 1 ]) ifTrue: [ self failValue ].
	old isEmpty ifTrue: [ ^ text ].
	count := 0.
	position := 1.
	^ self checked: (String streamContents: [ :stream |
				   | found |
				   [ (found := text indexOfSubCollection: old startingAt: position) > 0 ] whileTrue: [
						   count := count + 1.
						   stream << (text copyFrom: position to: found - 1) << ((instance isNil or: [ instance = count ])
							    ifTrue: [ new ]
							    ifFalse: [ old ]).
						   position := found + old size ].
				   stream << (text allButFirst: position - 1) ])
]

{ #category : 'functions' }
SFTextFunctions >> text: value format: format [
	"A number as a text, with a format such as `0.00` or `yyyy-mm-dd`."

	<formula: 'TEXT(value:value, format:text)'>
	| number pattern |
	pattern := SFNumberFormat new setText: format sectionClass: self conventions numberFormatSectionClass.
	(value sfType == #logical and: [ self conventions logicalsAreNumbers not ]) ifTrue: [
		^ pattern textOfString: (value sfTextIn: evaluation) ].
	number := value isString
		          ifTrue: [ self conventions numberFromText: value ]
		          ifFalse: [ value sfNumberIn: evaluation ].
	^ number ifNil: [ pattern textOfString: value ] ifNotNil: [ pattern textOf: number calendar: self calendar ]
]

{ #category : 'functions' }
SFTextFunctions >> text: value kind: kind [
	"A value as a text. The kind 1 writes it as in a formula, with quotes around texts."

	<formula: 'VALUETOTEXT(value:any, kind:integer?=0)'>
	(#( 0 1 ) includes: kind) ifFalse: [ self failValue ].
	^ self textOf: value isStrict: kind = 1
]

{ #category : 'functions' }
SFTextFunctions >> textAfter: text delimiter: delimiter instance: instance mode: mode end: matchEnd otherwise: otherwise [
	"What stands after a delimiter. A negative instance counts from the end. The mode 1 makes upper and lower case the same."

	<formula: 'TEXTAFTER(text:text, delimiter:raw, instance:integer?=1, mode:integer?=0, matchEnd:integer?=0, otherwise:lazy?)'>
	^ self
		  part: text
		  delimiters: delimiter
		  instance: instance
		  mode: mode
		  end: matchEnd
		  otherwise: otherwise
		  do: [ :start :end | text allButFirst: end ]
]

{ #category : 'functions' }
SFTextFunctions >> textBefore: text delimiter: delimiter instance: instance mode: mode end: matchEnd otherwise: otherwise [
	"What stands before a delimiter. A negative instance counts from the end. The mode 1 makes upper and lower case the same."

	<formula: 'TEXTBEFORE(text:text, delimiter:raw, instance:integer?=1, mode:integer?=0, matchEnd:integer?=0, otherwise:lazy?)'>
	^ self
		  part: text
		  delimiters: delimiter
		  instance: instance
		  mode: mode
		  end: matchEnd
		  otherwise: otherwise
		  do: [ :start :end | text first: start - 1 ]
]

{ #category : 'functions' }
SFTextFunctions >> textIn: value [
	"The value when it is a text, and an empty text otherwise. Of an area it is the first cell."

	<formula: 'T(value:raw)'>
	^ self mapFirstOf: value do: [ :each |
			  each sfType == #error ifTrue: [ each signal ].
			  each isString
				  ifTrue: [ each ]
				  ifFalse: [ '' ] ]
]

{ #category : 'private' }
SFTextFunctions >> textOf: aValue isStrict: aBoolean [
	"A logical value is TRUE or FALSE here also where it is a number elsewhere."

	| type |
	type := aValue sfType.
	type == #error ifTrue: [ ^ self conventions textFromError: aValue ].
	type == #logical ifTrue: [ ^ aValue asString asUppercase ].
	(aBoolean and: [ type == #text ]) ifTrue: [
		^ String streamContents: [ :stream | stream << '"' << (aValue copyReplaceAll: '"' with: '""') << '"' ] ].
	^ aValue sfTextIn: evaluation
]

{ #category : 'functions' }
SFTextFunctions >> textsOf: aValue [
	"The texts of all places of a value, along the rows, the empty ones too."

	| texts type |
	type := aValue sfType.
	type == #array ifTrue: [ ^ aValue contents collect: [ :each | each sfTextIn: evaluation ] ].
	type == #reference ifFalse: [
			^ { (aValue == SFArgument missing
				   ifTrue: [ '' ]
				   ifFalse: [ aValue sfTextIn: evaluation ]) } ].
	texts := OrderedCollection new.
	aValue areas do: [ :area |
			area demand.
			1 to: area usedRows do: [ :row |
			1 to: area usedColumns do: [ :column | texts add: ((area atRow: row column: column) sfTextIn: evaluation) ] ] ].
	^ texts
]

{ #category : 'functions' }
SFTextFunctions >> trim: text [
	"The text without spaces at its ends, and with single spaces between the words."

	<formula: 'TRIM(text:text)'>
	^ $  join: (text substrings: ' ') asArray
]

{ #category : 'functions' }
SFTextFunctions >> unicode: text [
	"The number of the first character in Unicode."

	<formula: 'UNICODE(text:text)'>
	text isEmpty ifTrue: [ self failValue ].
	^ text first codePoint
]

{ #category : 'functions' }
SFTextFunctions >> unicodeCharacter: number [
	"The character with this number in Unicode."

	<formula: 'UNICHAR(number:integer)'>
	((number between: 1 and: 16r10FFFF) and: [ (number between: 16rD800 and: 16rDFFF) not ]) ifFalse: [ self failValue ].
	^ (Character value: number) asString
]

{ #category : 'functions' }
SFTextFunctions >> upperCodes [
	"The code points of the characters 128 to 159 of Windows-1252."

	^ #( 16r20AC 16r81 16r201A 16r0192 16r201E 16r2026 16r2020 16r2021 16r02C6 16r2030 16r0160 16r2039 16r0152 16r8D 16r017D 16r8F
	     16r90 16r2018 16r2019 16r201C 16r201D 16r2022 16r2013 16r2014 16r02DC 16r2122 16r0161 16r203A 16r0153 16r9D 16r017E 16r0178 )
]

{ #category : 'functions' }
SFTextFunctions >> uppercase: text [
	"All letters in upper case."

	<formula: 'UPPER(text:text)'>
	^ text asUppercase
]

{ #category : 'functions' }
SFTextFunctions >> value: value [
	"The number that a text stands for."

	<formula: 'VALUE(value:value)'>
	value isString ifFalse: [
			(value sfType == #logical and: [ self conventions logicalsAreNumbers not ]) ifTrue: [ self failValue ].
			^ value sfNumberIn: evaluation ].
	^ (self conventions numberReader numberFrom: value) ifNil: [ self failValue ]
]
