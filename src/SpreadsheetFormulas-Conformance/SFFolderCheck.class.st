"
I compute all workbooks below a folder and write a report: how many tests and formulas pass in each folder, and which ones do not.

```smalltalk
(SFFolderCheck on: 'plain/libreoffice' asFileReference conventions: [ SFConventions libreOffice ]) run; report
```

A list of known differences gives the reason for each test that does not pass. A test that is in no list makes the check fail, and so does a test in the list that passes.
"
Class {
	#name : 'SFFolderCheck',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'conventions',
		'checks',
		'reasons',
		'problems',
		'checksEveryFormula'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'instance creation' }
SFFolderCheck class >> on: aFileReference conventions: aBlock [
	"The block gives new conventions for each workbook."

	^ self new setFolder: aFileReference conventions: aBlock
]

{ #category : 'computing' }
SFFolderCheck >> checks [

	^ checks
]

{ #category : 'accessing' }
SFFolderCheck >> checksEveryFormula: aBoolean [
	"Whether each formula with a stored value is a test. Otherwise the rows with a check in column C are the tests, as in the files of LibreOffice."

	checksEveryFormula := aBoolean
]

{ #category : 'computing' }
SFFolderCheck >> failures [
	"All tests that do not pass, each with its description."

	| all |
	all := OrderedDictionary new.
	checks do: [ :check |
			check failures keysAndValuesDo: [ :place :text |
				all at: (String streamContents: [ :stream | stream << check name << ' ' << place ]) put: text ] ].
	^ all
]

{ #category : 'computing' }
SFFolderCheck >> isGood [
	"No test at all is not good: the data is missing."

	^ checks isNotEmpty and: [ problems isEmpty and: [ self unexpectedFailures isEmpty and: [ self unexpectedPasses isEmpty ] ] ]
]

{ #category : 'computing' }
SFFolderCheck >> knownDifferences: aFileReference [
	"Read the list of the tests that do not pass. A line with `#` gives the reason of the tests below it, one in each line: `mathematical/sum Sheet2!A7`."

	| reason |
	reason := ''.
	aFileReference contents linesDo: [ :line |
			| text |
			text := line trimBoth.
			text isNotEmpty ifTrue: [
					text first = $#
						ifTrue: [ reason := text allButFirst trimBoth ]
						ifFalse: [ reasons at: text put: reason ] ] ]
]

{ #category : 'computing' }
SFFolderCheck >> originOf: anError [

	^ anError signalerContext ifNil: [ '?' ] ifNotNil: [ :context | (context sender ifNil: [ context ]) printString ]
]

{ #category : 'computing' }
SFFolderCheck >> problems [
	"The workbooks that could not be computed, each with its error."

	^ problems
]

{ #category : 'computing' }
SFFolderCheck >> report [
	"The table, and below it what is not as expected."

	^ String streamContents: [ :stream |
			  self writeTableOn: stream.
			  self
				  writeList: 'Workbooks that could not be computed'
				  of:
				  (problems associations collect: [ :each | String streamContents: [ :stream | stream << each key << ': ' << each value ] ])
				  on: stream.
			  self
				  writeList: 'Tests that do not pass and are in no list'
				  of:
				  (self unexpectedFailures collect: [ :each | String streamContents: [ :stream | stream << each key << ' ' << each value ] ])
				  on: stream.
			  self writeList: 'Tests of the list that pass' of: self unexpectedPasses on: stream.
			  self writeReasonsOn: stream ]
]

{ #category : 'computing' }
SFFolderCheck >> run [
	"Compute all workbooks."

	^ self runMatching: '*'
]

{ #category : 'running' }
SFFolderCheck >> runFile: aFileReference folder: aString [
	"A workbook that takes too long must not stop the others."

	| check |
	[
		[
			check := SFWorkbookCheck
				         on: (SFPlainWorkbook fromFile: aFileReference conventions: conventions value)
				         folder: aString
				         name: aFileReference basenameWithoutExtension.
			checksEveryFormula
				ifTrue: [ check runEveryFormula ]
				ifFalse: [ check run ] ] valueWithin: 120 seconds onTimeout: [
				^ problems
					  at: (String streamContents: [ :stream | stream << aString << '/' << aFileReference basenameWithoutExtension ])
					  put: 'it takes more than 120 seconds' ] ]
		on: Error
		do: [ :error |
				^ problems
					  at: (String streamContents: [ :stream | stream << aString << '/' << aFileReference basenameWithoutExtension ])
					  put: (String streamContents: [ :stream | stream << error description << ' in ' << (self originOf: error) ]) ].
	checks add: check
]

{ #category : 'computing' }
SFFolderCheck >> runMatching: aPattern [
	"Compute the workbooks whose folder and name match, such as `mathematical/*`."

	folder directories do: [ :directory |
			directory files select: [ :file | file extension = 'json' ] thenDo: [ :file |
					(aPattern match: (String streamContents: [ :stream | stream << directory basename << '/' << file basenameWithoutExtension ]))
						ifTrue: [ self runFile: file folder: directory basename ] ] ]
]

{ #category : 'initialization' }
SFFolderCheck >> setFolder: aFileReference conventions: aBlock [

	folder := aFileReference.
	conventions := aBlock.
	checksEveryFormula := false.
	checks := OrderedCollection new.
	problems := OrderedDictionary new.
	reasons := OrderedDictionary new
]

{ #category : 'computing' }
SFFolderCheck >> sum: aSymbol of: someChecks [

	^ someChecks inject: 0 into: [ :sum :check | sum + (check perform: aSymbol) ]
]

{ #category : 'computing' }
SFFolderCheck >> unexpectedFailures [
	"The tests that do not pass, and are in no list."

	^ self failures associations reject: [ :each | reasons includesKey: each key ]
]

{ #category : 'computing' }
SFFolderCheck >> unexpectedPasses [
	"The tests of the list that pass. The list must be shorter."

	| failures names |
	failures := self failures.
	names := checks collect: [ :check | check name ] as: Set.
	^ reasons keys select: [ :key | (names includes: (key copyUpTo: Character space)) and: [ (failures includesKey: key) not ] ]
]

{ #category : 'reporting' }
SFFolderCheck >> writeList: aTitle of: lines on: aStream [

	lines isEmpty ifTrue: [ ^ self ].
	aStream lf.
	aStream << aTitle << ' (' << lines size printString << '):'.
	aStream lf.
	lines do: [ :line |
			(aStream << '- ')
				<< line;
				lf ]
]

{ #category : 'computing' }
SFFolderCheck >> writeReasonsOn: aStream [

	| counts |
	counts := OrderedDictionary new.
	self failures keysDo: [ :key |
		reasons at: key ifPresent: [ :reason | counts at: reason put: (counts at: reason ifAbsent: [ 0 ]) + 1 ] ].
	self
		writeList: 'Known differences'
		of: (counts associations collect: [ :each |
				 String streamContents: [ :stream | stream << each value printString << ' tests: ' << each key ] ])
		on: aStream
]

{ #category : 'computing' }
SFFolderCheck >> writeRow: aString for: someChecks on: aStream [

	aStream << '| ' << aString << ' | '.
	{
		someChecks size.
		(someChecks count: [ :check | check allPass ]).
		(self sum: #testCount of: someChecks).
		(self sum: #passedTestCount of: someChecks).
		(self sum: #closeTestCount of: someChecks).
		(self sum: #notOfferedTestCount of: someChecks).
		(self sum: #failedTestCount of: someChecks).
		(self sum: #cellCount of: someChecks).
		(self sum: #sameCellCount of: someChecks) } do: [ :count | aStream print: count ] separatedBy: [ aStream << ' | ' ].
	aStream
		<< ' |';
		lf
]

{ #category : 'computing' }
SFFolderCheck >> writeTableOn: aStream [

	| groups |
	aStream
		<<
			'| Folder | Files | Files where all tests pass | Tests | Pass | Last digits differ | Not offered | Do not pass | Formulas | Same value |';
		lf;
		<< '| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |';
		lf.
	groups := checks groupedBy: [ :check | check folder ].
	groups keys sorted do: [ :key | self writeRow: key for: (groups at: key) on: aStream ].
	self writeRow: 'All' for: checks on: aStream
]
