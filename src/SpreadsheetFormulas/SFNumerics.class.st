"
I compute the functions of numerical mathematics that the distributions and the engineering functions need: gamma, error function, incomplete gamma and beta, Bessel functions, the place where a function has a value.

I use the definitions and series of the NIST Digital Library of Mathematical Functions (https://dlmf.nist.gov), and the way of C. Loader (""Fast and Accurate Computation of Binomial Probabilities"", 2000) to keep the digits of the terms of a distribution.

	(SFNumerics gamma: 5.0) >>> 24.0
"
Class {
	#name : 'SFNumerics',
	#superclass : 'Object',
	#classVars : [
		'Logarithms'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'bessel' }
SFNumerics class >> besselI: order at: x [
	"The modified Bessel function of the first kind, for an order without a fraction."

	| values |
	x = 0.0 ifTrue: [
			^ order = 0
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ].
	values := self besselValuesUpTo: order at: x abs growing: true.
	^ (x < 0.0 and: [ order odd ])
		  ifTrue: [ (values at: order + 1) negated ]
		  ifFalse: [ values at: order + 1 ]
]

{ #category : 'bessel' }
SFNumerics class >> besselJ: order at: x [
	"The Bessel function of the first kind, for an order without a fraction."

	| values |
	x = 0.0 ifTrue: [
			^ order = 0
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ].
	values := self besselValuesUpTo: order at: x abs growing: false.
	^ (x < 0.0 and: [ order odd ])
		  ifTrue: [ (values at: order + 1) negated ]
		  ifFalse: [ values at: order + 1 ]
]

{ #category : 'bessel' }
SFNumerics class >> besselK: order at: x [
	"The modified Bessel function of the second kind of a positive number: the integral of e^(-x cosh t) cosh(order t) over all positive t. The sum over equal steps is as exact as the numbers are, because the function falls so fast."

	| step sum t term peak |
	step := 1.0 / 16.0 min: 0.5 / x sqrt.
	sum := 0.5.
	peak := 0.0.
	t := 0.0.
	[
		| half exponent |
		t := t + step.
		half := self sinh: t / 2.0.
		exponent := -2.0 * x * half * half.
		term := (exponent + (order * t)) exp + (exponent - (order * t)) exp / 2.0.
		sum := sum + term.
		peak := peak max: term.
		term < (peak * 1.0e-18) or: [ t > 800.0 ] ] whileFalse.
	^ sum * step * x negated exp
]

{ #category : 'bessel' }
SFNumerics class >> besselValuesUpTo: order at: x growing: aBoolean [
	"The values for the orders from 0 on, computed downwards from an order where they are nearly nothing (the algorithm of Miller), and then scaled by a sum that is known: 1 for J, and e^x for I, which grows."

	| start values sum sign scale |
	start := (order max: x ceiling) + 30 + (12 * (order max: x) sqrt) ceiling.
	start odd ifTrue: [ start := start + 1 ].
	values := Array new: start + 2 withAll: 0.0.
	values at: start + 1 put: 1.0e-250.
	sign := aBoolean
		        ifTrue: [ 1.0 ]
		        ifFalse: [ -1.0 ].
	start to: 1 by: -1 do: [ :k |
			values at: k put: 2.0 * k / x * (values at: k + 1) + (sign * (values at: k + 2)).
			(values at: k) abs > 1.0e200 ifTrue: [ k to: start + 1 do: [ :each | values at: each put: (values at: each) * 1.0e-250 ] ] ].
	sum := 0.0.
	(aBoolean
		 ifTrue: [ start + 1 to: 2 by: -1 ]
		 ifFalse: [ start + 1 to: 3 by: -2 ]) do: [ :index | sum := sum + (values at: index) ].
	sum := 2.0 * sum + values first.
	scale := aBoolean
		         ifTrue: [ x exp / sum ]
		         ifFalse: [ 1.0 / sum ].
	^ values collect: [ :each | each * scale ]
]

{ #category : 'bessel' }
SFNumerics class >> besselY: order at: x [
	"The Bessel function of the second kind of a positive number. The two first orders come from the series of Neumann, the others by going upwards."

	| values start factor previous current |
	values := self besselValuesUpTo: 1 at: x growing: false.
	factor := (x / 2.0) ln + 0.57721566490153286061.
	start := values size - 2 // 2 * 2 - 2.
	previous := 0.0.
	current := 0.0.
	start // 2 to: 1 by: -1 do: [ :k |
			| sign |
			sign := k even
				        ifTrue: [ 1.0 ]
				        ifFalse: [ -1.0 ].
			previous := sign * (values at: 2 * k + 1) / k + previous.
			current := sign * (2 * k + 1) * (values at: 2 * k + 2) / (k * (k + 1)) + current ].
	previous := 2.0 / Float pi * (factor * values first - (2.0 * previous)).
	current := 2.0 / Float pi * (factor - 1.0 * values second - (values first / x) - current).
	order = 0 ifTrue: [ ^ previous ].
	1 to: order - 1 do: [ :k |
			| next |
			next := 2.0 * k / x * current - previous.
			previous := current.
			current := next ].
	^ current
]

{ #category : 'beta' }
SFNumerics class >> betaDensityFactorOf: a and: b at: x complement: y [
	"x^a y^b divided by the beta function of a and b."

	^ (self
		   binomialTermOf: a
		   and: b
		   of: a + b
		   probability: x
		   complement: y) * a * b / (a + b)
]

{ #category : 'private' }
SFNumerics class >> betaFractionOf: a and: b at: x complement: y [
	"The continued fraction of the lower part, by the method of Lentz."

	| c d product factor m start |
	c := 1.0.
	d := 1.0 - (a + b * x / (a + 1.0)).
	d = 0.0 ifTrue: [ d := 1.0e-300 ].
	d := 1.0 / d.
	product := d.
	m := 0.
	[
		| term |
		m := m + 1.
		term := m * (b - m) * x / (a + (2 * m) - 1.0 * (a + (2 * m))).
		d := term * d + 1.0.
		d = 0.0 ifTrue: [ d := 1.0e-300 ].
		d := 1.0 / d.
		c := term / c + 1.0.
		c = 0.0 ifTrue: [ c := 1.0e-300 ].
		product := product * c * d.
		term := (a + m) negated * (a + b + m) * x / (a + (2 * m) * (a + (2 * m) + 1.0)).
		d := term * d + 1.0.
		d = 0.0 ifTrue: [ d := 1.0e-300 ].
		d := 1.0 / d.
		c := term / c + 1.0.
		c = 0.0 ifTrue: [ c := 1.0e-300 ].
		factor := c * d.
		product := product * factor.
		(factor - 1.0) abs < 1.0e-16 or: [ m > 100000 ] ] whileFalse.
	start := (self
		          betaDensityFactorOf: a
		          and: b
		          at: x
		          complement: y) / a.
	^ start * product
]

{ #category : 'beta' }
SFNumerics class >> betaShareOf: a and: b at: x [
	"The regularized incomplete beta function: the share of the beta distribution below x."

	^ self
		  betaShareOf: a
		  and: b
		  at: x
		  complement: 1.0 - x
]

{ #category : 'beta' }
SFNumerics class >> betaShareOf: a and: b at: x complement: y [
	"y is 1 - x. Who has it with more digits gives it."

	x <= 0.0 ifTrue: [ ^ 0.0 ].
	y <= 0.0 ifTrue: [ ^ 1.0 ].
	^ x * (a + b + 2.0) < (a + 1.0)
		  ifTrue: [
				  self
					  betaFractionOf: a
					  and: b
					  at: x
					  complement: y ]
		  ifFalse: [
				  1.0 - (self
					   betaFractionOf: b
					   and: a
					   at: y
					   complement: x) ]
]

{ #category : 'distributions' }
SFNumerics class >> binomialTermOf: x and: rest of: n probability: p complement: q [
	"The binomial coefficient of n over x, times p^x q^rest, for any numbers. The rest is n - x. Who has it with more digits gives it."

	| exponent |
	p = 0.0 ifTrue: [
			^ x = 0.0
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ].
	q = 0.0 ifTrue: [
			^ rest = 0.0
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ].
	x = 0.0 ifTrue: [ ^ (n * (self logOf: q complement: p)) exp ].
	rest = 0.0 ifTrue: [ ^ (n * (self logOf: p complement: q)) exp ].
	(x < 0.0 or: [ rest < 0.0 ]) ifTrue: [ ^ 0.0 ].
	n <= 40.0 ifTrue: [
		^ (self gamma: n + 1.0) / ((self gamma: x + 1.0) * (self gamma: rest + 1.0)) * (self raise: p to: x) * (self raise: q to: rest) ].
	exponent := (self errorOfFactorial: n) - (self errorOfFactorial: x) - (self errorOfFactorial: rest)
	            - (self devianceOf: x from: n * p) - (self devianceOf: rest from: n * q).
	^ exponent exp * (n / (2.0 * Float pi * x * rest)) sqrt
]

{ #category : 'distributions' }
SFNumerics class >> binomialTermOf: x trials: n probability: p [

	^ self
		  binomialTermOf: x
		  trials: n
		  probability: p
		  complement: 1.0 - p
]

{ #category : 'distributions' }
SFNumerics class >> binomialTermOf: x trials: n probability: p complement: q [

	^ self
		  binomialTermOf: x
		  and: n - x
		  of: n
		  probability: p
		  complement: q
]

{ #category : 'error function' }
SFNumerics class >> complementaryErrorFunctionOf: x [
	"1 - erf(x), exact for a large x too."

	^ x >= 0.5
		  ifTrue: [ self errorTailOf: x ]
		  ifFalse: [ 1.0 - (self errorFunctionOf: x) ]
]

{ #category : 'trigonometry' }
SFNumerics class >> cos: angle [
	"The cosine of an angle in radians. The one of Float adds half of pi first, which loses digits."

	| quarters rest half |
	angle abs < 0.79 ifTrue: [
			half := (angle / 2.0) sin.
			^ 1.0 - (2.0 * half * half) ].
	quarters := (angle / self halfPi asFloat) rounded.
	rest := (angle asFraction - (quarters * self halfPi)) asFloat.
	quarters := quarters \\ 4.
	quarters = 0 ifTrue: [ ^ self cos: rest ].
	quarters = 1 ifTrue: [ ^ rest sin negated ].
	^ quarters = 2
		  ifTrue: [ (self cos: rest) negated ]
		  ifFalse: [ rest sin ]
]

{ #category : 'elementary' }
SFNumerics class >> cosh: x [
	"The hyperbolic cosine."

	^ x exp + x negated exp / 2.0
]

{ #category : 'private' }
SFNumerics class >> devianceOf: x from: mean [
	"x ln(x/mean) + mean - x, without losing digits when both are close."

	| difference ratio sum term next k |
	difference := x - mean.
	difference abs >= (0.1 * (x + mean)) ifTrue: [ ^ x * (x / mean) ln + mean - x ].
	ratio := difference / (x + mean).
	sum := difference * ratio.
	term := 2.0 * x * ratio.
	ratio := ratio * ratio.
	k := 1.
	[ true ] whileTrue: [
			term := term * ratio.
			next := sum + (term / (2 * k + 1)).
			next = sum ifTrue: [ ^ next ].
			sum := next.
			k := k + 1 ]
]

{ #category : 'error function' }
SFNumerics class >> errorFunctionOf: x [
	"The error function erf."

	| magnitude |
	magnitude := x abs.
	magnitude > 6.0 ifTrue: [ ^ x sign asFloat ].
	magnitude > 2.0 ifTrue: [ ^ x sign * (1.0 - (self errorTailOf: magnitude)) ].
	^ self errorSeriesOf: x
]

{ #category : 'private' }
SFNumerics class >> errorOfFactorial: n [
	"ln(n!) without the main part of the formula of Stirling, ln(sqrt(2 pi n) (n/e)^n)."

	n >= 15.0 ifTrue: [ ^ self stirlingErrorOf: n ].
	^ (self gamma: n + 1.0) ln - (n + 0.5 * n ln) + n - ((2.0 * Float pi) ln / 2.0)
]

{ #category : 'powers' }
SFNumerics class >> errorOfProduct: a with: b [
	"What the rounding took away from a * b, by the method of Dekker."

	| part aHigh aLow bHigh bLow product |
	product := a * b.
	part := 134217729.0 * a.
	aHigh := part - (part - a).
	aLow := a - aHigh.
	part := 134217729.0 * b.
	bHigh := part - (part - b).
	bLow := b - bHigh.
	^ aHigh * bHigh - product + (aHigh * bLow) + (aLow * bHigh) + (aLow * bLow)
]

{ #category : 'private' }
SFNumerics class >> errorSeriesOf: x [
	"All terms have the same sign, so that no digit is lost."

	| sum term square k next |
	x = 0.0 ifTrue: [ ^ 0.0 ].
	square := x * x.
	sum := term := x asFloat.
	k := 0.
	[
		k := k + 1.
		term := term * 2.0 * square / (2 * k + 1).
		next := sum + term.
		next = sum ] whileFalse: [ sum := next ].
	^ 2.0 / Float pi sqrt * square negated exp * sum
]

{ #category : 'private' }
SFNumerics class >> errorTailOf: x [
	"erfc by its continued fraction, for x from 0.5 on. It needs more steps for a small x."

	| fraction |
	x > 27.3 ifTrue: [ ^ 0.0 ].
	fraction := x.
	((200.0 / (x * x)) ceiling + 10 to: 1 by: -1) do: [ :k | fraction := k / 2.0 / fraction + x ].
	^ (self expOfNegatedSquareOf: x) / (Float pi sqrt * fraction)
]

{ #category : 'elementary' }
SFNumerics class >> expMinusOne: x [
	"e^x - 1, also exact for a small x."

	| power |
	x abs > 0.5 ifTrue: [ ^ x exp - 1.0 ].
	power := x exp.
	power = 1.0 ifTrue: [ ^ x ].
	^ power - 1.0 * x / power ln
]

{ #category : 'private' }
SFNumerics class >> expOfNegatedSquareOf: x [
	"e^(-x^2). The square is computed in two parts, because its rounding would cost digits."

	| rough |
	rough := (x * 16.0) truncated / 16.0.
	^ (rough * rough) negated exp * (x - rough * (x + rough)) negated exp
]

{ #category : 'gamma' }
SFNumerics class >> gamma: aNumber [
	"The gamma function. A number that is no positive number and has no fraction has none."

	| x |
	x := aNumber asFloat.
	(x <= 0.0 and: [ x fractionPart = 0.0 ]) ifTrue: [ ^ DomainError signal: 'the gamma function has no value here' ].
	x < 0.0 ifTrue: [ ^ Float pi / ((Float pi * x) sin * (self gamma: 1.0 - x)) ].
	x > 171.7 ifTrue: [ ^ ArithmeticError signal: 'the number is too large' ].
	(x fractionPart = 0.0 and: [ x <= 171.0 ]) ifTrue: [ ^ (x asInteger - 1) factorial asFloat ].
	^ self gammaOfShifted: x
]

{ #category : 'private' }
SFNumerics class >> gammaFractionOf: shape at: x [
	"The continued fraction of the upper part, by the method of Lentz."

	| b c d product factor k |
	x = Float infinity ifTrue: [ ^ 0.0 ].
	b := x + 1.0 - shape.
	c := 1.0e300.
	d := 1.0 / b.
	product := d.
	k := 0.
	[
		| a |
		k := k + 1.
		a := k * (shape - k).
		b := b + 2.0.
		d := a * d + b.
		d = 0.0 ifTrue: [ d := 1.0e-300 ].
		d := 1.0 / d.
		c := a / c + b.
		c = 0.0 ifTrue: [ c := 1.0e-300 ].
		factor := c * d.
		product := product * factor.
		(factor - 1.0) abs < 1.0e-16 or: [ k > 100000 ] ] whileFalse.
	^ product * (self poissonTermOf: shape mean: x) * shape
]

{ #category : 'private' }
SFNumerics class >> gammaOfShifted: x [
	"The series of Stirling is exact enough from 15 on."

	| product shifted half |
	product := 1.0.
	shifted := x.
	[ shifted < 15.0 ] whileTrue: [
			product := product * shifted.
			shifted := shifted + 1.0 ].
	half := self raise: shifted to: shifted - 0.5 / 2.0.
	^ (2.0 * Float pi) sqrt * half * (self stirlingErrorOf: shifted) exp * shifted negated exp * half / product
]

{ #category : 'private' }
SFNumerics class >> gammaSeriesOf: shape at: x [

	| sum term next k |
	sum := term := 1.0.
	k := shape.
	[
		k := k + 1.0.
		term := term * x / k.
		next := sum + term.
		next = sum ] whileFalse: [ sum := next ].
	^ sum * (self poissonTermOf: shape mean: x)
]

{ #category : 'trigonometry' }
SFNumerics class >> halfPi [
	"Half of pi as a fraction with 62 digits, so that large angles lose none."

	^ 314159265358979323846264338327950288419716939937510582097494459 / (2 * (10 raisedTo: 62))
]

{ #category : 'private' }
SFNumerics class >> logOf: p complement: q [
	"The logarithm of p, where q is 1 - p."

	^ q < 0.1
		  ifTrue: [ self logOfOnePlus: q negated ]
		  ifFalse: [ p ln ]
]

{ #category : 'gamma' }
SFNumerics class >> logOfBeta: a and: b [
	"The logarithm of the beta function."

	^ (self logOfGamma: a) + (self logOfGamma: b) - (self logOfGamma: a + b)
]

{ #category : 'gamma' }
SFNumerics class >> logOfGamma: aNumber [
	"The natural logarithm of the gamma function of a positive number."

	| x |
	x := aNumber asFloat.
	x <= 0.0 ifTrue: [ ^ DomainError signal: 'the number must be positive' ].
	x < 15.0 ifTrue: [ ^ (self gamma: x) ln ].
	^ x - 0.5 * x ln - x + ((2.0 * Float pi) ln / 2.0) + (self stirlingErrorOf: x)
]

{ #category : 'elementary' }
SFNumerics class >> logOfOnePlus: x [
	"ln(1 + x), also exact for a small x."

	| sum |
	sum := 1.0 + x.
	^ sum = 1.0
		  ifTrue: [ x ]
		  ifFalse: [ sum ln * x / (sum - 1.0) ]
]

{ #category : 'powers' }
SFNumerics class >> logarithmOf: aFraction [
	"The natural logarithm of a fraction near 1, as a pair of floats whose sum has about 32 digits."

	| z square term sum high |
	z := aFraction - 1 / (aFraction + 1).
	square := z * z.
	term := z.
	sum := 0.
	1 to: 77 by: 2 do: [ :k |
			sum := term / k + sum.
			term := term * square ].
	sum := sum * 2.
	high := sum asFloat.
	^ {
		  high.
		  (sum - high asTrueFraction) asFloat }
]

{ #category : 'powers' }
SFNumerics class >> logarithms [
	"The logarithms of 24/32, 25/32 and so on up to 48/32."

	^ Logarithms ifNil: [ Logarithms := (24 to: 48) collect: [ :each | self logarithmOf: each / 32 ] ]
]

{ #category : 'gamma' }
SFNumerics class >> lowerGammaShareOf: shape at: x [
	"The incomplete gamma function divided by the gamma function: the share of the gamma distribution below x."

	x <= 0.0 ifTrue: [ ^ 0.0 ].
	^ x < (shape + 1.0)
		  ifTrue: [ self gammaSeriesOf: shape at: x ]
		  ifFalse: [ 1.0 - (self gammaFractionOf: shape at: x) ]
]

{ #category : 'distributions' }
SFNumerics class >> normalDensityAt: x [

	^ (self expOfNegatedSquareOf: x abs / 2.0 sqrt) / (2.0 * Float pi) sqrt
]

{ #category : 'distributions' }
SFNumerics class >> normalPlaceOf: share [
	"The place below which a share of the standard normal distribution lies."

	| t x |
	(share > 0.0 and: [ share < 1.0 ]) ifFalse: [ ^ DomainError signal: 'a share is between 0 and 1' ].
	share = 0.5 ifTrue: [ ^ 0.0 ].
	share > 0.5 ifTrue: [ ^ (self normalPlaceOf: 1.0 - share) negated ].
	"A rough start, formula 26.2.23 of the Handbook of Mathematical Functions of Abramowitz and Stegun, and then steps of Halley."
	t := (-2.0 * share ln) sqrt.
	x := 0.010328 * t + 0.802853 * t + 2.515517 / (0.001308 * t + 0.189269 * t + 1.432788 * t + 1.0) - t.
	4 timesRepeat: [
			| density step |
			density := self normalDensityAt: x.
			density = 0.0 ifTrue: [ ^ x ].
			step := (self normalShareBelow: x) - share / density.
			x := x - (step / (x * step / 2.0 + 1.0)) ].
	^ x
]

{ #category : 'distributions' }
SFNumerics class >> normalShareBelow: x [
	"The share of the standard normal distribution below x."

	^ (self complementaryErrorFunctionOf: x negated / 2.0 sqrt) / 2.0
]

{ #category : 'solving' }
SFNumerics class >> placeAboveZeroWhere: aBlock reaches: target near: start [
	"The positive number where a function that grows has a value."

	| low high |
	low := high := start asFloat max: 1.0e-300.
	[ high < 1.0e300 and: [ (aBlock value: high) < target ] ] whileTrue: [
			low := high.
			high := high * 2.0 ].
	[ low > 1.0e-300 and: [ (aBlock value: low) > target ] ] whileTrue: [
			high := low.
			low := low / 2.0 ].
	^ self
		  placeWhere: aBlock
		  reaches: target
		  from: low
		  to: high
]

{ #category : 'solving' }
SFNumerics class >> placeWhere: aBlock reaches: target from: low to: high [
	"The number between two others where a function that grows has a value. The interval shrinks by the rule of false position when that goes fast, and by halves when it does not."

	| left right leftGap rightGap middle gap width |
	left := low asFloat.
	right := high asFloat.
	leftGap := (aBlock value: left) - target.
	rightGap := (aBlock value: right) - target.
	leftGap >= 0.0 ifTrue: [ ^ left ].
	rightGap <= 0.0 ifTrue: [ ^ right ].
	400 timesRepeat: [
			width := right - left.
			middle := left - (leftGap * width / (rightGap - leftGap)).
			(middle > left and: [ middle < right ]) ifFalse: [ middle := left + (width / 2.0) ].
			(middle = left or: [ middle = right ]) ifTrue: [ ^ middle ].
			gap := (aBlock value: middle) - target.
			gap = 0.0 ifTrue: [ ^ middle ].
			gap < 0.0
				ifTrue: [
						left := middle.
						leftGap := gap ]
				ifFalse: [
						right := middle.
						rightGap := gap ].
			right - left > (width / 2.0) ifTrue: [
					middle := left + (right - left / 2.0).
					(middle = left or: [ middle = right ]) ifTrue: [ ^ middle ].
					gap := (aBlock value: middle) - target.
					gap = 0.0 ifTrue: [ ^ middle ].
					gap < 0.0
						ifTrue: [
								left := middle.
								leftGap := gap ]
						ifFalse: [
								right := middle.
								rightGap := gap ] ] ].
	^ left + (right - left / 2.0)
]

{ #category : 'distributions' }
SFNumerics class >> poissonTermOf: x mean: mean [
	"mean^x e^-mean / x!, for any x from 0 on."

	mean = 0.0 ifTrue: [
			^ x = 0.0
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ].
	x = 0.0 ifTrue: [ ^ mean negated exp ].
	(x <= 40.0 and: [ mean <= 700.0 ]) ifTrue: [ ^ (self raise: mean to: x) * mean negated exp / (self gamma: x + 1.0) ].
	^ ((self errorOfFactorial: x) negated - (self devianceOf: x from: mean)) exp / (2.0 * Float pi * x) sqrt
]

{ #category : 'powers' }
SFNumerics class >> raise: x to: y [
	"A positive number to any power. The logarithm is computed with the digits of two floats, because the power multiplies its rounding error."

	| exponent rest index center numerator denominator s t high low part sum product error |
	(x = 1.0 or: [ y = 0.0 ]) ifTrue: [ ^ 1.0 ].
	y abs > 1.0e15 ifTrue: [ ^ (y * x ln) exp ].
	exponent := x exponent.
	rest := x timesTwoPower: exponent negated.
	rest > 1.5 ifTrue: [
			rest := rest / 2.0.
			exponent := exponent + 1 ].
	index := (rest * 32.0) rounded.
	center := index / 32.0.
	"ln(rest / center) = 2 (s + s^3/3 + s^5/5 ...)"
	numerator := rest - center.
	denominator := rest + center.
	s := numerator / denominator.
	error := self errorOfProduct: s with: denominator.
	low := numerator - (s * denominator) - error - (s * (center - (denominator - rest))) / denominator.
	t := s * s.
	low := 2.0 * (low + (s * t * (t * (t * (t * (t / 11.0 + (1.0 / 9.0)) + (1.0 / 7.0)) + 0.2) + (1.0 / 3.0)))).
	high := 2.0 * s.
	part := self logarithms at: index - 23.
	sum := part first + high.
	low := part first abs >= high abs
		       ifTrue: [ part first - sum + high + low + part second ]
		       ifFalse: [ high - sum + part first + low + part second ].
	high := sum.
	exponent = 0 ifFalse: [ "The first 42 bits of ln 2, so that the product has no rounding error, and the rest."
			part := exponent * 0.6931471805598903.
			sum := part + high.
			low := part - sum + high + low + (exponent * 5.497923018708371e-14).
			high := sum ].
	sum := high + low.
	low := high - sum + low.
	high := sum.
	product := y * high.
	error := (self errorOfProduct: y with: high) + (y * low).
	^ product exp * (1.0 + error)
]

{ #category : 'elementary' }
SFNumerics class >> sinh: x [
	"The hyperbolic sine. For a small x the difference of the exponentials would lose digits."

	| square |
	x abs >= 0.1 ifTrue: [ ^ x exp - x negated exp / 2.0 ].
	square := x * x.
	^ x
	  *
	  (1.0
	   + (square / 6.0 * (1.0 + (square / 20.0 * (1.0 + (square / 42.0 * (1.0 + (square / 72.0 * (1.0 + (square / 110.0))))))))))
]

{ #category : 'gamma' }
SFNumerics class >> stirlingErrorOf: x [
	"What the series of Stirling adds to the logarithm of the gamma function: ln Gamma(x) - (x - 1/2) ln x + x - ln(2 pi)/2, for a number from 15 on."

	| square |
	square := x * x.
	^ 1.0 / 12.0 - (1.0 / 360.0
	   -
	   (1.0 / 1260.0 - (1.0 / 1680.0 - (1.0 / 1188.0 - (691.0 / 360360.0 - (1.0 / 156.0 / square) / square) / square) / square)
	    / square) / square) / x
]

{ #category : 'trigonometry' }
SFNumerics class >> tan: angle [
	"The tangent of an angle in radians."

	^ angle sin / (self cos: angle)
]

{ #category : 'beta' }
SFNumerics class >> upperBetaShareOf: a and: b at: x complement: y [

	^ self
		  betaShareOf: b
		  and: a
		  at: y
		  complement: x
]

{ #category : 'gamma' }
SFNumerics class >> upperGammaShareOf: shape at: x [
	"The share of the gamma distribution above x."

	x <= 0.0 ifTrue: [ ^ 1.0 ].
	^ x < (shape + 1.0)
		  ifTrue: [ 1.0 - (self gammaSeriesOf: shape at: x) ]
		  ifFalse: [ self gammaFractionOf: shape at: x ]
]
