"
I read a workbook in the plain form that the scripts of this repository write, and make an SFWorkbook of it. I keep the values that the other program stored, to compare them.

```smalltalk
plain := SFPlainWorkbook fromFile: 'sum.json' asFileReference conventions: SFConventions libreOffice.
plain workbook valueAt: 'Sheet2!A2'.
plain storedValuesDo: [ :sheet :row :column :value | ].
```
"
Class {
	#name : 'SFPlainWorkbook',
	#superclass : 'Object',
	#instVars : [
		'data',
		'workbook',
		'conventions',
		'storedValues',
		'unreadableFormulas'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'instance creation' }
SFPlainWorkbook class >> fromFile: aFileReference conventions: someConventions [

	^ self new setData: (aFileReference readStreamDo: [ :stream | STONJSON fromStream: stream ]) conventions: someConventions
]

{ #category : 'reading' }
SFPlainWorkbook >> absoluteRange: aString [
	"`Sales.B6:Sales.D9` with dollars, because the range is the same for all formulas."

	^ ':' join: ((aString splitOn: $:) collect: [ :corner |
				   | address |
				   address := (corner copyAfterLast: $.) copyWithout: $$.
				   String streamContents: [ :stream |
						   stream << (corner copyUpToLast: $.) << '.$' << (address select: [ :each | each isLetter ]) << '$'
						   << (address select: [ :each | each isDigit ]) ] ])
]

{ #category : 'reading' }
SFPlainWorkbook >> addSheet: aDictionary [

	| stored |
	stored := OrderedDictionary new.
	workbook addSheet: (aDictionary at: #name) cells: (self cellsFrom: aDictionary storing: stored).
	storedValues at: (aDictionary at: #name) put: stored
]

{ #category : 'reading' }
SFPlainWorkbook >> cellsFrom: aDictionary storing: stored [
	"The cells that an array formula fills have a stored value, but no content of their own."

	| cells filled |
	cells := SFMemoryCells new.
	filled := Set new.
	(aDictionary at: #cells) do: [ :cell |
			| row column value formula |
			row := cell at: #row.
			column := cell at: #column.
			value := self valueOf: cell.
			formula := cell at: #formula ifAbsent: [ nil ].
			formula ifNil: [
					(filled includes: row @ column)
						ifTrue: [ stored at: row @ column put: value ]
						ifFalse: [ cells row: row column: column put: value ] ] ifNotNil: [
					cell
						at: #matrix
						ifPresent: [ :size |
						row to: row + size first - 1 do: [ :r | column to: column + size second - 1 do: [ :c | filled add: r @ c ] ] ].
					(cell at: #type) = 'unknown' ifFalse: [ stored at: row @ column put: value ].
					cells row: row column: column put: (self formulaOf: cell) ] ].
	(aDictionary at: #hidden ifAbsent: [ #(  ) ]) do: [ :row | cells hideRow: row ].
	(aDictionary at: #filtered ifAbsent: [ #(  ) ]) do: [ :row | cells filterRow: row ].
	^ cells
]

{ #category : 'private' }
SFPlainWorkbook >> dateFrom: aString [
	"2012-05-03, or 2012-05-03T10:15:00."

	| parts date time |
	parts := aString substrings: 'T'.
	date := (parts first substrings: '-') collect: [ :each | each asNumber ].
	aString first = $- ifTrue: [ date at: 1 put: date first negated + 1 ].
	time := parts size = 1
		        ifTrue: [ 0 ]
		        ifFalse: [ (parts second substrings: ':') inject: 0 into: [ :sum :each | sum * 60 + each asNumber asFraction ] ].
	^ ((conventions calendar serialForYear: date first month: date second day: date third) + (time / 86400)) asFloat
]

{ #category : 'reading' }
SFPlainWorkbook >> errorFrom: aString [
	"LibreOffice has errors with a number, such as `Err:502`. The word depends on the language of the program."

	| colon |
	colon := aString indexOf: $:.
	(aString beginsWith: '#') ifTrue: [ ^ SFError fromString: aString ].
	^ colon = 0
		  ifTrue: [ SFError value withDetail: aString ]
		  ifFalse: [ (SFLibreOfficeConventions errorNumbered: (aString allButFirst: colon) asInteger) withDetail: aString ]
]

{ #category : 'reading' }
SFPlainWorkbook >> formulaFrom: aString row: row column: column [

	^ SFFormula
		  fromString: aString
		  syntax: self syntax
		  row: row
		  column: column
]

{ #category : 'reading' }
SFPlainWorkbook >> formulaOf: aDictionary [
	"The formula, or an error value when nobody can read it."

	| formula text |
	text := aDictionary at: #formula.
	formula := [ self formulaFrom: text row: (aDictionary at: #row) column: (aDictionary at: #column) ]
		           on: SFSyntaxError
		           do: [ :error |
				           unreadableFormulas add: text.
				           ^ SFError unknownName withDetail: error messageText ].
	aDictionary at: #matrix ifPresent: [ :size | ^ formula asArrayOverRows: size first columns: size second ].
	^ (aDictionary at: #spill ifAbsent: [ false ])
		  ifTrue: [ formula ]
		  ifFalse: [ formula asSingle ]
]

{ #category : 'reading' }
SFPlainWorkbook >> linkSheet: aDictionary [
	"The copy of a sheet of another file: `'file:///folder/prices.ods'#Data`."

	| name mark address other |
	name := aDictionary at: #name.
	mark := name indexOf: $#.
	address := name copyFrom: 2 to: mark - 2.
	other := (workbook linkedWorkbookNamed: address) ifNil: [
			         | linked |
			         linked := SFWorkbook new
				                   conventions: conventions;
				                   yourself.
			         workbook link: address to: linked.
			         linked ].
	other addSheet: (name allButFirst: mark) cells: (self cellsFrom: aDictionary storing: nil)
]

{ #category : 'reading' }
SFPlainWorkbook >> numberFrom: aString [
	"LibreOffice writes 4.5E+023."

	^ (aString asLowercase copyWithoutAll: '+') asNumber asFloat
]

{ #category : 'initialization' }
SFPlainWorkbook >> readDatabaseRanges [
	"LibreOffice gives names to ranges in two places."

	(data at: #databaseRanges ifAbsent: [ #(  ) ]) do: [ :range |
			| name |
			name := range at: #name.
			(workbook names anySatisfy: [ :each | each name sameAs: name ]) ifFalse: [
					workbook
						define: name
						asFormula: (self
								 formulaFrom: (String streamContents: [ :stream | stream << 'of:=[' << (self absoluteRange: (range at: #range)) << ']' ])
								 row: 1
								 column: 1)
						onSheet: nil ] ]
]

{ #category : 'reading' }
SFPlainWorkbook >> readNames [

	(data at: #names ifAbsent: [ #(  ) ]) do: [ :name |
			| base point formula scope |
			base := (name at: #base ifAbsent: [ nil ]) ifNil: [ 'A1' ].
			base := base allButFirst: (base lastIndexOf: $.).
			point := SFAddress pointFrom: (base copyWithout: $$).
			scope := name at: #scope ifAbsent: [ nil ].
			formula := [ self formulaFrom: (name at: #formula) row: point y column: point x ]
				           on: SFSyntaxError
				           do: [ :error |
						           unreadableFormulas add: (name at: #formula).
						           nil ].
			formula ifNotNil: [
				workbook define: (name at: #name) asFormula: formula onSheet: (scope ifNotNil: [ workbook sheetNamed: scope ]) ] ]
]

{ #category : 'reading' }
SFPlainWorkbook >> readSettings [

	| settings |
	settings := data at: #settings ifAbsent: [ ^ self ].
	conventions
		usesWildcards: (self setting: 'use-wildcards' in: settings default: conventions usesWildcards);
		usesRegularExpressions: (self setting: 'use-regular-expressions' in: settings default: conventions usesRegularExpressions);
		matchesWholeCells: (self setting: 'search-criteria-must-apply-to-whole-cell' in: settings default: true).
	settings at: 'dates from 1904' ifPresent: [ :value | value = 'true' ifTrue: [ conventions calendar: SFCalendar from1904 ] ]
]

{ #category : 'reading' }
SFPlainWorkbook >> readSheets [

	workbook := SFWorkbook new
		            conventions: conventions;
		            yourself.
	(data at: #sheets) do: [ :sheet |
			((sheet at: #name) beginsWith: '''file:')
				ifTrue: [ self linkSheet: sheet ]
				ifFalse: [ self addSheet: sheet ] ]
]

{ #category : 'initialization' }
SFPlainWorkbook >> setData: aDictionary conventions: someConventions [

	data := aDictionary.
	conventions := someConventions.
	storedValues := OrderedDictionary new.
	unreadableFormulas := OrderedCollection new.
	self readSettings.
	self readSheets.
	self readNames.
	self readDatabaseRanges
]

{ #category : 'reading' }
SFPlainWorkbook >> setting: aString in: settings default: aBoolean [

	^ (settings at: aString ifAbsent: [ ^ aBoolean ]) = 'true'
]

{ #category : 'reading' }
SFPlainWorkbook >> storedValues [
	"For each sheet with formulas, a dictionary with the stored values by row and column."

	^ storedValues
]

{ #category : 'reading' }
SFPlainWorkbook >> syntax [

	^ (data at: #syntax ifAbsent: [ 'OpenFormula' ]) = 'Excel'
		  ifTrue: [ SFSyntax excel ]
		  ifFalse: [ SFSyntax openFormula ]
]

{ #category : 'private' }
SFPlainWorkbook >> timeFrom: aString [
	"The part of a day, from PT11H30M15S."

	| source seconds |
	source := aString readStream.
	source upTo: $T.
	seconds := 0.
	[ source atEnd ] whileFalse: [
			| number |
			number := (String streamContents: [ :stream | [ source peek isLetter ] whileFalse: [ stream nextPut: source next ] ]) asNumber
				          asFraction.
			seconds := seconds + (number * ((Dictionary newFromPairs: { $H. 3600. $M. 60. $S. 1 }) at: source next)) ].
	^ (seconds / 86400) asFloat
]

{ #category : 'reading' }
SFPlainWorkbook >> unreadableFormulas [
	"The text of the formulas that are none."

	^ unreadableFormulas
]

{ #category : 'private' }
SFPlainWorkbook >> valueOf: aDictionary [

	| type text |
	type := aDictionary at: #type.
	text := aDictionary at: #value.
	type = 'number' ifTrue: [ ^ self numberFrom: text ].
	type = 'logical' ifTrue: [ ^ text = 'true' ].
	type = 'text' ifTrue: [ ^ text ].
	type = 'date' ifTrue: [ ^ (self dateFrom: text) asFloat ].
	type = 'time' ifTrue: [ ^ self timeFrom: text ].
	type = 'error' ifTrue: [ ^ self errorFrom: text ].
	^ nil
]

{ #category : 'reading' }
SFPlainWorkbook >> workbook [

	^ workbook
]
