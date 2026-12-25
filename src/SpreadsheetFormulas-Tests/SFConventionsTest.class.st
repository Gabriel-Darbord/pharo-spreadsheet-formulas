"
I check how values are converted, compared and computed. The answers are those of Excel, unless a test says that it follows LibreOffice.
"
Class {
	#name : 'SFConventionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Values',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
SFConventionsTest >> assert: aFormula givesInExcel: aValue inLibreOffice: anotherValue [

	self assertValueOf: aFormula with: SFConventions excel is: aValue.
	self assertValueOf: aFormula with: SFConventions libreOffice is: anotherValue
]

{ #category : 'tests' }
SFConventionsTest >> assertValueOf: aFormula with: conventions is: aValue [
	"An error is written as its code."

	| value |
	book conventions: conventions.
	value := book valueOf: aFormula.
	value sfType == #error ifTrue: [ value := value code asSymbol ].
	self assert: value equals: aValue
]

{ #category : 'tests' }
SFConventionsTest >> test29February1900 [
	"Excel has a day that never was, so that its numbers agree with an older program."

	self
		assert: '=DATE(1900,3,1)' givesInExcel: 61 inLibreOffice: 61;
		assert: '=DATE(1900,2,28)' givesInExcel: 59 inLibreOffice: 60;
		assert: '=DAY(60)' givesInExcel: 29 inLibreOffice: 28;
		assert: '=MONTH(60)' givesInExcel: 2 inLibreOffice: 2;
		assert: '=TEXT(60,"yyyy-mm-dd")' givesInExcel: '1900-02-29' inLibreOffice: '1900-02-28';
		assert: '=TEXT(1,"yyyy-mm-dd")' givesInExcel: '1900-01-01' inLibreOffice: '1899-12-31'
]

{ #category : 'tests' }
SFConventionsTest >> testAndIsAnOperatorInLibreOffice [

	self assert: (book valueOfFormula: (SFFormula fromString: 'of:=1=1 AND 2=2' syntax: SFSyntax openFormula))
]

{ #category : 'tests' }
SFConventionsTest >> testCalendarOf1904 [

	book conventions: (SFConventions excel
			 calendar: SFCalendar from1904;
			 yourself).
	self
		assert: '=DATE(1904,1,1)' gives: 0;
		assert: '=DATE(2024,2,29)' gives: 45351 - 1462;
		assert: '=YEAR(0)' gives: 1904
]

{ #category : 'tests' }
SFConventionsTest >> testCriteriaPatterns [

	self put: #( #( 'Lyon' ) #( 'Lille' ) #( 'L.*' ) ).
	self assert: '=COUNTIF(A1:A3,"L*")' gives: 3.
	self assert: '=COUNTIF(A1:A3,"L.*")' gives: 1.
	book conventions: (SFConventions libreOffice
			 usesRegularExpressions: true;
			 yourself).
	self assert: '=COUNTIF(A1:A3,"L.*")' gives: 3
]

{ #category : 'tests' }
SFConventionsTest >> testLogicalValues [

	self
		assert: '=TRUE=1' givesInExcel: false inLibreOffice: true;
		assert: '="a"<TRUE' givesInExcel: true inLibreOffice: false
]

{ #category : 'tests' }
SFConventionsTest >> testPowerOfZero [

	self
		assert: '=0^0' givesInExcel: #'#NUM!' inLibreOffice: 1;
		assert: '=ATAN2(0,0)' givesInExcel: #'#DIV/0!' inLibreOffice: 0
]

{ #category : 'tests' }
SFConventionsTest >> testTextAsNumber [

	self
		assert: '="1,234"+0' givesInExcel: 1234 inLibreOffice: #'#VALUE!';
		assert: '="2024-02-29"+0' givesInExcel: 45351 inLibreOffice: 45351;
		assert: '="12"+0' givesInExcel: 12 inLibreOffice: 12
]
