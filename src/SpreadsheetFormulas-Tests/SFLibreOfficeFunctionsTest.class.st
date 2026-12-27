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
SFLibreOfficeFunctionsTest >> testCurrentIsMissing [
	"A wrong value would be worse than an error."

	self assert: '=1+CURRENT()' isError: '#NAME?'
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
SFLibreOfficeFunctionsTest >> testNewDistributionsRefuseValuesOutside [

	self
		assert: '=GAMMA.DIST(-1,1,1,TRUE)' isError: '#NUM!';
		assert: '=BETA.DIST(12,8,10,TRUE,1,3)' isError: '#NUM!';
		assert: '=CHISQ.DIST(-1,2,TRUE)' isError: '#NUM!';
		assert: '=CHISQ.DIST.RT(-1,2)' isError: '#NUM!';
		assert: '=F.DIST(-1,2,3,TRUE)' isError: '#NUM!';
		assert: '=LOGNORM.DIST(-1,0,1,FALSE)' isError: '#NUM!'
]

{ #category : 'tests' }
SFLibreOfficeFunctionsTest >> testOldDistributionsAcceptValuesOutside [

	self
		assert: '=GAMMADIST(-1,1,1,TRUE)' gives: 0;
		assert: '=BETADIST(12,8,10,1,3)' gives: 1;
		assert: '=CHISQDIST(-1,2,TRUE)' gives: 0;
		assert: '=CHIDIST(-1,2)' gives: 1;
		assert: '=LOGNORM.DIST(-1,0,1,TRUE)' gives: 0;
		assert: '=CHISQDIST(3,2)' isNear: 0.7768698398515702.
	book conventions: SFConventions excel.
	self
		assert: '=GAMMADIST(-1,1,1,TRUE)' isError: '#NUM!';
		assert: '=BETADIST(12,8,10,1,3)' isError: '#NUM!';
		assert: '=CHIDIST(-1,2)' isError: '#NUM!'
]

{ #category : 'tests' }
SFLibreOfficeFunctionsTest >> testTexts [

	self
		assert: '=ROT13("Uryyb")' gives: 'Hello';
		assert: '=REGEX("123456ABCDEF","[0-9]","Z")' gives: 'Z23456ABCDEF'
]
