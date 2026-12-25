"
I check how values are converted, compared and computed. The answers are those of Excel, unless a test says that it follows LibreOffice.
"
Class {
	#name : 'SFValuesTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Values',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
SFValuesTest >> testArithmetic [

	self
		assert: '=1+2*3' gives: 7;
		assert: '=-2^2' gives: 4;
		assert: '=2^3^2' gives: 64;
		assert: '=50%' gives: 0.5;
		assert: '=7/2-1' gives: 2.5;
		assert: '="a"&1&TRUE' gives: 'a1TRUE'
]

{ #category : 'tests' }
SFValuesTest >> testArrays [

	self
		assert: '={1,2;3,4}*2' givesRows: '{2,4;6,8}';
		assert: '={1;2}+{10,20}' givesRows: '{11,21;12,22}';
		assert: '=SUM({1,2;3,4}*{1,0;0,1})' gives: 5;
		assert: '=-{1,"a"}' givesRows: '{-1,#VALUE!}'
]

{ #category : 'tests' }
SFValuesTest >> testComparisonOfTexts [

	self
		assert: '="abc"="ABC"' gives: true;
		assert: '="a"<"B"' gives: true;
		assert: '="a"<>"b"' gives: true;
		assert: '=EXACT("abc","ABC")' gives: false
]

{ #category : 'tests' }
SFValuesTest >> testComparisonOfTypes [
	"Numbers come before texts, and texts before logical values."

	self
		assert: '=1<"a"' gives: true;
		assert: '="z"<FALSE' gives: true;
		assert: '=9999<"1"' gives: true;
		assert: '=1="1"' gives: false;
		assert: '=TRUE=1' gives: false
]

{ #category : 'tests' }
SFValuesTest >> testEmptyCellIsAnyValue [

	self
		assert: '=B9=0' gives: true;
		assert: '=B9=""' gives: true;
		assert: '=B9=FALSE' gives: true;
		assert: '=B9+1' gives: 1;
		assert: '=B9&"x"' gives: 'x';
		assert: '=B9' gives: 0
]

{ #category : 'tests' }
SFValuesTest >> testErrors [

	self
		assert: '=1/0' isError: '#DIV/0!';
		assert: '=SQRT(-1)' isError: '#NUM!';
		assert: '=10^400' isError: '#NUM!';
		assert: '=nothing' isError: '#NAME?';
		assert: '=#REF!+1' isError: '#REF!';
		assert: '=A1:A3 C1:C3' isError: '#NULL!';
		assert: '={1,2}+{1,2,3}' givesRows: '{2,4,#N/A}'
]

{ #category : 'tests' }
SFValuesTest >> testFirstErrorWins [

	self
		assert: '=1/0+NA()' isError: '#DIV/0!';
		assert: '=NA()+1/0' isError: '#N/A';
		assert: '=NA()&"a"' isError: '#N/A';
		assert: '="a"+NA()' isError: '#VALUE!';
		assert: '=(1/0)=(1/0)' isError: '#DIV/0!';
		assert: '=SUM(1/0,NA())' isError: '#DIV/0!'
]

{ #category : 'tests' }
SFValuesTest >> testImplicitIntersection [

	self put: #( #( 1 ) #( 2 ) #( 3 ) ).
	sheet at: 'C2' put: '=@A1:A3'.
	sheet at: 'D9' put: '=@A1:A3'.
	self assert: (sheet valueAt: 'C2') equals: 2.
	self assert: (sheet valueAt: 'D9') code equals: '#VALUE!'
]

{ #category : 'tests' }
SFValuesTest >> testLogicalIsConvertedToNumber [

	self
		assert: '=TRUE+1' gives: 2;
		assert: '=SUM(TRUE,1)' gives: 2;
		assert: '=-FALSE' gives: 0
]

{ #category : 'tests' }
SFValuesTest >> testMissingFunctionIsNamed [

	| value |
	value := book valueOf: '=1+NO.SUCH(1)'.
	self assert: value code equals: '#NAME?'.
	self assert: value detail equals: 'NO.SUCH is not a function of this library'
]

{ #category : 'tests' }
SFValuesTest >> testNumberIsConvertedToText [

	self
		assert: '=0.1&""' gives: '0.1';
		assert: '=1/3&""' gives: '0.333333333333333';
		assert: '=1E+20&""' gives: '100000000000000000000';
		assert: '=1E+21&""' gives: '1E+21';
		assert: '=0.00001&""' gives: '0.00001'
]

{ #category : 'tests' }
SFValuesTest >> testReferences [

	self put: #( #( 1 2 3 ) #( 4 5 6 ) #( 7 8 9 ) ).
	self
		assert: '=SUM(A1:B2)' gives: 12;
		assert: '=SUM(A1:B2 B2:C3)' gives: 5;
		assert: '=SUM((A1,C3))' gives: 10;
		assert: '=SUM(B:B)' gives: 15;
		assert: '=SUM(2:2)' gives: 15;
		assert: '=SUM(A1:INDEX(A1:C3,2,2))' gives: 12;
		assert: '=SUM(Data!A1,Data!C1)' gives: 4
]

{ #category : 'tests' }
SFValuesTest >> testRoundingOfDifferences [
	"Excel gives 0 when a sum has no right digit left."

	self
		assert: '=1.1-1-0.1' isNear: 0.0;
		assert: '=0.1+0.2-0.3' gives: 0;
		assert: '=0.1+0.2=0.3' gives: true
]

{ #category : 'tests' }
SFValuesTest >> testSpaceKeepsTheOrderOfOperators [

	self
		assert: '=1 + 2 * 3' gives: 7;
		assert: '=(1+2)*3' gives: 9;
		assert: '=1&2+3' gives: '15';
		assert: '=1+1=2' gives: true
]

{ #category : 'tests' }
SFValuesTest >> testTextIsConvertedToNumber [

	self
		assert: '="12"+1' gives: 13;
		assert: '=" 1.5 "*2' gives: 3;
		assert: '="1,234"+0' gives: 1234;
		assert: '="$5"+0' gives: 5;
		assert: '="10%"+0' gives: 0.1;
		assert: '="1 1/2"+0' gives: 1.5;
		assert: '="2024-02-29"+0' gives: 45351;
		assert: '="6:00"+0' gives: 0.25;
		assert: '="abc"+1' isError: '#VALUE!';
		assert: '=""+1' isError: '#VALUE!'
]
