"
I am a part of a number format, for one kind of value. I keep the format as tokens, each an association of a kind with a text:

- `#digit` with `0`, `#` or `?`, `#point`, `#comma`, `#percent`, `#slash`;
- `#exponent` with its sign;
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
SFNumberFormatSection >> dayNames [

	^ #( 'Sunday' 'Monday' 'Tuesday' 'Wednesday' 'Thursday' 'Friday' 'Saturday' )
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
									  ifFalse: [ token value = '?' ifTrue: [ stream nextPut: $  ] ] ]
						  ifFalse: [ token key == #comma ifFalse: [ stream << token value ] ] ] ]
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
SFNumberFormatSection >> fractionFor: aFraction denominator: someTokens [
	"The numerator and the denominator. The format gives the denominator, or how many digits it may have."

	| written best bestError |
	written := String new join: (someTokens collect: [ :token | token value ]).
	((written allSatisfy: [ :each | each isDigit ]) and: [ written asInteger > 0 ]) ifTrue: [
			^ {
				  (aFraction * written asInteger) rounded.
				  written asInteger } ].
	best := { 0. 1 }.
	bestError := aFraction.
	1 to: (10 raisedTo: (written size min: 4)) - 1 do: [ :denominator |
			| numerator error |
			numerator := (aFraction * denominator + (1 / 2)) floor.
			error := (aFraction - (numerator / denominator)) abs.
			error < bestError ifTrue: [
					bestError := error.
					best := {
						        numerator.
						        denominator } ] ].
	^ best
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
SFNumberFormatSection >> integerText: digits upTo: end isGrouped: isGrouped [
	"Give the digits to the places from the right. The first place takes all that are left."

	| parts rest first count |
	parts := OrderedCollection new.
	rest := digits = '0'
		        ifTrue: [ '' ]
		        ifFalse: [ digits ].
	first := tokens findFirst: [ :token | token key == #digit ].
	count := 0.
	end to: 1 by: -1 do: [ :index |
			| token |
			token := tokens at: index.
			token key == #digit
				ifTrue: [
						[
							rest isEmpty
								ifTrue: [
										parts addFirst: (token value = '#'
												 ifTrue: [ '' ]
												 ifFalse: [
														 token value = '0'
															 ifTrue: [ '0' ]
															 ifFalse: [ ' ' ] ]) ]
								ifFalse: [
										parts addFirst: rest last asString.
										rest := rest allButLast ].
							parts first isEmpty ifFalse: [
								(isGrouped and: [ count > 0 and: [ count \\ 3 = 0 and: [ parts first ~= ' ' ] ] ]) ifTrue: [
									parts at: 1 put: parts first , ',' ] ].
							count := count + 1.
							index = first and: [ rest isNotEmpty ] ] whileTrue ]
				ifFalse: [ (#( #literal #percent #slash ) includes: token key) ifTrue: [ parts addFirst: token value ] ] ].
	((first = 0 or: [ first > end ]) and: [ rest isNotEmpty and: [ self has: #digit ] ]) ifTrue: [ parts add: rest ].
	^ String new join: parts
]

{ #category : 'writing' }
SFNumberFormatSection >> isDate [

	^ (self has: #date) or: [ self has: #elapsed ]
]

{ #category : 'testing' }
SFNumberFormatSection >> isFraction [

	| slash |
	slash := self indexOf: #slash.
	^ slash > 1 and: [ slash < tokens size and: [ (tokens at: slash - 1) key == #digit ] ]
]

{ #category : 'writing' }
SFNumberFormatSection >> monthNames [

	^ #( 'January' 'February' 'March' 'April' 'May' 'June' 'July' 'August' 'September' 'October' 'November' 'December' )
]

{ #category : 'writing' }
SFNumberFormatSection >> partFrom: start to: stop [
	"A section with only some of my tokens."

	^ self class new setTokens: (tokens copyFrom: start to: stop)
]

{ #category : 'reading' }
SFNumberFormatSection >> read: aString [

	| source |
	tokens := OrderedCollection new.
	source := aString readStream.
	[ source atEnd ] whileFalse: [ self readTokenFrom: source ].
	self findMinutes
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
	(self skip: 'A/P' in: source) ifTrue: [ ^ self add: #half text: 'A/P' ].
	character := source next.
	('0#?' includes: character) ifTrue: [ ^ self add: #digit text: character asString ].
	('ymdhsYMDHS' includes: character) ifTrue: [
			source skip: -1.
			^ self readLettersFrom: source ].
	character = $" ifTrue: [ ^ self add: #literal text: (source upTo: $") ].
	character = $\ ifTrue: [ ^ source atEnd ifFalse: [ self add: #literal text: source next asString ] ].
	character = $_ ifTrue: [
			source atEnd ifFalse: [ source next ].
			^ self add: #literal text: ' ' ].
	character = $* ifTrue: [ ^ source atEnd ifFalse: [ source next ] ].
	character = $[ ifTrue: [ ^ self readBracket: (source upTo: $]) ].
	character = $@ ifTrue: [ ^ self add: #text text: '' ].
	(character = $E and: [ source atEnd not and: [ '+-' includes: source peek ] ]) ifTrue: [
		^ self add: #exponent text: source next asString ].
	character = $. ifTrue: [ ^ self readPointFrom: source ].
	character = $, ifTrue: [ ^ self add: #comma text: ',' ].
	character = $% ifTrue: [ ^ self add: #percent text: '%' ].
	character = $/ ifTrue: [ ^ self add: #slash text: '/' ].
	self add: #literal text: character asString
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
SFNumberFormatSection >> textOfFraction: aNumber [

	| slash first last whole number fraction denominator numeratorPart wholePart end |
	slash := self indexOf: #slash.
	first := slash - 1.
	[ first > 1 and: [ (tokens at: first - 1) key == #digit ] ] whileTrue: [ first := first - 1 ].
	last := slash.
	[
		last < tokens size and: [
			(tokens at: last + 1) key == #digit or: [ (tokens at: last + 1) value allSatisfy: [ :each | each isDigit ] ] ] ] whileTrue: [
		last := last + 1 ].
	wholePart := self partFrom: 1 to: first - 1.
	numeratorPart := self partFrom: first to: slash - 1.
	end := (self partFrom: last + 1 to: tokens size) textOfString: ''.
	number := (SFDecimal fromFloat: aNumber asFloat) asFloat asTrueFraction.
	whole := (wholePart has: #digit)
		         ifTrue: [ number floor ]
		         ifFalse: [ 0 ].
	fraction := self fractionFor: number - whole denominator: (tokens copyFrom: slash + 1 to: last).
	(fraction first = fraction last and: [ wholePart has: #digit ]) ifTrue: [
			whole := whole + 1.
			fraction := { 0. 1 } ].
	denominator := fraction last printString.
	^ (fraction first = 0 and: [ wholePart has: #digit ])
		  ifTrue: [
		  (wholePart integerText: whole printString upTo: first - 1 isGrouped: false) , (String new: last - first + 1 withAll: $ ) , end ]
		  ifFalse: [
				  (String streamContents: [ :stream |
						   stream << (wholePart integerText: whole printString upTo: first - 1 isGrouped: false)
						   << (numeratorPart integerText: fraction first printString upTo: slash - first isGrouped: false) << '/' << denominator ])
				  , (String new: (last - slash - denominator size max: 0) withAll: $ ) , end ]
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfHalf: aString hours: anInteger [

	| half |
	half := anInteger < 12
		        ifTrue: [ 'AM' ]
		        ifFalse: [ 'PM' ].
	^ aString size = 3
		  ifTrue: [ half first: 1 ]
		  ifFalse: [ half ]
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfNumber: aNumber [

	((self has: #general) or: [ self has: #text ]) ifTrue: [ ^ self textWithGeneral: aNumber ].
	(self has: #exponent) ifTrue: [ ^ self textOfScientific: aNumber ].
	self isFraction ifTrue: [ ^ self textOfFraction: aNumber ].
	^ self textOfPlain: aNumber
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfPlain: aNumber [

	| last scale decimal point places written count isGrouped |
	last := tokens findLast: [ :token | token key == #digit ].
	point := self indexOf: #point.
	point = 0 ifTrue: [ point := tokens size + 1 ].
	scale := (tokens count: [ :token | token key == #percent ]) * 2.
	(last + 1 to: tokens size) do: [ :index | (tokens at: index) key == #comma ifTrue: [ scale := scale - 3 ] ].
	isGrouped := (1 to: (last min: point)) anySatisfy: [ :index | (tokens at: index ifAbsent: [ nil -> nil ]) key == #comma ].
	places := (point to: tokens size) count: [ :index | (tokens at: index) key == #digit ].
	decimal := (SFDecimal fromFloat: aNumber asFloat) scaledBy: scale.
	written := (decimal roundedToPlaces: places) digitsWithPlaces: places.
	count := written size - places.
	^ (self integerText: (written first: count) upTo: point - 1 isGrouped: isGrouped)
	  , (self decimalText: (written allButFirst: count) from: point)
]

{ #category : 'writing' }
SFNumberFormatSection >> textOfScientific: aNumber [
	"The exponent is a multiple of the number of places before the point."

	| exponentIndex mantissa point width places decimal power rest number written |
	exponentIndex := self indexOf: #exponent.
	mantissa := self partFrom: 1 to: exponentIndex - 1.
	rest := self partFrom: exponentIndex + 1 to: tokens size.
	point := self indexOf: #point.
	(point = 0 or: [ point > exponentIndex ]) ifTrue: [ point := exponentIndex ].
	width := ((1 to: point - 1) count: [ :index | (tokens at: index) key == #digit ]) max: 1.
	places := (point to: exponentIndex - 1) count: [ :index | (tokens at: index) key == #digit ].
	power := 0.
	number := aNumber asFloat.
	number = 0.0 ifFalse: [
			decimal := SFDecimal fromFloat: number.
			power := decimal integerDigitCount - 1 // width * width.
			"Rounding may give one digit more."
			((decimal scaledBy: power negated) roundedToPlaces: places) integerDigitCount > width ifTrue: [ power := power + width ].
			number := (decimal scaledBy: power negated) asFloat ].
	written := rest textOfPlain: power abs.
	^ String streamContents: [ :stream |
			  stream
				  << (mantissa textOfPlain: number);
				  nextPut: $E.
			  power < 0
				  ifTrue: [ stream nextPut: $- ]
				  ifFalse: [ (tokens at: exponentIndex) value = '+' ifTrue: [ stream nextPut: $+ ] ].
			  stream << written ]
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
					  stream << ((#( #general #text ) includes: token key)
						   ifTrue: [ (SFDecimal fromFloat: aNumber asFloat) generalString ]
						   ifFalse: [ token value ]) ] ]
]
