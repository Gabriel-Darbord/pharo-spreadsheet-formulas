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
SFConventionsTest >> testErrorOfAnArea [
	"Excel reads an area along the rows, LibreOffice along the columns."

	self put: #( #( 1 '=NA()' ) #( '=1/0' 2 ) ).
	self
		assert: '=SUM(A1:B2)' givesInExcel: #'#N/A' inLibreOffice: #'#DIV/0!';
		assert: '=AND(A1:B2)' givesInExcel: #'#N/A' inLibreOffice: #'#DIV/0!';
		assert: '=SUBTOTAL(9,A1:B2)' givesInExcel: #'#N/A' inLibreOffice: #'#DIV/0!';
		assert: '=SUMPRODUCT(A1:B2)' givesInExcel: #'#N/A' inLibreOffice: #'#DIV/0!';
		assert: '=CONCAT(A1:B2)' givesInExcel: #'#N/A' inLibreOffice: #'#N/A'
]

{ #category : 'tests' }
SFConventionsTest >> testIfErrorKeepsTheReference [
	"A text in a cell is no number, but the text itself is an argument that is refused."

	self put: #( #( 'a' ) ).
	self assert: '=SUM(IFERROR(A1,1),2)' givesInExcel: #'#VALUE!' inLibreOffice: 2
]

{ #category : 'tests' }
SFConventionsTest >> testLiteralTextAmongNumbers [

	self
		assert: '=SUM("3",1)' givesInExcel: 4 inLibreOffice: #'#VALUE!';
		assert: '=AND("TRUE",1)' givesInExcel: true inLibreOffice: #'#VALUE!'
]

{ #category : 'tests' }
SFConventionsTest >> testLogicalValues [

	self
		assert: '=TRUE=1' givesInExcel: false inLibreOffice: true;
		assert: '="a"<TRUE' givesInExcel: true inLibreOffice: false
]

{ #category : 'tests' }
SFConventionsTest >> testNumbersAndTextsInCriteria [

	self put: #( #( 3 ) #( '3' ) #( 17 ) #( true ) ).
	self
		assert: '=COUNTIF(A1:A4,3)' givesInExcel: 2 inLibreOffice: 1;
		assert: '=COUNTIF(A1:A4,"<=2")' givesInExcel: 0 inLibreOffice: 1;
		assert: '=MATCH("17",A1:A4,0)' givesInExcel: #'#N/A' inLibreOffice: 3
]

{ #category : 'tests' }
SFConventionsTest >> testPowerOfZero [

	self
		assert: '=0^0' givesInExcel: #'#NUM!' inLibreOffice: 1;
		assert: '=ATAN2(0,0)' givesInExcel: #'#DIV/0!' inLibreOffice: 0
]

{ #category : 'tests' }
SFConventionsTest >> testTextAsCondition [

	self
		assert: '=IF("3.5",1,2)' givesInExcel: #'#VALUE!' inLibreOffice: 1;
		assert: '=IF("true",1,2)' givesInExcel: 1 inLibreOffice: 1
]

{ #category : 'tests' }
SFConventionsTest >> testTextAsDate [

	self
		assert: '="2/3/04"+0' givesInExcel: 38020 inLibreOffice: 38020;
		assert: '="04-2-3"+0' givesInExcel: 37713 inLibreOffice: 38020;
		assert: '="2024-02-29T12:00"+0' givesInExcel: 45351.5 inLibreOffice: 45351.5
]

{ #category : 'tests' }
SFConventionsTest >> testTextAsNumber [

	self
		assert: '="1,234"+0' givesInExcel: 1234 inLibreOffice: 1234;
		assert: '="2024-02-29"+0' givesInExcel: 45351 inLibreOffice: 45351;
		assert: '="12"+0' givesInExcel: 12 inLibreOffice: 12;
		assert: '="(3)"+0' givesInExcel: -3 inLibreOffice: -3;
		assert: '="5-"+0' givesInExcel: #'#VALUE!' inLibreOffice: -5;
		assert: '="5-%"+0' givesInExcel: #'#VALUE!' inLibreOffice: -0.05;
		assert: '="-5-"+0' givesInExcel: #'#VALUE!' inLibreOffice: #'#VALUE!';
		assert: '="TRUE"+0' givesInExcel: #'#VALUE!' inLibreOffice: 1
]

{ #category : 'tests' }
SFConventionsTest >> testTextOfLogicalValue [

	self
		assert: '=TRUE&"a"' givesInExcel: 'TRUEa' inLibreOffice: '1a';
		assert: '=VALUETOTEXT(TRUE)' givesInExcel: 'TRUE' inLibreOffice: 'TRUE'
]

{ #category : 'tests' }
SFConventionsTest >> testVeryLargeNumbersAsText [

	self
		assert: '=1E21&""' givesInExcel: '1E+21' inLibreOffice: '1E+021';
		assert: '=100&""' givesInExcel: '100' inLibreOffice: '100'
]

{ #category : 'tests' }
SFConventionsTest >> testWhichErrorWins [
	"In LibreOffice the last operand is taken first, except when the error is not in a cell."

	self put: #( #( '=NA()' '=1/0' ) ).
	self
		assert: '=A1+B1' givesInExcel: #'#N/A' inLibreOffice: #'#DIV/0!';
		assert: '=NA()+1/0' givesInExcel: #'#N/A' inLibreOffice: #'#N/A';
		assert: '="a"+NA()' givesInExcel: #'#VALUE!' inLibreOffice: #'#N/A';
		assert: '=SUM(A1,B1)' givesInExcel: #'#N/A' inLibreOffice: #'#DIV/0!';
		assert: '=SUM(-A1,B1)' givesInExcel: #'#N/A' inLibreOffice: #'#N/A';
		assert: '=OR(A1<1,B1)' givesInExcel: #'#N/A' inLibreOffice: #'#N/A'
]
