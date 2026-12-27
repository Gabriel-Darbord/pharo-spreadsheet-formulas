"
I hold the functions on payments, interest and depreciation.

	SFLibrary default at: 'PMT'
"
Class {
	#name : 'SFFinanceFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFFinanceFunctions class >> category [

	^ 'Finance'
]

{ #category : 'dollars' }
SFFinanceFunctions >> decimalFrom: number fraction: fraction [
	"A price such as 1.02, which means 1 and 2/16, as a decimal number."

	<formula: 'DOLLARDE(number:number, fraction:integer)'>
	^ number truncated + (number - number truncated * (self scaleOf: fraction) / fraction)
]

{ #category : 'private' }
SFFinanceFunctions >> decliningDepreciationOf: cost salvage: salvage life: life period: period factor: factor [

	| rate before after |
	rate := factor / life min: 1.0.
	rate = 1.0
		ifTrue: [
				before := period = 1.0
					          ifTrue: [ cost ]
					          ifFalse: [ 0.0 ].
				after := 0.0 ]
		ifFalse: [
				before := cost * (self grow: 1.0 - rate times: period - 1.0).
				after := cost * (self grow: 1.0 - rate times: period) ].
	^ before - (after max: salvage) max: 0.0
]

{ #category : 'depreciation' }
SFFinanceFunctions >> depreciationBySumOfYears: cost salvage: salvage life: life period: period [
	"The loss of value of a period, when it falls by the same amount each time."

	<formula: 'SYD(cost:number, salvage:number, life:number, period:number)'>
	self require: (salvage >= 0.0 and: [ life > 0.0 and: [ period > 0.0 and: [ period <= life ] ] ]).
	^ cost - salvage * (life - period + 1.0) * 2.0 / (life * (life + 1.0))
]

{ #category : 'depreciation' }
SFFinanceFunctions >> depreciationOf: cost salvage: salvage life: life from: start to: end factor: factor withoutSwitch: withoutSwitch [
	"The loss of value between two times, by a declining rate. It becomes the one of equal amounts as soon as this is larger, unless the last argument is TRUE. A part of a period loses the same part of its amount."

	<formula: 'VDB(cost:number, salvage:number, life:number, start:number, end:number, factor:number=2, withoutSwitch:logical=FALSE)'>
	| lost total |
	self require:
		(cost >= 0.0 and: [ salvage >= 0.0 and: [ start >= 0.0 and: [ end >= start and: [ end <= (life min: 1000000.0) and: [ factor > 0.0 ] ] ] ] ]).
	lost := total := 0.0.
	1 to: end ceiling do: [ :period |
			| amount |
			amount := self
				          decliningDepreciationOf: cost
				          salvage: salvage
				          life: life
				          period: period asFloat
				          factor: factor.
			withoutSwitch ifFalse: [ amount := amount max: cost - lost - salvage / (life - period + 1.0) ].
			lost := lost + amount.
			total := total + (amount * ((end min: period) - (start max: period - 1.0) max: 0.0)) ].
	^ total
]

{ #category : 'depreciation' }
SFFinanceFunctions >> depreciationOf: cost salvage: salvage life: life period: period factor: factor [
	"The loss of value of a period, at a rate that is a multiple of the one of equal amounts."

	<formula: 'DDB(cost:number, salvage:number, life:number, period:number, factor:number=2)'>
	self require:
		(cost >= 0.0 and: [ salvage >= 0.0 and: [ life > 0.0 and: [ period > 0.0 and: [ period <= life and: [ factor > 0.0 ] ] ] ] ]).
	^ self
		  decliningDepreciationOf: cost
		  salvage: salvage
		  life: life
		  period: period
		  factor: factor
]

{ #category : 'depreciation' }
SFFinanceFunctions >> depreciationOf: cost salvage: salvage life: life period: period months: months [
	"The loss of value of a period, with a fixed rate of three digits. The first year may be shorter."

	<formula: 'DB(cost:number, salvage:number, life:number, period:number, months:integer=12)'>
	| rate lost last amount |
	self require: (cost >= 0.0 and: [ salvage >= 0.0 and: [ life > 0.0 and: [ period >= 1.0 and: [ months between: 1 and: 12 ] ] ] ]).
	last := months = 12
		        ifTrue: [ life ]
		        ifFalse: [ life + 1.0 ].
	self require: period <= (last min: 1000000.0).
	cost = 0.0 ifTrue: [ ^ 0.0 ].
	rate := self conventions round: 1.0 - (self grow: salvage / cost times: 1.0 / life) toPlaces: 3.
	amount := cost * rate * months / 12.0.
	lost := amount.
	2 to: period floor do: [ :each |
			amount := cost - lost * rate.
			each > life ifTrue: [ amount := amount * (12 - months) / 12.0 ].
			lost := lost + amount ].
	^ amount
]

{ #category : 'rates' }
SFFinanceFunctions >> effectiveRateOf: rate periods: periods [
	"The rate of a year, from a nominal rate whose interest is added several times a year."

	<formula: 'EFFECT(rate:number, periods:integer)'>
	self require: (rate > 0.0 and: [ periods >= 1 ]).
	^ self growthLessOne: rate / periods for: periods
]

{ #category : 'dollars' }
SFFinanceFunctions >> fractionFrom: number fraction: fraction [
	"A decimal price as a price with a fraction, so that 1.125 becomes 1.02 for 16."

	<formula: 'DOLLARFR(number:number, fraction:integer)'>
	^ number truncated + (number - number truncated * fraction / (self scaleOf: fraction))
]

{ #category : 'annuities' }
SFFinanceFunctions >> futureValueAt: rate periods: periods payment: payment present: present type: type [
	"What a loan or a saving with equal payments is worth at the end. Money that you pay is negative."

	<formula: 'FV(rate:number, periods:number, payment:number=0, present:number=0, type:number=0)'>
	^ (present * (self grow: 1.0 + rate times: periods) + (payment * (self paymentsWorth: rate for: periods atStart: type)))
		  negated
]

{ #category : 'rates' }
SFFinanceFunctions >> futureValueOf: principal rates: rates [
	"The value after periods with different rates. An empty cell is a rate of 0."

	<formula: 'FVSCHEDULE(principal:number, rates:values)'>
	^ rates inject: principal into: [ :value :rate |
			  (rate sfType == #text or: [ rate sfType == #logical ]) ifTrue: [ self failValue ].
			  1.0 + (rate sfNumberIn: evaluation) * value ]
]

{ #category : 'private' }
SFFinanceFunctions >> grow: base times: count [

	^ (self conventions raise: base to: count asFloat) sfNumberIn: evaluation
]

{ #category : 'private' }
SFFinanceFunctions >> growthLessOne: rate for: count [
	"(1 + rate)^count - 1. For a very small rate, the addition of 1 would lose its digits."

	rate abs < 0.5 ifTrue: [ ^ SFNumerics expMinusOne: count * (SFNumerics logOfOnePlus: rate) ].
	^ (self grow: 1.0 + rate times: count) - 1.0
]

{ #category : 'annuities' }
SFFinanceFunctions >> interestAt: rate period: period of: periods present: present future: future type: type [
	"The part of a payment that is interest."

	<formula: 'IPMT(rate:number, period:number, periods:number, present:number, future:number=0, type:number=0)'>
	| payment owed |
	self require: (period >= 1.0 and: [ period < (periods + 1.0) ]).
	(type ~= 0.0 and: [ period = 1.0 ]) ifTrue: [ ^ 0.0 ].
	payment := self
		           paymentAt: rate
		           periods: periods
		           present: present
		           future: future
		           type: type.
	owed := self
		        futureValueAt: rate
		        periods: period - 1.0
		        payment: payment
		        present: present
		        type: type.
	^ type = 0.0
		  ifTrue: [ owed * rate ]
		  ifFalse: [ owed * rate / (1.0 + rate) ]
]

{ #category : 'annuities' }
SFFinanceFunctions >> interestAt: rate periods: periods present: present from: first to: last type: type [
	"The interest that is paid from one period to another."

	<formula: 'CUMIPMT(rate:number, periods:integer, present:number, first:integer, last:integer, type:number)'>
	self
		requireLoan: rate
		periods: periods
		present: present
		from: first
		to: last
		type: type.
	^ (first to: last) inject: 0.0 into: [ :sum :period |
			  sum + (self
				   interestAt: rate
				   period: period asFloat
				   of: periods
				   present: present
				   future: 0.0
				   type: type) ]
]

{ #category : 'rates' }
SFFinanceFunctions >> nominalRateOf: rate periods: periods [
	"The nominal rate, from the effective rate of a year."

	<formula: 'NOMINAL(rate:number, periods:integer)'>
	self require: (rate > 0.0 and: [ periods >= 1 ]).
	^ (self growthLessOne: rate for: 1.0 / periods) * periods
]

{ #category : 'annuities' }
SFFinanceFunctions >> paymentAt: rate periods: periods present: present future: future type: type [
	"The equal payment for each period of a loan."

	<formula: 'PMT(rate:number, periods:number, present:number, future:number=0, type:number=0)'>
	self require: periods ~= 0.0.
	^ (future + (present * (1.0 + (self growthLessOne: rate for: periods)))) negated
	  / (self paymentsWorth: rate for: periods atStart: type)
]

{ #category : 'private' }
SFFinanceFunctions >> paymentsWorth: rate for: count atStart: type [
	"What payments of 1 are worth after the last period. Payments at the start of the period have interest for one period more."

	rate = 0.0 ifTrue: [ ^ count asFloat ].
	^ (type = 0.0
		   ifTrue: [ 1.0 ]
		   ifFalse: [ 1.0 + rate ]) * (self growthLessOne: rate for: count) / rate
]

{ #category : 'annuities' }
SFFinanceFunctions >> periodsAt: rate payment: payment present: present future: future type: type [
	"How many periods it takes until a loan is paid, or a saving is reached."

	<formula: 'NPER(rate:number, payment:number, present:number, future:number=0, type:number=0)'>
	| paid ratio |
	present + future = 0.0 ifTrue: [ ^ 0.0 ].
	rate = 0.0 ifTrue: [
			payment = 0.0 ifTrue: [ self failDivision ].
			^ (present + future) negated / payment ].
	paid := type = 0.0
		        ifTrue: [ payment ]
		        ifFalse: [ payment * (1.0 + rate) ].
	self require: (rate > -1.0 and: [ present * rate + paid ~= 0.0 ]).
	ratio := paid - (future * rate) / (present * rate + paid).
	self require: ratio > 0.0.
	^ ratio ln / (SFNumerics logOfOnePlus: rate)
]

{ #category : 'rates' }
SFFinanceFunctions >> periodsOfGrowthAt: rate from: present to: future [
	"How many periods a value needs to become another one."

	<formula: 'PDURATION(rate:number, present:number, future:number)'>
	self require: (rate > 0.0 and: [ present > 0.0 and: [ future > 0.0 ] ]).
	^ (future / present) ln / (SFNumerics logOfOnePlus: rate)
]

{ #category : 'cash flows' }
SFFinanceFunctions >> presentValueAt: rate of: numbers [
	"What payments at the end of each period are worth now."

	<formula: 'NPV(rate:number, numbers:numbers...)'>
	| factor base |
	base := 1.0 + rate.
	base = 0.0 ifTrue: [ self failDivision ].
	factor := 1.0.
	^ numbers inject: 0.0 into: [ :sum :each |
			  factor := factor * base.
			  sum + (each / factor) ]
]

{ #category : 'cash flows' }
SFFinanceFunctions >> presentValueAt: rate of: values on: dates [
	"What payments at any dates are worth at the first date."

	<formula: 'XNPV(rate:number, values:numberMatrix, dates:numberMatrix)'>
	self require: rate > -1.0.
	^ self worthAt: rate of: values contents after: (self yearsOf: dates for: values)
]

{ #category : 'annuities' }
SFFinanceFunctions >> presentValueAt: rate periods: periods payment: payment future: future type: type [
	"What equal payments in the future are worth now."

	<formula: 'PV(rate:number, periods:number, payment:number=0, future:number=0, type:number=0)'>
	^ (future + (payment * (self paymentsWorth: rate for: periods atStart: type))) negated
	  / (1.0 + (self growthLessOne: rate for: periods))
]

{ #category : 'annuities' }
SFFinanceFunctions >> principalAt: rate period: period of: periods present: present future: future type: type [
	"The part of a payment that makes the loan smaller."

	<formula: 'PPMT(rate:number, period:number, periods:number, present:number, future:number=0, type:number=0)'>
	^ (self
		   paymentAt: rate
		   periods: periods
		   present: present
		   future: future
		   type: type) - (self
		   interestAt: rate
		   period: period
		   of: periods
		   present: present
		   future: future
		   type: type)
]

{ #category : 'annuities' }
SFFinanceFunctions >> principalAt: rate periods: periods present: present from: first to: last type: type [
	"How much smaller a loan becomes from one period to another."

	<formula: 'CUMPRINC(rate:number, periods:integer, present:number, first:integer, last:integer, type:number)'>
	self
		requireLoan: rate
		periods: periods
		present: present
		from: first
		to: last
		type: type.
	^ (first to: last) inject: 0.0 into: [ :sum :period |
			  sum + (self
				   principalAt: rate
				   period: period asFloat
				   of: periods
				   present: present
				   future: 0.0
				   type: type) ]
]

{ #category : 'private' }
SFFinanceFunctions >> rateByIntervalsWhere: aBlock near: guess [

	| rates values best |
	rates := (-99 to: 99 by: 3) asArray collect: [ :each | each / 100.0 ].
	rates := rates , #( 1.25 1.5 2.0 3.0 5.0 10.0 20.0 50.0 100.0 1000.0 ).
	values := rates collect: aBlock.
	1 to: rates size - 1 do: [ :index |
			| low high |
			low := values at: index.
			high := values at: index + 1.
			(low isFinite and: [ high isFinite and: [ low sign ~= high sign ] ]) ifTrue: [
					| found |
					found := SFNumerics
						         placeWhere: (low < high
								          ifTrue: [ aBlock ]
								          ifFalse: [ [ :x | (aBlock value: x) negated ] ])
						         reaches: 0.0
						         from: (rates at: index)
						         to: (rates at: index + 1).
					(best isNil or: [ (found - guess) abs < (best - guess) abs ]) ifTrue: [ best := found ] ] ].
	^ best ifNil: [ self failNumber: 'no rate gives this' ]
]

{ #category : 'rates' }
SFFinanceFunctions >> rateFor: periods payment: payment present: present future: future type: type guess: guess [
	"The interest rate of one period of a loan with equal payments. It is found by trying, from the guess on."

	<formula: 'RATE(periods:number, payment:number, present:number, future:number=0, type:number=0, guess:number=0.1)'>
	self require: (periods > 0.0 and: [ guess > -1.0 ]).
	^ self
		  rateWhere: [ :rate |
				  present * (1.0 + (self growthLessOne: rate for: periods))
				  + (payment * (self paymentsWorth: rate for: periods atStart: type)) + future ]
		  near: guess
]

{ #category : 'cash flows' }
SFFinanceFunctions >> rateOf: numbers borrowedAt: financeRate investedAt: investRate [
	"The rate of return, when the money that is paid costs one rate and the money that comes in earns another."

	<formula: 'MIRR(numbers:numbers, financeRate:number, investRate:number)'>
	| paid earned count |
	count := numbers size.
	paid := self presentValueAt: financeRate of: (numbers collect: [ :each | each min: 0.0 ]).
	earned := self presentValueAt: investRate of: (numbers collect: [ :each | each max: 0.0 ]).
	(paid = 0.0 or: [ count < 2 ]) ifTrue: [ self failDivision ].
	^ (self grow: earned negated * (self grow: 1.0 + investRate times: count) / (paid * (1.0 + financeRate)) times: 1.0 / (count - 1))
	  - 1.0
]

{ #category : 'cash flows' }
SFFinanceFunctions >> rateOf: numbers guess: guess [
	"The rate at which payments at the same distance are worth nothing now. There must be payments in both directions."

	<formula: 'IRR(numbers:numbers, guess:number=0.1)'>
	self require: guess > -1.0.
	self requireBothSigns: numbers.
	^ self
		  rateWhere: [ :rate |
				  | factor |
				  factor := 1.0.
				  numbers inject: 0.0 into: [ :sum :each |
						  | next |
						  next := sum + (each / factor).
						  factor := factor * (1.0 + rate).
						  next ] ]
		  near: guess
]

{ #category : 'cash flows' }
SFFinanceFunctions >> rateOf: values on: dates guess: guess [
	"The rate at which payments at any dates are worth nothing at the first date."

	<formula: 'XIRR(values:numberMatrix, dates:numberMatrix, guess:number=0.1)'>
	| years |
	self require: guess > -1.0.
	years := self yearsOf: dates for: values.
	self requireBothSigns: values contents.
	^ self rateWhere: [ :rate | self worthAt: rate of: values contents after: years ] near: guess
]

{ #category : 'rates' }
SFFinanceFunctions >> rateOfGrowthIn: periods from: present to: future [
	"The equal rate with which a value grows to another one."

	<formula: 'RRI(periods:number, present:number, future:number)'>
	self require: (periods > 0.0 and: [ present ~= 0.0 ]).
	^ (self grow: future / present times: 1.0 / periods) - 1.0
]

{ #category : 'private' }
SFFinanceFunctions >> rateWhere: aBlock near: guess [
	"The rate where a function is 0, by the secant method. When this leads nowhere, look for a change of the sign, and take the one nearest to the guess."

	| scale value other otherValue |
	scale := [ :x |
		         [ aBlock value: x ]
			         on: ArithmeticError , SFFailure
			         do: [ :error | error return: Float nan ] ].
	other := guess.
	otherValue := scale value: other.
	otherValue = 0.0 ifTrue: [ ^ other ].
	value := guess + 0.001 * 1.001.
	100 timesRepeat: [
			| next nextValue |
			nextValue := scale value: value.
			nextValue = 0.0 ifTrue: [ ^ value ].
			(nextValue isFinite and: [ nextValue ~= otherValue ]) ifFalse: [ ^ self rateByIntervalsWhere: scale near: guess ].
			next := value - (nextValue * (value - other) / (nextValue - otherValue)).
			next <= -1.0 ifTrue: [ next := value - 1.0 / 2.0 ].
			other := value.
			otherValue := nextValue.
			value := next.
			value < -0.999999 ifTrue: [ ^ self rateByIntervalsWhere: scale near: guess ].
			(value - other) abs <= (1.0e-15 * (value abs max: 0.001)) ifTrue: [ ^ value ] ].
	^ self rateByIntervalsWhere: scale near: guess
]

{ #category : 'private' }
SFFinanceFunctions >> requireBothSigns: numbers [

	self require: ((numbers anySatisfy: [ :each | each > 0.0 ]) and: [ numbers anySatisfy: [ :each | each < 0.0 ] ])
]

{ #category : 'private' }
SFFinanceFunctions >> requireLoan: rate periods: periods present: present from: first to: last type: type [

	self require: (rate > 0.0 and: [
				 periods > 0 and: [
					 present > 0.0 and: [ first >= 1 and: [ first <= last and: [ last <= periods and: [ type = 0.0 or: [ type = 1.0 ] ] ] ] ] ] ])
]

{ #category : 'private' }
SFFinanceFunctions >> scaleOf: fraction [
	"The power of 10 that has room for the numerator."

	self require: fraction >= 0.
	fraction = 0 ifTrue: [ self failDivision ].
	^ 10 raisedTo: (fraction log: 10) ceiling
]

{ #category : 'depreciation' }
SFFinanceFunctions >> straightDepreciationOf: cost salvage: salvage life: life [
	"The loss of value of each period, when all are equal."

	<formula: 'SLN(cost:number, salvage:number, life:number)'>
	life = 0.0 ifTrue: [ self failDivision ].
	^ cost - salvage / life
]

{ #category : 'annuities' }
SFFinanceFunctions >> straightInterestAt: rate period: period of: periods present: present [
	"The interest of a period, when the loan becomes smaller by the same amount each time."

	<formula: 'ISPMT(rate:number, period:number, periods:number, present:number)'>
	periods = 0.0 ifTrue: [ self failDivision ].
	^ present * rate * (period / periods - 1.0)
]

{ #category : 'private' }
SFFinanceFunctions >> worthAt: rate of: values after: years [

	| sum |
	sum := 0.0.
	values with: years do: [ :value :time | sum := sum + (value / (SFNumerics raise: 1.0 + rate to: time)) ].
	^ sum
]

{ #category : 'private' }
SFFinanceFunctions >> yearsOf: dates for: values [
	"The years of 365 days since the first date."

	| days |
	self require: dates size = values size.
	days := dates contents collect: [ :each | each floor ].
	days do: [ :each | self require: (each >= days first and: [ self conventions isValidDay: each ]) ].
	^ days collect: [ :each | each - days first / 365.0 ]
]
