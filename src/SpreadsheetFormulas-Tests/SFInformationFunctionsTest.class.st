"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFInformationFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFInformationFunctionsTest >> testFormulas [

	sheet at: 'A1' put: '=SUM(1,2)'.
	self
		assert: '=ISFORMULA(A1)' gives: true;
		assert: '=ISFORMULA(A2)' gives: false;
		assert: '=FORMULATEXT(A1)' gives: '=SUM(1,2)';
		assert: '=FORMULATEXT(A2)' isError: '#N/A'
]

{ #category : 'tests' }
SFInformationFunctionsTest >> testKindsOfValues [

	self put: #( #( 1 'text' true nil '=1/0' '=NA()' ) ).
	self
		assert: '=ISNUMBER(A1)' gives: true;
		assert: '=ISTEXT(B1)' gives: true;
		assert: '=ISNONTEXT(D1)' gives: true;
		assert: '=ISLOGICAL(C1)' gives: true;
		assert: '=ISBLANK(D1)' gives: true;
		assert: '=ISERROR(E1)' gives: true;
		assert: '=ISERR(F1)' gives: false;
		assert: '=ISNA(F1)' gives: true;
		assert: '=ISREF(A1)' gives: true;
		assert: '=ISREF(1)' gives: false
]

{ #category : 'tests' }
SFInformationFunctionsTest >> testParity [

	self
		assert: '=ISEVEN(-2.9)' gives: true;
		assert: '=ISODD(5)' gives: true;
		assert: '=ISEVEN("a")' isError: '#VALUE!'
]

{ #category : 'tests' }
SFInformationFunctionsTest >> testTypes [

	self
		assert: '=TYPE(1)' gives: 1;
		assert: '=TYPE("a")' gives: 2;
		assert: '=TYPE(TRUE)' gives: 4;
		assert: '=TYPE(1/0)' gives: 16;
		assert: '=TYPE({1,2})' gives: 64;
		assert: '=ERROR.TYPE(1/0)' gives: 2;
		assert: '=ERROR.TYPE(NA())' gives: 7;
		assert: '=ERROR.TYPE(1)' isError: '#N/A';
		assert: '=N(TRUE)' gives: 1;
		assert: '=N("7")' gives: 0
]
