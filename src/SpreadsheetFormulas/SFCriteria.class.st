"
I am the conditions of a function such as SUMIFS: areas of the same size, each with an SFCriterion. I find the places where all of them are met.

	criteria := SFCriteria new.
	criteria add: anArea criterion: aCriterion.
	criteria do: [ :row :column | ... ]
"
Class {
	#name : 'SFCriteria',
	#superclass : 'Object',
	#instVars : [
		'ranges',
		'criteria',
		'rows',
		'columns'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'adding' }
SFCriteria >> add: anArea criterion: aCriterion [
	"All areas must have the same size."

	rows ifNil: [
			rows := anArea rows.
			columns := anArea columns ].
	(anArea rows = rows and: [ anArea columns = columns ]) ifFalse: [ ^ SFError value signal: 'the areas have different sizes' ].
	ranges add: anArea.
	criteria add: aCriterion
]

{ #category : 'accessing' }
SFCriteria >> columns [

	^ columns
]

{ #category : 'accessing' }
SFCriteria >> count [
	"How many places meet the criteria, the empty rows at the end of the sheet too."

	| count |
	count := 0.
	self do: [ :row :column | count := count + 1 ].
	(criteria allSatisfy: [ :each | each matchesEmpty ]) ifTrue: [ count := rows - self usedRows * columns + count ].
	^ count
]

{ #category : 'enumerating' }
SFCriteria >> do: aBlock [
	"Give the row and the column of each place that has something in one of the areas and meets the criteria."

	1 to: self usedRows do: [ :row |
		1 to: columns do: [ :column | (self includesRow: row column: column) ifTrue: [ aBlock value: row value: column ] ] ]
]

{ #category : 'testing' }
SFCriteria >> includesRow: row column: column [

	ranges with: criteria do: [ :range :criterion | (criterion matches: (range atRow: row column: column)) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'initialization' }
SFCriteria >> initialize [

	super initialize.
	ranges := OrderedCollection new.
	criteria := OrderedCollection new
]

{ #category : 'accessing' }
SFCriteria >> rows [

	^ rows
]

{ #category : 'accessing' }
SFCriteria >> usedRows [

	^ ranges inject: 1 into: [ :most :range | most max: range usedRows ]
]
