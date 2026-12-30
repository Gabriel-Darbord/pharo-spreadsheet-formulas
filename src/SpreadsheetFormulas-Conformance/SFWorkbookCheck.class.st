"
I compute one workbook and compare the values with the stored ones.

A *test* is a row of the tests of LibreOffice: a function in the column A, the expected value in B, and in C a formula that says whether both are equal. It passes when C is TRUE and A has the stored value.

I also compare every cell with a formula.
"
Class {
	#name : 'SFWorkbookCheck',
	#superclass : 'Object',
	#instVars : [
		'plain',
		'name',
		'folder',
		'failures',
		'differences',
		'testCount',
		'cellCount',
		'textCount',
		'sameTexts',
		'closeTests',
		'testsNotOffered'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'instance creation' }
SFWorkbookCheck class >> on: aPlainWorkbook folder: aFolderName name: aString [

	^ self new setPlain: aPlainWorkbook folder: aFolderName name: aString
]

{ #category : 'testing' }
SFWorkbookCheck >> allPass [

	^ failures isEmpty and: [ testsNotOffered isEmpty ]
]

{ #category : 'accessing' }
SFWorkbookCheck >> cellCount [

	^ cellCount
]

{ #category : 'running' }
SFWorkbookCheck >> checkFormula: aPoint in: aSheet stored: aValue [

	testCount := testCount + 1.
	cellCount := cellCount + 1.
	((self is: (aSheet valueAtRow: aPoint x column: aPoint y) sameAs: aValue) or: [ self isVolatile: aPoint in: aSheet ]) ifTrue: [
		^ self ].
	differences at: (self placeOf: aPoint in: aSheet) put: (self describe: aPoint in: aSheet stored: aValue).
	(self needsMissingFunction: aPoint in: aSheet) ifTrue: [ ^ self lack: aPoint in: aSheet ].
	failures at: (self placeOf: aPoint in: aSheet) put: (self describe: aPoint in: aSheet stored: aValue)
]

{ #category : 'running' }
SFWorkbookCheck >> checkFormulasOf: sheets [

	sheets do: [ :each |
			each value keysAndValuesDo: [ :point :stored |
					(self isTextOfFormulaAt: point in: each key)
						ifTrue: [ self compareText: point in: each key stored: stored ]
						ifFalse: [ self checkFormula: point in: each key stored: stored ] ] ]
]

{ #category : 'running' }
SFWorkbookCheck >> checkTest: row in: aSheet with: values [
	"A test that does not pass is a failure, unless a function is not offered, or only the last digits differ."

	| own check stored |
	own := row @ 1.
	check := row @ 3.
	testCount := testCount + 1.
	(self
		 passes: check
		 of: own
		 in: aSheet
		 with: values) ifTrue: [ ^ self ].
	(self needsMissingFunction: own in: aSheet) ifTrue: [ ^ self lack: own in: aSheet ].
	stored := values at: own ifAbsent: [ aSheet valueAtRow: row column: 1 ].
	((self
		  isClose: check
		  of: own
		  in: aSheet
		  stored: stored)
		 ifTrue: [ closeTests ]
		 ifFalse: [ failures ]) at: (self placeOf: own in: aSheet) put: (String streamContents: [ :stream |
				 stream << (self describe: own in: aSheet stored: stored) << ' '
				 << (self describe: check in: aSheet stored: (values at: check ifAbsent: [ nil ])) ])
]

{ #category : 'running' }
SFWorkbookCheck >> checkTestsOf: aSheet with: values [
	"A row is a test when its column C has a formula."

	values keysDo: [ :point | (point y = 3 and: [ point x > 1 ]) ifTrue: [ self checkTest: point x in: aSheet with: values ] ]
]

{ #category : 'running' }
SFWorkbookCheck >> checkTextAt: point in: sheet stored: stored [
	"Only column A is a test. Change C even for a constant format. TEXT must propagate an input error, then return exactly the original string."

	| address original before changed after place |
	testCount := testCount + 1.
	cellCount := cellCount + 1.
	address := SFAddress textForRow: point x column: 3.
	original := sheet at: address.
	before := sheet valueAtRow: point x column: point y.
	sheet at: address put: SFError notAvailable.
	changed := sheet valueAtRow: point x column: point y.
	sheet at: address put: original.
	after := sheet valueAtRow: point x column: point y.
	(before = stored and: [ changed = SFError notAvailable and: [ after = stored ] ]) ifTrue: [ ^ self ].
	place := self placeOf: point in: sheet.
	differences at: place put: (String streamContents: [ :stream |
				 stream
					 << 'Stored ';
					 print: stored;
					 << ', computed ';
					 print: before;
					 << ', with #N/A ';
					 print: changed;
					 << ', restored ';
					 print: after ]).
	failures at: place put: (differences at: place)
]

{ #category : 'accessing' }
SFWorkbookCheck >> closeTestCount [

	^ closeTests size
]

{ #category : 'accessing' }
SFWorkbookCheck >> closeTests [
	"The tests that ask for more than the first 10 digits, where only the last ones differ: the place of each, with a description."

	^ closeTests
]

{ #category : 'computing' }
SFWorkbookCheck >> compareCellsOf: aSheet with: values [

	values keysAndValuesDo: [ :point :stored |
			(self isTextOfFormulaAt: point in: aSheet)
				ifTrue: [ self compareText: point in: aSheet stored: stored ]
				ifFalse: [
						cellCount := cellCount + 1.
						(self is: (aSheet valueAtRow: point x column: point y) sameAs: stored) ifFalse: [
							differences at: (self placeOf: point in: aSheet) put: (self describe: point in: aSheet stored: stored) ] ] ]
]

{ #category : 'running' }
SFWorkbookCheck >> compareText: aPoint in: aSheet stored: aValue [

	textCount := textCount + 1.
	(self is: (aSheet valueAtRow: aPoint x column: aPoint y) sameAs: aValue) ifTrue: [ sameTexts := sameTexts + 1 ]
]

{ #category : 'running' }
SFWorkbookCheck >> compute [
	"The clock and the random numbers are always the same."

	plain workbook host: (SFFixedHost
			 now: (DateAndTime
					  year: 2026
					  month: 1
					  day: 15
					  hour: 10
					  minute: 30
					  second: 0)
			 seed: 42).
	plain workbook compute
]

{ #category : 'accessing' }
SFWorkbookCheck >> describe: aPoint in: aSheet stored: aValue [

	^ String streamContents: [ :stream |
			  stream << (aPoint y = 3
				   ifTrue: [ '| ' ]
				   ifFalse: [ '' ]).
			  (aSheet formulaAtRow: aPoint x column: aPoint y) ifNotNil: [ :formula | stream << (formula textIn: SFSyntax calc) ].
			  stream
				  << ' -> ';
				  print: (aSheet valueAtRow: aPoint x column: aPoint y);
				  << ' and not ';
				  print: aValue ]
]

{ #category : 'computing' }
SFWorkbookCheck >> differences [
	"For each cell with another value than the stored one, its place with a description."

	^ differences
]

{ #category : 'accessing' }
SFWorkbookCheck >> failedTestCount [

	^ failures size
]

{ #category : 'accessing' }
SFWorkbookCheck >> failures [
	"For each test that does not pass, its place such as `Sheet2!A7`, with a description."

	^ failures
]

{ #category : 'accessing' }
SFWorkbookCheck >> folder [

	^ folder
]

{ #category : 'accessing' }
SFWorkbookCheck >> hasTests: aSheet [

	^ (aSheet valueAt: 'A1') = 'Function' and: [ (aSheet valueAt: 'C1') = 'Correct' ]
]

{ #category : 'accessing' }
SFWorkbookCheck >> is: aValue sameAs: storedValue [
	"A stored `Err:502` stands for any error, because Excel has no such numbers. A logical value is a number with a format."

	| type storedType first second |
	storedType := storedValue sfType.
	type := aValue sfType.
	storedType == #error ifTrue: [ ^ type == #error and: [ storedValue detail isNotNil or: [ storedValue code = aValue code ] ] ].
	storedType == #empty ifTrue: [ ^ #( '' 0.0 nil ) includes: aValue ].
	(storedType == #text or: [ type == #text ]) ifTrue: [ ^ self isText: aValue sameAs: storedValue ].
	(#( #number #logical #empty ) includes: type) ifFalse: [ ^ false ].
	first := self numberFrom: aValue.
	second := self numberFrom: storedValue.
	^ (first - second) abs <= ((first abs max: second abs) * 1.0e-10 max: 1.0e-14)
]

{ #category : 'testing' }
SFWorkbookCheck >> isClose: check of: own in: aSheet stored: storedValue [
	"Many tests round to 12 places a number that is stored with 15 digits, or ask for all 15 digits. When the value has the same 10 first digits as the stored one, only the last ones differ. When both are equal, something else is wrong."

	| value |
	value := aSheet valueAtRow: own x column: 1.
	^ (aSheet valueAtRow: check x column: 3) = false and: [
			  value isNumber and: [
				  storedValue isNumber and: [ value ~= storedValue and: [ (value - storedValue) abs <= (value abs * 1.0e-10) ] ] ] ]
]

{ #category : 'private' }
SFWorkbookCheck >> isDifferent: aPoint in: aSheet [

	^ differences includesKey: (self placeOf: aPoint in: aSheet)
]

{ #category : 'comparing' }
SFWorkbookCheck >> isText: aString sameAs: another [
	"The files have complex numbers that LibreOffice wrote with a decimal comma. Their parts are compared as numbers."

	| first second |
	aString = another ifTrue: [ ^ true ].
	(aString isString and: [ another isString ]) ifFalse: [ ^ false ].
	first := (SFComplex fromString: aString) ifNil: [ ^ false ].
	second := (SFComplex fromString: (another copyReplaceAll: ',' with: '.')) ifNil: [ ^ false ].
	(first unit isNil and: [ (another includes: $,) not ]) ifTrue: [ ^ false ].
	^ (first minus: second) length <= (second length * 1.0e-10)
]

{ #category : 'accessing' }
SFWorkbookCheck >> isTextOfFormulaAt: aPoint in: aSheet [

	| node |
	node := (aSheet formulaAtRow: aPoint x column: aPoint y) ifNil: [ ^ false ] ifNotNil: [ :formula | formula node ].
	^ (node isKindOf: SFCallNode) and: [ node name = 'FORMULA' ]
]

{ #category : 'comparing' }
SFWorkbookCheck >> isVolatile: aPoint in: aSheet [
	"Whether the value depends on the clock or on random numbers. A cell that an array fills has no formula of its own."

	| cell |
	cell := (aSheet formulaCellAtRow: aPoint x column: aPoint y) ifNil: [ aSheet spillAnchorAtRow: aPoint x column: aPoint y ].
	^ cell isNotNil and: [ cell formula node isVolatileIn: (SFEvaluation cell: cell) ]
]

{ #category : 'running' }
SFWorkbookCheck >> lack: aPoint in: aSheet [
	"Note the function that is missing. The detail of the error begins with its name."

	testsNotOffered
		at: (self placeOf: aPoint in: aSheet)
		put: ((aSheet valueAtRow: aPoint x column: aPoint y) detail copyUpTo: Character space)
]

{ #category : 'accessing' }
SFWorkbookCheck >> name [
	"Such as `mathematical/sum`."

	^ String streamContents: [ :stream | stream << folder << '/' << name ]
]

{ #category : 'testing' }
SFWorkbookCheck >> needsMissingFunction: aPoint in: aSheet [

	| value |
	value := aSheet valueAtRow: aPoint x column: aPoint y.
	^ value sfType == #error and: [ value detail isNotNil and: [ value detail endsWith: 'is not a function of this library' ] ]
]

{ #category : 'accessing' }
SFWorkbookCheck >> notOfferedTestCount [

	^ testsNotOffered size
]

{ #category : 'accessing' }
SFWorkbookCheck >> numberFrom: aValue [

	^ aValue isNumber
		  ifTrue: [ aValue ]
		  ifFalse: [
				  aValue = true
					  ifTrue: [ 1.0 ]
					  ifFalse: [ 0.0 ] ]
]

{ #category : 'accessing' }
SFWorkbookCheck >> passedTestCount [

	^ testCount - failures size - closeTests size - testsNotOffered size
]

{ #category : 'private' }
SFWorkbookCheck >> passes: point of: own in: aSheet with: values [
	"The check in column C is true, and the value in column A is the stored one. The stored value does not count when the function gives another value each time, such as RAND, or when the file says itself that its check failed. When its check failed, the same failure is right too."

	| isPassedInFile isTrue |
	isPassedInFile := #( true 1.0 ) includes: (values at: point ifAbsent: [ nil ]).
	isTrue := #( true 1.0 ) includes: (aSheet valueAtRow: point x column: 3).
	isPassedInFile ifFalse: [ ^ isTrue or: [ (self isDifferent: own in: aSheet) not and: [ (self isDifferent: point in: aSheet) not ] ] ].
	^ isTrue and: [ (self isDifferent: own in: aSheet) not or: [ self isVolatile: own in: aSheet ] ]
]

{ #category : 'accessing' }
SFWorkbookCheck >> placeOf: aPoint in: aSheet [

	^ String streamContents: [ :stream | stream << aSheet name << '!' << (SFAddress textForRow: aPoint x column: aPoint y) ]
]

{ #category : 'running' }
SFWorkbookCheck >> run [
	"The tests of LibreOffice: a row with a check in its column C. In a workbook that has no such rows, every formula is a test."

	| sheets |
	self compute.
	sheets := OrderedCollection new.
	plain storedValues keysAndValuesDo: [ :sheetName :values | sheets add: (plain workbook sheetNamed: sheetName) -> values ].
	(sheets anySatisfy: [ :each | self hasTests: each key ]) ifFalse: [ ^ self checkFormulasOf: sheets ].
	sheets do: [ :each |
			self compareCellsOf: each key with: each value.
			(self hasTests: each key) ifTrue: [ self checkTestsOf: each key with: each value ] ]
]

{ #category : 'running' }
SFWorkbookCheck >> runEveryFormula [
	"Every formula with a stored value is a test. The POI text folder also checks each result after an edit."

	| sheets |
	self compute.
	sheets := plain storedValues associations collect: [ :each | (plain workbook sheetNamed: each key) -> each value ].
	folder = 'text' ifFalse: [ ^ self checkFormulasOf: sheets ].
	sheets do: [ :each | each value keysAndValuesDo: [ :point :stored | self checkTextAt: point in: each key stored: stored ] ]
]

{ #category : 'computing' }
SFWorkbookCheck >> sameCellCount [

	^ cellCount - differences size
]

{ #category : 'accessing' }
SFWorkbookCheck >> sameTextCount [

	^ sameTexts
]

{ #category : 'initialization' }
SFWorkbookCheck >> setPlain: aPlainWorkbook folder: aFolderName name: aString [

	plain := aPlainWorkbook.
	folder := aFolderName.
	name := aString.
	failures := OrderedDictionary new.
	differences := OrderedDictionary new.
	closeTests := OrderedDictionary new.
	testsNotOffered := OrderedDictionary new.
	testCount := cellCount := textCount := sameTexts := 0
]

{ #category : 'accessing' }
SFWorkbookCheck >> testCount [

	^ testCount
]

{ #category : 'accessing' }
SFWorkbookCheck >> testsNotOffered [
	"The places of the tests of functions that this library does not have, each with the name of the function."

	^ testsNotOffered
]

{ #category : 'accessing' }
SFWorkbookCheck >> textCount [
	"How many cells have the function FORMULA, which gives the text of a formula."

	^ textCount
]
