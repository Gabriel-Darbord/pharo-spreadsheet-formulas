"
I check workbooks, sheets, names, tables, and what can stand behind a sheet.
"
Class {
	#name : 'SFSheetTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Sheets',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Sheets'
}

{ #category : 'tests' }
SFSheetTest >> testFormulaIsWrittenBack [

	sheet at: 'A1' put: '=sum( B1:B2 )'.
	self assert: (sheet formulaAt: 'A1') text equals: '=sum( B1:B2 )'
]

{ #category : 'tests' }
SFSheetTest >> testLinkedWorkbook [

	| other |
	other := SFWorkbook new.
	(other addSheet: 'List') at: 'A1' put: '=6*7'.
	book link: 'prices.xlsx' to: other.
	sheet at: 'A1' put: '=[Prices.xlsx]List!A1+1'.
	self assert: (sheet valueAt: 'A1') equals: 43.
	self assert: '=[Unknown.xlsx]List!A1' isError: '#REF!'
]

{ #category : 'tests' }
SFSheetTest >> testNameOfOneSheet [

	book define: 'Here' as: '=1'.
	book define: 'Here' asFormula: (SFFormula fromString: '=2') onSheet: (book addSheet: 'Second').
	sheet at: 'A1' put: '=Here'.
	(book sheetNamed: 'second') at: 'A1' put: '=Here'.
	self assert: (book valueAt: 'Data!A1') equals: 1.
	self assert: (book valueAt: 'Second!A1') equals: 2
]

{ #category : 'tests' }
SFSheetTest >> testNameWithRelativeReference [
	"Such a name means another cell in each cell that has it."

	book define: 'Above' asFormula: (SFFormula fromString: '=Data!A1' at: 'A2') onSheet: nil.
	sheet
		at: 'A1' put: 5;
		at: 'A2' put: '=Above+1';
		at: 'A3' put: '=Above+1'.
	self assert: (sheet valueAt: 'A3') equals: 7
]

{ #category : 'tests' }
SFSheetTest >> testNames [

	sheet at: 'B1' put: 0.2.
	book define: 'Rate' as: '=Data!$B$1'.
	book define: 'Twice' as: '=LAMBDA(x,2*x)'.
	self assert: '=100*Rate' gives: 20.
	self assert: '=TWICE(21)' gives: 42.
	sheet at: 'B1' put: 0.5.
	self assert: '=100*rate' gives: 50.
	book removeName: 'Rate'.
	self assert: '=100*Rate' isError: '#NAME?'
]

{ #category : 'tests' }
SFSheetTest >> testOtherSheets [

	(book addSheet: 'My prices')
		at: 'A1' put: 5;
		at: 'A2' put: '=A1*2'.
	sheet at: 'A1' put: '=''My prices''!A2+1'.
	self assert: (sheet valueAt: 'A1') equals: 11.
	book at: '''My prices''!A1' put: 6.
	self assert: (book valueAt: 'Data!A1') equals: 13.
	self assert: (book valueAt: 'A1') equals: 13.
	self assert: '=Nowhere!A1' isError: '#REF!'
]

{ #category : 'tests' }
SFSheetTest >> testReferenceOverSheets [

	(book addSheet: 'Two') at: 'A1' put: 2.
	(book addSheet: 'Three') at: 'A1' put: 3.
	sheet at: 'A1' put: 1.
	self assert: '=SUM(Data:Three!A1)' gives: 6
]

{ #category : 'tests' }
SFSheetTest >> testSheetNamesAreUnique [

	self
		should: [ book addSheet: 'DATA' ]
		raise: Error
		whoseDescriptionIncludes: 'already'
		description: 'the names differ only in case'
]

{ #category : 'tests' }
SFSheetTest >> testSheetThatComesLater [

	sheet at: 'A1' put: '=Later!A1'.
	self assert: (sheet valueAt: 'A1') code equals: '#REF!'.
	(book addSheet: 'Later') at: 'A1' put: 7.
	self assert: (sheet valueAt: 'A1') equals: 7
]

{ #category : 'tests' }
SFSheetTest >> testTable [

	self put: #( #( 'City' 'Amount' 'Tax' ) #( 'Lyon' 10 '=[@Amount]*0.2' ) #( 'Paris' 20 '=[@Amount]*0.2' ) ).
	book defineTable: 'Sales' area: 'Data!A1:C3'.
	self
		assert: '=SUM(Sales[Amount])' gives: 30;
		assert: '=SUM(Sales[Tax])' gives: 6;
		assert: '=ROWS(Sales)' gives: 2;
		assert: '=ROWS(Sales[#All])' gives: 3;
		assert: '=INDEX(Sales[#Headers],2)' gives: 'Amount';
		assert: '=SUM(Sales[[Amount]:[Tax]])' gives: 36;
		assert: '=SUM(Sales[Nothing])' isError: '#REF!'
]

{ #category : 'tests' }
SFSheetTest >> testWrongFormulaIsRefused [

	self should: [ sheet at: 'A1' put: '=1+' ] raise: SFSyntaxError.
	self assert: (sheet valueAt: 'A1') isNil
]
