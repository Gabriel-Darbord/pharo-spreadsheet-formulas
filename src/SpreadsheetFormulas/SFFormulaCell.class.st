"
I am a cell with a formula. I keep its last value, and whether that value is still right.

The engine uses my other variables while it looks for an order in which to compute.
"
Class {
	#name : 'SFFormulaCell',
	#superclass : 'Object',
	#instVars : [
		'sheet',
		'row',
		'column',
		'formula',
		'result',
		'isDirty',
		'precedents',
		'neededPrecedents',
		'dynamicPrecedents',
		'spillArea',
		'wantedArea',
		'visit',
		'lowLink',
		'isOnStack',
		'isInCircle',
		'pending',
		'attempts'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}

{ #category : 'instance creation' }
SFFormulaCell class >> sheet: aSheet row: row column: column formula: aFormula [

	^ self new
		  setSheet: aSheet
		  row: row
		  column: column
		  formula: aFormula
]

{ #category : 'dependencies' }
SFFormulaCell >> addDynamicPrecedent: anArea [

	((precedents anySatisfy: [ :area | area includesArea: anArea ]) or: [
		 self dynamicPrecedents anySatisfy: [ :area | area includesArea: anArea ] ]) ifTrue: [ ^ self ].
	dynamicPrecedents := self dynamicPrecedents copyWith: anArea.
	sheet workbook engine connect: self to: anArea
]

{ #category : 'searching' }
SFFormulaCell >> beginVisit: aNumber [

	visit := aNumber.
	lowLink := aNumber.
	attempts := 0.
	isOnStack := true.
	isInCircle := false
]

{ #category : 'accessing' }
SFFormulaCell >> column [

	^ column
]

{ #category : 'spilling' }
SFFormulaCell >> comesBefore: aFormulaCell [
	"The order in which cells take the space that several of them want."

	sheet == aFormulaCell sheet ifFalse: [ ^ sheet position < aFormulaCell sheet position ].
	row = aFormulaCell row ifFalse: [ ^ row < aFormulaCell row ].
	^ column < aFormulaCell column
]

{ #category : 'searching' }
SFFormulaCell >> countAttempt [
	"How often I was started since the search found me."

	^ attempts := attempts + 1
]

{ #category : 'dependencies' }
SFFormulaCell >> dynamicPrecedents [
	"The areas that my formula computed, as OFFSET and INDIRECT do."

	^ dynamicPrecedents ifNil: [ #(  ) ]
]

{ #category : 'dependencies' }
SFFormulaCell >> dynamicPrecedents: aCollection [

	dynamicPrecedents := aCollection
]

{ #category : 'searching' }
SFFormulaCell >> endVisit [

	visit := nil.
	isOnStack := false.
	pending := nil
]

{ #category : 'dependencies' }
SFFormulaCell >> forgetDependencies [

	isDirty := false.
	result := nil.
	precedents := #(  ).
	neededPrecedents := #(  ).
	dynamicPrecedents := nil.
	spillArea := nil.
	wantedArea := nil
]

{ #category : 'accessing' }
SFFormulaCell >> formula [

	^ formula
]

{ #category : 'testing' }
SFFormulaCell >> isDirty [
	"Whether my value must be computed again."

	^ isDirty
]

{ #category : 'accessing' }
SFFormulaCell >> isDirty: aBoolean [

	isDirty := aBoolean
]

{ #category : 'searching' }
SFFormulaCell >> isInCircle [

	^ isInCircle
]

{ #category : 'searching' }
SFFormulaCell >> isOnStack [

	^ isOnStack
]

{ #category : 'searching' }
SFFormulaCell >> isVisited [

	^ visit isNotNil
]

{ #category : 'searching' }
SFFormulaCell >> leaveStack [

	isOnStack := false
]

{ #category : 'searching' }
SFFormulaCell >> lowLink [
	"The first cell of the search that I can reach, by its number."

	^ lowLink
]

{ #category : 'dependencies' }
SFFormulaCell >> neededPrecedents [
	"The areas that every computation of me reads."

	^ neededPrecedents
]

{ #category : 'searching' }
SFFormulaCell >> needsItself [

	isInCircle := true
]

{ #category : 'searching' }
SFFormulaCell >> nextPending [

	^ (pending isNil or: [ pending isEmpty ])
		  ifTrue: [ nil ]
		  ifFalse: [ pending removeFirst ]
]

{ #category : 'searching' }
SFFormulaCell >> pending: aCollection [
	"The cells that I still wait for."

	pending := aCollection asOrderedCollection
]

{ #category : 'dependencies' }
SFFormulaCell >> precedents [
	"The areas that my formula names."

	^ precedents
]

{ #category : 'dependencies' }
SFFormulaCell >> precedents: areas needed: someOfThem [

	precedents := areas.
	neededPrecedents := someOfThem
]

{ #category : 'printing' }
SFFormulaCell >> printOn: aStream [

	aStream << sheet name << $! asString << (SFAddress textForRow: row column: column) << ' ' << formula text
]

{ #category : 'searching' }
SFFormulaCell >> reach: aNumber [

	lowLink := lowLink min: aNumber
]

{ #category : 'accessing' }
SFFormulaCell >> result [
	"The last value: a single one, or the array that fills my spill area."

	^ result
]

{ #category : 'accessing' }
SFFormulaCell >> result: aValue [

	result := aValue
]

{ #category : 'spilling' }
SFFormulaCell >> resultAtRow: rowNumber column: columnNumber [
	"The value that I give to a cell of my spill area."

	^ result sfType == #array
		  ifTrue: [ result atRow: rowNumber - row + 1 column: columnNumber - column + 1 ]
		  ifFalse: [ result ]
]

{ #category : 'accessing' }
SFFormulaCell >> row [

	^ row
]

{ #category : 'initialization' }
SFFormulaCell >> setSheet: aSheet row: rowNumber column: columnNumber formula: aFormula [

	sheet := aSheet.
	row := rowNumber.
	column := columnNumber.
	formula := aFormula.
	isDirty := false.
	isOnStack := false.
	isInCircle := false.
	precedents := #(  ).
	neededPrecedents := #(  )
]

{ #category : 'accessing' }
SFFormulaCell >> sheet [

	^ sheet
]

{ #category : 'spilling' }
SFFormulaCell >> spillArea [
	"The cells that my value fills, or nil when it fills only mine."

	^ spillArea
]

{ #category : 'spilling' }
SFFormulaCell >> spillArea: anArea [

	spillArea := anArea
]

{ #category : 'evaluating' }
SFFormulaCell >> value [
	"What my own cell shows."

	^ result sfType == #array
		  ifTrue: [ result at: 1 ]
		  ifFalse: [ result ]
]

{ #category : 'searching' }
SFFormulaCell >> visit [
	"The number of my turn in the search for circles."

	^ visit
]

{ #category : 'spilling' }
SFFormulaCell >> wantedArea [
	"The cells that I would fill if they were empty, or nil when nothing is in my way."

	^ wantedArea
]

{ #category : 'spilling' }
SFFormulaCell >> wantedArea: anArea [

	wantedArea := anArea
]
