"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFLambdaFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFLambdaFunctionsTest >> testFolds [

	self
		assert: '=REDUCE(0,{1,2,3},LAMBDA(a,b,a+b^2))' gives: 14;
		assert: '=SCAN(1,{1,2,3},LAMBDA(a,b,a*b))' givesRows: '{1,2,6}'
]

{ #category : 'tests' }
SFLambdaFunctionsTest >> testLambda [

	self
		assert: '=LAMBDA(x,y,x+y)(1,2)' gives: 3;
		assert: '=LET(double,LAMBDA(x,x*2),double(4))' gives: 8;
		assert: '=LAMBDA(x,x)(1,2)' isError: '#VALUE!';
		assert: '=LAMBDA(x,[y],IF(ISOMITTED(y),"one","two"))(1)' gives: 'one';
		assert: '=LAMBDA(x,x)' isError: '#CALC!'
]

{ #category : 'tests' }
SFLambdaFunctionsTest >> testLet [

	self
		assert: '=LET(x,5,SUM(x,1))' gives: 6;
		assert: '=LET(x,5,y,x*2,x+y)' gives: 15;
		assert: '=LET(x,1,LET(x,2,x)+x)' gives: 3
]

{ #category : 'tests' }
SFLambdaFunctionsTest >> testMaps [

	self
		assert: '=MAP({1,2,3},LAMBDA(x,x*x))' givesRows: '{1,4,9}';
		assert: '=MAP({1,2},{10,20},LAMBDA(x,y,x+y))' givesRows: '{11,22}';
		assert: '=BYROW({1,2;3,4},LAMBDA(r,SUM(r)))' givesRows: '{3;7}';
		assert: '=BYCOL({1,2;3,4},SUM)' givesRows: '{4,6}';
		assert: '=MAKEARRAY(2,2,LAMBDA(r,c,r*10+c))' givesRows: '{11,12;21,22}'
]

{ #category : 'tests' }
SFLambdaFunctionsTest >> testNamedLambda [

	book define: 'FACTORIAL' as: '=LAMBDA(n,IF(n<2,1,n*FACTORIAL(n-1)))'.
	self assert: '=FACTORIAL(10)' gives: 3628800
]
