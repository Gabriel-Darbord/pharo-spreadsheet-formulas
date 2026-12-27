"
I hold the functions for the statistics of numbers: averages, deviations, ranks and lines through points.

	SFLibrary default at: 'MEDIAN'
"
Class {
	#name : 'SFStatisticsFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFStatisticsFunctions class >> category [

	^ 'Statistics'
]

{ #category : 'functions' }
SFStatisticsFunctions >> allNumbersOf: values [
	"The numbers of the functions with an A at the end of their names. In cells a text is 0, and TRUE is 1."

	| numbers |
	self stopAtErrorsOf: values.
	numbers := OrderedCollection new.
	values do: [ :value |
			| type |
			type := value sfType.
			(type == #reference or: [ type == #array ])
				ifTrue: [
						value valuesDo: [ :each |
								each sfType == #error ifTrue: [ (value errorFor: self conventions) signal ].
								numbers add: (each sfType == #text
										 ifTrue: [ 0.0 ]
										 ifFalse: [ each sfNumberIn: evaluation ]) ] ]
				ifFalse: [
					numbers add: ((type == #text and: [ self conventions textArgumentIsZero ])
							 ifTrue: [ 0.0 ]
							 ifFalse: [ value sfNumberIn: evaluation ]) ] ].
	^ numbers
]

{ #category : 'functions' }
SFStatisticsFunctions >> average: numbers [
	"The sum of the numbers, divided by how many there are."

	<formula: 'AVERAGE(numbers:numbers...)'>
	numbers isEmpty ifTrue: [ self failDivision ].
	^ (self conventions sumOf: numbers) / numbers size
]

{ #category : 'functions' }
SFStatisticsFunctions >> averageDeviation: numbers [
	"The average of the distances to the mean."

	<formula: 'AVEDEV(numbers:numbers...)'>
	| mean |
	numbers isEmpty ifTrue: [ self failNumber ].
	mean := (self sample: numbers) mean.
	^ (self sample: (numbers collect: [ :each | (each - mean) abs ])) mean
]

{ #category : 'functions' }
SFStatisticsFunctions >> averageOfAll: values [
	"The average, where a text in a cell counts as 0 and TRUE as 1."

	<formula: 'AVERAGEA(values:raw...)'>
	^ (self sample: (self allNumbersOf: values)) mean
]

{ #category : 'functions' }
SFStatisticsFunctions >> averageRank: number in: numbers order: order [
	"The place of a number among others. Equal numbers have the average of their places."

	<formula: 'RANK.AVG(number:number, numbers:numbers, order:number=0)'>
	^ (self rank: number in: numbers order: order) + ((numbers count: [ :each | each = number ]) - 1 / 2.0)
]

{ #category : 'functions' }
SFStatisticsFunctions >> correlation: first with: second [
	"How well a line fits the points, from -1 to 1."

	<formula: 'CORREL(first:matrix, second:matrix)'>
	<formula: 'PEARSON(first:matrix, second:matrix)'>
	| pairs product |
	pairs := self pairsOf: first and: second.
	product := (self sumsOf: pairs first and: pairs first) * (self sumsOf: pairs second and: pairs second).
	product = 0.0 ifTrue: [ self failDivision ].
	^ (self sumsOf: pairs first and: pairs second) / product sqrt
]

{ #category : 'functions' }
SFStatisticsFunctions >> count: values [
	"How many numbers there are."

	<formula: 'COUNT(values:raw...)'>
	| count |
	count := 0.
	values do: [ :value |
			| type |
			type := value sfType.
			(type == #reference or: [ type == #array ])
				ifTrue: [
						value valuesDo: [ :each |
							(each isNumber or: [ self conventions logicalsAreNumbers and: [ each sfType == #logical ] ]) ifTrue: [ count := count + 1 ] ] ]
				ifFalse: [ (self protected: [ value sfNumberIn: evaluation ]) isNumber ifTrue: [ count := count + 1 ] ] ].
	^ count
]

{ #category : 'functions' }
SFStatisticsFunctions >> countAll: values [
	"How many values there are, errors and empty texts too."

	<formula: 'COUNTA(values:values...)'>
	^ values size
]

{ #category : 'functions' }
SFStatisticsFunctions >> countBlank: range [
	"How many cells are empty, or have an empty text."

	<formula: 'COUNTBLANK(range:matrix)'>
	| filled |
	filled := 0.
	range valuesDo: [ :value | value = '' ifFalse: [ filled := filled + 1 ] ].
	^ range size - filled
]

{ #category : 'functions' }
SFStatisticsFunctions >> covariance: first with: second [
	"The average of the products of the distances to the means."

	<formula: 'COVAR(first:matrix, second:matrix)'>
	<formula: 'COVARIANCE.P(first:matrix, second:matrix)'>
	| pairs |
	pairs := self pairsOf: first and: second.
	^ (self sumsOf: pairs first and: pairs second) / pairs first size
]

{ #category : 'functions' }
SFStatisticsFunctions >> determination: first with: second [
	"The square of the correlation."

	<formula: 'RSQ(y:matrix, x:matrix)'>
	^ (self correlation: first with: second) squared
]

{ #category : 'functions' }
SFStatisticsFunctions >> deviation: numbers [
	"The standard deviation of a whole, estimated from a sample."

	<formula: 'STDEV(numbers:numbers...)'>
	<formula: 'STDEV.S(numbers:numbers...)'>
	^ (self sample: numbers) deviation
]

{ #category : 'functions' }
SFStatisticsFunctions >> deviationOfAll: values [
	"STDEV, where a text in a cell counts as 0 and TRUE as 1."

	<formula: 'STDEVA(values:raw...)'>
	^ (self sample: (self allNumbersOf: values)) deviation
]

{ #category : 'functions' }
SFStatisticsFunctions >> exclusivePercentRank: numbers of: number digits: digits [
	"Which part of the numbers is below a number, without 0 and 1."

	<formula: 'PERCENTRANK.EXC(numbers:numbers, number:number, digits:integer=3)'>
	^ self
		  rank: number
		  among: numbers
		  digits: digits
		  do: [ :before | before + 1 / (numbers size + 1) ]
]

{ #category : 'functions' }
SFStatisticsFunctions >> exclusivePercentile: numbers at: fraction [
	"The number below which a part of the numbers are. 0 and 1 are not allowed."

	<formula: 'PERCENTILE.EXC(numbers:numbers, fraction:number)'>
	^ (self sample: numbers) exclusivePercentile: fraction
]

{ #category : 'functions' }
SFStatisticsFunctions >> exclusiveQuartile: numbers at: quarter [
	"One of the three numbers that cut the numbers in four parts: 1 to 3."

	<formula: 'QUARTILE.EXC(numbers:numbers, quarter:integer)'>
	^ (self sample: numbers) exclusivePercentile: quarter / 4.0
]

{ #category : 'functions' }
SFStatisticsFunctions >> fisher: number [
	"The transformation of Fisher."

	<formula: 'FISHER(number:number)'>
	number abs >= 1.0 ifTrue: [ self failNumber ].
	^ (1.0 + number / (1.0 - number)) ln / 2.0
]

{ #category : 'functions' }
SFStatisticsFunctions >> forecast: number y: y x: x [
	"The y that the line which fits the points best has for a new x."

	<formula: 'FORECAST(number:number, y:matrix, x:matrix)'>
	<formula: 'FORECAST.LINEAR(number:number, y:matrix, x:matrix)'>
	| pairs slope |
	pairs := self pairsOf: x and: y.
	slope := (self sumsOf: pairs first and: pairs second) / (self sumsOf: pairs first and: pairs first).
	^ (self sample: pairs second) mean + (slope * (number - (self sample: pairs first) mean))
]

{ #category : 'counting' }
SFStatisticsFunctions >> frequency: matrix classes: classes [
	"How many numbers are in each class: up to the first limit, up to the second one, and above the last one."

	<formula: 'FREQUENCY(numbers:areas, classes:matrix) -> array'>
	| numbers limits sorted counts |
	numbers := self numbersIn: matrix.
	limits := self numbersIn: classes.
	limits isEmpty ifTrue: [ ^ SFArray column: { numbers size asFloat } ].
	sorted := limits asSet asArray sorted.
	counts := Dictionary new.
	numbers do: [ :each |
			| limit |
			limit := sorted detect: [ :one | each <= one ] ifNone: [ nil ].
			counts at: limit put: (counts at: limit ifAbsent: [ 0.0 ]) + 1.0 ].
	"A limit that comes twice counts the first time only."
	^ SFArray column:
		  ((limits collect: [ :each | counts removeKey: each ifAbsent: [ 0.0 ] ] as: Array) copyWith: (counts at: nil ifAbsent: [ 0.0 ]))
]

{ #category : 'functions' }
SFStatisticsFunctions >> geometricMean: numbers [
	"The root of the product of the numbers."

	<formula: 'GEOMEAN(numbers:numbers...)'>
	numbers isEmpty ifTrue: [ self failNumber ].
	(numbers anySatisfy: [ :each | each <= 0.0 ]) ifTrue: [ self failNumber ].
	^ (self sample: (numbers collect: [ :each | each ln ])) mean exp
]

{ #category : 'functions' }
SFStatisticsFunctions >> harmonicMean: numbers [
	"The count of the numbers, divided by the sum of 1/number."

	<formula: 'HARMEAN(numbers:numbers...)'>
	numbers isEmpty ifTrue: [ self failNumber ].
	(numbers anySatisfy: [ :each | each <= 0.0 ]) ifTrue: [ self failNumber ].
	^ numbers size / (self sample: (numbers collect: [ :each | 1.0 / each ])) sum
]

{ #category : 'functions' }
SFStatisticsFunctions >> intercept: y with: x [
	"Where the line that fits the points best meets the y axis."

	<formula: 'INTERCEPT(y:matrix, x:matrix)'>
	^ self forecast: 0.0 y: y x: x
]

{ #category : 'functions' }
SFStatisticsFunctions >> inverseFisher: number [
	"The number that has this transformation of Fisher."

	<formula: 'FISHERINV(number:number)'>
	number abs > 20.0 ifTrue: [ ^ number sign ].
	^ (2.0 * number) exp - 1.0 / ((2.0 * number) exp + 1.0)
]

{ #category : 'functions' }
SFStatisticsFunctions >> kurtosis: numbers [
	"How heavy the ends of the distribution are."

	<formula: 'KURT(numbers:numbers...)'>
	| count deviation sample |
	sample := self sample: numbers.
	count := numbers size.
	count < 4 ifTrue: [ self failDivision ].
	deviation := sample deviation.
	^ (sample sumOfPowers: 4) / (deviation raisedTo: 4) * count * (count + 1) / (count - 1 * (count - 2) * (count - 3))
	  - (3.0 * (count - 1) * (count - 1) / (count - 2 * (count - 3)))
]

{ #category : 'functions' }
SFStatisticsFunctions >> largest: numbers at: position [
	"The largest number, the second largest, and so on."

	<formula: 'LARGE(numbers:numbers, position:number)'>
	^ (self sample: numbers) sorted at: numbers size + 1 - (self place: position in: numbers)
]

{ #category : 'functions' }
SFStatisticsFunctions >> maximum: numbers [
	"The largest number, 0 when there is none."

	<formula: 'MAX(numbers:numbers...)'>
	^ numbers ifEmpty: [ 0.0 ] ifNotEmpty: [ numbers max ]
]

{ #category : 'functions' }
SFStatisticsFunctions >> maximumOfAll: values [
	"The largest number, where a text in a cell counts as 0 and TRUE as 1."

	<formula: 'MAXA(values:raw...)'>
	^ self maximum: (self allNumbersOf: values)
]

{ #category : 'functions' }
SFStatisticsFunctions >> median: numbers [
	"The number in the middle, or the average of the two in the middle."

	<formula: 'MEDIAN(numbers:numbers...)'>
	^ (self sample: numbers) median
]

{ #category : 'functions' }
SFStatisticsFunctions >> minimum: numbers [
	"The smallest number, 0 when there is none."

	<formula: 'MIN(numbers:numbers...)'>
	^ numbers ifEmpty: [ 0.0 ] ifNotEmpty: [ numbers min ]
]

{ #category : 'functions' }
SFStatisticsFunctions >> minimumOfAll: values [
	"The smallest number, where a text in a cell counts as 0 and TRUE as 1."

	<formula: 'MINA(values:raw...)'>
	^ self minimum: (self allNumbersOf: values)
]

{ #category : 'functions' }
SFStatisticsFunctions >> mode: values [
	"The number that comes most often. Of several, the first one. A text never counts, not even the text of a number."

	<formula: 'MODE(numbers:values...)'>
	<formula: 'MODE.SNGL(numbers:values...)'>
	values detect: [ :each | each sfType == #error ] ifFound: [ :error | error signal ].
	^ (self mostFrequentOf: (values select: [ :each | each sfType == #number ])) first
]

{ #category : 'functions' }
SFStatisticsFunctions >> modes: numbers [
	"All the numbers that come most often, below each other, in the order in which they come."

	<formula: 'MODE.MULT(numbers:numbers...) -> array'>
	^ SFArray column: (self mostFrequentOf: numbers)
]

{ #category : 'functions' }
SFStatisticsFunctions >> mostFrequentOf: numbers [
	"The numbers that come most often, in the order in which they come."

	| counts most |
	counts := OrderedDictionary new.
	numbers do: [ :each | counts at: each put: (counts at: each ifAbsent: [ 0 ]) + 1 ].
	most := counts isEmpty
		        ifTrue: [ 0 ]
		        ifFalse: [ counts values max ].
	most < 2 ifTrue: [ self failNotAvailable ].
	^ counts keys select: [ :each | (counts at: each) = most ]
]

{ #category : 'private' }
SFStatisticsFunctions >> numbersIn: aMatrix [

	| numbers |
	numbers := OrderedCollection new.
	aMatrix valuesDo: [ :value |
			value sfType == #error ifTrue: [ (aMatrix errorFor: self conventions) signal ].
			value sfType == #number ifTrue: [ numbers add: value ] ].
	^ numbers
]

{ #category : 'functions' }
SFStatisticsFunctions >> ownDeviation: numbers [
	"The standard deviation of numbers that are the whole."

	<formula: 'STDEVP(numbers:numbers...)'>
	<formula: 'STDEV.P(numbers:numbers...)'>
	^ (self sample: numbers) ownDeviation
]

{ #category : 'functions' }
SFStatisticsFunctions >> ownDeviationOfAll: values [
	"STDEVP, where a text in a cell counts as 0 and TRUE as 1."

	<formula: 'STDEVPA(values:raw...)'>
	^ (self sample: (self allNumbersOf: values)) ownDeviation
]

{ #category : 'functions' }
SFStatisticsFunctions >> ownSkewness: numbers [
	"How far the distribution leans to one side, for numbers that are the whole."

	<formula: 'SKEW.P(numbers:numbers...)'>
	<formula: 'SKEWP(numbers:numbers...)'>
	| sample |
	sample := self sample: numbers.
	numbers size < 3 ifTrue: [ self failDivision ].
	^ (sample sumOfPowers: 3) / (sample ownDeviation raisedTo: 3) / numbers size
]

{ #category : 'functions' }
SFStatisticsFunctions >> ownVariance: numbers [
	"The variance of numbers that are the whole."

	<formula: 'VARP(numbers:numbers...)'>
	<formula: 'VAR.P(numbers:numbers...)'>
	^ (self sample: numbers) ownVariance
]

{ #category : 'functions' }
SFStatisticsFunctions >> ownVarianceOfAll: values [
	"VARP, where a text in a cell counts as 0 and TRUE as 1."

	<formula: 'VARPA(values:raw...)'>
	^ (self sample: (self allNumbersOf: values)) ownVariance
]

{ #category : 'functions' }
SFStatisticsFunctions >> pairsOf: first and: second [
	"Two collections, with the numbers at the places where both have one."

	| numbers others |
	first size = second size ifFalse: [ self failNotAvailable ].
	numbers := OrderedCollection new.
	others := OrderedCollection new.
	1 to: (first usedRows max: second usedRows) * first columns do: [ :index |
			| one other |
			one := index <= first size ifTrue: [ first at: index ].
			other := index <= second size ifTrue: [ second at: index ].
			one sfType == #error ifTrue: [ one signal ].
			other sfType == #error ifTrue: [ other signal ].
			(one isNumber and: [ other isNumber ]) ifTrue: [
					numbers add: one.
					others add: other ] ].
	numbers isEmpty ifTrue: [ self failDivision ].
	^ {
		  numbers.
		  others }
]

{ #category : 'functions' }
SFStatisticsFunctions >> percentRank: numbers of: number digits: digits [
	"Which part of the numbers is below a number, from 0 to 1."

	<formula: 'PERCENTRANK(numbers:numbers, number:number, digits:integer=3)'>
	<formula: 'PERCENTRANK.INC(numbers:numbers, number:number, digits:integer=3)'>
	^ self
		  rank: number
		  among: numbers
		  digits: digits
		  do: [ :before |
				  numbers size = 1
					  ifTrue: [ 1.0 ]
					  ifFalse: [ before / (numbers size - 1) ] ]
]

{ #category : 'functions' }
SFStatisticsFunctions >> percentile: numbers at: fraction [
	"The number below which a part of the numbers are. 0 is the smallest one, and 1 the largest one."

	<formula: 'PERCENTILE(numbers:numbers, fraction:number)'>
	<formula: 'PERCENTILE.INC(numbers:numbers, fraction:number)'>
	^ (self sample: numbers) percentile: fraction
]

{ #category : 'functions' }
SFStatisticsFunctions >> place: position in: numbers [
	"The place from the smallest number, which must exist."

	| place |
	place := position ceiling.
	(place between: 1 and: numbers size) ifFalse: [ self failNumber ].
	^ place
]

{ #category : 'functions' }
SFStatisticsFunctions >> probabilityOf: values with: probabilities from: lowest to: highest [
	"The sum of the probabilities of the values between two limits."

	<formula: 'PROB(values:matrix, probabilities:matrix, lowest:number, highest:number?)'>
	| pairs last sum total |
	pairs := self pairsOf: values and: probabilities.
	last := highest ifNil: [ lowest ].
	sum := total := 0.0.
	pairs first with: pairs second do: [ :value :probability |
			(probability between: 0.0 and: 1.0) ifFalse: [ self failNumber ].
			total := total + probability.
			(value between: lowest and: last) ifTrue: [ sum := sum + probability ] ].
	(total - 1.0) abs > 1.0e-7 ifTrue: [ self failNumber: 'the sum of the probabilities is not 1' ].
	^ sum
]

{ #category : 'functions' }
SFStatisticsFunctions >> quartile: numbers at: quarter [
	"The smallest number, one of the three that cut the numbers in four parts, or the largest number: 0 to 4."

	<formula: 'QUARTILE(numbers:numbers, quarter:integer)'>
	<formula: 'QUARTILE.INC(numbers:numbers, quarter:integer)'>
	^ (self sample: numbers) percentile: quarter / 4.0
]

{ #category : 'functions' }
SFStatisticsFunctions >> rank: number among: numbers digits: digits do: aBlock [
	"The block gets how many numbers are before the number, a fraction too, and answers the rank, which is cut to some digits."

	| sorted before |
	numbers isEmpty ifTrue: [ self failNotAvailable ].
	digits < 1 ifTrue: [ self failNumber ].
	sorted := (self sample: numbers) sorted.
	(number between: sorted first and: sorted last) ifFalse: [ self failNotAvailable ].
	before := sorted count: [ :each | each < number ].
	(sorted includes: number) ifFalse: [
			| below above |
			below := sorted at: before.
			above := sorted at: before + 1.
			before := before - 1 + (number - below / (above - below)) ].
	^ self conventions roundShare: (aBlock value: before asFloat) toDigits: digits
]

{ #category : 'functions' }
SFStatisticsFunctions >> rank: number in: numbers order: order [
	"The place of a number among others. The largest is 1, unless the order is not 0. Equal numbers have the same place."

	<formula: 'RANK(number:number, numbers:numbers, order:number=0)'>
	<formula: 'RANK.EQ(number:number, numbers:numbers, order:number=0)'>
	numbers isEmpty ifTrue: [ self conventions errorOfEmptyRank signal ].
	(numbers includes: number) ifFalse: [ self failNotAvailable ].
	^ (numbers count: [ :each |
			   order = 0.0
				   ifTrue: [ each > number ]
				   ifFalse: [ each < number ] ]) + 1
]

{ #category : 'functions' }
SFStatisticsFunctions >> sample: numbers [

	^ SFSample on: numbers
]

{ #category : 'functions' }
SFStatisticsFunctions >> sampleCovariance: first with: second [
	"The covariance of a whole, estimated from a sample."

	<formula: 'COVARIANCE.S(first:matrix, second:matrix)'>
	| pairs |
	pairs := self pairsOf: first and: second.
	^ (self sumsOf: pairs first and: pairs second) / (pairs first size - 1)
]

{ #category : 'functions' }
SFStatisticsFunctions >> skewness: numbers [
	"How far the distribution leans to one side, estimated from a sample."

	<formula: 'SKEW(numbers:numbers...)'>
	| count sample |
	sample := self sample: numbers.
	count := numbers size.
	count < 3 ifTrue: [ self failDivision ].
	^ (sample sumOfPowers: 3) / (sample deviation raisedTo: 3) * count / (count - 1 * (count - 2))
]

{ #category : 'functions' }
SFStatisticsFunctions >> slope: y with: x [
	"The slope of the line that fits the points best."

	<formula: 'SLOPE(y:matrix, x:matrix)'>
	| pairs |
	pairs := self pairsOf: x and: y.
	^ (self sumsOf: pairs first and: pairs second) / (self sumsOf: pairs first and: pairs first)
]

{ #category : 'functions' }
SFStatisticsFunctions >> smallest: numbers at: position [
	"The smallest number, the second smallest, and so on."

	<formula: 'SMALL(numbers:numbers, position:number)'>
	^ (self sample: numbers) sorted at: (self place: position in: numbers)
]

{ #category : 'functions' }
SFStatisticsFunctions >> squaredDeviations: numbers [
	"The sum of the squares of the distances to the mean."

	<formula: 'DEVSQ(numbers:numbers...)'>
	numbers isEmpty ifTrue: [ self failNumber ].
	^ (self sample: numbers) sumOfPowers: 2
]

{ #category : 'functions' }
SFStatisticsFunctions >> standardError: y with: x [
	"The standard error of the y that the line gives for each x."

	<formula: 'STEYX(y:matrix, x:matrix)'>
	| pairs count product |
	pairs := self pairsOf: x and: y.
	count := pairs first size.
	count < 3 ifTrue: [ self failDivision ].
	product := self sumsOf: pairs first and: pairs second.
	^ ((self sumsOf: pairs second and: pairs second) - (product * product / (self sumsOf: pairs first and: pairs first))
	   / (count - 2)) sqrt
]

{ #category : 'functions' }
SFStatisticsFunctions >> standardize: number mean: mean deviation: deviation [
	"How many standard deviations a number is above the mean."

	<formula: 'STANDARDIZE(number:number, mean:number, deviation:number)'>
	deviation < 0.0 ifTrue: [ self failNumber ].
	deviation = 0.0 ifTrue: [ ^ self conventions standardizeByZero ].
	^ number - mean / deviation
]

{ #category : 'functions' }
SFStatisticsFunctions >> sumsOf: numbers and: others [
	"The sum of the products of the differences to the means."

	| mean otherMean sum |
	mean := (self sample: numbers) mean.
	otherMean := (self sample: others) mean.
	sum := 0.0.
	numbers with: others do: [ :one :other | sum := sum + (one - mean * (other - otherMean)) ].
	^ sum
]

{ #category : 'functions' }
SFStatisticsFunctions >> trimmedMean: numbers without: fraction [
	"The average without a part of the largest and the smallest numbers."

	<formula: 'TRIMMEAN(numbers:numbers, fraction:number)'>
	| count |
	(numbers isEmpty or: [ fraction < 0.0 or: [ fraction >= 1.0 ] ]) ifTrue: [ self failNumber ].
	count := (self conventions floor: numbers size * fraction) // 2.
	^ (self sample: ((self sample: numbers) sorted copyFrom: count + 1 to: numbers size - count)) mean
]

{ #category : 'functions' }
SFStatisticsFunctions >> variance: numbers [
	"The variance of a whole, estimated from a sample."

	<formula: 'VAR(numbers:numbers...)'>
	<formula: 'VAR.S(numbers:numbers...)'>
	^ (self sample: numbers) variance
]

{ #category : 'functions' }
SFStatisticsFunctions >> varianceOfAll: values [
	"VAR, where a text in a cell counts as 0 and TRUE as 1."

	<formula: 'VARA(values:raw...)'>
	^ (self sample: (self allNumbersOf: values)) variance
]
