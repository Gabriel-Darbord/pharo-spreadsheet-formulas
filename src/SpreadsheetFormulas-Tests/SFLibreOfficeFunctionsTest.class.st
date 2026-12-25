"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFLibreOfficeFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'running' }
SFLibreOfficeFunctionsTest >> setUp [

	super setUp.
	book conventions: SFConventions libreOffice
]

{ #category : 'tests' }
SFLibreOfficeFunctionsTest >> testDates [

	self
		assert: '=EASTERSUNDAY(2024)=DATE(2024,3,31)' gives: true;
		assert: '=ISLEAPYEAR(DATE(1900,1,1))' gives: 0;
		assert: '=DAYSINMONTH(DATE(2024,2,1))' gives: 29;
		assert: '=DAYSINYEAR(DATE(2024,2,1))' gives: 366;
		assert: '=WEEKSINYEAR(DATE(2020,2,1))' gives: 53
]

{ #category : 'tests' }
SFLibreOfficeFunctionsTest >> testTexts [

	self
		assert: '=ROT13("Uryyb")' gives: 'Hello';
		assert: '=REGEX("123456ABCDEF","[0-9]","Z")' gives: 'Z23456ABCDEF'
]
