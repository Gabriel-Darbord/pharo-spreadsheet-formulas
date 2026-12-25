"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFFinanceFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFFinanceFunctionsTest >> testAnnuities [

	self
		assert: '=PMT(8%/12,10,10000)' isNear: -1037.0320893591606;
		assert: '=PMT(0,10,1000)' gives: -100;
		assert: '=PMT(6%/12,18*12,0,50000)' isNear: -129.0811608679973;
		assert: '=FV(6%/12,10,-200,-500,1)' isNear: 2581.4033740601362;
		assert: '=PV(8%/12,12*20,500)' isNear: -59777.14585118777 places: 6;
		assert: '=NPER(12%/12,-100,-1000,10000,1)' isNear: 59.67386567429457;
		assert: '=RATE(4*12,-200,8000)' isNear: 0.00770147248820165 places: 12
]

{ #category : 'tests' }
SFFinanceFunctionsTest >> testCashFlows [

	self put: #( #( -70000 12000 15000 18000 21000 26000 ) ).
	self
		assert: '=IRR(A1:F1)' isNear: 0.08663094803653162 places: 10;
		assert: '=IRR(A1:E1)' isNear: -0.0212448482734392 places: 10;
		assert: '=IRR({1,2})' isError: '#NUM!';
		assert: '=NPV(0.1,-10000,3000,4200,6800)' isNear: 1188.4434123352207 places: 9;
		assert: '=MIRR({-120000,39000,30000,21000,37000,46000},0.1,0.12)' isNear: 0.12609413036590511 places: 12
]

{ #category : 'tests' }
SFFinanceFunctionsTest >> testDatedCashFlows [

	self put: #( #( -10000 2750 4250 3250 2750 ) #( '=DATE(2008,1,1)' '=DATE(2008,3,1)' '=DATE(2008,10,30)' '=DATE(2009,2,15)'
		      '=DATE(2009,4,1)' ) ).
	self
		assert: '=XIRR(A1:E1,A2:E2)' isNear: 0.373362535 places: 7;
		assert: '=XNPV(0.09,A1:E1,A2:E2)' isNear: 2086.647602031535 places: 8
]

{ #category : 'tests' }
SFFinanceFunctionsTest >> testDepreciation [

	self
		assert: '=SLN(30000,7500,10)' gives: 2250;
		assert: '=SYD(30000,7500,10,1)' isNear: 4090.909090909091;
		assert: '=DDB(2400,300,10,1)' gives: 480;
		assert: '=DDB(2400,300,10*365,1)' isNear: 1.3150684931506849;
		assert: '=DB(1000000,100000,6,1,7)' isNear: 186083.33333333334 places: 8;
		assert: '=VDB(2400,300,10*12,6,18)' isNear: 396.3060532647896 places: 9;
		assert: '=AMORLINC(2400,DATE(2008,8,19),DATE(2008,12,31),300,1,0.15,1)' gives: 360;
		assert: '=AMORDEGRC(2400,DATE(2008,8,19),DATE(2008,12,31),300,1,0.15,1)' gives: 776
]

{ #category : 'tests' }
SFFinanceFunctionsTest >> testInterestAndPrincipal [

	self
		assert: '=IPMT(10%/12,1,3*12,8000)' isNear: -66.66666666666667;
		assert: '=PPMT(10%/12,1,2*12,2000)' isNear: -75.62318600836664 places: 10;
		assert: '=IPMT(0.1,1,3,1000)+PPMT(0.1,1,3,1000)-PMT(0.1,3,1000)' isNear: 0 places: 10;
		assert: '=CUMIPMT(0.09/12,30*12,125000,13,24,0)' isNear: -11135.232130750845 places: 6;
		assert: '=CUMPRINC(0.09/12,30*12,125000,13,24,0)' isNear: -934.1071234208765 places: 6;
		assert: '=ISPMT(0.1/12,1,3*12,8000000)' isNear: -64814.8148148148 places: 6
]

{ #category : 'tests' }
SFFinanceFunctionsTest >> testRates [

	self
		assert: '=EFFECT(0.0525,4)' isNear: 0.05354266737075841;
		assert: '=NOMINAL(0.053543,4)' isNear: 0.05250031986854;
		assert: '=RRI(96,10000,11000)' isNear: 0.0009933073762913303 places: 14;
		assert: '=PDURATION(0.025,2000,2200)' isNear: 3.859866162622655;
		assert: '=FVSCHEDULE(1,{0.09,0.11,0.1})' isNear: 1.3308900000000001;
		assert: '=DOLLARDE(1.02,16)' isNear: 1.125;
		assert: '=DOLLARFR(1.125,16)' isNear: 1.02
]
