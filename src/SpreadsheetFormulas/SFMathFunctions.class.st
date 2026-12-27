"
I hold the functions of arithmetic and trigonometry, and the sums.

	SFLibrary default at: 'ROUND'
"
Class {
	#name : 'SFMathFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFMathFunctions class >> category [

	^ 'Mathematics'
]

{ #category : 'functions' }
SFMathFunctions >> absolute: number [
	"The number without its sign."

	<formula: 'ABS(number:number)'>
	^ number abs
]

{ #category : 'private' }
SFMathFunctions >> addCellsOf: anArea to: values skipping: skipped [

	| sheet skipsSubtotals rows |
	sheet := anArea sheet.
	skipsSubtotals := skipped includes: #subtotals.
	rows := (anArea top to: (anArea bottom min: sheet rowCount)) reject: [ :row | self isRow: row of: sheet cells skippedBy: skipped ].
	self conventions rows: rows size columns: (anArea right min: sheet columnCount) - anArea left + 1 do: [ :rowIndex :columnIndex |
			| row column |
			row := rows at: rowIndex.
			column := anArea left + columnIndex - 1.
			(skipsSubtotals and: [ self isSubtotalAtRow: row column: column in: sheet ]) ifFalse: [
				(sheet valueAtRow: row column: column) ifNotNil: [ :value | values add: value ] ] ]
]

{ #category : 'functions' }
SFMathFunctions >> aggregate: function options: options of: arguments [
	"Like SUBTOTAL with more functions: 12 MEDIAN, 13 MODE.SNGL, and with a last argument 14 LARGE, 15 SMALL, 16 PERCENTILE.INC, 17 QUARTILE.INC, 18 PERCENTILE.EXC, 19 QUARTILE.EXC. The options leave out: 0 cells with a subtotal, 1 hidden rows too, 2 errors too, 3 all of them; 4 nothing, 5 hidden rows, 6 errors, 7 both."

	<formula: 'AGGREGATE(function:integer, options:integer, arguments:raw...)'>
	| skipped name |
	((function between: 1 and: 19) and: [ (options between: 0 and: 7) and: [ arguments isNotEmpty ] ]) ifFalse: [ self failValue ].
	skipped := #( #( subtotals ) #( subtotals hidden ) #( subtotals errors ) #( subtotals hidden errors )
	              #(  ) #( hidden ) #( errors ) #( hidden errors ) ) at: options + 1.
	name := self namesOfSubtotals at: function.
	function < 14 ifTrue: [ ^ self call: name with: { (self valuesOf: arguments skipping: skipped) } ].
	arguments size = 2 ifFalse: [ self failValue ].
	^ self call: name with: {
			  (self valuesOf: { arguments first } skipping: skipped).
			  (arguments second sfScalarIn: evaluation) }
]

{ #category : 'private' }
SFMathFunctions >> angleFrom: aNumber [

	(self conventions isAngleTooLarge: aNumber) ifFalse: [ ^ aNumber ].
	^ self conventions logicalsAreNumbers
		  ifTrue: [ self failValue ]
		  ifFalse: [ self failNumber ]
]

{ #category : 'functions' }
SFMathFunctions >> arcCosine: number [
	"The angle that has this cosine."

	<formula: 'ACOS(number:number)'>
	number abs > 1.0 ifTrue: [ self failNumber ].
	^ number arcCos
]

{ #category : 'functions' }
SFMathFunctions >> arcCotangent: number [
	"The angle that has this cotangent, between 0 and pi."

	<formula: 'ACOT(number:number)'>
	^ Float pi / 2.0 - number arcTan
]

{ #category : 'functions' }
SFMathFunctions >> arcSine: number [
	"The angle that has this sine."

	<formula: 'ASIN(number:number)'>
	number abs > 1.0 ifTrue: [ self failNumber ].
	^ number arcSin
]

{ #category : 'functions' }
SFMathFunctions >> arcTangent: number [
	"The angle that has this tangent."

	<formula: 'ATAN(number:number)'>
	^ number arcTan
]

{ #category : 'functions' }
SFMathFunctions >> arcTangentOf: x and: y [
	"The angle between the x axis and the line to a point."

	<formula: 'ATAN2(x:number, y:number)'>
	(x = 0.0 and: [ y = 0.0 ]) ifTrue: [ ^ self conventions angleOfZero ].
	^ y arcTan: x
]

{ #category : 'functions' }
SFMathFunctions >> binaryLogarithm: number [

	| result |
	result := number ln / 2.0 ln.
	^ (2 raisedTo: result rounded) asFloat = number
		  ifTrue: [ result rounded ]
		  ifFalse: [ result ]
]

{ #category : 'functions' }
SFMathFunctions >> binomial: number over: count [
	"Stop as soon as the result is larger than the largest number: it only grows."

	| result |
	result := 1.
	1 to: (count min: number - count) do: [ :index |
			result := result * (number - index + 1) // index.
			result > Float fmax ifTrue: [ self failNumber ] ].
	^ result
]

{ #category : 'functions' }
SFMathFunctions >> ceiling: number significance: significance [
	"The next multiple of the significance, away from zero."

	<formula: 'CEILING(number:number, significance:number)'>
	(number = 0.0 or: [ significance = 0.0 ]) ifTrue: [ ^ 0.0 ].
	(number > 0.0 and: [ significance < 0.0 ]) ifTrue: [ self failNumber ].
	^ significance < 0.0
		  ifTrue: [ self floorOf: number step: significance ]
		  ifFalse: [ self ceilingOf: number step: significance ]
]

{ #category : 'functions' }
SFMathFunctions >> ceilingMath: number significance: significance mode: mode [
	"Round up to a multiple. A mode other than 0 rounds a negative number away from zero."

	<formula: 'CEILING.MATH(number:number, significance:number=1, mode:number=0)'>
	significance = 0.0 ifTrue: [ ^ 0.0 ].
	^ (number < 0.0 and: [ mode ~= 0.0 ])
		  ifTrue: [ self floorOf: number step: significance ]
		  ifFalse: [ self ceilingOf: number step: significance ]
]

{ #category : 'functions' }
SFMathFunctions >> ceilingOf: number step: step [
	"The multiple of the step that is not below the number."

	^ (self conventions floor: number negated / step abs) negated * step abs
]

{ #category : 'functions' }
SFMathFunctions >> ceilingPrecise: number significance: significance [
	"Round up to a multiple. The sign of the significance does not count."

	<formula: 'CEILING.PRECISE(number:number, significance:number=1)'>
	<formula: 'ISO.CEILING(number:number, significance:number=1)'>
	significance = 0.0 ifTrue: [ ^ 0.0 ].
	^ self ceilingOf: number step: significance
]

{ #category : 'functions' }
SFMathFunctions >> combinations: number by: count [
	"In how many ways one can choose a number of things."

	<formula: 'COMBIN(number:integer, count:integer)'>
	(count < 0 or: [ number < count ]) ifTrue: [ self failNumber ].
	^ self binomial: number over: count
]

{ #category : 'functions' }
SFMathFunctions >> cosecant: number [
	"1 divided by the sine."

	<formula: 'CSC(angle:number)'>
	number = 0.0 ifTrue: [ self failDivision ].
	^ 1.0 / (self angleFrom: number) sin
]

{ #category : 'functions' }
SFMathFunctions >> cosine: number [
	"The cosine of an angle in radians."

	<formula: 'COS(angle:number)'>
	^ (SFNumerics cos: (self angleFrom: number))
]

{ #category : 'functions' }
SFMathFunctions >> cotangent: number [
	"The cotangent of an angle in radians."

	<formula: 'COT(angle:number)'>
	number = 0.0 ifTrue: [ self failDivision ].
	^ 1.0 / (SFNumerics tan: (self angleFrom: number))
]

{ #category : 'functions' }
SFMathFunctions >> decimalLogarithm: number [
	"The logarithm to the base 10."

	<formula: 'LOG10(number:number)'>
	| result |
	number <= 0.0 ifTrue: [ self failNumber ].
	result := number log: 10.0.
	"The power of ten itself has an exact logarithm."
	^ (result rounded abs < 300 and: [ (10 raisedTo: result rounded) asFloat = number ])
		  ifTrue: [ result rounded ]
		  ifFalse: [ result ]
]

{ #category : 'functions' }
SFMathFunctions >> degrees: angle [
	"An angle in radians as degrees."

	<formula: 'DEGREES(angle:number)'>
	^ angle * 180.0 / Float pi
]

{ #category : 'functions' }
SFMathFunctions >> doubleFactorial: number [
	"The product of the number and each second integer below it."

	<formula: 'FACTDOUBLE(number:number)'>
	| count |
	count := number truncated.
	(count < 0 or: [ count > 300 ]) ifTrue: [ self failNumber ].
	^ (count to: 1 by: -2) inject: 1 into: [ :product :each | product * each ]
]

{ #category : 'functions' }
SFMathFunctions >> even: number [
	"The next even integer, away from zero."

	<formula: 'EVEN(number:number)'>
	^ number sign * 2 * (number abs / 2.0) ceiling
]

{ #category : 'functions' }
SFMathFunctions >> exponential: number [
	"The number e raised to a power."

	<formula: 'EXP(number:number)'>
	^ number exp
]

{ #category : 'functions' }
SFMathFunctions >> factorFrom: aValue [

	| type |
	type := aValue sfType.
	type == #number ifTrue: [ ^ aValue ].
	type == #error ifTrue: [ ^ aValue signal ].
	^ (type == #logical and: [ self conventions logicalsAreNumbers and: [ aValue ] ])
		  ifTrue: [ 1.0 ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'functions' }
SFMathFunctions >> factorial: number [
	"The product of the integers from 1 to the number."

	<formula: 'FACT(number:number)'>
	(number < 0.0 or: [ number >= 171.0 ]) ifTrue: [ self failNumber ].
	^ number truncated factorial
]

{ #category : 'functions' }
SFMathFunctions >> floor: number significance: significance [
	"The next multiple of the significance, towards zero."

	<formula: 'FLOOR(number:number, significance:number)'>
	number = 0.0 ifTrue: [ ^ 0.0 ].
	significance = 0.0 ifTrue: [ self failDivision ].
	(number > 0.0 and: [ significance < 0.0 ]) ifTrue: [ self failNumber ].
	^ significance < 0.0
		  ifTrue: [ self ceilingOf: number step: significance ]
		  ifFalse: [ self floorOf: number step: significance ]
]

{ #category : 'functions' }
SFMathFunctions >> floorMath: number significance: significance mode: mode [
	"Round down to a multiple. A mode other than 0 rounds a negative number towards zero."

	<formula: 'FLOOR.MATH(number:number, significance:number=1, mode:number=0)'>
	significance = 0.0 ifTrue: [ ^ 0.0 ].
	^ (number < 0.0 and: [ mode ~= 0.0 ])
		  ifTrue: [ self ceilingOf: number step: significance ]
		  ifFalse: [ self floorOf: number step: significance ]
]

{ #category : 'functions' }
SFMathFunctions >> floorOf: number step: step [

	^ (self conventions floor: number / step abs) * step abs
]

{ #category : 'functions' }
SFMathFunctions >> floorPrecise: number significance: significance [
	"Round down to a multiple. The sign of the significance does not count."

	<formula: 'FLOOR.PRECISE(number:number, significance:number=1)'>
	significance = 0.0 ifTrue: [ ^ 0.0 ].
	^ self floorOf: number step: significance
]

{ #category : 'functions' }
SFMathFunctions >> greatestCommonDivisor: numbers [
	"The largest integer that divides all the numbers."

	<formula: 'GCD(numbers:numbers...)'>
	^ (self naturalNumbersFrom: numbers) inject: 0 into: [ :divisor :each | divisor gcd: each ]
]

{ #category : 'functions' }
SFMathFunctions >> hyperbolicCosecant: number [
	"1 divided by the hyperbolic sine."

	<formula: 'CSCH(number:number)'>
	number abs > 710.0 ifTrue: [ ^ 0.0 ].
	^ 1.0 / (self hyperbolicSine: number)
]

{ #category : 'functions' }
SFMathFunctions >> hyperbolicCosine: number [
	"The hyperbolic cosine."

	<formula: 'COSH(number:number)'>
	^ number exp + number negated exp / 2.0
]

{ #category : 'functions' }
SFMathFunctions >> hyperbolicCotangent: number [
	"The hyperbolic cotangent."

	<formula: 'COTH(number:number)'>
	^ 1.0 / (self hyperbolicTangent: number)
]

{ #category : 'functions' }
SFMathFunctions >> hyperbolicSecant: number [
	"1 divided by the hyperbolic cosine."

	<formula: 'SECH(number:number)'>
	number abs > 710.0 ifTrue: [ ^ 0.0 ].
	^ 1.0 / (self hyperbolicCosine: number)
]

{ #category : 'functions' }
SFMathFunctions >> hyperbolicSine: number [
	"The hyperbolic sine."

	<formula: 'SINH(number:number)'>
	^ SFNumerics sinh: number
]

{ #category : 'functions' }
SFMathFunctions >> hyperbolicTangent: number [
	"The hyperbolic tangent."

	<formula: 'TANH(number:number)'>
	number abs > 20.0 ifTrue: [ ^ number sign ].
	^ (self hyperbolicSine: number) / (self hyperbolicCosine: number)
]

{ #category : 'functions' }
SFMathFunctions >> integer: number [
	"The integer below the number."

	<formula: 'INT(number:number)'>
	^ self conventions floor: number
]

{ #category : 'functions' }
SFMathFunctions >> inverseHyperbolicCosine: number [
	"The number that has this hyperbolic cosine."

	<formula: 'ACOSH(number:number)'>
	number < 1.0 ifTrue: [ self failNumber ].
	number > 1.0e8 ifTrue: [ ^ number ln + 2.0 ln ].
	^ self logarithmOfOnePlus: number - 1.0 + (number - 1.0 * (number + 1.0)) sqrt
]

{ #category : 'functions' }
SFMathFunctions >> inverseHyperbolicCotangent: number [
	"The number that has this hyperbolic cotangent."

	<formula: 'ACOTH(number:number)'>
	number abs <= 1.0 ifTrue: [ self failNumber ].
	^ self inverseHyperbolicTangent: 1.0 / number
]

{ #category : 'functions' }
SFMathFunctions >> inverseHyperbolicSine: number [
	"The number that has this hyperbolic sine."

	<formula: 'ASINH(number:number)'>
	| magnitude |
	magnitude := number abs.
	magnitude > 1.0e8 ifTrue: [ ^ number sign * (magnitude ln + 2.0 ln) ].
	^ number sign * (self logarithmOfOnePlus: magnitude + (magnitude * magnitude / (1.0 + (magnitude * magnitude + 1.0) sqrt)))
]

{ #category : 'functions' }
SFMathFunctions >> inverseHyperbolicTangent: number [
	"The number that has this hyperbolic tangent."

	<formula: 'ATANH(number:number)'>
	number abs >= 1.0 ifTrue: [ self failNumber ].
	^ number sign * (self logarithmOfOnePlus: 2.0 * number abs / (1.0 - number abs)) / 2.0
]

{ #category : 'private' }
SFMathFunctions >> isRow: row of: cells skippedBy: skipped [

	(skipped includes: #hidden) ifTrue: [ ^ (cells isRowHidden: row) or: [ cells isRowFiltered: row ] ].
	^ (skipped includes: #filtered) and: [ cells isRowFiltered: row ]
]

{ #category : 'functions' }
SFMathFunctions >> isSubtotalAtRow: row column: column in: aSheet [

	(aSheet formulaCellAtRow: row column: column)
		ifNil: [ ^ false ]
		ifNotNil: [ :cell | cell formula node allNodesDo: [ :node | node isSubtotal ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'functions' }
SFMathFunctions >> leastCommonMultiple: numbers [
	"The smallest integer that all the numbers divide."

	<formula: 'LCM(numbers:numbers...)'>
	^ (self naturalNumbersFrom: numbers) inject: 1 into: [ :multiple :each |
			  each = 0
				  ifTrue: [ 0 ]
				  ifFalse: [
						  multiple = 0
							  ifTrue: [ 0 ]
							  ifFalse: [ multiple lcm: each ] ] ]
]

{ #category : 'functions' }
SFMathFunctions >> logarithm: number base: base [
	"The logarithm to a base, which is 10 when it is not given."

	<formula: 'LOG(number:number, base:number=10)'>
	(number <= 0.0 or: [ base <= 0.0 ]) ifTrue: [ self failNumber ].
	base = 1.0 ifTrue: [ self failDivision ].
	base = 10.0 ifTrue: [ ^ self decimalLogarithm: number ].
	^ base = 2.0
		  ifTrue: [ self binaryLogarithm: number ]
		  ifFalse: [ number ln / base ln ]
]

{ #category : 'private' }
SFMathFunctions >> logarithmOfOnePlus: x [

	^ SFNumerics logOfOnePlus: x
]

{ #category : 'private' }
SFMathFunctions >> mayRoman: smaller standBefore: larger form: form [
	"The arguments are indexes in M D C L X V I. In the form 0, C stands before D and M, X before L and C, and I before V and X. Each higher form allows the next smaller sign too."

	| classic |
	classic := larger + 1 // 2 * 2 + 1.
	^ smaller between: classic and: classic + form
]

{ #category : 'functions' }
SFMathFunctions >> multinomial: numbers [
	"The factorial of the sum, divided by the factorials of the numbers."

	<formula: 'MULTINOMIAL(numbers:numbers...)'>
	| total result |
	total := 0.
	result := 1.
	numbers do: [ :each |
			each < 0.0 ifTrue: [ self failNumber ].
			total := total + each truncated.
			result := result * (self binomial: total over: each truncated) ].
	^ result
]

{ #category : 'functions' }
SFMathFunctions >> namesOfSubtotals [

	^ #( 'AVERAGE' 'COUNT' 'COUNTA' 'MAX' 'MIN' 'PRODUCT' 'STDEV.S' 'STDEV.P' 'SUM' 'VAR.S' 'VAR.P' 'MEDIAN' 'MODE.SNGL' 'LARGE'
	     'SMALL' 'PERCENTILE.INC' 'QUARTILE.INC' 'PERCENTILE.EXC' 'QUARTILE.EXC' )
]

{ #category : 'functions' }
SFMathFunctions >> naturalLogarithm: number [
	"The logarithm to the base e."

	<formula: 'LN(number:number)'>
	number <= 0.0 ifTrue: [ self failNumber ].
	^ number ln
]

{ #category : 'functions' }
SFMathFunctions >> naturalNumbersFrom: numbers [

	numbers isEmpty ifTrue: [ self failValue ].
	^ numbers collect: [ :each |
			  (each < 0.0 or: [ each >= 9007199254740992.0 ]) ifTrue: [ self failNumber ].
			  each truncated ]
]

{ #category : 'functions' }
SFMathFunctions >> number: text [
	"The number that a text in Roman digits means."

	<formula: 'ARABIC(text:text)'>
	| digits isNegative total |
	digits := text trimBoth asUppercase.
	isNegative := digits beginsWith: '-'.
	isNegative ifTrue: [ digits := digits allButFirst ].
	digits := digits asArray collect: [ :character |
			          | index |
			          index := 'MDCLXVI' indexOf: character.
			          index = 0 ifTrue: [ self failValue ].
			          #( 1000 500 100 50 10 5 1 ) at: index ].
	total := 0.
	digits withIndexDo: [ :digit :index |
			total := (index < digits size and: [ (digits at: index + 1) > digit ])
				         ifTrue: [ total - digit ]
				         ifFalse: [ total + digit ] ].
	^ isNegative
		  ifTrue: [ total negated ]
		  ifFalse: [ total ]
]

{ #category : 'functions' }
SFMathFunctions >> number: text ofBase: base [
	"The number that a text means in a base from 2 to 36."

	<formula: 'DECIMAL(text:text, base:integer)'>
	| digits |
	(base between: 2 and: 36) ifFalse: [ self failNumber ].
	digits := text trimBoth asUppercase.
	(base = 16 and: [ digits beginsWith: '0X' ]) ifTrue: [ digits := digits allButFirst: 2 ].
	(base = 16 and: [ digits beginsWith: 'X' ]) ifTrue: [ digits := digits allButFirst ].
	((base = 16 and: [ digits endsWith: 'H' ]) or: [ base = 2 and: [ digits endsWith: 'B' ] ]) ifTrue: [ digits := digits allButLast ].
	^ digits inject: 0 into: [ :value :character |
			  | digit |
			  digit := character digitValue.
			  (digit between: 0 and: base - 1) ifFalse: [ self failNumber: 'the text has another digit' ].
			  value * base + digit ]
]

{ #category : 'functions' }
SFMathFunctions >> odd: number [
	"The next odd integer, away from zero."

	<formula: 'ODD(number:number)'>
	number = 0.0 ifTrue: [ ^ 1.0 ].
	^ number sign * (2 * (number abs - 1.0 / 2.0) ceiling + 1)
]

{ #category : 'functions' }
SFMathFunctions >> pairsOf: first and: second do: aBlock [
	"The sum of what the block answers for each two numbers at the same place. A row and a column with as many values fit too."

	| terms add |
	terms := OrderedCollection new.
	add := [ :one :other |
	       one sfType == #error ifTrue: [ one signal ].
	       other sfType == #error ifTrue: [ other signal ].
	       (one isNumber and: [ other isNumber ]) ifTrue: [ terms add: (aBlock value: one value: other) ] ].
	(first rows = second rows and: [ first columns = second columns ])
		ifTrue: [
			1 to: (first usedRows min: second usedRows) do: [ :row |
				1 to: first columns do: [ :column | add value: (first atRow: row column: column) value: (second atRow: row column: column) ] ] ]
		ifFalse: [
			first rows * first columns = (second rows * second columns) ifFalse: [ self failNotAvailable ].
			first asSFArray contents with: second asSFArray contents do: add ].
	terms isEmpty ifTrue: [ self failDivision ].
	^ self conventions sumOf: terms
]

{ #category : 'functions' }
SFMathFunctions >> permutations: number by: count [
	"In how many ways one can choose a number of things, when the order counts."

	<formula: 'PERMUT(number:integer, count:integer)'>
	(count < 0 or: [ number < count ]) ifTrue: [ self failNumber ].
	^ self productOf: (number - count + 1 to: number)
]

{ #category : 'functions' }
SFMathFunctions >> pi [
	"The number pi."

	<formula: 'PI()'>
	^ Float pi
]

{ #category : 'functions' }
SFMathFunctions >> power: number to: exponent [
	"The number raised to a power."

	<formula: 'POWER(number:number, power:number)'>
	^ self raise: number to: exponent
]

{ #category : 'functions' }
SFMathFunctions >> product: numbers [
	"The product of the numbers."

	<formula: 'PRODUCT(numbers:numbers...)'>
	numbers isEmpty ifTrue: [ ^ 0.0 ].
	^ numbers inject: 1.0 into: [ :product :each | product * each ]
]

{ #category : 'private' }
SFMathFunctions >> productOf: factors [
	"The product of integers. Stop as soon as it is larger than the largest number."

	| product |
	product := 1.
	factors do: [ :each |
			product := product * each.
			product > Float fmax ifTrue: [ self failNumber ] ].
	^ product
]

{ #category : 'functions' }
SFMathFunctions >> quotient: number by: divisor [
	"The integer part of a division."

	<formula: 'QUOTIENT(number:number, divisor:number)'>
	divisor = 0.0 ifTrue: [ self failDivision ].
	^ (number / divisor) truncated
]

{ #category : 'functions' }
SFMathFunctions >> radians: angle [
	"An angle in degrees as radians."

	<formula: 'RADIANS(angle:number)'>
	^ angle * Float pi / 180.0
]

{ #category : 'functions' }
SFMathFunctions >> raise: aNumber to: anExponent [

	| result |
	result := self conventions raise: aNumber to: anExponent.
	^ result isNumber
		  ifTrue: [ result ]
		  ifFalse: [ result signal ]
]

{ #category : 'functions' }
SFMathFunctions >> random [
	"A random number from 0, and smaller than 1."

	<formula: 'RAND()'>
	<volatile>
	^ evaluation host nextRandom
]

{ #category : 'functions' }
SFMathFunctions >> randomFrom: lowest to: highest [
	"A random integer between two numbers."

	<formula: 'RANDBETWEEN(lowest:number, highest:number)'>
	<volatile>
	| first last |
	first := lowest ceiling.
	last := highest floor.
	first > last ifTrue: [ self failNumber ].
	^ first + (evaluation host nextRandom * (last - first + 1)) floor
]

{ #category : 'functions' }
SFMathFunctions >> remainder: number by: divisor [
	"What is left after a division. It has the sign of the divisor."

	<formula: 'MOD(number:number, divisor:number)'>
	divisor = 0.0 ifTrue: [ self failDivision ].
	^ self conventions remainderOf: number by: divisor
]

{ #category : 'functions' }
SFMathFunctions >> repeatedCombinations: number by: count [
	"In how many ways one can choose a number of things, each as often as one likes."

	<formula: 'COMBINA(number:integer, count:integer)'>
	(number < 0 or: [ count < 0 ]) ifTrue: [ self failNumber ].
	count = 0 ifTrue: [ ^ 1.0 ].
	number = 0 ifTrue: [ ^ 0.0 ].
	^ self binomial: number + count - 1 over: count
]

{ #category : 'functions' }
SFMathFunctions >> repeatedPermutations: number by: count [
	"In how many ways one can choose a number of things, when the order counts and each may come again."

	<formula: 'PERMUTATIONA(number:integer, count:integer)'>
	(number < 0 or: [ count < 0 ]) ifTrue: [ self failNumber ].
	^ number asFloat raisedTo: count
]

{ #category : 'functions' }
SFMathFunctions >> roman: number form: form [
	"The number in Roman digits. The form, from 0 to 4, makes the text shorter."

	<formula: 'ROMAN(number:integer, form:any=0)'>
	| simplification |
	simplification := form == true
		                  ifTrue: [ 0 ]
		                  ifFalse: [
				                  form == false
					                  ifTrue: [ 4 ]
					                  ifFalse: [ (form sfNumberIn: evaluation) truncated ] ].
	((number between: 0 and: 3999) and: [ simplification between: 0 and: 4 ]) ifFalse: [ self failValue ].
	^ self romanDigitsOf: number form: simplification
]

{ #category : 'functions' }
SFMathFunctions >> romanDigitsOf: number form: form [
	"Each step takes the largest number that may be written. A higher form lets a small sign stand before much larger ones."

	| signs values rest |
	signs := 'MDCLXVI'.
	values := #( 1000 500 100 50 10 5 1 ).
	rest := number.
	^ String streamContents: [ :stream |
			  [ rest > 0 ] whileTrue: [
					  | step |
					  step := self
						          romanStepFor: rest
						          values: values
						          signs: signs
						          form: form.
					  stream << step value.
					  rest := rest - step key ] ]
]

{ #category : 'functions' }
SFMathFunctions >> romanStepFor: rest values: values signs: signs form: form [
	"An association of a number and how it is written, such as 90 and XC."

	| best |
	best := 0 -> ''.
	values withIndexDo: [ :value :index |
			(value <= rest and: [ value > best key ]) ifTrue: [ best := value -> (String with: (signs at: index)) ].
			1 to: values size do: [ :smaller |
					| before |
					before := values at: smaller.
					(before < value and: [
						 (self mayRoman: smaller standBefore: index form: form) and: [ value - before <= rest and: [ value - before > best key ] ] ])
						ifTrue: [ best := value - before -> (String with: (signs at: smaller) with: (signs at: index)) ] ] ].
	^ best
]

{ #category : 'functions' }
SFMathFunctions >> round: number toMultipleOf: multiple [
	"The nearest multiple."

	<formula: 'MROUND(number:number, multiple:number)'>
	(number = 0.0 or: [ multiple = 0.0 ]) ifTrue: [ ^ 0.0 ].
	(number sign = multiple sign or: [ self conventions takesMultiplesOfOtherSign ]) ifFalse: [ self failNumber: 'the numbers have different signs' ].
	^ multiple * (self conventions round: number / multiple toPlaces: 0)
]

{ #category : 'functions' }
SFMathFunctions >> round: number toPlaces: places [
	"Round to a number of places after the point. A negative number rounds to tens or hundreds."

	<formula: 'ROUND(number:number, places:integer=0)'>
	^ self conventions round: number toPlaces: places
]

{ #category : 'functions' }
SFMathFunctions >> roundDown: number toPlaces: places [
	"Cut the places after the given one."

	<formula: 'ROUNDDOWN(number:number, places:integer=0)'>
	<formula: 'TRUNC(number:number, places:integer=0)'>
	^ self conventions truncate: number toPlaces: places
]

{ #category : 'functions' }
SFMathFunctions >> roundUp: number toPlaces: places [
	"Round away from zero."

	<formula: 'ROUNDUP(number:number, places:integer=0)'>
	^ self conventions raise: number awayToPlaces: places
]

{ #category : 'functions' }
SFMathFunctions >> secant: number [
	"1 divided by the cosine."

	<formula: 'SEC(angle:number)'>
	^ 1.0 / (SFNumerics cos: (self angleFrom: number))
]

{ #category : 'functions' }
SFMathFunctions >> seriesSumOf: x from: power step: step coefficients: coefficients [
	"The sum of a power series: a1*x^n + a2*x^(n+m) + ..."

	<formula: 'SERIESSUM(x:number, power:number, step:number, coefficients:numbers)'>
	| exponent |
	self require: (x ~= 0.0 or: [ power ~= 0.0 ]).
	exponent := power - step.
	^ self conventions sumOf: (coefficients collect: [ :each |
				   exponent := exponent + step.
				   each * (self raise: x to: exponent) ])
]

{ #category : 'functions' }
SFMathFunctions >> share: part of: whole [
	"The sum of some values divided by the sum of all."

	<formula: 'PERCENTOF(part:numbers, whole:numbers)'>
	| sum |
	sum := self conventions sumOf: whole.
	sum = 0.0 ifTrue: [ self failDivision ].
	^ (self conventions sumOf: part) / sum
]

{ #category : 'functions' }
SFMathFunctions >> sign: number [
	"1 for a positive number, -1 for a negative one, and 0 for zero."

	<formula: 'SIGN(number:number)'>
	^ number sign
]

{ #category : 'functions' }
SFMathFunctions >> sine: number [
	"The sine of an angle in radians."

	<formula: 'SIN(angle:number)'>
	^ (self angleFrom: number) sin
]

{ #category : 'functions' }
SFMathFunctions >> squareRoot: number [
	"The square root."

	<formula: 'SQRT(number:number)'>
	number < 0.0 ifTrue: [ self failNumber ].
	^ number sqrt
]

{ #category : 'functions' }
SFMathFunctions >> squareRootOfPi: number [
	"The square root of the number times pi."

	<formula: 'SQRTPI(number:number)'>
	number < 0.0 ifTrue: [ self failNumber ].
	^ (number * Float pi) sqrt
]

{ #category : 'functions' }
SFMathFunctions >> subtotal: function of: references [
	"A sum, a mean and so on of cells, without the cells that have a subtotal themselves. The rows of a filter do not count, and with 101 to 111 the hidden rows do not either. 1 AVERAGE, 2 COUNT, 3 COUNTA, 4 MAX, 5 MIN, 6 PRODUCT, 7 STDEV.S, 8 STDEV.P, 9 SUM, 10 VAR.S, 11 VAR.P."

	<formula: 'SUBTOTAL(function:integer, references:reference...)'>
	| number |
	number := function > 100
		          ifTrue: [ function - 100 ]
		          ifFalse: [ function ].
	(number between: 1 and: 11) ifFalse: [ self failValue ].
	^ self call: (self namesOfSubtotals at: number) with: { (self valuesOf: references skipping: (function > 100
				    ifTrue: [ #( subtotals filtered hidden ) ]
				    ifFalse: [ #( subtotals filtered ) ])) }
]

{ #category : 'functions' }
SFMathFunctions >> sum: numbers [
	"The sum of the numbers."

	<formula: 'SUM(numbers:numbers...)'>
	^ self conventions sumOf: numbers
]

{ #category : 'functions' }
SFMathFunctions >> sumOfProducts: matrices [
	"Multiply the values at the same place of the arrays, and add the products. What is no number counts as zero."

	<formula: 'SUMPRODUCT(arrays:matrix...)'>
	| rows columns products |
	rows := matrices first rows.
	columns := matrices first columns.
	(matrices allSatisfy: [ :each | each rows = rows and: [ each columns = columns ] ]) ifFalse: [
		self failValue: 'the arrays have different sizes' ].
	products := OrderedCollection new.
	self conventions
		rows: (matrices inject: rows into: [ :least :each | least min: each usedRows ])
		columns: columns
		do: [ :row :column |
				| product |
				product := 1.0.
				matrices do: [ :each | product := product * (self factorFrom: (each atRow: row column: column)) ].
				products add: product ].
	^ self conventions sumOf: products
]

{ #category : 'functions' }
SFMathFunctions >> sumOfSquareDifferences: first with: second [
	"The sum of x^2-y^2 for the numbers at the same place."

	<formula: 'SUMX2MY2(x:matrix, y:matrix)'>
	^ self pairsOf: first and: second do: [ :x :y | x * x - (y * y) ]
]

{ #category : 'functions' }
SFMathFunctions >> sumOfSquareSums: first with: second [
	"The sum of x^2+y^2 for the numbers at the same place."

	<formula: 'SUMX2PY2(x:matrix, y:matrix)'>
	^ self pairsOf: first and: second do: [ :x :y | x * x + (y * y) ]
]

{ #category : 'functions' }
SFMathFunctions >> sumOfSquaredDifferences: first with: second [
	"The sum of (x-y)^2 for the numbers at the same place."

	<formula: 'SUMXMY2(x:matrix, y:matrix)'>
	^ self pairsOf: first and: second do: [ :x :y | x - y * (x - y) ]
]

{ #category : 'functions' }
SFMathFunctions >> sumOfSquares: numbers [
	"The sum of the squares of the numbers."

	<formula: 'SUMSQ(numbers:numbers...)'>
	^ self conventions sumOf: (numbers collect: [ :each | each * each ])
]

{ #category : 'functions' }
SFMathFunctions >> tangent: number [
	"The tangent of an angle in radians."

	<formula: 'TAN(angle:number)'>
	^ (SFNumerics tan: (self angleFrom: number))
]

{ #category : 'functions' }
SFMathFunctions >> text: number inBase: base length: length [
	"The number written in a base from 2 to 36."

	<formula: 'BASE(number:number, base:integer, length:integer=0)'>
	((base between: 2 and: 36) and: [ number >= 0.0 and: [ number < 9007199254740992.0 and: [ length between: 0 and: 255 ] ] ])
		ifFalse: [ self failNumber ].
	^ (number truncated printStringBase: base) asUppercase padLeftTo: length with: $0
]

{ #category : 'functions' }
SFMathFunctions >> valuesOf: arguments skipping: skipped [
	"The values that count, as one row."

	| values |
	values := OrderedCollection new.
	arguments do: [ :argument |
			argument sfType == #reference
				ifTrue: [ argument areas do: [ :area | self addCellsOf: area to: values skipping: skipped ] ]
				ifFalse: [
						argument sfType == #array
							ifTrue: [ argument valuesDo: [ :value | values add: value ] ]
							ifFalse: [ values add: argument ] ] ].
	(skipped includes: #errors) ifTrue: [ values := values reject: [ :value | value sfType == #error ] ].
	^ SFArray row: (values ifEmpty: [ { nil } ])
]
