"
I change cells of random sheets, one after the other. After each change I compare two workbooks: one that computed only what changed, and a new one that computed everything.

The sheets are those of `SFRandomSheets`, which are also compared with LibreOffice, those of `SFRandomArrays`, whose arrays fill other cells, and those of `SFRandomLinks`, which are in two linked workbooks. The new workbook for the last ones has both sheets, and no link.

```smalltalk
SFEditCheck new runFrom: 1 to: 10 edits: 20; failures
```

"
Class {
	#name : 'SFEditCheck',
	#superclass : 'Object',
	#instVars : [
		'failures',
		'count',
		'makers'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'private' }
SFEditCheck >> compare: aWorkbook with: someSheets after: aPlace [

	| other |
	other := someSheets expectedWorkbook.
	other compute.
	someSheets places do: [ :place |
			| value expected |
			value := someSheets valueAt: place in: aWorkbook.
			expected := someSheets valueAt: place in: other.
			count := count + 1.
			value = expected ifFalse: [
					failures add: (String streamContents: [ :stream |
								 stream << (someSheets nameOf: place) << ' is '.
								 stream print: value.
								 stream << ' and not '.
								 stream print: expected.
								 stream << ' after a change of ' << (someSheets nameOf: aPlace) ]) ] ]
]

{ #category : 'accessing' }
SFEditCheck >> count [
	"How many values were compared."

	^ count
]

{ #category : 'private' }
SFEditCheck >> edit: someSheets times: anInteger [

	| workbook |
	workbook := someSheets workbook.
	workbook compute.
	anInteger timesRepeat: [
			| place |
			place := someSheets editIn: workbook.
			workbook compute.
			self compare: workbook with: someSheets after: place ]
]

{ #category : 'accessing' }
SFEditCheck >> failures [
	"A line for each cell whose two values are not the same."

	^ failures
]

{ #category : 'initialization' }
SFEditCheck >> initialize [

	super initialize.
	failures := OrderedCollection new.
	count := 0.
	makers := {
		          SFRandomSheets.
		          SFRandomArrays.
		          SFRandomLinks }
]

{ #category : 'testing' }
SFEditCheck >> isGood [

	^ count > 0 and: [ failures isEmpty ]
]

{ #category : 'accessing' }
SFEditCheck >> makers: someClasses [
	"The classes that make the sheets: SFRandomSheets, SFRandomArrays, SFRandomLinks, or some of them."

	makers := someClasses
]

{ #category : 'reporting' }
SFEditCheck >> report [

	^ String streamContents: [ :stream |
			  stream print: count.
			  stream << ' values compared after the changes, '.
			  stream print: failures size.
			  stream
				  << ' are not the same';
				  lf.
			  (failures first: (failures size min: 50)) do: [ :line |
					  stream
						  << '- ';
						  << line;
						  lf ] ]
]

{ #category : 'running' }
SFEditCheck >> runFrom: firstSeed to: lastSeed edits: anInteger [
	"Each seed gives two sheets of each kind. They get this number of edits."

	firstSeed to: lastSeed do: [ :seed | makers do: [ :maker | self edit: (maker seed: seed) times: anInteger ] ]
]
