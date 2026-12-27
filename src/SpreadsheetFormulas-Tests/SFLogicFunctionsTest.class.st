"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFLogicFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFLogicFunctionsTest >> testAndOr [

	self put: #( #( 1 'text' nil ) ).
	self
		assert: '=AND(TRUE,1)' gives: true;
		assert: '=AND(A1:C1)' gives: true;
		assert: '=OR(FALSE,0)' gives: false;
		assert: '=XOR(TRUE,TRUE,TRUE)' gives: true;
		assert: '=NOT(0)' gives: true;
		assert: '=AND(B1)' isError: '#VALUE!'
]

{ #category : 'tests' }
SFLogicFunctionsTest >> testChoices [

	self
		assert: '=IFS(FALSE,1,TRUE,2)' gives: 2;
		assert: '=IFS(FALSE,1)' isError: '#N/A';
		assert: '=SWITCH(2,1,"a",2,"b","c")' gives: 'b';
		assert: '=SWITCH(9,1,"a","c")' gives: 'c';
		assert: '=SWITCH(9,1,"a")' isError: '#N/A';
		assert: '=CHOOSE(2,"a","b")' gives: 'b'
]

{ #category : 'tests' }
SFLogicFunctionsTest >> testErrors [

	self
		assert: '=IFERROR(1/0,"none")' gives: 'none';
		assert: '=IFERROR(5,"none")' gives: 5;
		assert: '=IFNA(NA(),1)' gives: 1;
		assert: '=IFNA(1/0,1)' isError: '#DIV/0!'
]

{ #category : 'tests' }
SFLogicFunctionsTest >> testIf [

	self
		assert: '=IF(1>2,"a","b")' gives: 'b';
		assert: '=IF(1>2,"a")' gives: false;
		assert: '=IF(TRUE,,5)' gives: 0;
		assert: '=IF(TRUE,1,1/0)' gives: 1;
		assert: '=IF({TRUE,FALSE},1,2)' givesRows: '{1,2}';
		assert: '=IF("a",1,2)' isError: '#VALUE!'
]
