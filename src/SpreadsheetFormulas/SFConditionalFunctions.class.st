"
I hold the functions that take only the cells that meet criteria: SUMIFS, COUNTIF, MAXIFS.

	SFLibrary default at: 'SUMIFS'
"
Class {
	#name : 'SFConditionalFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFConditionalFunctions class >> category [

	^ 'Sums and counts with conditions'
]

{ #category : 'functions' }
SFConditionalFunctions >> area: anArea like: aRange [
	"SUMIF needs only the first cell of the area to add. The size is the one of the range."

	(anArea rows = aRange rows and: [ anArea columns = aRange columns ]) ifTrue: [ ^ anArea ].
	anArea sfType == #reference ifFalse: [ self failValue: 'the arrays have different sizes' ].
	^ anArea
		  firstRow: 1
		  column: 1
		  rows: aRange rows
		  columns: aRange columns
]

{ #category : 'functions' }
SFConditionalFunctions >> average: numbers where: ranges are: criteria [
	"The average of the cells at the places that meet all criteria."

	<formula: 'AVERAGEIFS(numbers:matrix, range:matrix..., criterion:any...)'>
	^ (SFSample on: (self numbersOf: numbers where: (self criteriaFor: ranges with: criteria))) mean
]

{ #category : 'functions' }
SFConditionalFunctions >> averageOf: range if: criterion from: numbers [
	"The average of the cells that meet a criterion, or of the cells at the same places of another area."

	<formula: 'AVERAGEIF(range:matrix, criterion:any, numbers:matrix?)'>
	^ (SFSample on:
		   (self numbersOf: (self area: (numbers ifNil: [ range ]) like: range) where: (self criteriaFor: { range } with: { criterion })))
		  mean
]

{ #category : 'functions' }
SFConditionalFunctions >> countOf: range if: criterion [
	"How many cells meet a criterion."

	<formula: 'COUNTIF(range:matrix, criterion:any)'>
	^ (self criteriaFor: { range } with: { criterion }) count
]

{ #category : 'functions' }
SFConditionalFunctions >> countWhere: ranges are: criteria [
	"How many places meet all criteria."

	<formula: 'COUNTIFS(range:matrix..., criterion:any...)'>
	^ (self criteriaFor: ranges with: criteria) count
]

{ #category : 'functions' }
SFConditionalFunctions >> criteriaFor: ranges with: criteria [

	| all |
	all := SFCriteria new.
	ranges
		with: criteria
		do: [ :range :criterion | all add: range criterion: (SFCriterion from: criterion conventions: self conventions) ].
	^ all
]

{ #category : 'functions' }
SFConditionalFunctions >> maximum: numbers where: ranges are: criteria [
	"The largest number at the places that meet all criteria."

	<formula: 'MAXIFS(numbers:matrix, range:matrix..., criterion:any...)'>
	^ (self numbersOf: numbers where: (self criteriaFor: ranges with: criteria)) ifEmpty: [ 0.0 ] ifNotEmpty: [ :found | found max ]
]

{ #category : 'functions' }
SFConditionalFunctions >> minimum: numbers where: ranges are: criteria [
	"The smallest number at the places that meet all criteria."

	<formula: 'MINIFS(numbers:matrix, range:matrix..., criterion:any...)'>
	^ (self numbersOf: numbers where: (self criteriaFor: ranges with: criteria)) ifEmpty: [ 0.0 ] ifNotEmpty: [ :found | found min ]
]

{ #category : 'functions' }
SFConditionalFunctions >> numbersOf: anArea where: criteria [
	"The numbers of the area at the places that meet the criteria."

	| numbers |
	(anArea rows = criteria rows and: [ anArea columns = criteria columns ]) ifFalse: [
		self failValue: 'the areas have different sizes' ].
	numbers := OrderedCollection new.
	criteria do: [ :row :column |
			| value type |
			value := anArea atRow: row column: column.
			type := value sfType.
			type == #error ifTrue: [ value signal ].
			type == #number ifTrue: [ numbers add: value ].
			(type == #logical and: [ self conventions logicalsAreNumbers ]) ifTrue: [
					numbers add: (value
							 ifTrue: [ 1.0 ]
							 ifFalse: [ 0.0 ]) ] ].
	^ numbers
]

{ #category : 'functions' }
SFConditionalFunctions >> sum: numbers where: ranges are: criteria [
	"The sum of the cells at the places that meet all criteria."

	<formula: 'SUMIFS(numbers:matrix, range:matrix..., criterion:any...)'>
	^ self conventions sumOf: (self numbersOf: numbers where: (self criteriaFor: ranges with: criteria))
]

{ #category : 'functions' }
SFConditionalFunctions >> sumOf: range if: criterion from: numbers [
	"The sum of the cells that meet a criterion, or of the cells at the same places of another area."

	<formula: 'SUMIF(range:matrix, criterion:any, numbers:matrix?)'>
	^ self conventions sumOf:
		  (self numbersOf: (self area: (numbers ifNil: [ range ]) like: range) where: (self criteriaFor: { range } with: { criterion }))
]
