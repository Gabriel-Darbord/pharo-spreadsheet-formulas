"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFSecurityFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFSecurityFunctionsTest >> testCouponDays [

	self
		assert: '=COUPDAYBS(DATE(2011,1,25),DATE(2011,11,15),2,1)' gives: 71;
		assert: '=COUPDAYS(DATE(2011,1,25),DATE(2011,11,15),2,1)' gives: 181;
		assert: '=COUPDAYSNC(DATE(2011,1,25),DATE(2011,11,15),2,1)' gives: 110;
		assert: '=COUPNCD(DATE(2011,1,25),DATE(2011,11,15),2,1)=DATE(2011,5,15)' gives: true;
		assert: '=COUPNUM(DATE(2007,1,25),DATE(2008,11,15),2,1)' gives: 4;
		assert: '=COUPPCD(DATE(2011,1,25),DATE(2011,11,15),2,1)=DATE(2010,11,15)' gives: true
]

{ #category : 'tests' }
SFSecurityFunctionsTest >> testInterest [

	self
		assert: '=ACCRINT(39508,39691,39569,0.1,1000,2,0)' isNear: 16.666666666666664;
		assert: '=ACCRINTM(39539,39614,0.1,1000,3)' isNear: 20.54794520547945;
		assert: '=INTRATE(DATE(2008,2,15),DATE(2008,5,15),1000000,1014420,2)' isNear: 0.05768;
		assert: '=RECEIVED(DATE(2008,2,15),DATE(2008,5,15),1000000,5.75%,2)' isNear: 1014584.6544071021 places: 6;
		assert: '=DISC(DATE(2018,7,1),DATE(2048,1,1),97.975,100,1)' isNear: 0.000686384169121348 places: 6
]

{ #category : 'tests' }
SFSecurityFunctionsTest >> testOddPeriods [

	self
		assert: '=ODDFPRICE(DATE(2008,11,11),DATE(2021,3,1),DATE(2008,10,15),DATE(2009,3,1),7.85%,6.25%,100,2,1)'
		isNear: 113.59771747407883
		places: 6;
		assert: '=ODDLPRICE(DATE(2008,2,7),DATE(2008,6,15),DATE(2007,10,15),3.75%,4.05%,100,2,0)' isNear: 99.87828601472134 places: 8;
		assert: '=ODDLYIELD(DATE(2008,4,20),DATE(2008,6,15),DATE(2007,12,24),3.75%,99.875,100,2,0)'
		isNear: 0.0451922356291692
		places: 8
]

{ #category : 'tests' }
SFSecurityFunctionsTest >> testPrices [

	self
		assert: '=PRICE(DATE(2008,2,15),DATE(2017,11,15),5.75%,6.5%,100,2,0)' isNear: 94.63436162132213 places: 9;
		assert: '=YIELD(DATE(2008,2,15),DATE(2016,11,15),5.75%,95.04287,100,2,0)' isNear: 0.065 places: 7;
		assert: '=PRICEDISC(DATE(2008,2,16),DATE(2008,3,1),5.25%,100,2)' isNear: 99.79583333333333;
		assert: '=PRICEMAT(DATE(2008,2,15),DATE(2008,4,13),DATE(2007,11,11),6.1%,6.1%,0)' isNear: 99.98449887555694;
		assert: '=DURATION(DATE(2018,7,1),DATE(2048,1,1),8%,9%,2,1)' isNear: 10.919145281591925 places: 8;
		assert: '=MDURATION(DATE(2008,1,1),DATE(2016,1,1),8%,9%,2,1)' isNear: 5.73567 places: 5
]

{ #category : 'tests' }
SFSecurityFunctionsTest >> testTreasuryBills [

	self
		assert: '=TBILLEQ(DATE(2008,3,31),DATE(2008,6,1),9.14%)' isNear: 0.094151493565943 places: 10;
		assert: '=TBILLPRICE(DATE(2008,3,31),DATE(2008,6,1),9%)' isNear: 98.45;
		assert: '=TBILLYIELD(DATE(2008,3,31),DATE(2008,6,1),98.45)' isNear: 0.09141696292534264
]
