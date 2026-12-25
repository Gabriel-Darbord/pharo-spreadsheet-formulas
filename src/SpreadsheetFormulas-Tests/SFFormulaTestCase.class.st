"
I give my subclasses a workbook with one sheet, whose clock stands still at noon on 29 February 2024, and short messages to check the value of a formula.

	self assert: '=1+2' gives: 3.
	self assert: '=PI()' isNear: 3.14159265358979.
	self assert: '=1/0' isError: '#DIV/0!'
"
Class {
	#name : 'SFFormulaTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'book',
		'sheet'
	],
	#category : 'SpreadsheetFormulas-Tests-Values',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Values'
}

{ #category : 'asserting' }
SFFormulaTestCase >> assert: aFormula gives: aValue [

	self assert: (book valueOf: aFormula) equals: aValue
]

{ #category : 'asserting' }
SFFormulaTestCase >> assert: aFormula givesRows: rows [
	"The array, as a list of rows."

	| value |
	value := book valueOf: (String streamContents: [ :stream | stream << '=ARRAYTOTEXT(' << aFormula allButFirst << ',1)' ]).
	self assert: value equals: (book valueOf: (String streamContents: [ :stream | stream << '=ARRAYTOTEXT(' << rows << ',1)' ]))
]

{ #category : 'asserting' }
SFFormulaTestCase >> assert: aFormula isError: aString [

	| value |
	value := book valueOf: aFormula.
	self
		assert: value sfType == #error
		description: [ String streamContents: [ :stream | stream << aFormula << ' gives ' << value printString ] ].
	self assert: value code equals: aString
]

{ #category : 'asserting' }
SFFormulaTestCase >> assert: aFormula isNear: aNumber [
	"The numbers of a documentation often have few digits: write as many as are right."

	| value |
	value := book valueOf: aFormula.
	self
		assert: value isNumber
		description: [ String streamContents: [ :stream | stream << aFormula << ' gives ' << value printString ] ].
	self
		assert: (value - aNumber) abs <= (aNumber abs * 1.0e-12 max: 1.0e-12)
		description: [
		String streamContents: [ :stream | stream << aFormula << ' gives ' << value printString << ' and not ' << aNumber printString ] ]
]

{ #category : 'asserting' }
SFFormulaTestCase >> assert: aFormula isNear: aNumber places: anInteger [
	"Compare as many places after the point as the documentation prints."

	| value |
	value := book valueOf: aFormula.
	self
		assert: value isNumber
		description: [ String streamContents: [ :stream | stream << aFormula << ' gives ' << value printString ] ].
	self
		assert: (value - aNumber) abs <= (0.500001 * (10 raisedTo: anInteger negated))
		description: [
		String streamContents: [ :stream | stream << aFormula << ' gives ' << value printString << ' and not ' << aNumber printString ] ]
]

{ #category : 'running' }
SFFormulaTestCase >> put: rows [
	"Fill the sheet from A1."

	rows withIndexDo: [ :row :rowIndex |
		row withIndexDo: [ :value :columnIndex | sheet row: rowIndex column: columnIndex put: value ] ]
]

{ #category : 'running' }
SFFormulaTestCase >> setUp [

	super setUp.
	book := SFWorkbook new.
	book host: (SFFixedHost
			 now: (DateAndTime
					  year: 2024
					  month: 2
					  day: 29
					  hour: 12
					  minute: 0
					  second: 0)
			 seed: 42).
	sheet := book addSheet: 'Data'
]
