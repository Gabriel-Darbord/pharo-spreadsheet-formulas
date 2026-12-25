"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFDatabaseFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'running' }
SFDatabaseFunctionsTest >> setUp [

	super setUp.
	self put: #( #( 'Tree' 'Height' 'Age' 'Yield' 'Profit' 'Height' ) #( '="=Apple"' '>10' nil nil nil '<16' )
		   #( '="=Pear"' nil nil nil nil nil ) #( nil nil nil nil nil nil ) #( 'Tree' 'Height' 'Age' 'Yield' 'Profit' nil )
		   #( 'Apple' 18 20 14 105 nil ) #( 'Pear' 12 12 10 96 nil ) #( 'Cherry' 13 14 9 105 nil ) #( 'Apple' 14 15 10 75 nil )
		   #( 'Pear' 9 8 8 77 nil ) #( 'Apple' 8 9 6 45 nil ) )
]

{ #category : 'tests' }
SFDatabaseFunctionsTest >> testDatabases [

	self
		assert: '=DCOUNT(A5:E11,"Age",A1:F2)' gives: 1;
		assert: '=DCOUNTA(A5:E11,"Profit",A1:F2)' gives: 1;
		assert: '=DMAX(A5:E11,"Profit",A1:F3)' gives: 96;
		assert: '=DMIN(A5:E11,"Profit",A1:B2)' gives: 75;
		assert: '=DSUM(A5:E11,"Profit",A1:A2)' gives: 225;
		assert: '=DSUM(A5:E11,"Profit",A1:F3)' gives: 248;
		assert: '=DPRODUCT(A5:E11,"Yield",A1:F3)' gives: 800;
		assert: '=DAVERAGE(A5:E11,"Yield",A1:B2)' gives: 12;
		assert: '=DAVERAGE(A5:E11,3,A5:E11)' gives: 13
]

{ #category : 'tests' }
SFDatabaseFunctionsTest >> testOneRecord [

	self
		assert: '=DGET(A5:E11,"Yield",A1:F2)' gives: 10;
		assert: '=DGET(A5:E11,"Yield",A1:A3)' isError: '#NUM!';
		assert: '=DGET(A5:E11,"Nothing",A1:A3)' isError: '#VALUE!'
]

{ #category : 'tests' }
SFDatabaseFunctionsTest >> testSpread [

	self
		assert: '=DSTDEV(A5:E11,"Yield",A1:A3)' isNear: 2.9664793948382653;
		assert: '=DSTDEVP(A5:E11,"Yield",A1:A3)' isNear: 2.6532998322843198;
		assert: '=DVAR(A5:E11,"Yield",A1:A3)' isNear: 8.8;
		assert: '=DVARP(A5:E11,"Yield",A1:A3)' isNear: 7.04
]
