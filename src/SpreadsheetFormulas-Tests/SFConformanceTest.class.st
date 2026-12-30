"
I test the comparisons themselves with small data that is made here: the plain form of a workbook, the random sheets, the edits and the planted faults.
"
Class {
	#name : 'SFConformanceTest',
	#superclass : 'TestCase',
	#category : 'SpreadsheetFormulas-Tests-Conformance',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Conformance'
}

{ #category : 'private' }
SFConformanceTest >> checkOfTest: aFormula stored: aNumber [
	"A folder with one workbook, which has one test. The file says that the test passed."

	| root |
	root := FileSystem memory root.
	(root / 'mathematical') ensureCreateDirectory.
	root / 'mathematical' / 'sum.json' writeStreamDo: [ :stream |
			stream
			<< '{"settings": {}, "names": [], "databaseRanges": [], "sheets": [{"name": "Sheet2", "hidden": [], "filtered": [], "cells": ['
			<< '{"row": 1, "column": 1, "type": "text", "value": "Function"},'
			<< '{"row": 1, "column": 3, "type": "text", "value": "Correct"},' << '{"row": 2, "column": 1, "type": "number", "value": "'
			<< aNumber << '", "formula": "' << aFormula << '"},'
			<< '{"row": 2, "column": 3, "type": "logical", "value": "true", "formula": "of:=[.A2]=' << aNumber << '"}]}]}' ].
	^ SFFolderCheck on: root conventions: [ SFConventions libreOffice ]
]

{ #category : 'private' }
SFConformanceTest >> listOf: anEntry [
	"A file with one entry and its reason."

	| list |
	list := FileSystem memory root / 'list.txt'.
	list writeStreamDo: [ :stream |
			stream
				<< '# The reason';
				lf;
				<< anEntry ].
	^ list
]

{ #category : 'tests' }
SFConformanceTest >> testDiceGivesTheSameNumbers [
	"The random sheets of a seed must be the same in every version of Pharo."

	| dice |
	dice := SFDice seed: 7.
	self assert: ((1 to: 8) collect: [ :index | dice next: 6 ]) equals: #( 4 1 2 3 6 3 1 3 )
]

{ #category : 'tests' }
SFConformanceTest >> testEditsComputeTheSame [

	| check |
	check := SFEditCheck new.
	self deny: check isGood.
	check runFrom: 1 to: 5 edits: 20.
	self assertEmpty: check failures.
	self assert: check isGood
]

{ #category : 'tests' }
SFConformanceTest >> testExamplesNeedAResult [

	self deny: (SFExamplesCheck new
			 runPage: 'page' text: 'No example.';
			 isGood)
]

{ #category : 'tests' }
SFConformanceTest >> testExamplesOfAPage [

	| check |
	check := SFExamplesCheck new.
	check runPage: 'page' text: (String lf join:
			 { '```smalltalk'. 'book := SFWorkbook new.'. '(book valueOf: ''=6*7''). "42.0"'. '(book valueOf: ''=6*8''). "47.0"'.
			 '```' }).
	self deny: check isGood.
	self assertCollection: check failures hasSameElements: { 'page: 48.0 and not 47.0' }
]

{ #category : 'tests' }
SFConformanceTest >> testExamplesOfATable [

	| check |
	check := SFExamplesCheck new.
	check
		runPage: 'page'
		text: (String lf join: { '| Cell | Content |'. '| --- | --- |'. '| `A1` | `"5"` |'. ''. '| Formula | Excel | LibreOffice |'.
				 '| --- | --- | --- |'. '| `=SUM(A1,1)` | `1` | `2` |' }).
	self assertCollection: check failures hasSameElements: { 'page: =SUM(A1,1) 1 and not =SUM(A1,1) 2' }
]

{ #category : 'tests' }
SFConformanceTest >> testFlatFile [

	| text |
	text := String streamContents: [ :stream | (SFFlatFile on: stream) writeAll: { (SFRandomSheets seed: 1) } ].
	self assert: (text includesSubstring: 'table:name="S1b"').
	self assert: (text includesSubstring: 'table:formula="of:=')
]

{ #category : 'tests' }
SFConformanceTest >> testFolderCheck [

	| check |
	check := self checkOfTest: 'of:=SUM(1;2)' stored: '3'.
	self deny: check isGood description: 'nothing has been compared yet'.
	check run.
	self assertEmpty: check problems.
	self assert: check isGood.
	self assert: (check report includesSubstring: '| mathematical | 1 | 1 | 1 | 1 |')
]

{ #category : 'tests' }
SFConformanceTest >> testFolderCheckFindsAnotherValue [

	| check |
	check := self checkOfTest: 'of:=SUM(1;2)' stored: '4'.
	check run.
	self deny: check isGood.
	self assert: check failures keys asArray equals: #( 'mathematical/sum Sheet2!A2' )
]

{ #category : 'tests' }
SFConformanceTest >> testFunctionsPage [

	| text |
	text := SFFunctionsPage new text.
	self assert: (text includesSubstring: 'XLOOKUP').
	self deny: (text includesSubstring: 'SFTestFunctions')
]

{ #category : 'tests' }
SFConformanceTest >> testKnownDifferences [
	"A test of the list may fail. When it passes, the list is wrong."

	| list check |
	list := self listOf: 'mathematical/sum Sheet2!A2'.
	check := self checkOfTest: 'of:=SUM(1;2)' stored: '4'.
	check knownDifferences: list.
	check run.
	self assert: check isGood.
	self assert: (check report includesSubstring: '1 tests: The reason').
	check := self checkOfTest: 'of:=SUM(1;2)' stored: '3'.
	check knownDifferences: list.
	check run.
	self deny: check isGood
]

{ #category : 'tests' }
SFConformanceTest >> testLastDigitsNeedAReason [

	| list check |
	check := self checkOfTest: 'of:=1/3' stored: '0.33333333333'.
	check run.
	self assert: check closeTests keys asArray equals: #( 'mathematical/sum Sheet2!A2' ).
	self deny: check isGood.
	list := self listOf: 'mathematical/sum Sheet2!A2'.
	check lastDigits: list.
	self assert: check isGood.
	"More than the last digits differ."
	check := self checkOfTest: 'of:=1/3' stored: '0.3333'.
	check lastDigits: list.
	check run.
	self deny: check isGood
]

{ #category : 'tests' }
SFConformanceTest >> testLastDigitsOfASmallNumber [
	"The difference is small, but not beside the number."

	| check |
	check := self checkOfTest: 'of:=1E-20' stored: '1.001E-20'.
	check run.
	self assertEmpty: check closeTests.
	self assert: check failures size equals: 1
]

{ #category : 'tests' }
SFConformanceTest >> testMissingFunctionsNeedAReason [

	| check |
	check := self checkOfTest: 'of:=NOSUCHTHING(1)' stored: '3'.
	check run.
	self assert: check testsNotOffered asArray equals: #( 'NOSUCHTHING' ).
	self deny: check isGood.
	check missingFunctions: (self listOf: 'NOSUCHTHING').
	self assert: check isGood.
	check := self checkOfTest: 'of:=SUM(1;2)' stored: '3'.
	check missingFunctions: (self listOf: 'SUM').
	check run.
	self assertCollection: check unexpectedPasses hasSameElements: #( 'SUM' )
]

{ #category : 'tests' }
SFConformanceTest >> testPlantedFaultIsFoundAndTakenAway [

	| fault source check |
	fault := SFPlantedFault all first.
	source := (SFSheet >> #addDependent:to:) sourceCode.
	check := SFFaultCheck on: { (#edits -> [
			          SFEditCheck new
				          runFrom: 1 to: 10 edits: 20;
				          yourself ]) }.
	check run: { fault }.
	self assert: check isGood.
	self assert: (SFSheet >> #addDependent:to:) sourceCode equals: source
]

{ #category : 'tests' }
SFConformanceTest >> testRandomSheetsAreTheSameForASeed [

	| one other |
	one := SFRandomSheets seed: 7.
	other := SFRandomSheets seed: 7.
	one places do: [ :place | self assert: (one contentAt: place) equals: (other contentAt: place) ]
]

{ #category : 'tests' }
SFConformanceTest >> testWrongTextCache [

	| root check |
	root := FileSystem memory root.
	(root / 'text') ensureCreateDirectory.
	root / 'text' / 'format.json' writeStreamDo: [ :stream |
			stream << '{"syntax":"Excel","sheets":[{"name":"Tests","cells":['
			<< '{"row":2,"column":1,"type":"text","value":"1,00","formula":"=TEXT(C2,B2)"},'
			<< '{"row":2,"column":2,"type":"text","value":"0.00"},' << '{"row":2,"column":3,"type":"number","value":"1"}]}]}' ].
	check := (SFFolderCheck on: root conventions: [ SFConventions excel ])
		         checksEveryFormula: true;
		         run;
		         yourself.
	self deny: check isGood.
	self assert: check failures keys asArray equals: #( 'text/format Tests!A2' ).
	self assert: (check failures values first includesSubstring: 'restored ''1.00''')
]
