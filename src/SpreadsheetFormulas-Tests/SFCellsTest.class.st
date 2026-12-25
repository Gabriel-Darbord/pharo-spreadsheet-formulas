"
I check workbooks, sheets, names, tables, and what can stand behind a sheet.
"
Class {
	#name : 'SFCellsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Sheets',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Sheets'
}

{ #category : 'tests' }
SFCellsTest >> testCSV [

	| data |
	data := book addSheet: 'File' cells: (SFCSVCells fromString: 'City,Amount
Lyon,12
"Aix, Provence",=B2*2
"say ""hi""",').
	self assert: (data valueAt: 'A3') equals: 'Aix, Provence'.
	self assert: (data valueAt: 'A4') equals: 'say "hi"'.
	self assert: (data valueAt: 'B3') equals: 24.
	self assert: '=SUM(File!B:B)' gives: 36.
	self assert: data rowCount equals: 4
]

{ #category : 'tests' }
SFCellsTest >> testCSVWithAnotherSeparator [

	| data |
	data := book addSheet: 'File' cells: (SFCSVCells
			         fromString: 'a;1,5
b;2'
			         separator: $;).
	self assert: (data valueAt: 'A2') equals: 'b'.
	self assert: (data valueAt: 'B2') equals: 2
]

{ #category : 'tests' }
SFCellsTest >> testDatesAndTimesOfPharo [

	sheet
		at: 'A1' put: (Date year: 2024 month: 2 day: 29);
		at: 'A2' put: '=A1+1';
		at: 'A3' put: (Time hour: 18 minute: 0 second: 0).
	self assert: (sheet valueAt: 'A1') equals: 45351.
	self assert: (sheet valueAt: 'A2') equals: 45352.
	self assert: (sheet valueAt: 'A3') equals: 0.75
]

{ #category : 'tests' }
SFCellsTest >> testHiddenRows [

	| cells data |
	cells := SFMemoryCells new.
	data := book addSheet: 'Rows' cells: cells.
	data
		at: 'A1' put: 1;
		at: 'A2' put: 2;
		at: 'A3' put: 4.
	cells hideRow: 2.
	data changed.
	self assert: '=SUBTOTAL(9,Rows!A1:A3)' gives: 7.
	self assert: '=SUBTOTAL(109,Rows!A1:A3)' gives: 5
]

{ #category : 'tests' }
SFCellsTest >> testNumbersAreFloats [

	sheet
		at: 'A1' put: 1 / 3;
		at: 'A2' put: 0.1s2.
	self assert: (sheet valueAt: 'A1') equals: 1 / 3.0.
	self assert: (sheet valueAt: 'A2') equals: 0.1
]

{ #category : 'tests' }
SFCellsTest >> testObjects [

	| points data |
	points := OrderedCollection withAll: {
			          (3 @ 4).
			          (6 @ 8) }.
	data := book addSheet: 'Points' cells: (SFObjectCells on: points columns: {
				         #x.
				         #y.
				         ('length' -> [ :point | (point x squared + point y squared) sqrt ]) }).
	self assert: (data valueAt: 'C1') equals: 'length'.
	self assert: '=SUM(Points!C2:C99)' gives: 15.
	sheet at: 'A1' put: '=MAX(Points!A:A)'.
	self assert: (sheet valueAt: 'A1') equals: 6.
	points add: 9 @ 12.
	data changed.
	self assert: (sheet valueAt: 'A1') equals: 9
]
