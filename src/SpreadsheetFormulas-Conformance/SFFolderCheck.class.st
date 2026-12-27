"
I compute all workbooks below a folder and write a report: how many tests and formulas pass in each folder, and which ones do not.

```smalltalk
(SFFolderCheck on: 'plain/libreoffice' asFileReference conventions: [ SFConventions libreOffice ]) run; report
```

A test that does not pass must be in a list with the reason. There is a list for each way not to pass:
- `knownDifferences:` has the tests with another value;
- `lastDigits:` has the tests where only the last digits differ;
- `missingFunctions:` has the functions that this library does not have.

A test that is in no list makes the check fail, and so does an entry of a list that is not true any more.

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
		'checksEveryFormula',
		'digitReasons',
		'missingReasons'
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
SFFolderCheck >> closeTests [
	"All tests where only the last digits differ, each with its description."

	^ self testsOf: #closeTests
]

{ #category : 'private' }
SFFolderCheck >> entriesOf: aDictionary without: tests [

	^ aDictionary keys reject: [ :key | tests includesKey: key ]
]

{ #category : 'computing' }
SFFolderCheck >> failures [
	"All tests with another value, each with its description."

	^ self testsOf: #failures
]

{ #category : 'computing' }
SFFolderCheck >> isGood [
	"No test at all is not good: the data is missing."

	^ checks isNotEmpty and: [ problems isEmpty and: [ self unexpectedFailures isEmpty and: [ self unexpectedPasses isEmpty ] ] ]
]

{ #category : 'accessing' }
SFFolderCheck >> knownDifferences: aFileReference [
	"The list of the tests that do not pass, such as `mathematical/sum Sheet2!A7`."

	reasons := self reasonsIn: aFileReference
]

{ #category : 'accessing' }
SFFolderCheck >> lastDigits: aFileReference [
	"The list of the tests where only the last digits differ. Its form is the one of `knownDifferences:`."

	digitReasons := self reasonsIn: aFileReference
]

{ #category : 'accessing' }
SFFolderCheck >> missingFunctions: aFileReference [
	"The list of the functions that this library does not have, such as `WEBSERVICE`."

	missingReasons := self reasonsIn: aFileReference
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

{ #category : 'private' }
SFFolderCheck >> reasonsIn: aFileReference [
	"Read a list. A line with `#` gives the reason of the entries below it, one in each line."

	| reason entries |
	reason := ''.
	entries := OrderedDictionary new.
	aFileReference contents linesDo: [ :line |
			| text |
			text := line trimBoth.
			text isNotEmpty ifTrue: [
					text first = $#
						ifTrue: [ reason := text allButFirst trimBoth ]
						ifFalse: [ entries at: text put: reason ] ] ].
	^ entries
]

{ #category : 'reporting' }
SFFolderCheck >> report [
	"The table, and below it what is not as expected."

	^ String streamContents: [ :stream |
			  self writeTableOn: stream.
			  self
				  writeList: 'Workbooks that could not be computed'
				  of: (problems associations collect: [ :each | String streamContents: [ :line | line << each key << ': ' << each value ] ])
				  on: stream.
			  self
				  writeList: 'Tests that do not pass and are in no list'
				  of: (self unexpectedFailures collect: [ :each | String streamContents: [ :line | line << each key << ' ' << each value ] ])
				  on: stream.
			  self writeList: 'Entries of the lists that are not true any more' of: self unexpectedPasses on: stream.
			  self
				  writeReasons: reasons
				  of: self failures keys
				  title: 'Known differences'
				  on: stream.
			  self
				  writeReasons: digitReasons
				  of: self closeTests keys
				  title: 'Last digits that differ'
				  on: stream.
			  self
				  writeReasons: missingReasons
				  of: self testsNotOffered values
				  title: 'Functions that are not offered'
				  on: stream ]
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
	reasons := OrderedDictionary new.
	digitReasons := OrderedDictionary new.
	missingReasons := OrderedDictionary new
]

{ #category : 'computing' }
SFFolderCheck >> sum: aSymbol of: someChecks [

	^ someChecks inject: 0 into: [ :sum :check | sum + (check perform: aSymbol) ]
]

{ #category : 'computing' }
SFFolderCheck >> testsNotOffered [
	"All tests that need a missing function, each with the name of the function."

	^ self testsOf: #testsNotOffered
]

{ #category : 'private' }
SFFolderCheck >> testsOf: aSymbol [

	| all |
	all := OrderedDictionary new.
	checks do: [ :check |
			(check perform: aSymbol) keysAndValuesDo: [ :place :text |
				all at: (String streamContents: [ :stream | stream << check name << ' ' << place ]) put: text ] ].
	^ all
]

{ #category : 'computing' }
SFFolderCheck >> unexpectedFailures [
	"The tests that do not pass, and are in no list."

	^ (self failures associations reject: [ :each | reasons includesKey: each key ])
	  , (self closeTests associations reject: [ :each | digitReasons includesKey: each key ])
	  , (self testsNotOffered associations reject: [ :each | missingReasons includesKey: each value ])
]

{ #category : 'computing' }
SFFolderCheck >> unexpectedPasses [
	"The entries of the lists that are not true any more. A workbook that was not computed says nothing."

	| names |
	names := checks collect: [ :check | check name ] as: Set.
	^ ((self entriesOf: reasons without: self failures) , (self entriesOf: digitReasons without: self closeTests) select: [ :key |
		   names includes: (key copyUpTo: Character space) ])
	  , (missingReasons keys select: [ :name | SFLibrary default includes: name ])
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

{ #category : 'reporting' }
SFFolderCheck >> writeReasons: aDictionary of: keys title: aTitle on: aStream [
	"How many tests each reason has."

	| counts |
	counts := OrderedDictionary new.
	keys do: [ :key | aDictionary at: key ifPresent: [ :reason | counts at: reason put: (counts at: reason ifAbsent: [ 0 ]) + 1 ] ].
	self
		writeList: aTitle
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
