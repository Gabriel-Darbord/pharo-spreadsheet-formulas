"
I hold the functions on securities: prices, yields and coupons.

	SFLibrary default at: 'PRICE'
"
Class {
	#name : 'SFSecurityFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFSecurityFunctions class >> category [

	^ 'Bonds and other securities'
]

{ #category : 'private' }
SFSecurityFunctions >> billDaysFrom: settlement to: maturity [
	"A treasury bill lives one year at most."

	| parts |
	parts := self calendar yearMonthDayOf: settlement.
	self require:
		(settlement < maturity and: [ maturity <= (self calendar serialForYear: parts first + 1 month: parts second day: parts third) ]).
	^ maturity - settlement
]

{ #category : 'treasury bills' }
SFSecurityFunctions >> billEquivalentOn: settlement maturity: maturity discount: discount [
	"The yield of a bond that is worth the same as a treasury bill. After half a year a bond pays interest once."

	<formula: 'TBILLEQ(settlement:date, maturity:date, discount:number)'>
	| days time price root |
	self require: discount > 0.0.
	days := self billDaysFrom: settlement to: maturity.
	days <= 182 ifTrue: [ ^ 365.0 * discount / (360.0 - (discount * days)) ].
	price := 1.0 - (discount * days / 360.0).
	self require: price > 0.0.
	time := days / (days = 366
		         ifTrue: [ 366.0 ]
		         ifFalse: [ 365.0 ]).
	root := (time * time - (2.0 * time - 1.0 * (1.0 - (1.0 / price)))) sqrt.
	^ root - time * 2.0 / (2.0 * time - 1.0)
]

{ #category : 'treasury bills' }
SFSecurityFunctions >> billPriceOn: settlement maturity: maturity discount: discount [
	"The price for 100 of a treasury bill."

	<formula: 'TBILLPRICE(settlement:date, maturity:date, discount:number)'>
	| price |
	self require: discount > 0.0.
	price := 100.0 * (1.0 - (discount * (self billDaysFrom: settlement to: maturity) / 360.0)).
	self require: price >= 0.0.
	^ price
]

{ #category : 'treasury bills' }
SFSecurityFunctions >> billYieldOn: settlement maturity: maturity price: price [
	"The yield of a treasury bill."

	<formula: 'TBILLYIELD(settlement:date, maturity:date, price:number)'>
	self require: price > 0.0.
	^ 100.0 - price / price * 360.0 / (self billDaysFrom: settlement to: maturity)
]

{ #category : 'private' }
SFSecurityFunctions >> coefficientFor: life [
	"By how much the declining rate is larger, for a life in years."

	life < 3.0 ifTrue: [ ^ 1.0 ].
	life < 5.0 ifTrue: [ ^ 1.5 ].
	^ life <= 6.0
		  ifTrue: [ 2.0 ]
		  ifFalse: [ 2.5 ]
]

{ #category : 'private' }
SFSecurityFunctions >> couponsFrom: settlement to: maturity frequency: frequency basis: basis [

	self require: (settlement < maturity and: [ #( 1 2 4 ) includes: frequency ]).
	^ SFCoupons
		  settlement: settlement
		  maturity: maturity
		  frequency: frequency
		  dayCount: (self dayCount: basis)
]

{ #category : 'private' }
SFSecurityFunctions >> dayCount: basis [

	self require: (basis between: 0 and: 4).
	^ SFDayCount basis: basis calendar: self calendar
]

{ #category : 'coupons' }
SFSecurityFunctions >> daysAfter: settlement maturity: maturity frequency: frequency basis: basis [
	"The days from the settlement to the next payment of interest."

	<formula: 'COUPDAYSNC(settlement:date, maturity:date, frequency:integer, basis:integer=0)'>
	^ (self
		   couponsFrom: settlement
		   to: maturity
		   frequency: frequency
		   basis: basis) daysAfter
]

{ #category : 'coupons' }
SFSecurityFunctions >> daysBefore: settlement maturity: maturity frequency: frequency basis: basis [
	"The days from the last payment of interest to the settlement."

	<formula: 'COUPDAYBS(settlement:date, maturity:date, frequency:integer, basis:integer=0)'>
	^ (self
		   couponsFrom: settlement
		   to: maturity
		   frequency: frequency
		   basis: basis) daysBefore
]

{ #category : 'coupons' }
SFSecurityFunctions >> daysInPeriod: settlement maturity: maturity frequency: frequency basis: basis [
	"The days of the period of interest with the settlement."

	<formula: 'COUPDAYS(settlement:date, maturity:date, frequency:integer, basis:integer=0)'>
	^ (self
		   couponsFrom: settlement
		   to: maturity
		   frequency: frequency
		   basis: basis) days
]

{ #category : 'discounts' }
SFSecurityFunctions >> discountOn: settlement maturity: maturity price: price redemption: redemption basis: basis [
	"The rate of the discount of a security."

	<formula: 'DISC(settlement:date, maturity:date, price:number, redemption:number, basis:integer=0)'>
	self require: (price > 0.0 and: [ redemption > 0.0 ]).
	^ 1.0 - (price / redemption) / (self yearsFrom: settlement to: maturity basis: basis)
]

{ #category : 'prices' }
SFSecurityFunctions >> durationOn: settlement maturity: maturity rate: rate yield: yield frequency: frequency basis: basis [
	"The mean time until the payments of a security, weighted by their worth, in years. This is the duration of Macaulay."

	<formula: 'DURATION(settlement:date, maturity:date, rate:number, yield:number, frequency:integer, basis:integer=0)'>
	| coupons count payment first factor sum worth |
	self require: (rate >= 0.0 and: [ yield >= 0.0 ]).
	coupons := self
		           couponsFrom: settlement
		           to: maturity
		           frequency: frequency
		           basis: basis.
	count := coupons count.
	payment := 100.0 * rate / frequency.
	first := coupons daysAfter asFloat / coupons days.
	factor := yield / frequency + 1.0.
	sum := worth := 0.0.
	0 to: count - 1 do: [ :index |
			| amount |
			amount := index = (count - 1)
				          ifTrue: [ payment + 100.0 ]
				          ifFalse: [ payment ].
			amount := amount / (SFNumerics raise: factor to: index + first).
			worth := worth + amount.
			sum := index + first * amount + sum ].
	^ sum / worth / frequency
]

{ #category : 'depreciation' }
SFSecurityFunctions >> frenchDepreciationOf: cost purchased: purchased firstEnd: firstEnd salvage: salvage period: period rate: rate basis: basis [
	"The loss of value of a period by the declining method of France, in whole units. The first period may be shorter, and the last two share what is left."

	<formula: 'AMORDEGRC(cost:number, purchased:date, firstEnd:date, salvage:number, period:integer, rate:number, basis:integer=0)'>
	| value rest speed amount |
	self
		requireAmortisation: {
				cost.
				salvage.
				rate }
		from: purchased
		to: firstEnd
		period: period
		basis: basis.
	speed := rate * (self coefficientFor: 1.0 / rate).
	amount := self conventions round: ((self dayCount: basis) yearsFrom: purchased to: firstEnd) * speed * cost toPlaces: 0.
	value := cost - amount.
	rest := value - salvage.
	1 to: period do: [ :index |
			amount := self conventions round: value * speed toPlaces: 0.
			rest := rest - amount.
			rest < 0.0 ifTrue: [
					^ period - index <= 1
						  ifTrue: [ self conventions round: value / 2.0 toPlaces: 0 ]
						  ifFalse: [ 0.0 ] ].
			value := value - amount ].
	^ amount
]

{ #category : 'discounts' }
SFSecurityFunctions >> interestRateOn: settlement maturity: maturity investment: investment redemption: redemption basis: basis [
	"The interest rate of a security that pays nothing before its end."

	<formula: 'INTRATE(settlement:date, maturity:date, investment:number, redemption:number, basis:integer=0)'>
	self require: (investment > 0.0 and: [ redemption > 0.0 ]).
	^ redemption / investment - 1.0 / (self yearsFrom: settlement to: maturity basis: basis)
]

{ #category : 'interest' }
SFSecurityFunctions >> interestSince: issue first: first until: settlement rate: rate par: par frequency: frequency basis: basis fromIssue: fromIssue [
	"The interest of a security that pays regularly, from the issue to the settlement. When the last argument is FALSE, it starts with the first payment."

	<formula:
	'ACCRINT(issue:date, first:date, settlement:date, rate:number, par:number?=1000, frequency:integer, basis:integer=0, fromIssue:logical=TRUE)'>
	| start |
	self require: (rate > 0.0 and: [ par > 0.0 and: [ issue < settlement and: [ issue < first ] ] ]).
	start := (fromIssue not and: [ settlement > first ])
		         ifTrue: [ first ]
		         ifFalse: [ issue ].
	^ par * rate / frequency
	  * (self periodsFrom: start to: settlement by: (self scheduleOf: first frequency: frequency basis: basis))
]

{ #category : 'interest' }
SFSecurityFunctions >> interestSince: issue until: settlement rate: rate par: par basis: basis [
	"The interest of a security that pays only at the end."

	<formula: 'ACCRINTM(issue:date, settlement:date, rate:number, par:number?=1000, basis:integer=0)'>
	self require: (rate > 0.0 and: [ par > 0.0 ]).
	^ par * rate * (self yearsFrom: issue to: settlement basis: basis)
]

{ #category : 'depreciation' }
SFSecurityFunctions >> linearDepreciationOf: cost purchased: purchased firstEnd: firstEnd salvage: salvage period: period rate: rate basis: basis [
	"The loss of value of a period by the linear method of France. The first period may be shorter, and the last one takes what is left."

	<formula: 'AMORLINC(cost:number, purchased:date, firstEnd:date, salvage:number, period:integer, rate:number, basis:integer=0)'>
	| amount first lost |
	self
		requireAmortisation: {
				cost.
				salvage.
				rate }
		from: purchased
		to: firstEnd
		period: period
		basis: basis.
	amount := cost * rate.
	first := amount * ((self dayCount: basis) yearsFrom: purchased to: firstEnd).
	period = 0 ifTrue: [ ^ first min: cost - salvage ].
	lost := period - 1 * amount + first.
	^ (cost - salvage - lost min: amount) max: 0.0
]

{ #category : 'prices' }
SFSecurityFunctions >> modifiedDurationOn: settlement maturity: maturity rate: rate yield: yield frequency: frequency basis: basis [
	"The duration divided by the yield of one period: how much the price falls when the yield grows."

	<formula: 'MDURATION(settlement:date, maturity:date, rate:number, yield:number, frequency:integer, basis:integer=0)'>
	^ (self
		   durationOn: settlement
		   maturity: maturity
		   rate: rate
		   yield: yield
		   frequency: frequency
		   basis: basis) / (yield / frequency + 1.0)
]

{ #category : 'coupons' }
SFSecurityFunctions >> nextPayment: settlement maturity: maturity frequency: frequency basis: basis [
	"The day of the next payment of interest."

	<formula: 'COUPNCD(settlement:date, maturity:date, frequency:integer, basis:integer=0)'>
	^ (self
		   couponsFrom: settlement
		   to: maturity
		   frequency: frequency
		   basis: basis) nextDay
]

{ #category : 'private' }
SFSecurityFunctions >> oddFirstPriceOn: settlement maturity: maturity issue: issue rate: rate yield: yield redemption: redemption by: schedule [
	"The schedule counts from the first payment."

	| payment factor until count sum |
	payment := 100.0 * rate / schedule frequency.
	factor := yield / schedule frequency + 1.0.
	until := self periodsFrom: settlement to: (schedule dayAt: 0) by: schedule.
	count := 0.
	[ (schedule dayAt: count negated) < maturity ] whileTrue: [ count := count + 1 ].
	sum := redemption / (SFNumerics raise: factor to: count + until).
	sum := sum + (payment * (self periodsFrom: issue to: (schedule dayAt: 0) by: schedule) / (SFNumerics raise: factor to: until)).
	1 to: count do: [ :index | sum := sum + (payment / (SFNumerics raise: factor to: index + until)) ].
	^ sum - (payment * (self periodsFrom: issue to: settlement by: schedule))
]

{ #category : 'coupons' }
SFSecurityFunctions >> payments: settlement maturity: maturity frequency: frequency basis: basis [
	"How many payments of interest are still to come."

	<formula: 'COUPNUM(settlement:date, maturity:date, frequency:integer, basis:integer=0)'>
	^ (self
		   couponsFrom: settlement
		   to: maturity
		   frequency: frequency
		   basis: basis) count
]

{ #category : 'private' }
SFSecurityFunctions >> periodsFrom: start to: end by: schedule [
	"How many regular periods are between two days. A part of a period counts by its days."

	| index sum |
	start >= end ifTrue: [ ^ 0.0 ].
	index := 0.
	[ (schedule dayAt: index) < end ] whileTrue: [ index := index - 1 ].
	[ (schedule dayAt: index + 1) >= end ] whileTrue: [ index := index + 1 ].
	sum := 0.0.
	[
		| from to |
		to := schedule dayAt: index.
		from := schedule dayAt: index + 1.
		sum := sum + (schedule
			        shareFrom: (from max: start)
			        to: (to min: end)
			        of: from
			        to: to).
		index := index + 1.
		from <= start ] whileFalse.
	^ sum
]

{ #category : 'coupons' }
SFSecurityFunctions >> previousPayment: settlement maturity: maturity frequency: frequency basis: basis [
	"The day of the last payment of interest before the settlement."

	<formula: 'COUPPCD(settlement:date, maturity:date, frequency:integer, basis:integer=0)'>
	^ (self
		   couponsFrom: settlement
		   to: maturity
		   frequency: frequency
		   basis: basis) previousDay
]

{ #category : 'private' }
SFSecurityFunctions >> priceOf: coupons rate: rate yield: yield redemption: redemption [
	"The payments to come, worth at the settlement, without the interest that belongs to the seller. With only one payment left, the interest between is simple."

	| count payment first owned factor sum |
	count := coupons count.
	payment := 100.0 * rate / coupons frequency.
	first := coupons daysAfter asFloat / coupons days.
	owned := payment * coupons daysBefore / coupons days.
	count = 1 ifTrue: [ ^ redemption + payment / (first * yield / coupons frequency + 1.0) - owned ].
	factor := yield / coupons frequency + 1.0.
	sum := redemption / (SFNumerics raise: factor to: count - 1.0 + first).
	0 to: count - 1 do: [ :index | sum := sum + (payment / (SFNumerics raise: factor to: index + first)) ].
	^ sum - owned
]

{ #category : 'prices' }
SFSecurityFunctions >> priceOn: settlement maturity: maturity discount: discount redemption: redemption basis: basis [
	"The price for 100 of a security with a discount."

	<formula: 'PRICEDISC(settlement:date, maturity:date, discount:number, redemption:number, basis:integer=0)'>
	self require: (discount > 0.0 and: [ redemption > 0.0 ]).
	^ redemption * (1.0 - (discount * (self yearsFrom: settlement to: maturity basis: basis)))
]

{ #category : 'odd periods' }
SFSecurityFunctions >> priceOn: settlement maturity: maturity issue: issue first: first rate: rate yield: yield redemption: redemption frequency: frequency basis: basis [
	"The price for 100 of a security whose first period is shorter or longer than the others."

	<formula:
	'ODDFPRICE(settlement:date, maturity:date, issue:date, first:date, rate:number, yield:number, redemption:number, frequency:integer, basis:integer=0)'>
	self require: (rate >= 0.0 and: [ yield >= 0.0 and: [ redemption > 0.0 ] ]).
	self requireDays: {
			issue.
			settlement.
			first.
			maturity }.
	^ self
		  oddFirstPriceOn: settlement
		  maturity: maturity
		  issue: issue
		  rate: rate
		  yield: yield
		  redemption: redemption
		  by: (self scheduleOf: first frequency: frequency basis: basis)
]

{ #category : 'prices' }
SFSecurityFunctions >> priceOn: settlement maturity: maturity issue: issue rate: rate yield: yield basis: basis [
	"The price for 100 of a security that pays its interest at the end."

	<formula: 'PRICEMAT(settlement:date, maturity:date, issue:date, rate:number, yield:number, basis:integer=0)'>
	| before after whole |
	self require: (rate >= 0.0 and: [ yield >= 0.0 ]).
	whole := self yearsFrom: issue to: maturity basis: basis.
	after := self yearsFrom: settlement to: maturity basis: basis.
	before := self yearsFrom: issue to: settlement basis: basis.
	^ whole * rate + 1.0 / (after * yield + 1.0) - (before * rate) * 100.0
]

{ #category : 'odd periods' }
SFSecurityFunctions >> priceOn: settlement maturity: maturity last: last rate: rate yield: yield redemption: redemption frequency: frequency basis: basis [
	"The price for 100 of a security whose last period is shorter or longer than the others."

	<formula:
	'ODDLPRICE(settlement:date, maturity:date, last:date, rate:number, yield:number, redemption:number, frequency:integer, basis:integer=0)'>
	| schedule payment |
	self require: (rate >= 0.0 and: [ yield >= 0.0 and: [ redemption > 0.0 ] ]).
	self requireDays: {
			last.
			settlement.
			maturity }.
	schedule := self scheduleOf: last frequency: frequency basis: basis.
	payment := 100.0 * rate / frequency.
	^ (self periodsFrom: last to: maturity by: schedule) * payment + redemption
	  / ((self periodsFrom: settlement to: maturity by: schedule) * yield / frequency + 1.0)
	  - ((self periodsFrom: last to: settlement by: schedule) * payment)
]

{ #category : 'prices' }
SFSecurityFunctions >> priceOn: settlement maturity: maturity rate: rate yield: yield redemption: redemption frequency: frequency basis: basis [
	"The price for 100 of a security that pays interest regularly."

	<formula:
	'PRICE(settlement:date, maturity:date, rate:number, yield:number, redemption:number, frequency:integer, basis:integer=0)'>
	| coupons |
	self require: (rate >= 0.0 and: [ yield >= 0.0 and: [ redemption > 0.0 ] ]).
	coupons := self
		           couponsFrom: settlement
		           to: maturity
		           frequency: frequency
		           basis: basis.
	^ self
		  priceOf: coupons
		  rate: rate
		  yield: yield
		  redemption: redemption
]

{ #category : 'discounts' }
SFSecurityFunctions >> receivedOn: settlement maturity: maturity investment: investment discount: discount basis: basis [
	"The amount that a security pays at its end."

	<formula: 'RECEIVED(settlement:date, maturity:date, investment:number, discount:number, basis:integer=0)'>
	| rest |
	self require: (investment > 0.0 and: [ discount > 0.0 ]).
	rest := 1.0 - (discount * (self yearsFrom: settlement to: maturity basis: basis)).
	self require: rest > 0.0.
	^ investment / rest
]

{ #category : 'private' }
SFSecurityFunctions >> requireAmortisation: numbers from: purchased to: firstEnd period: period basis: basis [

	self require: ((numbers allSatisfy: [ :each | each >= 0.0 ]) and: [
			 numbers last > 0.0 and: [
				 numbers second <= numbers first and: [ purchased <= firstEnd and: [ period >= 0 and: [ basis ~= 2 ] ] ] ] ])
]

{ #category : 'private' }
SFSecurityFunctions >> requireDays: days [
	"Each day must be later than the one before."

	days overlappingPairsDo: [ :one :other | self require: one < other ]
]

{ #category : 'private' }
SFSecurityFunctions >> scheduleOf: day frequency: frequency basis: basis [
	"The regular days of payment, of which one is known."

	self require: (#( 1 2 4 ) includes: frequency).
	^ SFCoupons
		  settlement: day
		  maturity: day
		  frequency: frequency
		  dayCount: (self dayCount: basis)
]

{ #category : 'private' }
SFSecurityFunctions >> yearsFrom: start to: end basis: basis [
	"The part of a year between two dates, of which the second must be later."

	self require: start < end.
	^ (self dayCount: basis) yearsFrom: start to: end
]

{ #category : 'odd periods' }
SFSecurityFunctions >> yieldOn: settlement maturity: maturity issue: issue first: first rate: rate price: price redemption: redemption frequency: frequency basis: basis [
	"The yield of a security whose first period is shorter or longer than the others."

	<formula:
	'ODDFYIELD(settlement:date, maturity:date, issue:date, first:date, rate:number, price:number, redemption:number, frequency:integer, basis:integer=0)'>
	| schedule |
	self require: (rate >= 0.0 and: [ price > 0.0 and: [ redemption > 0.0 ] ]).
	self requireDays: {
			issue.
			settlement.
			first.
			maturity }.
	schedule := self scheduleOf: first frequency: frequency basis: basis.
	^ self
		  yieldWhere: [ :yield |
				  self
					  oddFirstPriceOn: settlement
					  maturity: maturity
					  issue: issue
					  rate: rate
					  yield: yield
					  redemption: redemption
					  by: schedule ]
		  is: price
]

{ #category : 'yields' }
SFSecurityFunctions >> yieldOn: settlement maturity: maturity issue: issue rate: rate price: price basis: basis [
	"The yield of a security that pays its interest at the end."

	<formula: 'YIELDMAT(settlement:date, maturity:date, issue:date, rate:number, price:number, basis:integer=0)'>
	| before after whole |
	self require: (rate >= 0.0 and: [ price > 0.0 ]).
	whole := self yearsFrom: issue to: maturity basis: basis.
	after := self yearsFrom: settlement to: maturity basis: basis.
	before := self yearsFrom: issue to: settlement basis: basis.
	^ whole * rate + 1.0 / (price / 100.0 + (before * rate)) - 1.0 / after
]

{ #category : 'odd periods' }
SFSecurityFunctions >> yieldOn: settlement maturity: maturity last: last rate: rate price: price redemption: redemption frequency: frequency basis: basis [
	"The yield of a security whose last period is shorter or longer than the others."

	<formula:
	'ODDLYIELD(settlement:date, maturity:date, last:date, rate:number, price:number, redemption:number, frequency:integer, basis:integer=0)'>
	| schedule payment |
	self require: (rate >= 0.0 and: [ price > 0.0 and: [ redemption > 0.0 ] ]).
	self requireDays: {
			last.
			settlement.
			maturity }.
	schedule := self scheduleOf: last frequency: frequency basis: basis.
	payment := 100.0 * rate / frequency.
	^ (self periodsFrom: last to: maturity by: schedule) * payment + redemption
	  / ((self periodsFrom: last to: settlement by: schedule) * payment + price) - 1.0 * frequency
	  / (self periodsFrom: settlement to: maturity by: schedule)
]

{ #category : 'yields' }
SFSecurityFunctions >> yieldOn: settlement maturity: maturity price: price redemption: redemption basis: basis [
	"The yield of a year of a security with a discount."

	<formula: 'YIELDDISC(settlement:date, maturity:date, price:number, redemption:number, basis:integer=0)'>
	self require: (price > 0.0 and: [ redemption > 0.0 ]).
	^ redemption / price - 1.0 / (self yearsFrom: settlement to: maturity basis: basis)
]

{ #category : 'yields' }
SFSecurityFunctions >> yieldOn: settlement maturity: maturity rate: rate price: price redemption: redemption frequency: frequency basis: basis [
	"The yield of a security that pays interest regularly."

	<formula:
	'YIELD(settlement:date, maturity:date, rate:number, price:number, redemption:number, frequency:integer, basis:integer=0)'>
	| coupons |
	self require: (rate >= 0.0 and: [ price > 0.0 and: [ redemption > 0.0 ] ]).
	coupons := self
		           couponsFrom: settlement
		           to: maturity
		           frequency: frequency
		           basis: basis.
	^ self
		  yieldWhere: [ :yield |
				  self
					  priceOf: coupons
					  rate: rate
					  yield: yield
					  redemption: redemption ]
		  is: price
]

{ #category : 'private' }
SFSecurityFunctions >> yieldWhere: aBlock is: price [
	"The yield for which a price is the one asked. A price falls when the yield grows."

	| low high |
	high := 1.0.
	[ (aBlock value: high) > price and: [ high < 1.0e6 ] ] whileTrue: [ high := high * 2.0 ].
	low := 0.0.
	(aBlock value: low) < price ifTrue: [ low := -0.99 ].
	^ SFNumerics
		  placeWhere: [ :yield | (aBlock value: yield) negated ]
		  reaches: price negated
		  from: low
		  to: high
]
