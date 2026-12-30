"
I am a part of a number format, for one kind of value. I keep the format as tokens, each an association of a kind with a text:

- `#digit` with `0`, `#` or `?`, `#point`, `#comma`, `#percent`, `#slash`;
- `#exponent` with its letter and sign, `#denominator` with a fixed divisor;
- `#date` with letters such as `yyyy`, `#elapsed` with the letters of `[hh]`, `#fraction` with the zeros after the seconds, `#half` with `AM/PM`;
- `#text` for `@`, `#general`, and `#literal` for all other text.

```smalltalk
(SFNumberFormatSection fromString: '0.0%') textOf: 0.285 isNegative: false calendar: SFCalendar from1900.	""'28.5%'""
```
"
Class {
	#name : 'SFNumberFormatSection',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'condition',
		'limit'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFNumberFormatSection class >> fromString: aString [

	^ self new
		read: aString;
		yourself
]

{ #category : 'writing' }
SFNumberFormatSection >> accepts: aNumber [
	"Whether the number fulfils my condition."

	condition = '<' ifTrue: [ ^ aNumber < limit ].
	condition = '<=' ifTrue: [ ^ aNumber <= limit ].
	condition = '>' ifTrue: [ ^ aNumber > limit ].
	condition = '>=' ifTrue: [ ^ aNumber >= limit ].
	condition = '<>' ifTrue: [ ^ aNumber ~= limit ].
	^ aNumber = limit
]

{ #category : 'reading' }
SFNumberFormatSection >> add: aSymbol text: aString [

	tokens add: aSymbol -> aString
]

{ #category : 'writing' }
SFNumberFormatSection >> blankPlaces: field [

	^ String new: (field sum: [ :token | token value size ]) withAll: self digitSpace
]

{ #category : 'writing' }
SFNumberFormatSection >> dayNames [

	^ #( 'Sunday' 'Monday' 'Tuesday' 'Wednesday' 'Thursday' 'Friday' 'Saturday' )
]

{ #category : 'writing' }
SFNumberFormatSection >> decimalPlaces [

	^ (self pointIndex to: tokens size) count: [ :index | (tokens at: index) key == #digit ]
]

{ #category : 'writing' }
SFNumberFormatSection >> decimalText: digits from: start [

	| index needed |
	index := 0.
	"The places # at the end show no zeros."
	needed := digits findLast: [ :each | each ~= $0 ].
	^ String streamContents: [ :stream |
			  start to: tokens size do: [ :place |
					  | token |
					  token := tokens at: place.
					  token key == #digit
						  ifTrue: [
								  index := index + 1.
								  (token value = '0' or: [ index <= needed ])
									  ifTrue: [ stream nextPut: (digits at: index) ]
									  ifFalse: [ token value = '?' ifTrue: [ stream nextPut: self digitSpace ] ] ]
						  ifFalse: [ token key == #comma ifFalse: [ stream << token value ] ] ] ]
]

{ #category : 'writing' }
SFNumberFormatSection >> digitOf: digits fromRight: count placeholder: placeholder [

	^ count < digits size
		  ifTrue: [ digits at: digits size - count ]
		  ifFalse: [ self paddingFor: placeholder ]
]

{ #category : 'writing' }
SFNumberFormatSection >> digitSpace [

	^ Character space
]

{ #category : 'writing' }
SFNumberFormatSection >> exponentSignPosition [
	"The sign goes immediately before the first placeholder, after any literal."

	| first |
	first := self indexOf: #digit.
	^ first = 0
		  ifTrue: [ tokens size + 1 ]
		  ifFalse: [ first ]
]

{ #category : 'reading' }
SFNumberFormatSection >> findMinutes [
	"The letter m stands for minutes after hours and before seconds, and for months elsewhere."

	| parts |
	parts := tokens select: [ :token | #( #date #elapsed ) includes: token key ].
	parts withIndexDo: [ :token :index |
			(token value first = $m and: [
					 token value size <= 2 and: [
							 (index > 1 and: [ (parts at: index - 1) value first = $h ]) or: [
								 index < parts size and: [ (parts at: index + 1) value first = $s ] ] ] ]) ifTrue: [
				token value: (String new: token value size withAll: $n) ] ]
]

{ #category : 'writing' }
SFNumberFormatSection >> generalText: aNumber [
	"Below 1E-4 keep plain notation only if all significant digits fit in nine decimal places."

	| decimal count |
	decimal := SFDecimal fromFloat: aNumber asFloat.
	count := decimal integerDigitCount.
	(count > 11 or: [ count < -3 and: [ decimal withoutTrailingZeros exponent < -9 ] ]) ifTrue: [
		^ (decimal roundedToPlaces: 6 - count) withoutTrailingZeros scientificString ].
	^ (decimal roundedToPlaces: ((10 - count min: 9) max: 0)) withoutTrailingZeros plainString
]

{ #category : 'writing' }
SFNumberFormatSection >> has: aSymbol [

	^ tokens anySatisfy: [ :token | token key == aSymbol ]
]

{ #category : 'writing' }
SFNumberFormatSection >> hasCondition [

	^ condition isNotNil
]

{ #category : 'writing' }
SFNumberFormatSection >> indexOf: aSymbol [

	^ tokens findFirst: [ :token | token key == aSymbol ]
]

{ #category : 'writing' }
SFNumberFormatSection >> integerPlaces [

	^ (1 to: self pointIndex - 1) count: [ :index | (tokens at: index) key == #digit ]
]

{ #category : 'writing' }
SFNumberFormatSection >> integerText: digits upTo: end isGrouped: isGrouped [
	"Give the digits to the places from the right. The first place takes all that are left."

	| parts first count |
	parts := OrderedCollection new.
	first := self indexOf: #digit.
	count := 0.
	end to: 1 by: -1 do: [ :index |
			| token |
			token := tokens at: index.
			token key == #digit
				ifTrue: [
						[
							| character |
							character := self digitOf: digits fromRight: count placeholder: token value.
							character ifNotNil: [
									self
										prepend: character
										to: parts
										after: count
										grouped: isGrouped ].
							count := count + 1.
							index = first and: [ count < digits size ] ] whileTrue ]
				ifFalse: [ (#( literal percent slash ) includes: token key) ifTrue: [ parts addFirst: token value ] ] ].
	first > end ifTrue: [ parts add: digits ].
	^ String new join: parts
]

{ #category : 'writing' }
SFNumberFormatSection >> isDate [

	^ (self has: #date) or: [ self has: #elapsed ]
]

{ #category : 'writing' }
SFNumberFormatSection >> lastIntegerPlace [

	^ (1 to: self pointIndex - 1) findLast: [ :index | (tokens at: index) key == #digit ]
]

{ #category : 'reading' }
SFNumberFormatSection >> markDurationParts [
	"In a duration m is minutes in any order. A unit in brackets also denotes a total where it occurs again without brackets."

	| units |
	units := tokens select: [ :token | token key == #elapsed ] thenCollect: [ :token | token value first ].
	tokens do: [ :token |
			token key == #date ifTrue: [
					(units includes: token value first)
						ifTrue: [ token key: #elapsed ]
						ifFalse: [
						(token value first = $m and: [ token value size <= 2 ]) ifTrue: [ token value: (String new: token value size withAll: $n) ] ] ] ]
]

{ #category : 'writing' }
SFNumberFormatSection >> monthNames [

	^ #( 'January' 'February' 'March' 'April' 'May' 'June' 'July' 'August' 'September' 'October' 'November' 'December' )
]

{ #category : 'writing' }
SFNumberFormatSection >> paddingFor: placeholder [

	placeholder = '#' ifTrue: [ ^ nil ].
	^ placeholder = '0'
		  ifTrue: [ $0 ]
		  ifFalse: [ self digitSpace ]
]

{ #category : 'writing' }
SFNumberFormatSection >> partFrom: start to: stop [
	"A section with only some of my tokens."

	^ self class new setTokens: (tokens copyFrom: start to: stop)
]

{ #category : 'writing' }
SFNumberFormatSection >> pointIndex [

	| point |
	point := self indexOf: #point.
	^ point = 0
		  ifTrue: [ tokens size + 1 ]
		  ifFalse: [ point ]
]

{ #category : 'writing' }
SFNumberFormatSection >> prepend: character to: parts after: count grouped: grouped [

	(grouped and: [ count > 0 and: [ count \\ 3 = 0 ] ]) ifTrue: [
			parts addFirst: (character = self digitSpace
					 ifTrue: [ self digitSpace asString ]
					 ifFalse: [ ',' ]) ].
	parts addFirst: character asString
]

{ #category : 'reading' }
SFNumberFormatSection >> read: aString [

	| source |
	tokens := OrderedCollection new.
	source := aString readStream.
	[ source atEnd ] whileFalse: [ self readTokenFrom: source ].
	(self has: #elapsed)
		ifTrue: [ self markDurationParts ]
		ifFalse: [ self findMinutes ]
]

{ #category : 'reading' }
SFNumberFormatSection >> readBracket: aString [
	"A condition, a currency such as [$EUR-407], the letters of a duration, or a colour."

	| lowercase |
	aString isEmpty ifTrue: [ ^ self ].
	lowercase := aString asLowercase.
	('<>=' includes: aString first) ifTrue: [
			condition := aString select: [ :each | '<>=' includes: each ].
			limit := (aString allButFirst: condition size) trimBoth asNumber.
			^ self ].
	aString first = $$ ifTrue: [ ^ self add: #literal text: (aString allButFirst copyUpTo: $-) ].
	(('hms' includes: lowercase first) and: [ lowercase allSatisfy: [ :each | each = lowercase first ] ]) ifTrue: [
		self add: #elapsed text: lowercase ]
]

{ #category : 'reading' }
SFNumberFormatSection >> readDigit: character from: source [
	"Zero is already a placeholder. A nonzero digit after the fraction bar starts a fixed denominator."

	((self has: #digit) and: [ tokens last key == #slash ]) ifFalse: [ ^ self add: #literal text: character asString ].
	self add: #denominator text: (String streamContents: [ :stream |
				 stream nextPut: character.
				 [ source atEnd not and: [ source peek isDigit ] ] whileTrue: [ stream nextPut: source next ] ])
]

{ #category : 'reading' }
SFNumberFormatSection >> readLettersFrom: source [

	| letter count |
	letter := source next asLowercase.
	count := 1.
	[ source atEnd not and: [ source peek asLowercase = letter ] ] whileTrue: [
			source next.
			count := count + 1 ].
	self add: #date text: (String new: count withAll: letter)
]

{ #category : 'reading' }
SFNumberFormatSection >> readLiteral: character from: source [

	character = $" ifTrue: [ ^ self add: #literal text: (source upTo: $") ].
	character = $\ ifTrue: [
			source atEnd ifFalse: [ self add: #literal text: source next asString ].
			^ self ].
	character = $_ ifTrue: [
			source atEnd ifFalse: [ source next ].
			^ self add: #literal text: ' ' ].
	character = $* ifTrue: [
			source atEnd ifFalse: [ source next ].
			^ self ].
	character = $[ ifTrue: [ ^ self readBracket: (source upTo: $]) ].
	character = $@ ifTrue: [ ^ self add: #text text: '' ]
]

{ #category : 'reading' }
SFNumberFormatSection >> readNumberSymbol: character from: source [

	(character asUppercase = $E and: [ source atEnd not and: [ '+-' includes: source peek ] ]) ifTrue: [
		^ self add: #exponent text: (String with: character with: source next) ].
	character isDigit ifTrue: [ ^ self readDigit: character from: source ].
	character = $. ifTrue: [ ^ self readPointFrom: source ].
	(character = $, and: [ self has: #digit ]) ifTrue: [ ^ self add: #comma text: ',' ].
	character = $% ifTrue: [ ^ self add: #percent text: '%' ].
	character = $/ ifTrue: [ ^ self add: #slash text: '/' ].
	self add: #literal text: character asString
]

{ #category : 'reading' }
SFNumberFormatSection >> readPointFrom: source [
	"A point after seconds begins their fraction."

	| last |
	last := tokens reversed detect: [ :token | token key ~= #literal ] ifNone: [ nil ].
	(last isNotNil and: [
		 (#( #date #elapsed ) includes: last key) and: [ last value first = $s and: [ source atEnd not and: [ source peek = $0 ] ] ] ])
		ifFalse: [ ^ self add: #point text: '.' ].
	self
		add: #fraction
		text:
		(String streamContents: [ :stream | [ source atEnd not and: [ source peek = $0 ] ] whileTrue: [ stream nextPut: source next ] ])
]

{ #category : 'reading' }
SFNumberFormatSection >> readTokenFrom: source [

	| character |
	(self skip: 'General' in: source) ifTrue: [ ^ self add: #general text: '' ].
	(self skip: 'AM/PM' in: source) ifTrue: [ ^ self add: #half text: 'AM/PM' ].
	(self skip: 'A/P' in: source) ifTrue: [
			source skip: -3.
			^ self add: #half text: (source next: 3) ].
	character := source next.
	('0#?' includes: character) ifTrue: [ ^ self add: #digit text: character asString ].
	('ymdhsYMDHS' includes: character) ifTrue: [
			source skip: -1.
			^ self readLettersFrom: source ].
	('"_*\[@' includes: character) ifTrue: [ ^ self readLiteral: character from: source ].
	self readNumberSymbol: character from: source
]

{ #category : 'writing' }
SFNumberFormatSection >> scale [
	"A comma after the last integer or fractional place divides by a thousand."

	| last integer point commas |
	point := self pointIndex.
	integer := self lastIntegerPlace.
	last := tokens findLast: [ :token | token key == #digit ].
	commas := (1 to: tokens size) count: [ :i |
		          (tokens at: i) key == #comma and: [ i > last or: [ i > integer and: [ i < point ] ] ] ].
	^ (tokens count: [ :token | token key == #percent ]) * 2 - (commas * 3)
]

{ #category : 'writing' }
SFNumberFormatSection >> setTokens: aCollection [

	tokens := aCollection
]

{ #category : 'reading' }
SFNumberFormatSection >> skip: aString in: source [

	| position |
	position := source position.
	((source next: (aString size min: source size - position)) sameAs: aString) ifTrue: [ ^ true ].
	source position: position.
	^ false
]

{ #category : 'writing' }
SFNumberFormatSection >> textOf: aNumber isNegative: aBoolean calendar: aCalendar [
	"The number is positive. With a sign, the minus stands before all."

	| text |
	text := self isDate
		        ifTrue: [ self textOfDate: aNumber calendar: aCalendar ]
		        ifFalse: [ self textOfNumber: aNumber ].
	^ (aBoolean and: [ text anySatisfy: [ :each | '123456789' includes: each ] ])
		  ifTrue: [ '-' , text ]
		  ifFalse: [ text ]
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfDate: aNumber calendar: aCalendar [
	"The seconds are rounded to the places that the format shows."

	| places units day parts seconds fraction hasHalf |
	places := tokens inject: 0 into: [ :most :token |
			          token key == #fraction
				          ifTrue: [ most max: token value size ]
				          ifFalse: [ most ] ].
	units := 10 raisedTo: places.
	seconds := (aNumber asTrueFraction * 86400 * units + (1 / 2)) floor.
	fraction := seconds \\ units.
	seconds := seconds // units.
	day := seconds // 86400.
	parts := Dictionary new.
	(tokens anySatisfy: [ :token | token key == #date and: [ 'ymd' includes: token value first ] ]) ifTrue: [
			| date |
			(day between: aCalendar firstSerial and: aCalendar lastSerial) ifFalse: [ ^ SFError value signal: 'there is no such day' ].
			date := aCalendar yearMonthDayOf: day.
			parts
				at: $y put: date first;
				at: $m put: date second;
				at: $d put: date third;
				at: $w put: (aCalendar dayOfWeek: day) ].
	hasHalf := self has: #half.
	parts
		at: $h put: seconds \\ 86400 // 3600;
		at: $n put: seconds // 60 \\ 60;
		at: $s put: seconds \\ 60;
		at: #seconds put: seconds.
	^ String streamContents: [ :stream |
			  tokens do: [ :token |
					  token key == #date ifTrue: [ stream << (self textOfDatePart: token value with: parts hasHalf: hasHalf) ].
					  token key == #elapsed ifTrue: [ stream << (self textOfDuration: token value seconds: seconds) ].
					  token key == #half ifTrue: [ stream << (self textOfHalf: token value hours: (parts at: $h)) ].
					  token key == #fraction ifTrue: [ stream << '.' << ((fraction printPaddedWith: $0 to: places) first: token value size) ].
					  (#( #literal #slash #comma #percent #point #digit ) includes: token key) ifTrue: [ stream << token value ] ] ]
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfDatePart: letters with: parts hasHalf: hasHalf [

	| letter size number name |
	letter := letters first.
	size := letters size.
	(letter = $d and: [ size >= 3 ]) ifTrue: [
			name := self dayNames at: (parts at: $w).
			^ size = 3
				  ifTrue: [ name first: 3 ]
				  ifFalse: [ name ] ].
	number := parts at: letter.
	letter = $y ifTrue: [
			^ size <= 2
				  ifTrue: [ number \\ 100 printPaddedWith: $0 to: 2 ]
				  ifFalse: [ number printPaddedWith: $0 to: 4 ] ].
	(letter = $m and: [ size >= 3 ]) ifTrue: [
			name := self monthNames at: number.
			^ size = 4
				  ifTrue: [ name ]
				  ifFalse: [
						  name first: (size = 3
								   ifTrue: [ 3 ]
								   ifFalse: [ 1 ]) ] ].
	(letter = $h and: [ hasHalf ]) ifTrue: [ number := number + 11 \\ 12 + 1 ].
	^ number printPaddedWith: $0 to: (size min: 2)
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfDecimal: decimal scientific: scientific [

	| places written count grouped integer |
	places := self decimalPlaces.
	written := (decimal roundedToPlaces: places) digitsWithPlaces: places.
	count := written size - places.
	grouped := (1 to: self lastIntegerPlace) anySatisfy: [ :index | (tokens at: index) key == #comma ].
	integer := written first: count.
	integer = '0' ifTrue: [
			integer := scientific
				           ifTrue: [ self zeroMantissa ]
				           ifFalse: [ '' ] ].
	^ String streamContents: [ :stream |
			  stream << (self integerText: integer upTo: self pointIndex - 1 isGrouped: grouped)
			  << (self decimalText: (written allButFirst: count) from: self pointIndex) ]
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfDuration: letters seconds: anInteger [

	| unit |
	unit := letters first = $h
		        ifTrue: [ 3600 ]
		        ifFalse: [
				        letters first = $s
					        ifTrue: [ 1 ]
					        ifFalse: [ 60 ] ].
	^ anInteger // unit printPaddedWith: $0 to: letters size
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfHalf: aString hours: anInteger [

	aString size = 3 ifTrue: [
			^ (anInteger < 12
				   ifTrue: [ aString first ]
				   ifFalse: [ aString last ]) asString ].
	^ anInteger < 12
		  ifTrue: [ 'AM' ]
		  ifFalse: [ 'PM' ]
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfNumber: aNumber [

	| slash fraction |
	((self has: #general) or: [ self has: #text ]) ifTrue: [ ^ self textWithGeneral: aNumber ].
	(self has: #exponent) ifTrue: [ ^ self textOfScientific: aNumber ].
	slash := self indexOf: #slash.
	slash > 0 ifTrue: [
			fraction := SFFractionFormat new.
			(fraction read: tokens slash: slash) ifTrue: [ ^ fraction textOf: aNumber in: self ] ].
	^ self textOfPlain: aNumber
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfPlain: aNumber [

	^ self textOfDecimal: ((SFDecimal fromFloat: aNumber asFloat) scaledBy: self scale) scientific: false
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfScientific: aNumber [
	"The power is a multiple of the number of places before the point. In scientific notation % is literal and a trailing comma does not scale."

	| index mantissa marker rest width decimal power scaled |
	index := self indexOf: #exponent.
	mantissa := self partFrom: 1 to: index - 1.
	marker := (tokens at: index) value.
	rest := self partFrom: index + 1 to: tokens size.
	width := mantissa integerPlaces max: 1.
	decimal := SFDecimal fromFloat: aNumber asFloat.
	power := decimal integerDigitCount - 1 // width * width.
	scaled := decimal scaledBy: power negated.
	(scaled roundedToPlaces: mantissa decimalPlaces) integerDigitCount > width ifTrue: [
			power := power + width.
			scaled := decimal scaledBy: power negated ].
	^ String streamContents: [ :stream |
			  stream
				  << (mantissa textOfDecimal: scaled scientific: true);
				  nextPut: marker first.
			  rest writeExponent: power showPlus: marker last = $+ on: stream ]
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfString: aString [
	"A text with me: it stands in the place of @."

	^ String streamContents: [ :stream |
			  tokens do: [ :token |
					  token key == #text ifTrue: [ stream << aString ].
					  token key == #literal ifTrue: [ stream << token value ] ] ]
]

{ #category : 'writing' }
SFNumberFormatSection >> textWithGeneral: aNumber [

	^ String streamContents: [ :stream |
			  tokens do: [ :token |
					  stream << (token key == #general
						   ifTrue: [ self generalText: aNumber ]
						   ifFalse: [
								   token key == #text
									   ifTrue: [ (SFDecimal fromFloat: aNumber asFloat) generalString ]
									   ifFalse: [ token value ] ]) ] ]
]

{ #category : 'writing' }
SFNumberFormatSection >> writeExponent: power showPlus: showPlus on: stream [

	| first field |
	first := self exponentSignPosition.
	1 to: first - 1 do: [ :i | (tokens at: i) key == #comma ifFalse: [ stream << (tokens at: i) value ] ].
	power < 0
		ifTrue: [ stream nextPut: $- ]
		ifFalse: [ showPlus ifTrue: [ stream nextPut: $+ ] ].
	field := self partFrom: first to: tokens size.
	stream << (field integerText: power abs printString upTo: tokens size - first + 1 isGrouped: false)
]

{ #category : 'writing' }
SFNumberFormatSection >> zeroMantissa [

	^ String new: self integerPlaces withAll: $0
]
