"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFTextFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFTextFunctionsTest >> testCase [

	self
		assert: '=UPPER("total")' gives: 'TOTAL';
		assert: '=LOWER("E. E. Cummings")' gives: 'e. e. cummings';
		assert: '=PROPER("2-way street, 76BudGet")' gives: '2-Way Street, 76Budget'
]

{ #category : 'tests' }
SFTextFunctionsTest >> testCharacters [

	self
		assert: '=CHAR(65)' gives: 'A';
		assert: '=CODE("Alphabet")' gives: 65;
		assert: '=UNICHAR(8364)' gives: (String with: (Character value: 8364));
		assert: '=UNICODE(UNICHAR(8364))' gives: 8364
]

{ #category : 'tests' }
SFTextFunctionsTest >> testCleaning [

	self
		assert: '=TRIM("  First   Quarter ")' gives: 'First Quarter';
		assert: '=CLEAN(CHAR(9)&"Monthly report"&CHAR(10))' gives: 'Monthly report'
]

{ #category : 'tests' }
SFTextFunctionsTest >> testJoining [

	self put: #( #( 'a' nil ) #( 'b' 'c' ) ).
	self
		assert: '=CONCATENATE("a",1,TRUE)' gives: 'a1TRUE';
		assert: '=CONCAT(A1:B2)' gives: 'abc';
		assert: '=TEXTJOIN("-",TRUE,A1:B2)' gives: 'a-b-c';
		assert: '=TEXTJOIN("-",FALSE,A1:B2)' gives: 'a--b-c'
]

{ #category : 'tests' }
SFTextFunctionsTest >> testNumbersAndTexts [

	self
		assert: '=FIXED(1234.567,1)' gives: '1,234.6';
		assert: '=FIXED(-1234.567,-1,TRUE)' gives: '-1230';
		assert: '=DOLLAR(1234.567,2)' gives: '$1,234.57';
		assert: '=VALUE("$1,000")' gives: 1000;
		assert: '=NUMBERVALUE("2.500,27",",",".")' gives: 2500.27;
		assert: '=T(5)' gives: '';
		assert: '=T("a")' gives: 'a';
		assert: '=VALUETOTEXT("a",1)' gives: '"a"'
]

{ #category : 'tests' }
SFTextFunctionsTest >> testParts [

	self
		assert: '=LEFT("Sale Price",4)' gives: 'Sale';
		assert: '=RIGHT("Stock Number")' gives: 'r';
		assert: '=MID("Fluid Flow",7,20)' gives: 'Flow';
		assert: '=MID("abc",0,1)' isError: '#VALUE!';
		assert: '=LEN("     One   ")' gives: 11;
		assert: '=REPLACE("abcdefghijk",6,5,"*")' gives: 'abcde*k';
		assert: '=REPT("*-",3)' gives: '*-*-*-'
]

{ #category : 'tests' }
SFTextFunctionsTest >> testRegularExpressions [

	self
		assert: '=REGEXTEST("alfalfa","[0-9]")' gives: false;
		assert: '=REGEXEXTRACT("tel 555-1234","[0-9]+-[0-9]+")' gives: '555-1234';
		assert: '=REGEXREPLACE("a1b22","[0-9]+","#")' gives: 'a#b#'
]

{ #category : 'tests' }
SFTextFunctionsTest >> testSearching [

	self
		assert: '=FIND("M","Miriam McGovern")' gives: 1;
		assert: '=FIND("m","Miriam McGovern")' gives: 6;
		assert: '=FIND("z","abc")' isError: '#VALUE!';
		assert: '=SEARCH("e","Statements",6)' gives: 7;
		assert: '=SEARCH("b?d","aBCDe")' gives: 2;
		assert: '=SEARCH("~?","a?b")' gives: 2;
		assert: '=SUBSTITUTE("Quarter 1, 2011","1","2",3)' gives: 'Quarter 1, 2012';
		assert: '=SUBSTITUTE("aaa","a","b")' gives: 'bbb'
]

{ #category : 'tests' }
SFTextFunctionsTest >> testSplitting [

	self
		assert: '=TEXTBEFORE("Red riding hood''s, red hood","hood")' gives: 'Red riding ';
		assert: '=TEXTAFTER("a-b-c","-",-1)' gives: 'c';
		assert: '=TEXTAFTER("abc","-")' isError: '#N/A';
		assert: '=TEXTSPLIT("a,b;c,d",",",";")' givesRows: '{"a","b";"c","d"}';
		assert: '=TEXTSPLIT("a,,b",",",,TRUE)' givesRows: '{"a","b"}'
]
