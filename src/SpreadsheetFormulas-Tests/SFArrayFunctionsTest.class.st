"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFArrayFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFArrayFunctionsTest >> testFilterAndSort [

	self
		assert: '=FILTER({1,2;3,4;5,6},{TRUE;FALSE;TRUE})' givesRows: '{1,2;5,6}';
		assert: '=FILTER({1;2},{FALSE;FALSE},"none")' gives: 'none';
		assert: '=FILTER({1;2},{FALSE;FALSE})' isError: '#CALC!';
		assert: '=SORT({3;1;2})' givesRows: '{1;2;3}';
		assert: '=SORT({3,"c";1,"a";2,"b"},2,-1)' givesRows: '{3,"c";2,"b";1,"a"}';
		assert: '=SORTBY({"a";"b";"c"},{2;3;1})' givesRows: '{"c";"a";"b"}';
		assert: '=UNIQUE({1;2;2;3;1})' givesRows: '{1;2;3}';
		assert: '=UNIQUE({1;2;2;3;1},,TRUE)' gives: 3
]

{ #category : 'tests' }
SFArrayFunctionsTest >> testParts [

	self
		assert: '=TAKE({1,2,3;4,5,6},1)' givesRows: '{1,2,3}';
		assert: '=TAKE({1,2,3;4,5,6},,-1)' givesRows: '{3;6}';
		assert: '=DROP({1,2,3;4,5,6},1,1)' givesRows: '{5,6}';
		assert: '=DROP({1,2},,2)' isError: '#CALC!';
		assert: '=CHOOSECOLS({1,2,3;4,5,6},3,1)' givesRows: '{3,1;6,4}';
		assert: '=CHOOSEROWS({1,2;3,4},-1)' givesRows: '{3,4}'
]

{ #category : 'tests' }
SFArrayFunctionsTest >> testSequence [

	self
		assert: '=SEQUENCE(2,3)' givesRows: '{1,2,3;4,5,6}';
		assert: '=SEQUENCE(3,,10,-5)' givesRows: '{10;5;0}';
		assert: '=ROWS(RANDARRAY(4,2))' gives: 4
]

{ #category : 'tests' }
SFArrayFunctionsTest >> testShapes [

	self
		assert: '=HSTACK({1;2},{3;4})' givesRows: '{1,3;2,4}';
		assert: '=VSTACK({1,2},{3,4})' givesRows: '{1,2;3,4}';
		assert: '=VSTACK({1,2},3)' givesRows: '{1,2;3,#N/A}';
		assert: '=TOROW({1,2;3,4})' givesRows: '{1,2,3,4}';
		assert: '=TOCOL({1,2;3,4},,TRUE)' givesRows: '{1;3;2;4}';
		assert: '=WRAPROWS({1,2,3},2,0)' givesRows: '{1,2;3,0}';
		assert: '=WRAPCOLS({1,2,3},2)' givesRows: '{1,3;2,#N/A}';
		assert: '=EXPAND({1,2},2,2,"")' givesRows: '{1,2;"",""}'
]
