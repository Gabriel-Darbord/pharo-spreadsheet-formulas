"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFLookupFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'running' }
SFLookupFunctionsTest >> setUp [

	super setUp.
	self put:
		#( #( 'Fruit' 'Price' 'Count' ) #( 'Apples' 0.69 40 ) #( 'Bananas' 0.34 38 ) #( 'Lemons' 0.55 15 ) #( 'Oranges' 0.25 25 ) )
]

{ #category : 'tests' }
SFLookupFunctionsTest >> testIndex [

	self
		assert: '=INDEX(A2:C5,3,2)' gives: 0.55;
		assert: '=SUM(INDEX(A2:C5,0,3))' gives: 118;
		assert: '=INDEX(A2:C5,9,1)' isError: '#REF!';
		assert: '=INDEX((A2:A5,B2:B5),2,1,2)' gives: 0.34;
		assert: '=SUM(C2:INDEX(C2:C5,2))' gives: 78
]

{ #category : 'tests' }
SFLookupFunctionsTest >> testLookupInColumns [

	self
		assert: '=VLOOKUP("lemons",A2:C5,2,FALSE)' gives: 0.55;
		assert: '=VLOOKUP("Kiwis",A2:C5,2)' gives: 0.34;
		assert: '=VLOOKUP("Kiwis",A2:C5,2,FALSE)' isError: '#N/A';
		assert: '=VLOOKUP("L*",A2:C5,3,FALSE)' gives: 15;
		assert: '=VLOOKUP("lemons",A2:C5,4,FALSE)' isError: '#REF!';
		assert: '=HLOOKUP("price",A1:C5,3,FALSE)' gives: 0.34;
		assert: '=LOOKUP("Lemons",A2:A5,C2:C5)' gives: 15;
		assert: '=LOOKUP(4.19,{1,4,5})' gives: 4
]

{ #category : 'tests' }
SFLookupFunctionsTest >> testMatch [

	self
		assert: '=MATCH(38,C2:C5,0)' gives: 2;
		assert: '=MATCH("b*",A2:A5,0)' gives: 2;
		assert: '=MATCH(4.5,{1,4,5})' gives: 2;
		assert: '=MATCH(4.5,{5,4,1},-1)' gives: 1;
		assert: '=MATCH(0,{1,4,5})' isError: '#N/A';
		assert: '=XMATCH("Oranges",A2:A5)' gives: 4;
		assert: '=XMATCH(4,{1,3,5},1)' gives: 3
]

{ #category : 'tests' }
SFLookupFunctionsTest >> testOffsetAndIndirect [

	self
		assert: '=OFFSET(A1,2,1)' gives: 0.34;
		assert: '=SUM(OFFSET(C1,1,0,2,1))' gives: 78;
		assert: '=OFFSET(A1,-1,0)' isError: '#REF!';
		assert: '=INDIRECT("B"&3)' gives: 0.34;
		assert: '=INDIRECT("R3C2",FALSE)' gives: 0.34;
		assert: '=INDIRECT("nowhere")' isError: '#REF!'
]

{ #category : 'tests' }
SFLookupFunctionsTest >> testPlaces [

	self
		assert: '=ROW(C10)' gives: 10;
		assert: '=COLUMN(C10)' gives: 3;
		assert: '=ROWS(C1:E4)' gives: 4;
		assert: '=COLUMNS(C1:E4)' gives: 3;
		assert: '=AREAS((B2:D4,E5,F6:I9))' gives: 3;
		assert: '=ADDRESS(2,3)' gives: '$C$2';
		assert: '=ADDRESS(2,3,2)' gives: 'C$2';
		assert: '=ADDRESS(2,3,2,FALSE)' gives: 'R2C[3]';
		assert: '=ADDRESS(2,3,1,TRUE,"My sheet")' gives: '''My sheet''!$C$2'
]

{ #category : 'tests' }
SFLookupFunctionsTest >> testTranspose [

	self assert: '=TRANSPOSE({1,2;3,4})' givesRows: '{1,3;2,4}'
]

{ #category : 'tests' }
SFLookupFunctionsTest >> testXlookup [

	self
		assert: '=XLOOKUP("Lemons",A2:A5,B2:B5)' gives: 0.55;
		assert: '=XLOOKUP("Kiwis",A2:A5,B2:B5,"none")' gives: 'none';
		assert: '=XLOOKUP("Kiwis",A2:A5,B2:B5)' isError: '#N/A';
		assert: '=XLOOKUP(30,C2:C5,A2:A5,,1)' gives: 'Bananas';
		assert: '=XLOOKUP(30,C2:C5,A2:A5,,-1)' gives: 'Oranges';
		assert: '=XLOOKUP("*s",A2:A5,A2:A5,,2,-1)' gives: 'Oranges';
		assert: '=XLOOKUP("Lemons",A2:A5,B2:C5)' givesRows: '{0.55,15}'
]
