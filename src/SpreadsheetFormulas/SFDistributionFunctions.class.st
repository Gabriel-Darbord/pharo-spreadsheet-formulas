"
I hold the functions for the distributions of probability, and the tests that use them.

	SFLibrary default at: 'NORM.DIST'
"
Class {
	#name : 'SFDistributionFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFDistributionFunctions class >> category [

	^ 'Distributions and tests'
]

{ #category : 'continuous' }
SFDistributionFunctions >> beta: x alpha: alpha beta: beta isCumulative: isCumulative low: low high: high [
	"The beta distribution between two limits: the share below x, or the density."

	<formula: 'BETA.DIST(x:number, alpha:number, beta:number, isCumulative:logical, low:number=0, high:number=1)'>
	| width place rest |
	self require: (alpha > 0.0 and: [ beta > 0.0 and: [ low < high ] ]).
	self require: (x between: low and: high).
	width := high - low.
	place := x - low / width.
	rest := high - x / width.
	isCumulative ifTrue: [
			^ SFNumerics
				  betaShareOf: alpha
				  and: beta
				  at: place
				  complement: rest ].
	(place = 0.0 or: [ rest = 0.0 ]) ifTrue: [
			| power |
			power := place = 0.0
				         ifTrue: [ alpha ]
				         ifFalse: [ beta ].
			power < 1.0 ifTrue: [ self failDivision ].
			^ power = 1.0
				  ifTrue: [
						  (place = 0.0
							   ifTrue: [ beta ]
							   ifFalse: [ alpha ]) / width ]
				  ifFalse: [ 0.0 ] ].
	^ (SFNumerics
		   betaDensityFactorOf: alpha
		   and: beta
		   at: place
		   complement: rest) / (place * rest * width)
]

{ #category : 'continuous' }
SFDistributionFunctions >> betaPlaceOf: share alpha: alpha beta: beta low: low high: high [
	"The number below which a share of a beta distribution lies."

	<formula: 'BETA.INV(share:number, alpha:number, beta:number, low:number=0, high:number=1)'>
	<formula: 'BETAINV(share:number, alpha:number, beta:number, low:number=0, high:number=1)'>
	self require: (share >= 0.0 and: [ share <= 1.0 and: [ alpha > 0.0 and: [ beta > 0.0 and: [ low < high ] ] ] ]).
	^ (SFNumerics
		   placeWhere: [ :x | SFNumerics betaShareOf: alpha and: beta at: x ]
		   reaches: share
		   from: 0.0
		   to: 1.0) * (high - low) + low
]

{ #category : 'discrete' }
SFDistributionFunctions >> binomial: count trials: trials probability: probability isCumulative: isCumulative [
	"The binomial distribution: the probability of up to a count of successes, or of exactly that count."

	<formula: 'BINOM.DIST(count:integer, trials:integer, probability:number, isCumulative:logical)'>
	<formula: 'BINOMDIST(count:integer, trials:integer, probability:number, isCumulative:logical)'>
	self require: (count >= 0 and: [ count <= trials and: [ probability between: 0.0 and: 1.0 ] ]).
	^ isCumulative
		  ifTrue: [ self binomialShareUpTo: count trials: trials probability: probability ]
		  ifFalse: [ SFNumerics binomialTermOf: count asFloat trials: trials asFloat probability: probability ]
]

{ #category : 'discrete' }
SFDistributionFunctions >> binomialCountFor: trials probability: probability share: share [
	"The smallest count of successes whose binomial distribution reaches a share."

	<formula: 'BINOM.INV(trials:integer, probability:number, share:number)'>
	<formula: 'CRITBINOM(trials:integer, probability:number, share:number)'>
	| low high |
	self require: (trials >= 0 and: [ probability >= 0.0 and: [ probability <= 1.0 and: [ share between: 0.0 and: 1.0 ] ] ]).
	share = 1.0 ifTrue: [
			^ probability = 0.0
				  ifTrue: [ 0 ]
				  ifFalse: [ trials ] ].
	low := 0.
	high := trials.
	[ low < high ] whileTrue: [
			| middle |
			middle := low + high // 2.
			(self binomialShareUpTo: middle trials: trials probability: probability) >= share
				ifTrue: [ high := middle ]
				ifFalse: [ low := middle + 1 ] ].
	^ low
]

{ #category : 'discrete' }
SFDistributionFunctions >> binomialOf: trials probability: probability from: low to: high [
	"The probability of a count of successes, or of a count between two numbers."

	<formula: 'BINOM.DIST.RANGE(trials:integer, probability:number, low:integer, high:integer?)'>
	<formula: 'B(trials:integer, probability:number, low:integer, high:integer?)'>
	| last |
	last := high ifNil: [ low ].
	self require:
		(trials >= 0 and: [ probability >= 0.0 and: [ probability <= 1.0 and: [ low >= 0 and: [ last between: low and: trials ] ] ] ]).
	last - low < 1000 ifTrue: [
			^ (low to: last)
				  inject: 0.0
				  into: [ :sum :count | sum + (SFNumerics binomialTermOf: count asFloat trials: trials asFloat probability: probability) ] ].
	^ (self binomialShareUpTo: last trials: trials probability: probability)
	  - (self binomialShareUpTo: low - 1 trials: trials probability: probability)
]

{ #category : 'discrete' }
SFDistributionFunctions >> binomialShareUpTo: count trials: trials probability: probability [

	count < 0 ifTrue: [ ^ 0.0 ].
	count >= trials ifTrue: [ ^ 1.0 ].
	^ SFNumerics
		  betaShareOf: (trials - count) asFloat
		  and: count + 1.0
		  at: 1.0 - probability
		  complement: probability
]

{ #category : 'continuous' }
SFDistributionFunctions >> chiSquare: x degrees: degrees isCumulative: isCumulative [
	"The chi-square distribution: the share below x, or the density."

	<formula: 'CHISQ.DIST(x:number, degrees:integer, isCumulative:logical=TRUE)'>
	self require: (degrees between: 1 and: 10000000000).
	^ self
		  gamma: x
		  shape: degrees / 2.0
		  scale: 2.0
		  isCumulative: isCumulative
]

{ #category : 'continuous' }
SFDistributionFunctions >> chiSquarePlaceOf: share degrees: degrees [
	"The number below which a share of the chi-square distribution lies."

	<formula: 'CHISQ.INV(share:number, degrees:integer)'>
	self require: (share >= 0.0 and: [ share < 1.0 and: [ degrees between: 1 and: 10000000000 ] ]).
	^ share = 0.0
		  ifTrue: [ 0.0 ]
		  ifFalse: [ (self gammaPlaceOf: share shape: degrees / 2.0) * 2.0 ]
]

{ #category : 'continuous' }
SFDistributionFunctions >> chiSquarePlaceOfUpper: share degrees: degrees [
	"The number above which a share of the chi-square distribution lies."

	<formula: 'CHISQ.INV.RT(share:number, degrees:integer)'>
	<formula: 'CHIINV(share:number, degrees:integer)'>
	| shape |
	self require: (share > 0.0 and: [ share <= 1.0 and: [ degrees between: 1 and: 10000000000 ] ]).
	share = 1.0 ifTrue: [ ^ 0.0 ].
	shape := degrees / 2.0.
	^ (SFNumerics
		   placeAboveZeroWhere: [ :x | (SFNumerics upperGammaShareOf: shape at: x) negated ]
		   reaches: share negated
		   near: shape) * 2.0
]

{ #category : 'continuous' }
SFDistributionFunctions >> chiSquareShareAbove: x degrees: degrees [
	"The share of the chi-square distribution above x."

	<formula: 'CHISQ.DIST.RT(x:number, degrees:integer)'>
	self require: (degrees between: 1 and: 10000000000).
	self require: x >= 0.0.
	^ SFNumerics upperGammaShareOf: degrees / 2.0 at: x / 2.0
]

{ #category : 'normal' }
SFDistributionFunctions >> confidence: alpha deviation: deviation size: size [
	"Half of the width of the confidence interval of a mean, for a normal distribution."

	<formula: 'CONFIDENCE(alpha:number, deviation:number, size:integer)'>
	<formula: 'CONFIDENCE.NORM(alpha:number, deviation:number, size:integer)'>
	self require: (alpha > 0.0 and: [ alpha < 1.0 and: [ deviation > 0.0 and: [ size >= 1 ] ] ]).
	^ (SFNumerics normalPlaceOf: alpha / 2.0) negated * deviation / size asFloat sqrt
]

{ #category : 'continuous' }
SFDistributionFunctions >> exponential: x rate: rate isCumulative: isCumulative [
	"The exponential distribution: the share below x, or the density."

	<formula: 'EXPON.DIST(x:number, rate:number, isCumulative:logical)'>
	<formula: 'EXPONDIST(x:number, rate:number, isCumulative:logical)'>
	self require: rate > 0.0.
	x < 0.0 ifTrue: [
			self require: self conventions acceptsNumbersOutsideDistribution.
			^ 0.0 ].
	^ isCumulative
		  ifTrue: [ (SFNumerics expMinusOne: (rate * x) negated) negated ]
		  ifFalse: [ rate * (rate * x) negated exp ]
]

{ #category : 'samples' }
SFDistributionFunctions >> fisher: x first: first second: second isCumulative: isCumulative [
	"The F distribution: the share below x, or the density."

	<formula: 'F.DIST(x:number, first:integer, second:integer, isCumulative:logical=TRUE)'>
	| all |
	self requireDegrees: first and: second.
	self require: x >= 0.0.
	all := first * x + second.
	isCumulative ifTrue: [
			^ SFNumerics
				  betaShareOf: first / 2.0
				  and: second / 2.0
				  at: first * x / all
				  complement: second / all ].
	x = 0.0 ifTrue: [
			first < 2 ifTrue: [ self failDivision ].
			^ first = 2
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ].
	^ (SFNumerics
		   betaDensityFactorOf: first / 2.0
		   and: second / 2.0
		   at: first * x / all
		   complement: second / all) / x
]

{ #category : 'samples' }
SFDistributionFunctions >> fisherPlaceOf: share first: first second: second [
	"The number below which a share of the F distribution lies."

	<formula: 'F.INV(share:number, first:integer, second:integer)'>
	self requireDegrees: first and: second.
	self require: (share >= 0.0 and: [ share < 1.0 ]).
	share = 0.0 ifTrue: [ ^ 0.0 ].
	^ SFNumerics
		  placeAboveZeroWhere: [ :x |
				  self
					  fisher: x
					  first: first
					  second: second
					  isCumulative: true ]
		  reaches: share
		  near: 1.0
]

{ #category : 'samples' }
SFDistributionFunctions >> fisherPlaceOfUpper: share first: first second: second [
	"The number above which a share of the F distribution lies."

	<formula: 'F.INV.RT(share:number, first:integer, second:integer)'>
	<formula: 'FINV(share:number, first:integer, second:integer)'>
	self requireDegrees: first and: second.
	self require: (share > 0.0 and: [ share <= 1.0 ]).
	share = 1.0 ifTrue: [ ^ 0.0 ].
	^ SFNumerics
		  placeAboveZeroWhere: [ :x | (self fisherShareAbove: x first: first second: second) negated ]
		  reaches: share negated
		  near: 1.0
]

{ #category : 'samples' }
SFDistributionFunctions >> fisherShareAbove: x first: first second: second [
	"The share of the F distribution above x."

	<formula: 'F.DIST.RT(x:number, first:integer, second:integer)'>
	<formula: 'FDIST(x:number, first:integer, second:integer)'>
	| all |
	self requireDegrees: first and: second.
	self require: x >= 0.0.
	all := first * x + second.
	^ SFNumerics
		  betaShareOf: second / 2.0
		  and: first / 2.0
		  at: second / all
		  complement: first * x / all
]

{ #category : 'continuous' }
SFDistributionFunctions >> gamma: x shape: shape scale: scale isCumulative: isCumulative [
	"The gamma distribution: the share below x, or the density."

	<formula: 'GAMMA.DIST(x:number, shape:number, scale:number, isCumulative:logical)'>
	self require: (shape > 0.0 and: [ scale > 0.0 ]).
	self require: x >= 0.0.
	isCumulative ifTrue: [ ^ SFNumerics lowerGammaShareOf: shape at: x / scale ].
	x = 0.0 ifTrue: [
			shape < 1.0 ifTrue: [ self failDivision ].
			^ shape = 1.0
				  ifTrue: [ 1.0 / scale ]
				  ifFalse: [ 0.0 ] ].
	^ (SFNumerics poissonTermOf: shape mean: x / scale) * shape / x
]

{ #category : 'continuous' }
SFDistributionFunctions >> gammaOf: number [
	"The gamma function, which is the factorial of the number before for an integer."

	<formula: 'GAMMA(number:number)'>
	self require: (number <= 0.0 and: [ number fractionPart = 0.0 ]) not.
	^ SFNumerics gamma: number
]

{ #category : 'continuous' }
SFDistributionFunctions >> gammaPlaceOf: share shape: shape [

	^ SFNumerics placeAboveZeroWhere: [ :x | SFNumerics lowerGammaShareOf: shape at: x ] reaches: share near: shape
]

{ #category : 'continuous' }
SFDistributionFunctions >> gammaPlaceOf: share shape: shape scale: scale [
	"The number below which a share of a gamma distribution lies."

	<formula: 'GAMMA.INV(share:number, shape:number, scale:number)'>
	<formula: 'GAMMAINV(share:number, shape:number, scale:number)'>
	self require: (share >= 0.0 and: [ share < 1.0 and: [ shape > 0.0 and: [ scale > 0.0 ] ] ]).
	share = 0.0 ifTrue: [ ^ 0.0 ].
	^ (self gammaPlaceOf: share shape: shape) * scale
]

{ #category : 'samples' }
SFDistributionFunctions >> hypergeometric: count sample: sample successes: successes population: population isCumulative: isCumulative [
	"The probability of a count of successes in a sample that is not put back, or of up to that count."

	<formula: 'HYPGEOM.DIST(count:integer, sample:integer, successes:integer, population:integer, isCumulative:logical)'>
	<formula: 'HYPGEOMDIST(count:integer, sample:integer, successes:integer, population:integer, isCumulative:logical=FALSE)'>
	| least most |
	self require: (count >= 0 and: [
			 sample >= 0 and: [ successes >= 0 and: [ population >= 1 and: [ sample <= population and: [ successes <= population ] ] ] ] ]).
	least := sample + successes - population max: 0.
	most := sample min: successes.
	self require: count <= sample.
	(count between: least and: most) ifFalse: [
			self require: self conventions acceptsNumbersOutsideDistribution.
			^ (isCumulative and: [ count > most ])
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ].
	isCumulative ifFalse: [
			^ self
				  hypergeometricTermOf: count
				  sample: sample
				  successes: successes
				  population: population ].
	^ (least to: count) inject: 0.0 into: [ :sum :each |
			  sum + (self
				   hypergeometricTermOf: each
				   sample: sample
				   successes: successes
				   population: population) ]
]

{ #category : 'discrete' }
SFDistributionFunctions >> hypergeometricTermOf: count sample: sample successes: successes population: population [

	| share |
	share := sample asFloat / population.
	^ (SFNumerics binomialTermOf: count asFloat trials: successes asFloat probability: share)
	  * (SFNumerics binomialTermOf: (sample - count) asFloat trials: (population - successes) asFloat probability: share)
	  / (SFNumerics binomialTermOf: sample asFloat trials: population asFloat probability: share)
]

{ #category : 'continuous' }
SFDistributionFunctions >> logOfGamma: number [
	"The natural logarithm of the gamma function."

	<formula: 'GAMMALN(number:number)'>
	<formula: 'GAMMALN.PRECISE(number:number)'>
	self require: number > 0.0.
	^ SFNumerics logOfGamma: number
]

{ #category : 'normal' }
SFDistributionFunctions >> lognormal: x mean: mean deviation: deviation isCumulative: isCumulative [
	"The distribution of a number whose logarithm has a normal distribution."

	<formula: 'LOGNORM.DIST(x:number, mean:number, deviation:number, isCumulative:logical)'>
	<formula: 'LOGNORMDIST(x:number, mean:number=0, deviation:number=1, isCumulative:logical=TRUE)'>
	| place |
	self require: deviation > 0.0.
	x <= 0.0 ifTrue: [
			self require: (isCumulative and: [ self conventions acceptsNumbersOutsideDistribution ]).
			^ 0.0 ].
	place := x ln - mean / deviation.
	^ isCumulative
		  ifTrue: [ SFNumerics normalShareBelow: place ]
		  ifFalse: [ (SFNumerics normalDensityAt: place) / deviation / x ]
]

{ #category : 'normal' }
SFDistributionFunctions >> lognormalPlaceOf: share mean: mean deviation: deviation [
	"The number below which a share of a lognormal distribution lies."

	<formula: 'LOGNORM.INV(share:number, mean:number=0, deviation:number=1)'>
	<formula: 'LOGINV(share:number, mean:number=0, deviation:number=1)'>
	^ (self normalPlaceOf: share mean: mean deviation: deviation) exp
]

{ #category : 'discrete' }
SFDistributionFunctions >> negativeBinomial: failures successes: successes probability: probability isCumulative: isCumulative [
	"The probability of up to a count of failures before so many successes, or of exactly that count."

	<formula: 'NEGBINOM.DIST(failures:integer, successes:integer, probability:number, isCumulative:logical)'>
	self require: (failures >= 0 and: [ successes >= 1 and: [ probability between: 0.0 and: 1.0 ] ]).
	isCumulative ifTrue: [
			^ SFNumerics
				  betaShareOf: successes asFloat
				  and: failures + 1.0
				  at: probability
				  complement: 1.0 - probability ].
	^ (SFNumerics binomialTermOf: successes asFloat trials: (failures + successes) asFloat probability: probability) * successes
	  / (failures + successes)
]

{ #category : 'normal' }
SFDistributionFunctions >> normal: x mean: mean deviation: deviation isCumulative: isCumulative [
	"The normal distribution: the share below x, or the density."

	<formula: 'NORM.DIST(x:number, mean:number, deviation:number, isCumulative:logical)'>
	<formula: 'NORMDIST(x:number, mean:number, deviation:number, isCumulative:logical=TRUE)'>
	| place |
	self require: deviation > 0.0.
	place := x - mean / deviation.
	^ isCumulative
		  ifTrue: [ SFNumerics normalShareBelow: place ]
		  ifFalse: [ (SFNumerics normalDensityAt: place) / deviation ]
]

{ #category : 'normal' }
SFDistributionFunctions >> normalPlaceOf: share mean: mean deviation: deviation [
	"The number below which a share of a normal distribution lies."

	<formula: 'NORM.INV(share:number, mean:number, deviation:number)'>
	<formula: 'NORMINV(share:number, mean:number, deviation:number)'>
	self require: (deviation > 0.0 and: [ share > 0.0 and: [ share < 1.0 ] ]).
	^ (SFNumerics normalPlaceOf: share) * deviation + mean
]

{ #category : 'continuous' }
SFDistributionFunctions >> olderBeta: x alpha: alpha beta: beta low: low high: high isCumulative: isCumulative [
	"The beta distribution between two limits: the share below x."

	<formula: 'BETADIST(x:number, alpha:number, beta:number, low:number=0, high:number=1, isCumulative:logical=TRUE)'>
	(x between: low and: high) ifFalse: [
			self require: (alpha > 0.0 and: [ beta > 0.0 and: [ low < high ] ]).
			self require: self conventions acceptsNumbersOutsideDistribution.
			^ (isCumulative and: [ x > high ])
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ].
	^ self
		  beta: x
		  alpha: alpha
		  beta: beta
		  isCumulative: isCumulative
		  low: low
		  high: high
]

{ #category : 'continuous' }
SFDistributionFunctions >> olderChiSquare: x degrees: degrees isCumulative: isCumulative [
	"The chi-square distribution of OpenFormula: the share below x, or the density."

	<formula: 'CHISQDIST(x:number, degrees:integer, isCumulative:logical=TRUE)'>
	self require: (degrees between: 1 and: 10000000000).
	^ self
		  olderGamma: x
		  shape: degrees / 2.0
		  scale: 2.0
		  isCumulative: isCumulative
]

{ #category : 'continuous' }
SFDistributionFunctions >> olderChiSquareShareAbove: x degrees: degrees [
	"The share of the chi-square distribution above x."

	<formula: 'CHIDIST(x:number, degrees:integer)'>
	(x < 0.0 and: [ self conventions acceptsNumbersOutsideDistribution ]) ifFalse: [ ^ self chiSquareShareAbove: x degrees: degrees ].
	self require: degrees >= 1.
	^ 1.0
]

{ #category : 'continuous' }
SFDistributionFunctions >> olderGamma: x shape: shape scale: scale isCumulative: isCumulative [
	"The gamma distribution: the share below x, or the density."

	<formula: 'GAMMADIST(x:number, shape:number, scale:number, isCumulative:logical)'>
	x < 0.0 ifTrue: [
			self require: (shape > 0.0 and: [ scale > 0.0 ]).
			self require: self conventions acceptsNumbersOutsideDistribution.
			^ 0.0 ].
	^ self
		  gamma: x
		  shape: shape
		  scale: scale
		  isCumulative: isCumulative
]

{ #category : 'discrete' }
SFDistributionFunctions >> olderNegativeBinomial: failures successes: successes probability: probability [
	"The probability of a count of failures before so many successes."

	<formula: 'NEGBINOMDIST(failures:integer, successes:integer, probability:number)'>
	^ self
		  negativeBinomial: failures
		  successes: successes
		  probability: probability
		  isCumulative: false
]

{ #category : 'samples' }
SFDistributionFunctions >> olderStudent: x degrees: degrees tails: tails [
	"The share of the distribution of Student in one or in both tails."

	<formula: 'TDIST(x:number, degrees:integer, tails:integer)'>
	| both |
	self require: (tails between: 1 and: 2).
	both := self studentShareInBothTails: x degrees: degrees.
	^ tails = 2
		  ifTrue: [ both ]
		  ifFalse: [ both / 2.0 ]
]

{ #category : 'discrete' }
SFDistributionFunctions >> poisson: count mean: mean isCumulative: isCumulative [
	"The distribution of Poisson: the probability of up to a count, or of exactly that count."

	<formula: 'POISSON.DIST(count:integer, mean:number, isCumulative:logical)'>
	<formula: 'POISSON(count:integer, mean:number, isCumulative:logical=TRUE)'>
	self require: (count >= 0 and: [ mean >= 0.0 ]).
	isCumulative ifFalse: [ ^ SFNumerics poissonTermOf: count asFloat mean: mean ].
	^ mean = 0.0
		  ifTrue: [ 1.0 ]
		  ifFalse: [ SFNumerics upperGammaShareOf: count + 1.0 at: mean ]
]

{ #category : 'continuous' }
SFDistributionFunctions >> raise: aNumber to: aPower [

	(aNumber = 0.0 and: [ aPower = 0.0 ]) ifTrue: [ ^ 1.0 ].
	^ (self conventions raise: aNumber to: aPower) sfNumberIn: evaluation
]

{ #category : 'samples' }
SFDistributionFunctions >> requireDegrees: first and: second [

	self require: (first >= 1 and: [ second >= 1 and: [ first <= 10000000000 and: [ second <= 10000000000 ] ] ])
]

{ #category : 'normal' }
SFDistributionFunctions >> standardNormal: x isCumulative: isCumulative [
	"The normal distribution with the mean 0 and the deviation 1."

	<formula: 'NORM.S.DIST(x:number, isCumulative:logical)'>
	^ isCumulative
		  ifTrue: [ SFNumerics normalShareBelow: x ]
		  ifFalse: [ SFNumerics normalDensityAt: x ]
]

{ #category : 'normal' }
SFDistributionFunctions >> standardNormalDensityAt: x [
	"The density of the standard normal distribution."

	<formula: 'PHI(x:number)'>
	^ SFNumerics normalDensityAt: x
]

{ #category : 'normal' }
SFDistributionFunctions >> standardNormalPlaceOf: share [
	"The number below which a share of the standard normal distribution lies."

	<formula: 'NORM.S.INV(share:number)'>
	<formula: 'NORMSINV(share:number)'>
	self require: (share > 0.0 and: [ share < 1.0 ]).
	^ SFNumerics normalPlaceOf: share
]

{ #category : 'normal' }
SFDistributionFunctions >> standardNormalShareBelow: x [
	"The share of the standard normal distribution below x."

	<formula: 'NORMSDIST(x:number)'>
	^ SFNumerics normalShareBelow: x
]

{ #category : 'normal' }
SFDistributionFunctions >> standardNormalShareFromMeanTo: x [
	"The share of the standard normal distribution between 0 and x."

	<formula: 'GAUSS(x:number)'>
	^ (SFNumerics errorFunctionOf: x / 2.0 sqrt) / 2.0
]

{ #category : 'samples' }
SFDistributionFunctions >> student: x degrees: degrees isCumulative: isCumulative [
	"The distribution of Student: the share below x, or the density."

	<formula: 'T.DIST(x:number, degrees:integer, isCumulative:logical)'>
	| tail |
	self requireDegrees: degrees and: 1.
	isCumulative ifFalse: [
			| all |
			all := x * x + degrees.
			x = 0.0 ifTrue: [ ^ (0.0 - (SFNumerics logOfBeta: degrees / 2.0 and: 0.5)) exp / degrees asFloat sqrt ].
			^ (SFNumerics
				   betaDensityFactorOf: 0.5
				   and: degrees / 2.0
				   at: x * x / all
				   complement: degrees / all) / x abs ].
	tail := (self studentShareInBothTails: x abs degrees: degrees) / 2.0.
	^ x > 0.0
		  ifTrue: [ 1.0 - tail ]
		  ifFalse: [ tail ]
]

{ #category : 'normal' }
SFDistributionFunctions >> studentConfidence: alpha deviation: deviation size: size [
	"Half of the width of the confidence interval of a mean, for the distribution of Student."

	<formula: 'CONFIDENCE.T(alpha:number, deviation:number, size:integer)'>
	self require: (alpha > 0.0 and: [ alpha < 1.0 and: [ deviation > 0.0 and: [ size >= 1 ] ] ]).
	size = 1 ifTrue: [ self failDivision ].
	^ (self studentPlaceOfBothTails: alpha degrees: size - 1) * deviation / size asFloat sqrt
]

{ #category : 'samples' }
SFDistributionFunctions >> studentPlaceOf: share degrees: degrees [
	"The number below which a share of the distribution of Student lies."

	<formula: 'T.INV(share:number, degrees:integer)'>
	| place |
	self requireDegrees: degrees and: 1.
	self require: (share > 0.0 and: [ share < 1.0 ]).
	place := (share between: 0.25 and: 0.75)
		         ifTrue: [ self studentPlaceOfCenter: (1.0 - (2.0 * share)) abs degrees: degrees ]
		         ifFalse: [ self studentPlaceOfBothTails: (share min: 1.0 - share) * 2.0 degrees: degrees ].
	^ share < 0.5
		  ifTrue: [ place negated ]
		  ifFalse: [ place ]
]

{ #category : 'samples' }
SFDistributionFunctions >> studentPlaceOfBothTails: share degrees: degrees [
	"The number that leaves a share of the distribution of Student in both tails."

	<formula: 'T.INV.2T(share:number, degrees:integer)'>
	<formula: 'TINV(share:number, degrees:integer)'>
	self requireDegrees: degrees and: 1.
	self require: (share > 0.0 and: [ share <= 1.0 ]).
	share > 0.5 ifTrue: [ ^ self studentPlaceOfCenter: 1.0 - share degrees: degrees ].
	^ SFNumerics
		  placeAboveZeroWhere: [ :x | (self studentShareInBothTails: x degrees: degrees) negated ]
		  reaches: share negated
		  near: 1.0
]

{ #category : 'samples' }
SFDistributionFunctions >> studentPlaceOfCenter: share degrees: degrees [
	"The number x for which a share of the distribution lies between -x and x. For a small x this keeps more digits than the tails."

	share = 0.0 ifTrue: [ ^ 0.0 ].
	^ SFNumerics
		  placeAboveZeroWhere: [ :x |
				  | all |
				  all := x * x + degrees.
				  SFNumerics
					  betaShareOf: 0.5
					  and: degrees / 2.0
					  at: x * x / all
					  complement: degrees / all ]
		  reaches: share
		  near: 1.0
]

{ #category : 'samples' }
SFDistributionFunctions >> studentShareAbove: x degrees: degrees [
	"The share of the distribution of Student above x."

	<formula: 'T.DIST.RT(x:number, degrees:integer)'>
	^ self student: x negated degrees: degrees isCumulative: true
]

{ #category : 'samples' }
SFDistributionFunctions >> studentShareInBothTails: x degrees: degrees [
	"The share of the distribution of Student below -x and above x."

	<formula: 'T.DIST.2T(x:number, degrees:integer)'>
	| all |
	self requireDegrees: degrees and: 1.
	self require: x >= 0.0.
	all := x * x + degrees.
	^ SFNumerics
		  betaShareOf: degrees / 2.0
		  and: 0.5
		  at: degrees / all
		  complement: x * x / all
]

{ #category : 'continuous' }
SFDistributionFunctions >> testIndependenceOf: actual expected: expected [
	"The probability that the differences between the actual and the expected numbers are chance, by the chi-square distribution."

	<formula: 'CHISQ.TEST(actual:matrix, expected:matrix)'>
	<formula: 'CHITEST(actual:matrix, expected:matrix)'>
	| sum degrees |
	(actual rows = expected rows and: [ actual columns = expected columns ]) ifFalse: [ self failNotAvailable ].
	sum := 0.0.
	1 to: actual rows do: [ :row |
			1 to: actual columns do: [ :column |
					| own other |
					own := actual atRow: row column: column.
					other := expected atRow: row column: column.
					{
						own.
						other } do: [ :each | each sfType == #error ifTrue: [ each signal ] ].
					(own sfType == #number and: [ other sfType == #number ]) ifTrue: [
							other = 0.0 ifTrue: [ self failDivision ].
							sum := own - other * (own - other) / other + sum ] ] ].
	degrees := actual rows - 1 * (actual columns - 1).
	degrees = 0 ifTrue: [
			degrees := actual rows * actual columns - 1.
			degrees = 0 ifTrue: [ self failNotAvailable ] ].
	^ self chiSquareShareAbove: sum degrees: degrees
]

{ #category : 'normal' }
SFDistributionFunctions >> testMeanOf: numbers against: x deviation: deviation [
	"The probability to find a mean that is above the one of the sample, when the true mean is x."

	<formula: 'Z.TEST(numbers:numbers, x:number, deviation:number?)'>
	<formula: 'ZTEST(numbers:numbers, x:number, deviation:number?)'>
	| sample own |
	numbers isEmpty ifTrue: [ self failNotAvailable ].
	sample := SFSample on: numbers.
	own := deviation ifNil: [ sample deviation ].
	own = 0.0 ifTrue: [
			deviation ifNil: [ self failDivision ].
			self failNumber ].
	self require: own > 0.0.
	^ SFNumerics normalShareBelow: x - sample mean / (own / numbers size asFloat sqrt)
]

{ #category : 'samples' }
SFDistributionFunctions >> testMeansOf: first and: second tails: tails type: type [
	"The probability that the means of two samples do not differ, by the distribution of Student. Type 1: pairs, 2: the same variance, 3: another variance."

	<formula: 'T.TEST(first:numberMatrix, second:numberMatrix, tails:integer, type:integer)'>
	<formula: 'TTEST(first:numberMatrix, second:numberMatrix, tails:integer, type:integer)'>
	| x degrees one other place |
	self require: ((tails between: 1 and: 2) and: [ type between: 1 and: 3 ]).
	type = 1
		ifTrue: [
				| differences |
				first size = second size ifFalse: [ self failNotAvailable ].
				differences := SFSample on: (first contents with: second contents collect: [ :a :b | a - b ]).
				differences size < 2 ifTrue: [ self failDivision ].
				degrees := differences size - 1.
				one := differences deviation.
				one = 0.0 ifTrue: [ self failDivision ].
				x := differences mean * differences size asFloat sqrt / one ]
		ifFalse: [
				| top |
				(first size < 2 or: [ second size < 2 ]) ifTrue: [ self failDivision ].
				one := SFSample on: first contents.
				other := SFSample on: second contents.
				top := one mean - other mean.
				type = 2
					ifTrue: [
							| pooled |
							degrees := one size + other size - 2.
							pooled := one variance * (one size - 1) + (other variance * (other size - 1)) / degrees.
							pooled = 0.0 ifTrue: [ self failDivision ].
							x := top / (pooled * (1.0 / one size + (1.0 / other size))) sqrt ]
					ifFalse: [
							| a b |
							a := one variance / one size.
							b := other variance / other size.
							a + b = 0.0 ifTrue: [ self failDivision ].
							x := top / (a + b) sqrt.
							degrees := a + b * (a + b) / (a * a / (one size - 1) + (b * b / (other size - 1))) ] ].
	place := x * x + degrees.
	^ (SFNumerics
		   betaShareOf: degrees / 2.0
		   and: 0.5
		   at: degrees / place
		   complement: x * x / place) * tails / 2.0
]

{ #category : 'samples' }
SFDistributionFunctions >> testVariancesOf: first and: second [
	"The probability that the variances of two samples do not differ, by the F distribution."

	<formula: 'F.TEST(first:numbers, second:numbers)'>
	<formula: 'FTEST(first:numbers, second:numbers)'>
	| one other share |
	(first size < 2 or: [ second size < 2 ]) ifTrue: [ self failDivision ].
	one := (SFSample on: first) variance.
	other := (SFSample on: second) variance.
	(one = 0.0 or: [ other = 0.0 ]) ifTrue: [ self failDivision ].
	share := one > other
		         ifTrue: [ self fisherShareAbove: one / other first: first size - 1 second: second size - 1 ]
		         ifFalse: [ self fisherShareAbove: other / one first: second size - 1 second: first size - 1 ].
	^ 2.0 * (share min: 1.0 - share)
]

{ #category : 'continuous' }
SFDistributionFunctions >> weibull: x shape: shape scale: scale isCumulative: isCumulative [
	"The distribution of Weibull: the share below x, or the density."

	<formula: 'WEIBULL.DIST(x:number, shape:number, scale:number, isCumulative:logical)'>
	<formula: 'WEIBULL(x:number, shape:number, scale:number, isCumulative:logical)'>
	| power |
	self require: (x >= 0.0 and: [ shape > 0.0 and: [ scale > 0.0 ] ]).
	power := (self raise: x / scale to: shape) negated.
	isCumulative ifTrue: [ ^ (SFNumerics expMinusOne: power) negated ].
	^ shape / scale * (self raise: x / scale to: shape - 1.0) * power exp
]
