"
I split a fraction format into the whole part, numerator and denominator. Each has its own places for digits. The literals around the slash belong to the fraction, so they can disappear with it.

```smalltalk
(SFNumberFormat fromString: '# ?/?') textOf: 2.75 calendar: SFCalendar from1900. "" '2 3/4' ""
```
"
Class {
	#name : 'SFFractionFormat',
	#superclass : 'Object',
	#instVars : [
		'whole',
		'separator',
		'numerator',
		'bar',
		'denominator',
		'suffix'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'writing' }
SFFractionFormat >> fractionFor: aFraction [
	"The numerator and the denominator. The format gives the denominator, or how many digits it may have."

	| written best bestError |
	written := self join: denominator.
	((written allSatisfy: [ :each | each isDigit ]) and: [ written asInteger > 0 ]) ifTrue: [
			^ {
				  (aFraction * written asInteger) rounded.
				  written asInteger } ].
	best := { 0. 1 }.
	bestError := aFraction.
	1 to: (10 raisedTo: (written size min: 4)) - 1 do: [ :divisor |
			| dividend error |
			dividend := (aFraction * divisor + (1 / 2)) floor.
			error := (aFraction - (dividend / divisor)) abs.
			error < bestError ifTrue: [
					bestError := error.
					best := {
						        dividend.
						        divisor } ] ].
	^ best
]

{ #category : 'writing' }
SFFractionFormat >> hasPlace: placeholder in: tokens [

	^ tokens anySatisfy: [ :token | token key == #digit and: [ token value = placeholder ] ]
]

{ #category : 'writing' }
SFFractionFormat >> integer: digits in: field [

	^ (SFNumberFormatSection new setTokens: field)
		  integerText: digits
		  upTo: field size
		  isGrouped: (field anySatisfy: [ :token | token key == #comma ])
]

{ #category : 'reading' }
SFFractionFormat >> isDenominatorPlace: token [

	^ token key == #digit or: [ token key == #literal and: [ token value isNotEmpty and: [ token value allSatisfy: #isDigit ] ] ]
]

{ #category : 'reading' }
SFFractionFormat >> join: tokens [

	^ String streamContents: [ :stream | tokens do: [ :token | stream << token value ] ]
]

{ #category : 'reading' }
SFFractionFormat >> read: tokens slash: slash [

	| last start |
	last := (1 to: slash - 1) findLast: [ :i | (tokens at: i) key == #digit ].
	last = 0 ifTrue: [ ^ false ].
	start := slash + 1.
	[ start <= tokens size and: [ (self isDenominatorPlace: (tokens at: start)) not ] ] whileTrue: [ start := start + 1 ].
	start > tokens size ifTrue: [ ^ false ].
	self readDenominatorIn: tokens startingAt: start.
	self readNumeratorIn: tokens endingAt: last.
	bar := self join: (tokens copyFrom: last + 1 to: start - 1).
	^ true
]

{ #category : 'reading' }
SFFractionFormat >> readDenominatorIn: tokens startingAt: start [

	| stop |
	stop := start.
	[ stop < tokens size and: [ self isDenominatorPlace: (tokens at: stop + 1) ] ] whileTrue: [ stop := stop + 1 ].
	denominator := tokens copyFrom: start to: stop.
	suffix := self join: (tokens allButFirst: stop)
]

{ #category : 'reading' }
SFFractionFormat >> readNumeratorIn: tokens endingAt: last [
	"The last run of placeholders before the slash is the numerator. The whole part, if any, ends at the preceding placeholder."

	| first split |
	first := last.
	[ first > 1 and: [ (tokens at: first - 1) key == #digit ] ] whileTrue: [ first := first - 1 ].
	split := (1 to: first - 1) findLast: [ :i | (tokens at: i) key == #digit ].
	split = 0 ifTrue: [ split := first - 1 ].
	whole := tokens first: split.
	separator := self join: (tokens copyFrom: split + 1 to: first - 1).
	numerator := tokens copyFrom: first to: last
]

{ #category : 'writing' }
SFFractionFormat >> reservesSpace [

	^ (self hasPlace: '?' in: whole) or: [ self hasPlace: '?' in: numerator ]
]

{ #category : 'writing' }
SFFractionFormat >> showsWhole: integer numerator: dividend [

	^ integer ~= 0 or: [ (self hasPlace: '0' in: whole) or: [ dividend = 0 and: [ self hasPlace: '?' in: whole ] ] ]
]

{ #category : 'writing' }
SFFractionFormat >> textOf: aNumber [

	| number integer fraction mixed |
	mixed := whole anySatisfy: [ :token | token key == #digit ].
	number := (SFDecimal fromFloat: aNumber asFloat) asFloat asTrueFraction.
	integer := mixed
		           ifTrue: [ number floor ]
		           ifFalse: [ 0 ].
	fraction := self fractionFor: number - integer.
	(mixed and: [ fraction first = fraction last ]) ifTrue: [
			integer := integer + 1.
			fraction := #( 0 1 ) ].
	^ String streamContents: [ :stream |
			  mixed
				  ifTrue: [ self writeMixed: integer fraction: fraction on: stream ]
				  ifFalse: [
						  stream << (self join: whole).
						  self writeFraction: fraction on: stream ].
			  stream << suffix ]
]

{ #category : 'writing' }
SFFractionFormat >> writeFraction: pair on: stream [

	| digits required |
	required := numerator findFirst: [ :each | each value = '0' ].
	digits := pair first printString.
	required > 0 ifTrue: [ digits := pair first printPaddedWith: $0 to: numerator size - required + 1 ].
	stream << (self integer: digits in: numerator) << bar.
	(denominator anySatisfy: [ :each | each key == #literal ]) ifTrue: [
			stream << (self join: denominator).
			^ self ].
	(self hasPlace: '0' in: denominator) ifTrue: [
			stream << (self integer: pair last printString in: denominator).
			^ self ].
	stream print: pair last.
	pair last printString size + 1 to: denominator size do: [ :i | (denominator at: i) value = '?' ifTrue: [ stream space ] ]
]

{ #category : 'writing' }
SFFractionFormat >> writeMixed: integer fraction: fraction on: stream [
	"Hide an optional part with its separator. A question mark reserves space for the hidden part."

	(fraction first = 0 and: [ (self hasPlace: '0' in: numerator) not ]) ifTrue: [
			stream << (self integer: integer printString in: whole).
			(self reservesSpace or: [ self hasPlace: '?' in: denominator ]) ifTrue: [
				stream next: separator size + numerator size + bar size + (self join: denominator) size put: Character space ].
			^ self ].
	(self showsWhole: integer numerator: fraction first)
		ifTrue: [ stream << (self integer: integer printString in: whole) << separator ]
		ifFalse: [
				stream << (self integer: '' in: whole).
				self reservesSpace ifTrue: [ stream next: separator size put: Character space ] ].
	self writeFraction: fraction on: stream
]
