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
SFSheetTest >> testLinkIsReplaced [
	"The two workbooks read each other no more, and each has its own engine again."

	| other third data |
	other := SFWorkbook new.
	data := other addSheet: 'Data'.
	third := SFWorkbook new.
	(third addSheet: 'Data') at: 'A1' put: 5.
	book link: 'other.xlsx' to: other.
	other link: 'mine.xlsx' to: book.
	self assert: other engine identicalTo: book engine.
	data at: 'A1' put: '=[mine.xlsx]Data!A1+1'.
	sheet at: 'A1' put: '=[other.xlsx]Data!A1+1'.
	self assert: (sheet valueAt: 'A1') code equals: '#CIRCULAR!'.
	other link: 'mine.xlsx' to: third.
	self deny: other engine equals: book engine.
	self assert: (sheet valueAt: 'A1') equals: 7.
	third at: 'Data!A1' put: 6.
	self assert: (sheet valueAt: 'A1') equals: 8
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
SFSheetTest >> testLinkedWorkbookThatChanges [

	| other data |
	other := SFWorkbook new.
	data := other addSheet: 'Data'.
	data
		at: 'A1' put: 5;
		at: 'A2' put: '=A1*2'.
	book link: 'P.xlsx' to: other.
	sheet
		at: 'A1' put: '=[P.xlsx]Data!A1+[P.xlsx]Data!A2';
		at: 'B1' put: '=A1*10';
		at: 'C1' put: '=SUM(INDIRECT("[P.xlsx]Data!A1:A2"))'.
	#( 5 6 7 ) do: [ :value |
			data at: 'A1' put: value.
			self assert: (sheet valueAt: 'B1') equals: value * 30.
			self assert: (sheet valueAt: 'A1') equals: value * 3.
			self assert: (sheet valueAt: 'C1') equals: value * 3 ].
	data at: 'A2' put: 1.
	self assert: (sheet valueAt: 'B1') equals: 80
]

{ #category : 'tests' }
SFSheetTest >> testLinkedWorkbookThatReadsAnother [

	| middle last |
	last := SFWorkbook new.
	(last addSheet: 'Data') at: 'A1' put: 1.
	middle := SFWorkbook new.
	middle link: 'last.xlsx' to: last.
	(middle addSheet: 'Data') at: 'A1' put: '=[last.xlsx]Data!A1+1'.
	book link: 'middle.xlsx' to: middle.
	sheet at: 'A1' put: '=[middle.xlsx]Data!A1+1'.
	self assert: (sheet valueAt: 'A1') equals: 3.
	last at: 'Data!A1' put: 10.
	self assert: (sheet valueAt: 'A1') equals: 12
]

{ #category : 'tests' }
SFSheetTest >> testLinkedWorkbookWithoutChangeComputesNothing [

	| other before |
	other := SFWorkbook new.
	(other addSheet: 'Data') at: 'A1' put: 5.
	book link: 'P.xlsx' to: other.
	sheet at: 'A1' put: '=[P.xlsx]Data!A1'.
	sheet valueAt: 'A1'.
	before := book engine computationCount.
	sheet at: 'C1' put: 1.
	self assert: (sheet valueAt: 'A1') equals: 5.
	self assert: book engine computationCount equals: before
]

{ #category : 'tests' }
SFSheetTest >> testLinkedWorkbooksInACircle [
	"Each of the two reads the other."

	| other data |
	other := SFWorkbook new.
	data := other addSheet: 'Data'.
	book link: 'other.xlsx' to: other.
	other link: 'mine.xlsx' to: book.
	data at: 'A1' put: '=[mine.xlsx]Data!A1+1'.
	sheet at: 'A1' put: '=[other.xlsx]Data!A1+1'.
	self assert: (sheet valueAt: 'A1') code equals: '#CIRCULAR!'.
	self assert: (data valueAt: 'A1') code equals: '#CIRCULAR!'.
	sheet at: 'A1' put: 5.
	self assert: (data valueAt: 'A1') equals: 6.
	sheet at: 'A1' put: '=[other.xlsx]Data!B1'.
	self assert: (data valueAt: 'A1') equals: 1.
	data at: 'B1' put: 7.
	self assert: (data valueAt: 'A1') equals: 8
]

{ #category : 'tests' }
SFSheetTest >> testLinkedWorkbooksInACircleWithIteration [

	| other data |
	other := SFWorkbook new.
	data := other addSheet: 'Data'.
	book
		link: 'other.xlsx' to: other;
		isIterative: true;
		maximumIterations: 100;
		maximumChange: 1.0e-9.
	other link: 'mine.xlsx' to: book.
	data at: 'A1' put: '=[mine.xlsx]Data!A2*10%'.
	sheet
		at: 'A1' put: 1000;
		at: 'A2' put: '=A1-[other.xlsx]Data!A1'.
	self assert: ((sheet valueAt: 'A2') closeTo: 1000 / 1.1 precision: 1.0e-6)
]

{ #category : 'tests' }
SFSheetTest >> testLinkedWorkbooksWithArrays [
	"An array of the first workbook reads a cell of the other one, which reads a cell that another array fills."

	| other data readings |
	other := SFWorkbook new.
	data := other addSheet: 'Data'.
	book link: 'other.xlsx' to: other.
	other link: 'mine.xlsx' to: book.
	sheet
		at: 'C3' put: '=SEQUENCE(2)';
		at: 'B1' put: '=[other.xlsx]Data!B4:B5'.
	data at: 'B4' put: '=[mine.xlsx]Data!C4*10'.
	readings := {
		            [ sheet valueAt: 'B1' ].
		            [ data valueAt: 'B4' ] }.
	{
		readings.
		readings reversed } do: [ :order |
			book recalculateAll.
			order do: [ :reading | self assert: reading value equals: 20 ] ].
	sheet at: 'C3' put: '=SEQUENCE(2)*3'.
	readings do: [ :reading | self assert: reading value equals: 60 ].
	sheet at: 'C4' put: 7.
	readings do: [ :reading | self assert: reading value equals: 70 ]
]

{ #category : 'tests' }
SFSheetTest >> testNameOfALinkedWorkbook [
	"The name refers to a sheet of its own workbook."

	| other |
	other := SFWorkbook new.
	(other addSheet: 'Prices') at: 'A1' put: 5.
	other define: 'Rate' as: '=Prices!$A$1'.
	book link: 'P.xlsx' to: other.
	sheet at: 'A1' put: '=[P.xlsx]!Rate*2'.
	self assert: (sheet valueAt: 'A1') equals: 10.
	other at: 'Prices!A1' put: 6.
	self assert: (sheet valueAt: 'A1') equals: 12.
	other define: 'Rate' as: '=1'.
	self assert: (sheet valueAt: 'A1') equals: 2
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
SFSheetTest >> testThreeLinkedWorkbooksInACircle [

	| second third |
	second := SFWorkbook new.
	third := SFWorkbook new.
	book link: 'second' to: second.
	second link: 'third' to: third.
	third link: 'first' to: book.
	self assert: second engine identicalTo: book engine.
	self assert: third engine identicalTo: book engine.
	sheet at: 'A1' put: '=[second]Data!A1+1'.
	(second addSheet: 'Data') at: 'A1' put: '=SUM([third]Data!A1:A3)'.
	(third addSheet: 'Data') at: 'A1' put: '=SEQUENCE(3)*[first]Data!B1'.
	self assert: (sheet valueAt: 'A1') equals: 1.
	sheet at: 'B1' put: 2.
	self assert: (sheet valueAt: 'A1') equals: 13.
	sheet at: 'B1' put: '=A1'.
	self assert: (sheet valueAt: 'A1') code equals: '#CIRCULAR!'
]

{ #category : 'tests' }
SFSheetTest >> testWrongFormulaIsRefused [

	self should: [ sheet at: 'A1' put: '=1+' ] raise: SFSyntaxError.
	self assert: (sheet valueAt: 'A1') isNil
]
