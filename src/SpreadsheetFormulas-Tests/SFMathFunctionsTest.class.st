"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFMathFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFMathFunctionsTest >> testAngles [

	self
		assert: '=SIN(PI()/2)' gives: 1;
		assert: '=COS(RADIANS(60))' isNear: 0.5;
		assert: '=TAN(0.785)' isNear: 0.9992039901050427;
		assert: '=ATAN2(-1,-1)' isNear: -2.356194490192345;
		assert: '=DEGREES(ACOS(-0.5))' isNear: 120;
		assert: '=ASINH(10)' isNear: 2.99822295029797;
		assert: '=ACOTH(6)' isNear: 0.168236118310606;
		assert: '=SECH(45)' isNear: 5.725037161098787e-20;
		assert: '=COT(0)' isError: '#DIV/0!'
]

{ #category : 'tests' }
SFMathFunctionsTest >> testCounting [

	self
		assert: '=FACT(5)' gives: 120;
		assert: '=FACT(171)' isError: '#NUM!';
		assert: '=FACTDOUBLE(7)' gives: 105;
		assert: '=COMBIN(8,2)' gives: 28;
		assert: '=COMBINA(4,3)' gives: 20;
		assert: '=PERMUT(100,3)' gives: 970200;
		assert: '=PERMUTATIONA(3,2)' gives: 9;
		assert: '=MULTINOMIAL(2,3,4)' gives: 1260
]

{ #category : 'tests' }
SFMathFunctionsTest >> testDivision [

	self
		assert: '=MOD(-3,2)' gives: 1;
		assert: '=MOD(3,-2)' gives: -1;
		assert: '=MOD(3,0)' isError: '#DIV/0!';
		assert: '=QUOTIENT(-10,3)' gives: -3;
		assert: '=GCD(24,36)' gives: 12;
		assert: '=LCM(24,36)' gives: 72
]

{ #category : 'tests' }
SFMathFunctionsTest >> testMultiples [

	self
		assert: '=CEILING(2.5,1)' gives: 3;
		assert: '=CEILING(-2.5,-2)' gives: -4;
		assert: '=CEILING(2.5,-2)' isError: '#NUM!';
		assert: '=CEILING.MATH(-5.5,2,-1)' gives: -6;
		assert: '=CEILING.MATH(-8.1,2)' gives: -8;
		assert: '=FLOOR(3.7,2)' gives: 2;
		assert: '=FLOOR.MATH(-8.1,2)' gives: -10;
		assert: '=FLOOR.PRECISE(-3.2,-1)' gives: -4;
		assert: '=ISO.CEILING(-4.3)' gives: -4
]

{ #category : 'tests' }
SFMathFunctionsTest >> testPowersAndLogarithms [

	self
		assert: '=POWER(98.6,3.2)' isNear: 2401077.2220695773;
		assert: '=SQRT(16)' gives: 4;
		assert: '=SQRTPI(1)' isNear: 1.772453850905516;
		assert: '=EXP(1)' isNear: 2.718281828459045;
		assert: '=LN(86)' isNear: 4.454347296253507;
		assert: '=LOG(8,2)' gives: 3;
		assert: '=LOG10(1E5)' gives: 5;
		assert: '=LN(0)' isError: '#NUM!'
]

{ #category : 'tests' }
SFMathFunctionsTest >> testRandomNumbers [

	self
		assert: '=AND(RANDBETWEEN(3,5)>=3,RANDBETWEEN(3,5)<=5)' gives: true;
		assert: '=INT(RAND())' gives: 0;
		assert: '=RANDBETWEEN(5,3)' isError: '#NUM!'
]

{ #category : 'tests' }
SFMathFunctionsTest >> testRounding [

	self
		assert: '=ROUND(2.15,1)' gives: 2.2;
		assert: '=ROUND(-1.475,2)' gives: -1.48;
		assert: '=ROUND(21.5,-1)' gives: 20;
		assert: '=ROUNDUP(3.2,0)' gives: 4;
		assert: '=ROUNDDOWN(-3.14159,1)' gives: -3.1;
		assert: '=INT(-8.9)' gives: -9;
		assert: '=TRUNC(-8.9)' gives: -8;
		assert: '=MROUND(10,3)' gives: 9;
		assert: '=MROUND(5,-2)' isError: '#NUM!';
		assert: '=EVEN(1.5)' gives: 2;
		assert: '=ODD(-2)' gives: -3
]

{ #category : 'tests' }
SFMathFunctionsTest >> testSubtotals [

	self put: #( #( 120 ) #( 10 ) #( 150 ) #( 23 ) ).
	sheet at: 'A5' put: '=SUBTOTAL(9,A1:A4)'.
	self
		assert: '=SUBTOTAL(9,A1:A5)' gives: 303;
		assert: '=SUBTOTAL(1,A1:A5)' gives: 75.75;
		assert: '=SUBTOTAL(12,A1:A5)' isError: '#VALUE!'.
	sheet at: 'A2' put: '=1/0'.
	self
		assert: '=AGGREGATE(4,6,A1:A4)' gives: 150;
		assert: '=AGGREGATE(14,6,A1:A4,2)' gives: 120;
		assert: '=AGGREGATE(4,0,A1:A4)' isError: '#DIV/0!'
]

{ #category : 'tests' }
SFMathFunctionsTest >> testSums [

	self put: #( #( 3 'x' ) #( 4 true ) #( nil 5 ) ).
	self
		assert: '=SUM(A1:B3)' gives: 12;
		assert: '=SUM(A1:B3,"2",TRUE)' gives: 15;
		assert: '=PRODUCT(A1:A3)' gives: 12;
		assert: '=SUMSQ(3,4)' gives: 25;
		assert: '=SUMPRODUCT({3,4;8,6},{2,7;6,7})' gives: 124;
		assert: '=SUMPRODUCT((A1:A3>3)*A1:A3)' gives: 4;
		assert: '=SUMX2MY2({2,3,9},{6,5,11})' gives: -88;
		assert: '=SUMX2PY2({2,3},{1;1})' gives: 15;
		assert: '=SUMXMY2({2,3},{1,1})' gives: 5;
		assert: '=SERIESSUM(2,0,1,{1,1,1})' gives: 7
]

{ #category : 'tests' }
SFMathFunctionsTest >> testWritingOfNumbers [

	self
		assert: '=ROMAN(499)' gives: 'CDXCIX';
		assert: '=ROMAN(499,4)' gives: 'ID';
		assert: '=ARABIC("mcmxii")' gives: 1912;
		assert: '=BASE(7,2,6)' gives: '000111';
		assert: '=DECIMAL("FF",16)' gives: 255;
		assert: '=SIGN(-5)' gives: -1;
		assert: '=ABS(-2)' gives: 2
]
