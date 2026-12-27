"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFStatisticsFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testCounts [

	self put: #( #( 1 'a' true nil '=1/0' ) ).
	self
		assert: '=COUNT(A1:E1)' gives: 1;
		assert: '=COUNTA(A1:E1)' gives: 4;
		assert: '=COUNTBLANK(A1:E1)' gives: 1;
		assert: '=COUNT(1,"2","x",TRUE)' gives: 3
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testExtremes [

	self put: #( #( 10 7 9 27 2 'x' true ) ).
	self
		assert: '=MAX(A1:G1)' gives: 27;
		assert: '=MIN(A1:G1)' gives: 2;
		assert: '=MINA(A1:G1)' gives: 0;
		assert: '=MAX(F1)' gives: 0;
		assert: '=LARGE(A1:G1,2)' gives: 10;
		assert: '=SMALL(A1:G1,2)' gives: 7;
		assert: '=SMALL(A1:G1,6)' isError: '#NUM!'
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testFrequency [

	self assert: '=FREQUENCY({79,85,78,85,50,81,95,88,97},{70,79,89})' givesRows: '{1;2;4;2}'
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testLineKeepsTheDigitsOfSmallErrors [
	"The errors are 0.2, 0, -0.2, -0.4 and 0.4: very small beside y."

	| squares |
	squares := book valueOf: '=INDEX(LINEST({1000001,1000002,1000003,1000004,1000006},{1,2,3,4,5},TRUE,TRUE),5,2)'.
	self assert: (squares - 0.4) abs < 1.0e-15 description: [ squares printString ]
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testLines [

	self put: #( #( 6 7 9 15 21 ) #( 20 28 31 38 40 ) ).
	self
		assert: '=FORECAST(30,A1:E1,A2:E2)' isNear: 10.607253086419753;
		assert: '=SLOPE({2,3,9,1,8,7,5},{6,5,11,7,5,4,4})' isNear: 0.3055555555555556;
		assert: '=INTERCEPT({2,3,9,1,8},{6,5,11,7,5})' isNear: 0.04838709677419217 places: 12;
		assert: '=CORREL({3,2,4,5,6},{9,7,12,15,17})' isNear: 0.9970544855015815;
		assert: '=RSQ({2,3,9,1,8,7,5},{6,5,11,7,5,4,4})' isNear: 0.05795019157088122;
		assert: '=STEYX({2,3,9,1,8,7,5},{6,5,11,7,5,4,4})' isNear: 3.305718950210041;
		assert: '=COVARIANCE.P({3,2,4,5,6},{9,7,12,15,17})' isNear: 5.2;
		assert: '=COVARIANCE.S({2,4,8},{5,11,12})' isNear: 9.666666666666666
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testMeans [

	self put: #( #( 10 7 9 27 2 'x' ) ).
	self
		assert: '=AVERAGE(A1:F1)' gives: 11;
		assert: '=AVERAGEA(A1:F1)' isNear: 55 / 6;
		assert: '=AVERAGE(F1)' isError: '#DIV/0!';
		assert: '=GEOMEAN(4,5,8,7,11,4,3)' isNear: 5.476986969656962;
		assert: '=HARMEAN(4,5,8,7,11,4,3)' isNear: 5.028375962061728;
		assert: '=TRIMMEAN({4,5,6,7,2,3,4,5,1,2,3},0.2)' isNear: 3.7777777777777777;
		assert: '=AVEDEV(4,5,6,7,5,4,3)' isNear: 1.0204081632653061
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testMiddles [

	self
		assert: '=MEDIAN(1,2,3,4,5,6)' gives: 3.5;
		assert: '=MODE({5.6,4,4,3,2,4})' gives: 4;
		assert: '=MODE({1,2})' isError: '#N/A';
		assert: '=PERCENTILE.INC({1,2,3,4},0.3)' isNear: 1.9;
		assert: '=PERCENTILE.EXC({6,7,15,36,39,40,41,42,43,47,49},0.25)' gives: 15;
		assert: '=QUARTILE({1,2,4,7,8,9,10,12},1)' gives: 3.5
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testRanks [

	self put: #( #( 7 3.5 3.5 1 2 ) ).
	self
		assert: '=RANK(B1,A1:E1,1)' gives: 3;
		assert: '=RANK(A1,A1:E1,1)' gives: 5;
		assert: '=RANK.AVG(B1,A1:E1)' gives: 2.5;
		assert: '=RANK(9,A1:E1)' isError: '#N/A';
		assert: '=PERCENTRANK.INC({13,12,11,8,4,3,2,1,1,1},2)' gives: 0.333;
		assert: '=PERCENTRANK.EXC({1,2,3,6,6,6,7,8,9},7)' gives: 0.7
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testRegressions [

	self
		assert: '=LINEST({1,9,5,7},{0,4,2,3})' givesRows: '{2,1}';
		assert: '=TREND({1,9,5,7},{0,4,2,3},{5,6})' givesRows: '{11,13}';
		assert: '=SUM(LOGEST({2,4,8,16},{1,2,3,4}))' isNear: 3;
		assert: '=GROWTH({2,4,8,16},{1,2,3,4},5)' isNear: 32
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testShape [

	self
		assert: '=SKEW(3,4,5,2,3,4,5,6,4,7)' isNear: 0.3595430714067974;
		assert: '=SKEW.P(3,4,5,2,3,4,5,6,4,7)' isNear: 0.30319333935414406;
		assert: '=KURT(3,4,5,2,3,4,5,6,4,7)' isNear: -0.15179963720841627
]

{ #category : 'tests' }
SFStatisticsFunctionsTest >> testSpread [

	self put: #( #( 1345 1301 1368 1322 1310 1370 1318 1350 1303 1299 ) ).
	self
		assert: '=STDEV(A1:J1)' isNear: 27.46391571984349;
		assert: '=STDEV.P(A1:J1)' isNear: 26.054558142482477;
		assert: '=VAR.S(A1:J1)' isNear: 754.2666666666667;
		assert: '=VAR.P(A1:J1)' isNear: 678.84;
		assert: '=DEVSQ(4,5,8,7,11,4,3)' gives: 48;
		assert: '=STDEV(1)' isError: '#DIV/0!'
]
