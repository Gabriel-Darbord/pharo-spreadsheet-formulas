"
I make the sheets of `SFRandomArrays`, but each of the two sheets is in a workbook of its own. The workbooks link to each other. For an even seed only the first one reads the second.

The same formulas on two sheets of one workbook must have the same values: that is what the check of the edits compares.

```smalltalk
(SFRandomLinks seed: 7) workbook linkedWorkbookNamed: 'other'
```

"
Class {
	#name : 'SFRandomLinks',
	#superclass : 'SFRandomArrays',
	#instVars : [
		'isOneWay'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'private' }
SFRandomLinks >> addressOf: aPlace from: anotherPlace [

	| address |
	address := super addressOf: aPlace from: anotherPlace.
	^ aPlace first = anotherPlace first
		  ifTrue: [ address ]
		  ifFalse: [ self link , address ]
]

{ #category : 'private' }
SFRandomLinks >> blockSeenFrom: anInteger isLinked: aBoolean [
	"An area of the first sheet, or of the own sheet when the second one does not read the first."

	| sheet prefix |
	sheet := names at: (isOneWay
			          ifTrue: [ anInteger ]
			          ifFalse: [ 1 ]).
	prefix := (aBoolean and: [ anInteger = 2 and: [ isOneWay not ] ])
		          ifTrue: [ self link ]
		          ifFalse: [ '' ].
	^ String streamContents: [ :stream | stream << '=' << prefix << sheet << '!$B$2:$C$4' ]
]

{ #category : 'private' }
SFRandomLinks >> book: anInteger of: aWorkbook [
	"The one with the first or the second sheet. The workbook with the expected values has both."

	^ anInteger = 1
		  ifTrue: [ aWorkbook ]
		  ifFalse: [ (aWorkbook linkedWorkbookNamed: 'other') ifNil: [ aWorkbook ] ]
]

{ #category : 'accessing' }
SFRandomLinks >> expectedWorkbook [
	"One workbook with both sheets, and the same formulas."

	| workbook |
	workbook := SFWorkbook new.
	names do: [ :each | workbook addSheet: each ].
	self fill: workbook.
	^ workbook
]

{ #category : 'private' }
SFRandomLinks >> fill: aWorkbook [

	names withIndexDo: [ :name :index |
			| book block |
			book := self book: index of: aWorkbook.
			block := self blockSeenFrom: index isLinked: book ~~ aWorkbook.
			book
				conventions: self conventions;
				define: 'Block' asFormula: (SFFormula fromString: block) onSheet: (book sheetNamed: name);
				define: 'Cell' asFormula: (SFFormula fromString: '=A1' at: 'B1') onSheet: nil ].
	contents keysAndValuesDo: [ :place :content | self put: content at: place into: aWorkbook ]
]

{ #category : 'accessing' }
SFRandomLinks >> link [
	"What is before the name of a sheet of the other workbook."

	^ '[other]'
]

{ #category : 'private' }
SFRandomLinks >> lowerPlacesThan: aPlace [

	| places |
	places := super lowerPlacesThan: aPlace.
	^ (isOneWay and: [ aPlace first = 2 ])
		  ifTrue: [ places select: [ :place | place first = 2 ] ]
		  ifFalse: [ places ]
]

{ #category : 'accessing' }
SFRandomLinks >> put: aContent at: aPlace into: aWorkbook [

	| content |
	content := ((aWorkbook linkedWorkbookNamed: 'other') isNil and: [ aContent isString ])
		           ifTrue: [ aContent copyReplaceAll: self link with: '' ]
		           ifFalse: [ aContent ].
	super put: content at: aPlace into: (self book: aPlace first of: aWorkbook)
]

{ #category : 'initialization' }
SFRandomLinks >> setSeed: anInteger [

	isOneWay := anInteger even.
	super setSeed: anInteger
]

{ #category : 'accessing' }
SFRandomLinks >> valueAt: aPlace in: aWorkbook [

	^ super valueAt: aPlace in: (self book: aPlace first of: aWorkbook)
]

{ #category : 'accessing' }
SFRandomLinks >> workbook [
	"The one with the first sheet. The other one is linked to it."

	| first second |
	first := SFWorkbook new.
	second := SFWorkbook new.
	isOneWay ifFalse: [ second link: 'other' to: first ].
	first link: 'other' to: second.
	first addSheet: names first.
	second addSheet: names last.
	self fill: first.
	^ first
]
