"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFMatrixFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFMatrixFunctionsTest >> testInverses [

	self
		assert: '=MDETERM({1,3,8,5;1,3,6,1;1,1,1,0;7,3,10,2})' isNear: 88;
		assert: '=MINVERSE({4,-1;2,0})' givesRows: '{0,0.5;-1,2}';
		assert: '=MINVERSE({1,2;2,4})' isError: '#NUM!';
		assert: '=MDETERM({1,2,3;4,5,6})' isError: '#VALUE!'
]

{ #category : 'tests' }
SFMatrixFunctionsTest >> testProducts [

	self
		assert: '=MMULT({1,3;7,2},{2,0;0,2})' givesRows: '{2,6;14,4}';
		assert: '=MMULT({1,2},{1,2})' isError: '#VALUE!';
		assert: '=MUNIT(2)' givesRows: '{1,0;0,1}'
]
