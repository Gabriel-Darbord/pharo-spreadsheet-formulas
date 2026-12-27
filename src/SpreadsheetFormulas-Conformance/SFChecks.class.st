"
I run the comparisons, one message for each. My folder is the one of the repository: I read the data below `data`, and the lists of known differences below `scripts`. `docs/checks.md` says how to get the data.

```smalltalk
(SFChecks on: 'pharo-spreadsheet-formulas' asFileReference) edits report
```

From a command line, `SFChecks run: #edits` prints the report, writes it to `data/reports`, and quits the image, with an error when something is not as expected.

"
Class {
	#name : 'SFChecks',
	#superclass : 'Object',
	#instVars : [
		'folder'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'instance creation' }
SFChecks class >> on: aFileReference [

	^ self new setFolder: aFileReference
]

{ #category : 'command line' }
SFChecks class >> run: aSymbol [
	"Run a comparison on the repository in the working directory, and quit."

	(self on: FileSystem workingDirectory) run: aSymbol
]

{ #category : 'comparisons' }
SFChecks >> edits [
	"The same random sheets, each with 20 edits."

	^ SFEditCheck new
		  runFrom: 1 to: self seedCount edits: 20;
		  yourself
]

{ #category : 'comparisons' }
SFChecks >> examples [
	"The examples and the tables of the documentation."

	| check |
	check := SFExamplesCheck new.
	{ (folder / 'README.md') } , (folder / 'docs') files do: [ :file |
		file basename = 'functions.md' ifFalse: [ check runPage: file basename text: file contents ] ].
	^ check
]

{ #category : 'comparisons' }
SFChecks >> faults [
	"The planted faults, each of which one of the comparisons must find. The first 100 seeds do not find the one of the arrays."

	^ (SFFaultCheck on: {
				   (#edits -> [
						    SFEditCheck new
							    runFrom: 1 to: 150 edits: 20;
							    yourself ]).
				   (#poi -> [ self poi ]).
				   (#random -> [ self random ]).
				   (#libreOffice -> [ self libreOffice ]) })
		  run: SFPlantedFault all;
		  yourself
]

{ #category : 'initialization' }
SFChecks >> initialize [

	super initialize.
	folder := FileSystem workingDirectory
]

{ #category : 'comparisons' }
SFChecks >> libreOffice [
	"The tests of the functions that LibreOffice has."

	| lists |
	lists := folder / 'scripts' / 'libreoffice'.
	^ (SFFolderCheck on: self plainFolder / 'libreoffice' conventions: [ SFConventions libreOffice ])
		  knownDifferences: lists / 'known-differences.txt';
		  lastDigits: lists / 'last-digits.txt';
		  missingFunctions: lists / 'missing-functions.txt';
		  run;
		  yourself
]

{ #category : 'accessing' }
SFChecks >> plainFolder [

	^ folder / 'data' / 'plain'
]

{ #category : 'comparisons' }
SFChecks >> poi [
	"The workbooks of Apache POI, with the values that Excel stored."

	^ (SFFolderCheck on: self plainFolder / 'poi' conventions: [ SFConventions excel ])
		  checksEveryFormula: true;
		  knownDifferences: folder / 'scripts' / 'poi' / 'known-differences.txt';
		  run;
		  yourself
]

{ #category : 'comparisons' }
SFChecks >> random [
	"The random sheets, with the values that LibreOffice computed."

	^ (SFFolderCheck on: self plainFolder / 'random' conventions: [ (SFRandomSheets seed: 1) conventions ])
		  run;
		  yourself
]

{ #category : 'command line' }
SFChecks >> run: aSymbol [
	"Print the report of a comparison, write it to a file, and quit."

	| check report file |
	check := self perform: aSymbol.
	report := check report.
	file := folder / 'data' / 'reports' / aSymbol , 'md'.
	file parent ensureCreateDirectory.
	file ensureDelete.
	file writeStreamDo: [ :stream | stream << report ].
	Stdio stdout
		nextPutAll: report utf8Encoded;
		flush.
	check isGood
		ifTrue: [ Smalltalk exitSuccess ]
		ifFalse: [ Smalltalk exitFailure ]
]

{ #category : 'accessing' }
SFChecks >> seedCount [
	"Each seed gives two sheets."

	^ 1500
]

{ #category : 'initialization' }
SFChecks >> setFolder: aFileReference [

	folder := aFileReference
]

{ #category : 'writing' }
SFChecks >> writeFunctionsPage [
	"Write the table of the functions, `docs/functions.md`."

	| file |
	file := folder / 'docs' / 'functions.md'.
	file ensureDelete.
	file writeStreamDo: [ :stream | stream << SFFunctionsPage new text ]
]

{ #category : 'writing' }
SFChecks >> writeRandomSheets [
	"Write the random sheets for LibreOffice, 100 in a file."

	| target |
	target := folder / 'data' / 'random' / 'source' / 'sheets'.
	target ensureCreateDirectory.
	1 to: self seedCount by: 50 do: [ :first |
			| file |
			file := target / (first printPaddedWith: $0 to: 4) , 'fods'.
			file ensureDelete.
			file writeStreamDo: [ :stream |
				(SFFlatFile on: stream) writeAll: ((first to: first + 49) collect: [ :seed | SFRandomSheets seed: seed ]) ] ]
]
