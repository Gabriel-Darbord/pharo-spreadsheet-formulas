"
I am a number written with decimal digits: digits * 10 ^ exponent. Spreadsheets show and compare 15 digits, and round what they show, not what the computer holds.

	(SFDecimal fromFloat: 2.675 digits: 15) roundedToPlaces: 2. ""2.68, though the float is a bit smaller than 2.675""
	(SFDecimal fromFloat: 0.1 + 0.2 digits: 15) asFloat = 0.3
"
Class {
	#name : 'SFDecimal',
	#superclass : 'Object',
	#instVars : [
		'isNegative',
		'digits',
		'exponent'
	],
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'instance creation' }
SFDecimal class >> fromFloat: aFloat [
	"With the 15 digits that spreadsheets keep."

	^ self fromFloat: aFloat digits: 15
]

{ #category : 'instance creation' }
SFDecimal class >> fromFloat: aFloat digits: count [
	"Round the exact value of the float to this many digits, halves away from zero."

	| magnitude exact exponent digits |
	aFloat = 0.0 ifTrue: [ ^ self negative: false digits: 0 exponent: 0 ].
	magnitude := aFloat abs.
	(magnitude < 1.0e15 and: [ count >= 15 and: [ magnitude fractionPart = 0.0 ] ]) ifTrue: [
		^ self negative: aFloat < 0.0 digits: magnitude truncated exponent: 0 ].
	exact := magnitude asTrueFraction.
	exponent := (magnitude log: 10) floor - count + 1.
	[
		digits := self quotientOf: exact scaledBy: exponent negated.
		digits >= (10 raisedTo: count) ] whileTrue: [ exponent := exponent + 1 ].
	[ digits < (10 raisedTo: count - 1) ] whileTrue: [
			exponent := exponent - 1.
			digits := self quotientOf: exact scaledBy: exponent negated ].
	^ self negative: aFloat < 0.0 digits: digits exponent: exponent
]

{ #category : 'instance creation' }
SFDecimal class >> fromShortestTextOf: aFloat [
	"Round the shortest text that stands for the float to 15 digits, halves away from zero. `fromFloat:` rounds the exact value, so the last digit can differ."

	| parts whole fraction decimal |
	aFloat = 0.0 ifTrue: [ ^ self negative: false digits: 0 exponent: 0 ].
	parts := $e split: aFloat abs printString.
	whole := parts first copyUpTo: $..
	fraction := parts first copyAfter: $..
	decimal := self negative: aFloat < 0.0 digits: (whole , fraction) asInteger exponent: (parts size = 1
			            ifTrue: [ 0 ]
			            ifFalse: [ parts second asInteger ]) - fraction size.
	^ decimal roundedToPlaces: 15 - decimal integerDigitCount
]

{ #category : 'instance creation' }
SFDecimal class >> negative: aBoolean digits: anInteger exponent: anExponent [

	^ self new setNegative: aBoolean digits: anInteger exponent: anExponent
]

{ #category : 'instance creation' }
SFDecimal class >> quotientOf: anExactNumber scaledBy: power [

	| numerator denominator |
	numerator := anExactNumber numerator.
	denominator := anExactNumber denominator.
	power >= 0
		ifTrue: [ numerator := numerator * (10 raisedTo: power) ]
		ifFalse: [ denominator := denominator * (10 raisedTo: power negated) ].
	^ 2 * numerator + denominator // (2 * denominator)
]

{ #category : 'converting' }
SFDecimal >> asFloat [

	| magnitude |
	digits = 0 ifTrue: [ ^ 0.0 ].
	magnitude := (exponent abs <= 22 and: [ digits < 9007199254740992 ])
		             ifTrue: [
				             exponent < 0
					             ifTrue: [ digits asFloat / (10 raisedTo: exponent negated) asFloat ]
					             ifFalse: [ digits asFloat * (10 raisedTo: exponent) asFloat ] ]
		             ifFalse: [
				             exponent < 0
					             ifTrue: [ (digits / (10 raisedTo: exponent negated)) asFloat ]
					             ifFalse: [ (digits * (10 raisedTo: exponent)) asFloat ] ].
	^ isNegative
		  ifTrue: [ magnitude negated ]
		  ifFalse: [ magnitude ]
]

{ #category : 'accessing' }
SFDecimal >> digits [

	^ digits
]

{ #category : 'converting' }
SFDecimal >> digitsWithPlaces: places [
	"All digits without a point: the last ones, as many as the places, come after it. At least one comes before it."

	| written |
	written := exponent + places >= 0
		ifTrue: [ digits * (10 raisedTo: exponent + places) ]
		ifFalse: [ digits // (10 raisedTo: (exponent + places) negated) ].
	^ written printPaddedWith: $0 to: places + 1
]

{ #category : 'accessing' }
SFDecimal >> exponent [

	^ exponent
]

{ #category : 'printing' }
SFDecimal >> generalString [
	"The text of a number in a cell without a format. A number that needs more than 20 characters has a power of ten."

	| short plain |
	short := self withoutTrailingZeros.
	short digits = 0 ifTrue: [ ^ '0' ].
	short integerDigitCount > 21 ifTrue: [ ^ short scientificString ].
	short integerDigitCount < -20 ifTrue: [ ^ short scientificString ].
	plain := short plainString.
	^ (short integerDigitCount <= 0 and: [
			   plain size > (isNegative
				    ifTrue: [ 21 ]
				    ifFalse: [ 20 ]) ])
		  ifTrue: [ short scientificString ]
		  ifFalse: [ plain ]
]

{ #category : 'accessing' }
SFDecimal >> integerDigitCount [
	"How many digits are before the point. Zero or less means that zeros follow the point."

	^ digits printString size + exponent
]

{ #category : 'accessing' }
SFDecimal >> isNegative [

	^ isNegative
]

{ #category : 'printing' }
SFDecimal >> plainString [
	"All the digits, without a power of ten."

	| written count |
	written := digits printString.
	count := written size + exponent.
	^ String streamContents: [ :stream |
			  isNegative ifTrue: [ stream nextPut: $- ].
			  count <= 0
				  ifTrue: [ stream nextPut: $0 ]
				  ifFalse: [
						  stream << (written first: (count min: written size)).
						  stream next: (exponent max: 0) put: $0 ].
			  exponent < 0 ifTrue: [
					  stream nextPut: $..
					  stream next: (count negated max: 0) put: $0.
					  stream << (written allButFirst: (count max: 0)) ] ]
]

{ #category : 'printing' }
SFDecimal >> printOn: aStream [

	aStream nextPutAll: self generalString
]

{ #category : 'rounding' }
SFDecimal >> raisedToPlaces: places [
	"Round away from zero."

	^ self shiftedToPlaces: places rounding: [ :number :divisor | number + divisor - 1 // divisor ]
]

{ #category : 'rounding' }
SFDecimal >> roundedToPlaces: places [
	"Round to this many places after the point, halves away from zero. A negative number rounds to tens, hundreds, and so on."

	^ self shiftedToPlaces: places rounding: [ :number :divisor | number + (divisor // 2) // divisor ]
]

{ #category : 'converting' }
SFDecimal >> scaledBy: power [
	"The number multiplied by a power of ten."

	^ self class negative: isNegative digits: digits exponent: exponent + power
]

{ #category : 'printing' }
SFDecimal >> scientificString [

	^ self scientificStringWithDigits: 2
]

{ #category : 'printing' }
SFDecimal >> scientificStringWithDigits: count [
	"With at least so many digits in the power."

	| written power |
	written := digits printString.
	power := written size + exponent - 1.
	^ String streamContents: [ :stream |
			  isNegative ifTrue: [ stream nextPut: $- ].
			  stream nextPut: written first.
			  written size > 1 ifTrue: [
					  stream nextPut: $..
					  stream << written allButFirst ].
			  stream
				  nextPut: $E;
				  nextPut: (power < 0
						   ifTrue: [ $- ]
						   ifFalse: [ $+ ]).
			  stream << (power abs printPaddedWith: $0 to: count) ]
]

{ #category : 'initialization' }
SFDecimal >> setNegative: aBoolean digits: anInteger exponent: anExponent [

	isNegative := aBoolean.
	digits := anInteger.
	exponent := anExponent
]

{ #category : 'private' }
SFDecimal >> shiftedToPlaces: places rounding: aBlock [

	| shift |
	shift := places negated - exponent.
	shift <= 0 ifTrue: [ ^ self ].
	^ self class negative: isNegative digits: (aBlock value: digits value: (10 raisedTo: shift)) exponent: places negated
]

{ #category : 'printing' }
SFDecimal >> textWithLongPower [
	"The text of a number as LibreOffice writes it: `1E+020`."

	| short |
	short := self withoutTrailingZeros.
	short digits = 0 ifTrue: [ ^ '0' ].
	^ (short integerDigitCount between: -13 and: 16)
		  ifTrue: [ short plainString ]
		  ifFalse: [ short scientificStringWithDigits: 3 ]
]

{ #category : 'rounding' }
SFDecimal >> truncatedToPlaces: places [

	^ self shiftedToPlaces: places rounding: [ :number :divisor | number // divisor ]
]

{ #category : 'accessing' }
SFDecimal >> withoutTrailingZeros [

	| rest power |
	digits = 0 ifTrue: [ ^ self class negative: isNegative digits: 0 exponent: 0 ].
	rest := digits.
	power := exponent.
	[ rest \\ 10 = 0 ] whileTrue: [
			rest := rest // 10.
			power := power + 1 ].
	^ self class negative: isNegative digits: rest exponent: power
]
