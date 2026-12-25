"
I hold the functions on number systems, bits, units, Bessel functions and complex numbers.

	SFLibrary default at: 'HEX2DEC'
"
Class {
	#name : 'SFEngineeringFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFEngineeringFunctions class >> category [

	^ 'Engineering'
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> angleOf: number [
	"The angle of a complex number, in radians."

	<formula: 'IMARGUMENT(number:value)'>
	| complex |
	complex := self complexFrom: number.
	complex isZero ifTrue: [ self failDivision ].
	^ complex angle
]

{ #category : 'functions' }
SFEngineeringFunctions >> besselI: number order: order [
	"The modified Bessel function of the first kind."

	<formula: 'BESSELI(number:number, order:integer)'>
	self requireNumber: number order: order.
	^ SFNumerics besselI: order at: number
]

{ #category : 'functions' }
SFEngineeringFunctions >> besselJ: number order: order [
	"The Bessel function of the first kind."

	<formula: 'BESSELJ(number:number, order:integer)'>
	self requireNumber: number order: order.
	^ SFNumerics besselJ: order at: number
]

{ #category : 'functions' }
SFEngineeringFunctions >> besselK: number order: order [
	"The modified Bessel function of the second kind."

	<formula: 'BESSELK(number:number, order:integer)'>
	self requireNumber: number order: order.
	number <= 0.0 ifTrue: [ self failNumber ].
	^ SFNumerics besselK: order at: number
]

{ #category : 'functions' }
SFEngineeringFunctions >> besselY: number order: order [
	"The Bessel function of the second kind."

	<formula: 'BESSELY(number:number, order:integer)'>
	self requireNumber: number order: order.
	number <= 0.0 ifTrue: [ self failNumber ].
	^ SFNumerics besselY: order at: number
]

{ #category : 'number systems' }
SFEngineeringFunctions >> binaryFrom: aValue [

	^ self numberFrom: aValue base: 2 limit: 512
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> binaryLogarithmOf: number [
	"The logarithm of a complex number to the base 2."

	<formula: 'IMLOG2(number:value)'>
	^ self logarithmOf: number scaledBy: 1.0 / 2.0 ln
]

{ #category : 'number systems' }
SFEngineeringFunctions >> binaryOf: anInteger places: places [

	^ self
		  textOf: anInteger
		  base: 2
		  limit: 512
		  places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> binaryToDecimal: number [
	"The number that binary digits mean."

	<formula: 'BIN2DEC(number:value)'>
	^ self binaryFrom: number
]

{ #category : 'number systems' }
SFEngineeringFunctions >> binaryToHexadecimal: number places: places [
	"The hexadecimal digits of a binary number."

	<formula: 'BIN2HEX(number:value, places:integer?)'>
	^ self hexadecimalOf: (self binaryFrom: number) places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> binaryToOctal: number places: places [
	"The octal digits of a binary number."

	<formula: 'BIN2OCT(number:value, places:integer?)'>
	^ self octalOf: (self binaryFrom: number) places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> bits: number and: other [
	"The bits that both numbers have."

	<formula: 'BITAND(number:number, other:number)'>
	^ (self bitsOf: number) bitAnd: (self bitsOf: other)
]

{ #category : 'number systems' }
SFEngineeringFunctions >> bits: number or: other [
	"The bits that at least one of the numbers has."

	<formula: 'BITOR(number:number, other:number)'>
	^ (self bitsOf: number) bitOr: (self bitsOf: other)
]

{ #category : 'number systems' }
SFEngineeringFunctions >> bits: number xor: other [
	"The bits that only one of the numbers has."

	<formula: 'BITXOR(number:number, other:number)'>
	^ (self bitsOf: number) bitXor: (self bitsOf: other)
]

{ #category : 'number systems' }
SFEngineeringFunctions >> bitsOf: aNumber [
	"The functions on bits take numbers from 0 to 2^48 - 1 without a fraction."

	(aNumber >= 0.0 and: [ aNumber < 281474976710656.0 and: [ aNumber fractionPart = 0.0 ] ]) ifFalse: [ self failNumber ].
	^ aNumber truncated
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> combine: values with: aBlock [

	| numbers result |
	numbers := values reject: [ :each | each isNil ] thenCollect: [ :each | self complexFrom: each ].
	numbers isEmpty ifTrue: [ self failValue ].
	result := numbers allButFirst inject: numbers first into: aBlock.
	result unit: (self unitOf: numbers).
	^ self textOf: result
]

{ #category : 'functions' }
SFEngineeringFunctions >> complementaryErrorFunctionOf: number [
	"1 minus the error function."

	<formula: 'ERFC(number:number)'>
	<formula: 'ERFC.PRECISE(number:number)'>
	^ SFNumerics complementaryErrorFunctionOf: number
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> complexFrom: aValue [
	"The complex number that a cell keeps as a text, or a number."

	| type text |
	type := aValue sfType.
	type == #number ifTrue: [ ^ SFComplex real: aValue imaginary: 0.0 ].
	type == #empty ifTrue: [ ^ SFComplex real: 0.0 imaginary: 0.0 ].
	(type == #logical and: [ self conventions logicalsAreNumbers not ]) ifTrue: [ self failValue ].
	text := aValue sfTextIn: evaluation.
	^ (SFComplex fromString: text) ifNil: [ self failNumber: 'the text is no complex number' ]
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> conjugateOf: number [
	"The complex number with the other sign of the imaginary part."

	<formula: 'IMCONJUGATE(number:value)'>
	^ self textOf: (self complexFrom: number) conjugate
]

{ #category : 'functions' }
SFEngineeringFunctions >> convert: number from: unit to: other [
	"A number in another unit, such as `mi` and `km`. #N/A when the units are unknown or do not measure the same."

	<formula: 'CONVERT(number:number, from:text, to:text)'>
	| first second |
	first := (SFUnit named: unit) ifNil: [ self failNotAvailable ].
	second := (SFUnit named: other) ifNil: [ self failNotAvailable ].
	^ (first convert: number to: second) ifNil: [ self failNotAvailable ]
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> cosecantOf: number [
	"The cosecant of a complex number."

	<formula: 'IMCSC(number:value)'>
	^ self reciprocalOf: (self complexFrom: number) sin
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> cosineOf: number [
	"The cosine of a complex number."

	<formula: 'IMCOS(number:value)'>
	^ self textOf: (self complexFrom: number) cos
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> cotangentOf: number [
	"The cotangent of a complex number."

	<formula: 'IMCOT(number:value)'>
	^ self reciprocalOf: (self complexFrom: number) tan
]

{ #category : 'number systems' }
SFEngineeringFunctions >> decimalFrom: aValue [

	(aValue sfType == #logical and: [ self conventions logicalsAreNumbers not ]) ifTrue: [ self failValue ].
	^ (aValue sfNumberIn: evaluation) truncated
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> decimalLogarithmOf: number [
	"The logarithm of a complex number to the base 10."

	<formula: 'IMLOG10(number:value)'>
	^ self logarithmOf: number scaledBy: 1.0 / 10.0 ln
]

{ #category : 'number systems' }
SFEngineeringFunctions >> decimalToBinary: number places: places [
	"The binary digits of a number."

	<formula: 'DEC2BIN(number:value, places:integer?)'>
	^ self binaryOf: (self decimalFrom: number) places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> decimalToHexadecimal: number places: places [
	"The hexadecimal digits of a number."

	<formula: 'DEC2HEX(number:value, places:integer?)'>
	^ self hexadecimalOf: (self decimalFrom: number) places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> decimalToOctal: number places: places [
	"The octal digits of a number."

	<formula: 'DEC2OCT(number:value, places:integer?)'>
	^ self octalOf: (self decimalFrom: number) places: places
]

{ #category : 'functions' }
SFEngineeringFunctions >> delta: number with: other [
	"1 when both numbers are equal, and 0 when they are not."

	<formula: 'DELTA(number:number, other:number=0)'>
	^ number = other
		  ifTrue: [ 1.0 ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> difference: number minus: other [
	"The difference of two complex numbers."

	<formula: 'IMSUB(number:value, other:value)'>
	^ self
		  combine: {
				  number.
				  other }
		  with: [ :first :second | first minus: second ]
]

{ #category : 'number systems' }
SFEngineeringFunctions >> digitsFrom: aValue [
	"The digits in a text or in a number."

	| type |
	type := aValue sfType.
	type == #empty ifTrue: [ ^ '0' ].
	type == #logical ifTrue: [
			self conventions logicalsAreNumbers ifFalse: [ self failValue ].
			^ aValue
				  ifTrue: [ '1' ]
				  ifFalse: [ '0' ] ].
	^ aValue sfTextIn: evaluation
]

{ #category : 'functions' }
SFEngineeringFunctions >> errorFunctionFrom: low to: high [
	"The error function between 0 and a number, or between two numbers."

	<formula: 'ERF(low:number, high:number?)'>
	| value |
	value := SFNumerics errorFunctionOf: low.
	^ high ifNil: [ value ] ifNotNil: [ (SFNumerics errorFunctionOf: high) - value ]
]

{ #category : 'functions' }
SFEngineeringFunctions >> errorFunctionOf: number [
	"The error function between 0 and a number."

	<formula: 'ERF.PRECISE(number:number)'>
	^ SFNumerics errorFunctionOf: number
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> exponentialOf: number [
	"The number e raised to a complex power."

	<formula: 'IMEXP(number:value)'>
	^ self textOf: (self complexFrom: number) exp
]

{ #category : 'number systems' }
SFEngineeringFunctions >> hexadecimalFrom: aValue [

	^ self numberFrom: aValue base: 16 limit: 549755813888
]

{ #category : 'number systems' }
SFEngineeringFunctions >> hexadecimalOf: anInteger places: places [

	^ self
		  textOf: anInteger
		  base: 16
		  limit: 549755813888
		  places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> hexadecimalToBinary: number places: places [
	"The binary digits of a hexadecimal number."

	<formula: 'HEX2BIN(number:value, places:integer?)'>
	^ self binaryOf: (self hexadecimalFrom: number) places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> hexadecimalToDecimal: number [
	"The number that hexadecimal digits mean."

	<formula: 'HEX2DEC(number:value)'>
	^ self hexadecimalFrom: number
]

{ #category : 'number systems' }
SFEngineeringFunctions >> hexadecimalToOctal: number places: places [
	"The octal digits of a hexadecimal number."

	<formula: 'HEX2OCT(number:value, places:integer?)'>
	^ self octalOf: (self hexadecimalFrom: number) places: places
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> hyperbolicCosecantOf: number [
	"The hyperbolic cosecant of a complex number."

	<formula: 'IMCSCH(number:value)'>
	^ self reciprocalOf: (self complexFrom: number) sinh
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> hyperbolicCosineOf: number [
	"The hyperbolic cosine of a complex number."

	<formula: 'IMCOSH(number:value)'>
	^ self textOf: (self complexFrom: number) cosh
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> hyperbolicSecantOf: number [
	"The hyperbolic secant of a complex number."

	<formula: 'IMSECH(number:value)'>
	^ self reciprocalOf: (self complexFrom: number) cosh
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> hyperbolicSineOf: number [
	"The hyperbolic sine of a complex number."

	<formula: 'IMSINH(number:value)'>
	^ self textOf: (self complexFrom: number) sinh
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> imaginaryOf: number [
	"The imaginary part of a complex number."

	<formula: 'IMAGINARY(number:value)'>
	^ (self complexFrom: number) imaginary
]

{ #category : 'functions' }
SFEngineeringFunctions >> is: number atLeast: step [
	"1 when the number is not below the step, and 0 when it is."

	<formula: 'GESTEP(number:number, step:number=0)'>
	^ number >= step
		  ifTrue: [ 1.0 ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> lengthOf: number [
	"The absolute value of a complex number."

	<formula: 'IMABS(number:value)'>
	^ (self complexFrom: number) length
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> logarithmOf: aValue scaledBy: aNumber [

	| complex |
	complex := self complexFrom: aValue.
	complex isZero ifTrue: [ self failNumber ].
	^ self textOf: (complex ln scaledBy: aNumber)
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> naturalLogarithmOf: number [
	"The natural logarithm of a complex number."

	<formula: 'IMLN(number:value)'>
	^ self logarithmOf: number scaledBy: 1.0
]

{ #category : 'number systems' }
SFEngineeringFunctions >> numberFrom: aValue base: base limit: limit [
	"At most ten digits. From the limit on they mean a negative number: the complement on two."

	| digits number |
	digits := (self digitsFrom: aValue) asUppercase.
	digits size > 10 ifTrue: [ self failNumber ].
	number := digits inject: 0 into: [ :sum :character |
			          (character digitValue between: 0 and: base - 1) ifFalse: [ self failNumber: 'the text has another digit' ].
			          sum * base + character digitValue ].
	number >= (2 * limit) ifTrue: [ self failNumber ].
	^ number >= limit
		  ifTrue: [ number - (2 * limit) ]
		  ifFalse: [ number ]
]

{ #category : 'number systems' }
SFEngineeringFunctions >> octalFrom: aValue [

	^ self numberFrom: aValue base: 8 limit: 536870912
]

{ #category : 'number systems' }
SFEngineeringFunctions >> octalOf: anInteger places: places [

	^ self
		  textOf: anInteger
		  base: 8
		  limit: 536870912
		  places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> octalToBinary: number places: places [
	"The binary digits of an octal number."

	<formula: 'OCT2BIN(number:value, places:integer?)'>
	^ self binaryOf: (self octalFrom: number) places: places
]

{ #category : 'number systems' }
SFEngineeringFunctions >> octalToDecimal: number [
	"The number that octal digits mean."

	<formula: 'OCT2DEC(number:value)'>
	^ self octalFrom: number
]

{ #category : 'number systems' }
SFEngineeringFunctions >> octalToHexadecimal: number places: places [
	"The hexadecimal digits of an octal number."

	<formula: 'OCT2HEX(number:value, places:integer?)'>
	^ self hexadecimalOf: (self octalFrom: number) places: places
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> power: number to: power [
	"A complex number raised to a power."

	<formula: 'IMPOWER(number:value, power:number)'>
	| complex |
	complex := self complexFrom: number.
	complex isZero ifTrue: [
			power > 0.0 ifFalse: [ self failNumber ].
			^ '0' ].
	^ self textOf: (complex raisedTo: power)
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> productOf: numbers [
	"The product of complex numbers."

	<formula: 'IMPRODUCT(number:values...)'>
	^ self combine: numbers with: [ :product :each | product times: each ]
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> quotient: number by: divisor [
	"A complex number divided by another one."

	<formula: 'IMDIV(number:value, divisor:value)'>
	(self complexFrom: divisor) isZero ifTrue: [ self failNumber ].
	^ self
		  combine: {
				  number.
				  divisor }
		  with: [ :first :second | first dividedBy: second ]
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> real: real imaginary: imaginary unit: unit [
	"The complex number with these two parts, as a text."

	<formula: 'COMPLEX(real:number, imaginary:number, unit:text?="i")'>
	| letter |
	letter := unit ifEmpty: [ 'i' ].
	(#( 'i' 'j' ) includes: letter) ifFalse: [ self failValue: 'the unit is i or j' ].
	^ self textOf: (SFComplex real: real imaginary: imaginary unit: letter)
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> realOf: number [
	"The real part of a complex number."

	<formula: 'IMREAL(number:value)'>
	^ (self complexFrom: number) real
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> reciprocalOf: aComplex [

	aComplex isZero ifTrue: [ self failNumber ].
	^ self textOf: aComplex reciprocal
]

{ #category : 'private' }
SFEngineeringFunctions >> requireNumber: number order: order [
	"Large numbers would need a very long time, and nobody has asked for them. Excel gives this error for some of them too."

	(order < 0 or: [ order > 10000 or: [ number abs > 100000.0 ] ]) ifTrue: [ self failNumber: 'the number or the order is too large' ]
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> secantOf: number [
	"The secant of a complex number."

	<formula: 'IMSEC(number:value)'>
	^ self reciprocalOf: (self complexFrom: number) cos
]

{ #category : 'number systems' }
SFEngineeringFunctions >> shiftLeft: number by: amount [
	"The bits of a number moved to the left, or to the right by a negative amount."

	<formula: 'BITLSHIFT(number:number, amount:integer)'>
	amount abs > 53 ifTrue: [ self failNumber ].
	^ self bitsOf: ((self bitsOf: number) bitShift: amount) asFloat
]

{ #category : 'number systems' }
SFEngineeringFunctions >> shiftRight: number by: amount [
	"The bits of a number moved to the right, or to the left by a negative amount."

	<formula: 'BITRSHIFT(number:number, amount:integer)'>
	^ self shiftLeft: number by: amount negated
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> sineOf: number [
	"The sine of a complex number."

	<formula: 'IMSIN(number:value)'>
	^ self textOf: (self complexFrom: number) sin
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> squareRootOf: number [
	"The square root of a complex number."

	<formula: 'IMSQRT(number:value)'>
	^ self textOf: (self complexFrom: number) sqrt
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> sumOf: numbers [
	"The sum of complex numbers."

	<formula: 'IMSUM(number:values...)'>
	^ self combine: numbers with: [ :sum :each | sum plus: each ]
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> tangentOf: number [
	"The tangent of a complex number."

	<formula: 'IMTAN(number:value)'>
	^ self textOf: (self complexFrom: number) tan
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> textOf: aComplex [

	aComplex isFinite ifFalse: [ self failNumber ].
	^ aComplex asText
]

{ #category : 'number systems' }
SFEngineeringFunctions >> textOf: anInteger base: base limit: limit places: places [
	"A negative number always has ten digits, its complement on two."

	| digits |
	(anInteger between: limit negated and: limit - 1) ifFalse: [ self failNumber: 'the number is too large for ten digits' ].
	anInteger < 0 ifTrue: [ ^ (2 * limit + anInteger printStringBase: base) asUppercase ].
	digits := (anInteger printStringBase: base) asUppercase.
	places ifNil: [ ^ digits ].
	((places between: 1 and: 10) and: [ places >= digits size ]) ifFalse: [ self failNumber ].
	^ digits padLeftTo: places with: $0
]

{ #category : 'complex numbers' }
SFEngineeringFunctions >> unitOf: numbers [
	"All numbers of a sum must have the same unit."

	| units |
	units := (numbers collect: [ :each | each unit ] as: Set) copyWithout: nil.
	units size > 1 ifTrue: [ self failValue: 'the numbers mix the units i and j' ].
	^ units isEmpty
		  ifTrue: [ nil ]
		  ifFalse: [ units anyOne ]
]
