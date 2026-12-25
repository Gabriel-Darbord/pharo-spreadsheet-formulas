"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFConditionalFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'running' }
SFConditionalFunctionsTest >> setUp [

	super setUp.
	self put: #( #( 'Lyon' 5 'x' ) #( 'Paris' 7 'y' ) #( 'lyon' 11 'y' ) #( nil 13 'y' ) #( 'Lyon*' 17 'x' ) )
]

{ #category : 'tests' }
SFConditionalFunctionsTest >> testCountIf [

	self
		assert: '=COUNTIF(A1:A5,"Lyon")' gives: 2;
		assert: '=COUNTIF(A1:A5,"L*")' gives: 3;
		assert: '=COUNTIF(A1:A5,"*~*")' gives: 1;
		assert: '=COUNTIF(A1:A5,"")' gives: 1;
		assert: '=COUNTIF(A1:A5,"<>Lyon")' gives: 3;
		assert: '=COUNTIF(B1:B5,">=11")' gives: 3;
		assert: '=COUNTIF(B1:B5,7)' gives: 1;
		assert: '=COUNTIF(B1:B5,{5,99})' givesRows: '{1,0}'
]

{ #category : 'tests' }
SFConditionalFunctionsTest >> testSeveralConditions [

	self
		assert: '=SUMIFS(B1:B5,A1:A5,"Lyon",C1:C5,"y")' gives: 11;
		assert: '=COUNTIFS(A1:A5,"L*",C1:C5,"x")' gives: 2;
		assert: '=AVERAGEIFS(B1:B5,C1:C5,"y",B1:B5,">7")' gives: 12;
		assert: '=MAXIFS(B1:B5,C1:C5,"y")' gives: 13;
		assert: '=MINIFS(B1:B5,C1:C5,"z")' gives: 0;
		assert: '=SUMIFS(B1:B5,A1:A4,"Lyon")' isError: '#VALUE!'
]

{ #category : 'tests' }
SFConditionalFunctionsTest >> testSumIf [

	self
		assert: '=SUMIF(A1:A5,"Lyon",B1:B5)' gives: 16;
		assert: '=SUMIF(A1:A5,"Lyon",B1)' gives: 16;
		assert: '=SUMIF(B1:B5,">10")' gives: 41;
		assert: '=AVERAGEIF(A1:A5,"Lyon",B1:B5)' gives: 8;
		assert: '=AVERAGEIF(A1:A5,"Nice",B1:B5)' isError: '#DIV/0!'
]
