"
I am a complex number of the functions IMSUM, IMPOWER and so on. A cell keeps me as a text, such as `3+4i`. My unit is `i` or `j`, or nil when I have no imaginary part to write.

	((SFComplex fromString: '3+4i') times: (SFComplex fromString: '2i')) asString >>> '-8+6i'
"
Class {
	#name : 'SFComplex',
	#superclass : 'Object',
	#instVars : [
		'real',
		'imaginary',
		'unit'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFComplex class >> fromString: aString [
	"Nil when the text is no complex number."

	| unit body cut real imaginary |
	aString isEmpty ifTrue: [ ^ nil ].
	('ij' includes: aString last) ifFalse: [ ^ (self numberFrom: aString) ifNotNil: [ :number | self real: number imaginary: 0.0 ] ].
	unit := aString last asString.
	body := aString allButLast.
	cut := self startOfLastNumberIn: body.
	real := cut = 1
		        ifTrue: [ 0.0 ]
		        ifFalse: [ self numberFrom: (body copyFrom: 1 to: cut - 1) ].
	imaginary := body copyFrom: cut to: body size.
	imaginary := (#( '' '+' ) includes: imaginary)
		             ifTrue: [ 1.0 ]
		             ifFalse: [
				             imaginary = '-'
					             ifTrue: [ -1.0 ]
					             ifFalse: [ self numberFrom: imaginary ] ].
	(real isNil or: [ imaginary isNil ]) ifTrue: [ ^ nil ].
	^ self real: real imaginary: imaginary unit: unit
]

{ #category : 'instance creation' }
SFComplex class >> length: aNumber angle: anAngle unit: aStringOrNil [

	^ self real: aNumber * (SFNumerics cos: anAngle) imaginary: aNumber * anAngle sin unit: aStringOrNil
]

{ #category : 'private' }
SFComplex class >> numberFrom: aString [

	| digits |
	(aString matchesRegex: '[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?') ifFalse: [ ^ nil ].
	digits := (aString copyWithoutAll: '+') asLowercase.
	(digits beginsWith: '.') ifTrue: [ digits := '0' , digits ].
	(digits beginsWith: '-.') ifTrue: [ digits := '-0' , (digits allButFirst) ].
	^ digits asNumber asFloat
]

{ #category : 'instance creation' }
SFComplex class >> real: aNumber imaginary: anotherNumber [

	^ self real: aNumber imaginary: anotherNumber unit: nil
]

{ #category : 'instance creation' }
SFComplex class >> real: aNumber imaginary: anotherNumber unit: aStringOrNil [

	^ self new setReal: aNumber asFloat imaginary: anotherNumber asFloat unit: aStringOrNil
]

{ #category : 'instance creation' }
SFComplex class >> startOfLastNumberIn: aString [
	"The place of the last sign that is not the sign of an exponent."

	aString size to: 2 by: -1 do: [ :index |
	(('+-' includes: (aString at: index)) and: [ ('eE' includes: (aString at: index - 1)) not ]) ifTrue: [ ^ index ] ].
	^ 1
]

{ #category : 'accessing' }
SFComplex >> angle [

	^ imaginary arcTan: real
]

{ #category : 'converting' }
SFComplex >> asText [
	"The text that a cell keeps: `3+4i`, `-i`, `2`."

	^ String streamContents: [ :stream |
			  (real ~= 0.0 or: [ imaginary = 0.0 ]) ifTrue: [ stream << (SFDecimal fromFloat: real) generalString ].
			  imaginary = 0.0 ifFalse: [
					  (imaginary > 0.0 and: [ real ~= 0.0 ]) ifTrue: [ stream << '+' ].
					  stream << (imaginary = 1.0
						   ifTrue: [ '' ]
						   ifFalse: [
								   imaginary = -1.0
									   ifTrue: [ '-' ]
									   ifFalse: [ (SFDecimal fromFloat: imaginary) generalString ] ]).
					  stream << (unit ifNil: [ 'i' ]) ] ]
]

{ #category : 'arithmetic' }
SFComplex >> conjugate [

	^ self real: real imaginary: imaginary negated
]

{ #category : 'functions' }
SFComplex >> cos [

	^ self real: (SFNumerics cos: real) * (SFNumerics cosh: imaginary) imaginary: (real sin * (SFNumerics sinh: imaginary)) negated
]

{ #category : 'functions' }
SFComplex >> cosh [

	^ self real: (SFNumerics cosh: real) * (SFNumerics cos: imaginary) imaginary: (SFNumerics sinh: real) * imaginary sin
]

{ #category : 'arithmetic' }
SFComplex >> dividedBy: aComplex [
	"The way of R. L. Smith, which avoids numbers that are too large."

	| ratio divisor |
	aComplex isZero ifTrue: [ ^ ZeroDivide new signalWithDividend: self ].
	aComplex real abs >= aComplex imaginary abs ifTrue: [
			ratio := aComplex imaginary / aComplex real.
			divisor := aComplex imaginary * ratio + aComplex real.
			^ self real: imaginary * ratio + real / divisor imaginary: imaginary - (real * ratio) / divisor ].
	ratio := aComplex real / aComplex imaginary.
	divisor := aComplex real * ratio + aComplex imaginary.
	^ self real: real * ratio + imaginary / divisor imaginary: imaginary * ratio - real / divisor
]

{ #category : 'functions' }
SFComplex >> exp [

	^ self class length: real exp angle: imaginary unit: unit
]

{ #category : 'accessing' }
SFComplex >> imaginary [

	^ imaginary
]

{ #category : 'testing' }
SFComplex >> isFinite [

	^ real isFinite and: [ imaginary isFinite ]
]

{ #category : 'testing' }
SFComplex >> isZero [

	^ real = 0.0 and: [ imaginary = 0.0 ]
]

{ #category : 'accessing' }
SFComplex >> length [
	"The distance from zero. The larger part is taken out, so that its square does not become too large."

	| large small |
	large := real abs max: imaginary abs.
	large = 0.0 ifTrue: [ ^ 0.0 ].
	small := (real abs min: imaginary abs) / large.
	^ large * (small * small + 1.0) sqrt
]

{ #category : 'functions' }
SFComplex >> ln [

	^ self real: self length ln imaginary: self angle
]

{ #category : 'arithmetic' }
SFComplex >> minus: aComplex [

	^ self real: real - aComplex real imaginary: imaginary - aComplex imaginary
]

{ #category : 'arithmetic' }
SFComplex >> plus: aComplex [

	^ self real: real + aComplex real imaginary: imaginary + aComplex imaginary
]

{ #category : 'printing' }
SFComplex >> printOn: aStream [

	aStream << self asText
]

{ #category : 'functions' }
SFComplex >> raisedTo: aNumber [

	^ self class length: (self length raisedTo: aNumber) angle: self angle * aNumber unit: unit
]

{ #category : 'accessing' }
SFComplex >> real [

	^ real
]

{ #category : 'private' }
SFComplex >> real: aNumber imaginary: anotherNumber [
	"A number with my unit."

	^ self class real: aNumber imaginary: anotherNumber unit: unit
]

{ #category : 'arithmetic' }
SFComplex >> reciprocal [

	^ (self real: 1.0 imaginary: 0.0) dividedBy: self
]

{ #category : 'arithmetic' }
SFComplex >> scaledBy: aNumber [

	^ self real: real * aNumber imaginary: imaginary * aNumber
]

{ #category : 'initialization' }
SFComplex >> setReal: aNumber imaginary: anotherNumber unit: aStringOrNil [

	real := aNumber.
	imaginary := anotherNumber.
	unit := aStringOrNil
]

{ #category : 'functions' }
SFComplex >> sin [

	^ self real: real sin * (SFNumerics cosh: imaginary) imaginary: (SFNumerics cos: real) * (SFNumerics sinh: imaginary)
]

{ #category : 'functions' }
SFComplex >> sinh [

	^ self real: (SFNumerics sinh: real) * (SFNumerics cos: imaginary) imaginary: (SFNumerics cosh: real) * imaginary sin
]

{ #category : 'functions' }
SFComplex >> sqrt [

	| part |
	self isZero ifTrue: [ ^ self ].
	part := (self length + real abs / 2.0) sqrt.
	real >= 0.0 ifTrue: [ ^ self real: part imaginary: imaginary / (2.0 * part) ].
	^ self real: imaginary abs / (2.0 * part) imaginary: (imaginary < 0.0
			   ifTrue: [ part negated ]
			   ifFalse: [ part ])
]

{ #category : 'functions' }
SFComplex >> tan [
	"The quotient of sine and cosine would lose digits when the imaginary part is large."

	| divisor |
	imaginary abs > 300.0 ifTrue: [ ^ self real: 0.0 imaginary: imaginary sign asFloat ].
	divisor := (SFNumerics cos: 2.0 * real) + (SFNumerics cosh: 2.0 * imaginary).
	^ self real: (2.0 * real) sin / divisor imaginary: (SFNumerics sinh: 2.0 * imaginary) / divisor
]

{ #category : 'arithmetic' }
SFComplex >> times: aComplex [

	^ self
		  real: real * aComplex real - (imaginary * aComplex imaginary)
		  imaginary: real * aComplex imaginary + (imaginary * aComplex real)
]

{ #category : 'accessing' }
SFComplex >> unit [
	"i, j or nil."

	^ unit
]

{ #category : 'accessing' }
SFComplex >> unit: aStringOrNil [

	unit := aStringOrNil
]
