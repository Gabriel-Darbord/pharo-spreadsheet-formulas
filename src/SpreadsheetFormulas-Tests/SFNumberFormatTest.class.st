"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFNumberFormatTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFNumberFormatTest >> testCommas [

	self
		assert: '=TEXT(1234567,"#,.#,")' gives: '1.2';
		assert: '=TEXT(1234567,",#")' gives: ',1234567';
		assert: '=TEXT(12,"?,???")' gives: '   12'
]

{ #category : 'tests' }
SFNumberFormatTest >> testConditionalFormat [

	self
		assert: '=TEXT(-9,"[=10]0.00")' gives: '-9';
		assert: '=TEXT(10,"[=10]0.00")' gives: '10.00';
		assert: '=TEXT(11,"[=10]0.00;0.0")' gives: '11.0';
		assert: '=TEXT(11,"[<10]0.00;")' gives: ''
]

{ #category : 'tests' }
SFNumberFormatTest >> testDates [

	self
		assert: '=TEXT(45351.75,"yyyy-mm-dd hh:mm")' gives: '2024-02-29 18:00';
		assert: '=TEXT(45351,"dddd, mmmm d, yyyy")' gives: 'Thursday, February 29, 2024';
		assert: '=TEXT(45351,"ddd dd/mm/yy")' gives: 'Thu 29/02/24';
		assert: '=TEXT(0.75,"h:mm AM/PM")' gives: '6:00 PM';
		assert: '=TEXT(1.5,"[h]:mm:ss")' gives: '36:00:00'
]

{ #category : 'tests' }
SFNumberFormatTest >> testExponents [

	self
		assert: '=TEXT(3200,"0.0e+|00")' gives: '3.2e|+03';
		assert: '=TEXT(0.0032,"0.0E-|#")' gives: '3.2E|-3';
		assert: '=TEXT(0,"##.##e+??")' gives: '00.e+ 0';
		assert: '=TEXT(0.00032,"##.0e+0")' gives: '3.2e-4';
		assert: '=TEXT(999.99,"0.0E+00")' gives: '1.0E+03';
		assert: '=TEXT(3200,"0%e+0")' gives: '3%e+3'
]

{ #category : 'tests' }
SFNumberFormatTest >> testFractionLiterals [

	self
		assert: '=TEXT(0.75,"#/##""2""")' gives: '3/42';
		assert: '=TEXT(0.3,"# #/10")' gives: '3/10';
		assert: '=TEXT(1,"# ?/?")' gives: '1    '
]

{ #category : 'tests' }
SFNumberFormatTest >> testFractions [

	self
		assert: '=TEXT(-4.75,"#\:#=/=#")' gives: '-4:3=/=4';
		assert: '=TEXT(0.75,"#\:#=/=#")' gives: '3=/=4';
		assert: '=TEXT(3,"#\:?=/=#")' gives: '3      ';
		assert: '=TEXT(3,"#\:#=/=#")' gives: '3';
		assert: '=TEXT(3.75,"#_#=/=#")' gives: '15 =/=4';
		assert: '=TEXT(0,"#/#")' gives: '0/1';
		assert: '=TEXT(1.75,"# ?0#/000")' gives: '1  03/004';
		assert: '=TEXT(0.375,"# #/8")' gives: '3/8'
]

{ #category : 'tests' }
SFNumberFormatTest >> testGeneral [

	self
		assert: '=TEXT(1.2345678919,"General")' gives: '1.234567892';
		assert: '=TEXT(1E10,"General")' gives: '10000000000';
		assert: '=TEXT(-112345900000,"General")' gives: '-1.12346E+11';
		assert: '=TEXT(1E-9,"General")' gives: '0.000000001';
		assert: '=TEXT(1E-10,"General")' gives: '1E-10';
		assert: '=1E11&""' gives: '100000000000'
]

{ #category : 'tests' }
SFNumberFormatTest >> testLibreOfficeFigureSpaces [

	| space |
	space := (Character value: 16r2007) asString.
	book conventions: SFConventions libreOffice.
	self
		assert: '=TEXT(1,"# ?/?")' gives: ('1 {1} {1}' format: { space });
		assert: '=TEXT(0.25,"# ??/??")' gives: (' {1}1/4{1}' format: { space });
		assert: '=TEXT(1,"0.0E+??")' gives: ('1.0E+{1}0' format: { space })
]

{ #category : 'tests' }
SFNumberFormatTest >> testLibreOfficeFormats [

	book conventions: SFConventions libreOffice.
	self
		assert: '=TEXT(TRUE,"0")' gives: '1';
		assert: '=TEXT(1E11,"General")' gives: '100000000000';
		assert: '=TEXT(0.75,"h A/P")' gives: '6 p';
		assert: '=TEXT(32,"0E+|00")' gives: '3E+|01';
		assert: '=TEXT(0,"##.0e+#")' gives: '0.0e+0'
]

{ #category : 'tests' }
SFNumberFormatTest >> testLogicalFormat [

	self
		assert: '=TEXT(TRUE,";;;-@-@")' gives: '-TRUE-TRUE';
		assert: '=TEXT(FALSE,";;;""no""")' gives: 'no';
		assert: '=TEXT(FALSE,"0")' gives: 'FALSE'
]

{ #category : 'tests' }
SFNumberFormatTest >> testNumbers [

	self
		assert: '=TEXT(1234.567,"#,##0.00")' gives: '1,234.57';
		assert: '=TEXT(0.285,"0.0%")' gives: '28.5%';
		assert: '=TEXT(4.34,"# ?/?")' gives: '4 1/3';
		assert: '=TEXT(12200000,"0.00E+00")' gives: '1.22E+07';
		assert: '=TEXT(1234,"0000000")' gives: '0001234';
		assert: '=TEXT(1234567,"#,##0,")' gives: '1,235';
		assert: '=TEXT(0.5,"#.##")' gives: '.5';
		assert: '=TEXT(5551234,"000-0000")' gives: '555-1234'
]

{ #category : 'tests' }
SFNumberFormatTest >> testOptionalNumeratorPlaces [

	self assert: '=TEXT(0.6,"0?#/#")' gives: '0 3/5'.
	{
		SFConventions excel.
		SFConventions libreOffice } do: [ :conventions |
			book conventions: conventions.
			self
				assert: '=TEXT(12.3456789,"#0#00??/??")' gives: '01000/81';
				assert: '=TEXT(0.6,"0##/#")' gives: '03/5' ]
]

{ #category : 'tests' }
SFNumberFormatTest >> testSections [

	self
		assert: '=TEXT(-5,"0;(0);zero;@")' gives: '(5)';
		assert: '=TEXT(0,"0;(0);zero;@")' gives: 'zero';
		assert: '=TEXT("a","0;(0);zero;<@>")' gives: '<a>';
		assert: '=TEXT(-5,"0.0")' gives: '-5.0';
		assert: '=TEXT(5,"0"" km""")' gives: '5 km'
]

{ #category : 'tests' }
SFNumberFormatTest >> testSmallNumbersInGeneral [

	self
		assert: '=TEXT(0.000012345,"General")' gives: '0.000012345';
		assert: '=TEXT(0.00001234567,"General")' gives: '1.23457E-05';
		assert: '=TEXT(1.234E-9,"General")' gives: '1.234E-09';
		assert: '=TEXT(-1.234E-9,"[>=0]0.00")' gives: '-1.234E-09';
		assert: '=TEXT(0.00012345678,"General")' gives: '0.000123457'.
	book conventions: SFConventions libreOffice.
	self assert: '=TEXT(0.00001234567,"General")' gives: '0.00001234567'
]

{ #category : 'tests' }
SFNumberFormatTest >> testTimeFields [

	self
		assert: '=TEXT(0.75,"h a/p")' gives: '6 p';
		assert: '=TEXT(0.75,"h A/P")' gives: '6 P';
		assert: '=TEXT(0.75,"h am/pm")' gives: '6 PM';
		assert: '=TEXT(2.25,"[h] hh")' gives: '54 54';
		assert: '=TEXT(1.5,"[s] ss")' gives: '129600 129600';
		assert: '=TEXT(1.25,"s:m [hh]")' gives: '0:0 30'
]
