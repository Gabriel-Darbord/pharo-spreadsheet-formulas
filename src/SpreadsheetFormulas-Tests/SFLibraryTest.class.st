"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFLibraryTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'private' }
SFLibraryTest >> callOf: function with: argument [

	^ String streamContents: [ :stream |
			  stream << '=' << function name << '('.
			  function parameters do: [ :each | stream << argument ] separatedBy: [ stream << ',' ].
			  stream << ')' ]
]

{ #category : 'tests' }
SFLibraryTest >> testEveryFunctionAnswersAnyArgument [
	"Each function gives a value or an error for arguments that make no sense. An exception stops the test."

	self put: #( #( 1 2 3 ) #( 'a' nil true ) #( 4 '=1/0' 5 ) ).
	#( '(A1,B2)' 'A1:C3' '1E300' '"a"' 'LAMBDA(x,x)' '' '-1' ) do: [ :argument |
		SFLibrary default functions do: [ :function | self deny: (book valueOf: (self callOf: function with: argument)) isNil ] ]
]

{ #category : 'tests' }
SFLibraryTest >> testEveryFunctionIsDocumented [

	SFLibrary default functions do: [ :function |
			self deny: function documentation trimBoth isEmpty description: [ function name , ' has no comment' ].
			self assert: function documentation trimBoth last equals: $. ]
]

{ #category : 'tests' }
SFLibraryTest >> testFunctionFromBlock [

	book library: (SFLibrary default copy
			 add: (SFFunction signature: 'HYPOTENUSE(a:number, b:number)' do: [ :a :b | (a squared + b squared) sqrt ]);
			 yourself).
	self assert: '=HYPOTENUSE(3,4)' gives: 5.
	self deny: (SFLibrary default includes: 'HYPOTENUSE')
]

{ #category : 'tests' }
SFLibraryTest >> testFunctionsOfYourOwn [

	| library |
	library := SFLibrary default copy.
	library addFunctionsOf: SFTestFunctions.
	book library: library.
	self
		assert: '=TEST.TWICE(21)' gives: 42;
		assert: '=TEST.TWICE({1,2})' givesRows: '{2,4}';
		assert: '=TEST.TWICE("a")' isError: '#VALUE!';
		assert: '=TEST.DIVIDE(6)' gives: 6;
		assert: '=TEST.DIVIDE(6,0)' isError: '#DIV/0!';
		assert: '=TEST.DIVIDE(6,13)' isError: '#NUM!';
		assert: '=TEST.TWICE()' isError: '#VALUE!'
]

{ #category : 'tests' }
SFLibraryTest >> testLargeArraysAreRefused [

	self
		assert: '=SEQUENCE(1E9)' isError: '#VALUE!';
		assert: '=MAKEARRAY(1E6,1000,LAMBDA(r,c,r))' isError: '#CALC!';
		assert: '=COMBIN(1E15,5E14)' isError: '#NUM!'
]

{ #category : 'tests' }
SFLibraryTest >> testMissingFunctionIsComputedOnlyWhenNeeded [

	self assert: '=IF(TRUE,1,NOSUCHTHING())' gives: 1
]

{ #category : 'tests' }
SFLibraryTest >> testMissingFunctionIsNamed [

	| value |
	value := book valueOf: '=1+NOSUCHTHING(1)'.
	self assert: value equals: SFError unknownName.
	self assert: value detail equals: 'NOSUCHTHING is not a function of this library'
]

{ #category : 'tests' }
SFLibraryTest >> testNoFunctionIsDefinedTwice [

	| names |
	names := SFFunctions allSubclasses flatCollect: [ :each | each functions collect: #name ].
	self assert: names asSet size equals: names size
]

{ #category : 'tests' }
SFLibraryTest >> testWrongNumberOfArguments [

	self
		assert: '=ABS()' isError: '#VALUE!';
		assert: '=ABS(1,2)' isError: '#VALUE!'
]
