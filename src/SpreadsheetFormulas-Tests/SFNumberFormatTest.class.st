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
SFNumberFormatTest >> testSections [

	self
		assert: '=TEXT(-5,"0;(0);zero;@")' gives: '(5)';
		assert: '=TEXT(0,"0;(0);zero;@")' gives: 'zero';
		assert: '=TEXT("a","0;(0);zero;<@>")' gives: '<a>';
		assert: '=TEXT(-5,"0.0")' gives: '-5.0';
		assert: '=TEXT(5,"0"" km""")' gives: '5 km'
]
