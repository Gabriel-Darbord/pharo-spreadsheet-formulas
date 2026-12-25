"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFEngineeringFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFEngineeringFunctionsTest >> testBases [

	self
		assert: '=BIN2DEC(1100100)' gives: 100;
		assert: '=BIN2DEC(1111111111)' gives: -1;
		assert: '=BIN2HEX(11111011,4)' gives: '00FB';
		assert: '=DEC2BIN(9,4)' gives: '1001';
		assert: '=DEC2BIN(-100)' gives: '1110011100';
		assert: '=DEC2BIN(512)' isError: '#NUM!';
		assert: '=DEC2HEX(-54)' gives: 'FFFFFFFFCA';
		assert: '=HEX2DEC("3DA408B9")' gives: 1034160313;
		assert: '=HEX2OCT("F",3)' gives: '017';
		assert: '=OCT2BIN(3,3)' gives: '011'
]

{ #category : 'tests' }
SFEngineeringFunctionsTest >> testBessel [

	self
		assert: '=BESSELI(1.5,1)' isNear: 0.981666428577908 places: 8;
		assert: '=BESSELJ(1.9,2)' isNear: 0.329925728 places: 8;
		assert: '=BESSELK(1.5,1)' isNear: 0.277387804 places: 8;
		assert: '=BESSELY(2.5,1)' isNear: 0.145918138 places: 8
]

{ #category : 'tests' }
SFEngineeringFunctionsTest >> testBits [

	self
		assert: '=BITAND(13,25)' gives: 9;
		assert: '=BITOR(23,10)' gives: 31;
		assert: '=BITXOR(5,3)' gives: 6;
		assert: '=BITLSHIFT(4,2)' gives: 16;
		assert: '=BITRSHIFT(13,2)' gives: 3;
		assert: '=BITAND(-1,1)' isError: '#NUM!'
]

{ #category : 'tests' }
SFEngineeringFunctionsTest >> testComplexNumbers [

	self
		assert: '=COMPLEX(3,4)' gives: '3+4i';
		assert: '=COMPLEX(0,1,"j")' gives: 'j';
		assert: '=IMABS("5+12i")' gives: 13;
		assert: '=IMSUM("3+4i","5-3i")' gives: '8+i';
		assert: '=IMPRODUCT("3+4i","5-3i")' gives: '27+11i';
		assert: '=IMDIV("-238+240i","10+24i")' gives: '5+12i';
		assert: '=IMCONJUGATE("3+4i")' gives: '3-4i';
		assert: '=IMREAL("6-9i")' gives: 6;
		assert: '=IMAGINARY("0-j")' gives: -1;
		assert: '=IMARGUMENT("3+4i")' isNear: 0.9272952180016122;
		assert: '=IMABS(IMSUB(IMSQRT("3+4i"),"2+i"))' isNear: 0;
		assert: '=IMSUM("3+4i","5-3j")' isError: '#VALUE!'
]

{ #category : 'tests' }
SFEngineeringFunctionsTest >> testSteps [

	self
		assert: '=DELTA(5,4)' gives: 0;
		assert: '=DELTA(0.5,0.5)' gives: 1;
		assert: '=GESTEP(5,4)' gives: 1;
		assert: '=GESTEP(-4,-5)' gives: 1
]

{ #category : 'tests' }
SFEngineeringFunctionsTest >> testUnits [

	self
		assert: '=CONVERT(1,"lbm","kg")' isNear: 0.45359237;
		assert: '=CONVERT(68,"F","C")' isNear: 20;
		assert: '=CONVERT(2.5,"ft","sec")' isError: '#N/A';
		assert: '=CONVERT(CONVERT(100,"ft","m"),"ft","m")' isNear: 9.290304;
		assert: '=CONVERT(1,"km","m")' gives: 1000;
		assert: '=CONVERT(1,"kibyte","bit")' gives: 8192
]
