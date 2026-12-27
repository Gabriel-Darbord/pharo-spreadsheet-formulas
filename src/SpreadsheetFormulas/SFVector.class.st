"
I am the row or the column in which a lookup function searches.

A value matches only values of its own type: the number 5 does not find the text `5`.

```smalltalk
vector := SFVector on: (SFArray row: #(10.0 20.0 30.0)) conventions: SFConventions excel.
vector indexOf: 20.0.	""2""
vector lastIndexUpTo: 25.0	""2""
```
"
Class {
	#name : 'SFVector',
	#superclass : 'Object',
	#instVars : [
		'values',
		'size',
		'conventions',
		'hasCells'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFVector class >> on: aMatrix conventions: someConventions [
	"The matrix has one row or one column."

	^ self new setValues: aMatrix conventions: someConventions
]

{ #category : 'accessing' }
SFVector >> at: index [

	^ values at: index
]

{ #category : 'searching' }
SFVector >> firstEqualBefore: anIndex to: aValue [

	| index |
	index := anIndex.
	[ index > 1 and: [ self is: (values at: index - 1) equalTo: aValue ] ] whileTrue: [ index := index - 1 ].
	^ index
]

{ #category : 'searching' }
SFVector >> indexFinding: aValue [
	"The first index with an equal value, where a text can have wildcards. 0 when there is none."

	| pattern |
	aValue isString ifFalse: [ ^ self indexOf: aValue ].
	pattern := conventions patternFrom: aValue.
	^ ((pattern isText: aValue) and: [ conventions matchesWholeCells ])
		  ifTrue: [ self indexOf: aValue ]
		  ifFalse: [
				  self
					  indexMatching: pattern
					  from: 1
					  to: size
					  by: 1 ]
]

{ #category : 'searching' }
SFVector >> indexMatching: aPattern from: start to: stop by: step [
	"The first index with a text that the pattern matches, or 0."

	start to: stop by: step do: [ :index |
			| value |
			value := self textOrValueAt: index.
			(value isString and: [ conventions does: aPattern match: value ]) ifTrue: [ ^ index ] ].
	^ 0
]

{ #category : 'searching' }
SFVector >> indexNextTo: aValue isLarger: aBoolean from: start to: stop by: step [
	"The index of an equal value, or else of the nearest one that is larger, or smaller. The values may have any order."

	| best |
	best := 0.
	start to: stop by: step do: [ :index |
			| value order |
			value := values at: index.
			(self is: value like: aValue) ifTrue: [
					order := conventions compare: value with: aValue.
					order = 0 ifTrue: [ ^ index ].
					order > 0 = aBoolean ifTrue: [
						(best = 0 or: [ (conventions compare: value with: (values at: best)) = order negated ]) ifTrue: [ best := index ] ] ] ].
	^ best
]

{ #category : 'searching' }
SFVector >> indexOf: aValue [
	"The first index with an equal value, or 0."

	^ self
		  indexOf: aValue
		  from: 1
		  to: size
		  by: 1
]

{ #category : 'searching' }
SFVector >> indexOf: aValue from: start to: stop by: step [

	start to: stop by: step do: [ :index |
			| value |
			value := aValue isString
				         ifTrue: [ self textOrValueAt: index ]
				         ifFalse: [ values at: index ].
			(aValue isNil
				 ifTrue: [ value isNil or: [ value = '' ] ]
				 ifFalse: [ (self is: value like: aValue) and: [ conventions is: value equalTo: aValue ] ]) ifTrue: [ ^ index ] ].
	^ 0
]

{ #category : 'testing' }
SFVector >> is: aValue equalTo: anotherValue [

	^ (self is: aValue like: anotherValue) and: [ conventions is: aValue equalTo: anotherValue ]
]

{ #category : 'searching' }
SFVector >> is: aValue like: anotherValue [
	"Whether both have the same type, and can be compared."

	^ aValue isNotNil and: [ (conventions typeInLookupOf: aValue) == (conventions typeInLookupOf: anotherValue) ]
]

{ #category : 'searching' }
SFVector >> lastEqualAfter: anIndex to: aValue [

	| index |
	index := anIndex.
	[ index < size and: [ self is: (values at: index + 1) equalTo: aValue ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'searching' }
SFVector >> lastIndexDownTo: aValue [
	"The last index with a value that is not smaller, in values that go down."

	^ self lastIndexSuchThat: [ :value | (conventions compare: value with: aValue) >= 0 ] like: aValue
]

{ #category : 'searching' }
SFVector >> lastIndexSuchThat: aBlock like: aValue [
	"Halve the values. A value of another type is passed over. An equal value ends the search, and the equal ones after it are passed."

	| low high |
	low := 0.
	high := size + 1.
	[ high - low > 1 ] whileTrue: [
			| middle candidate |
			middle := low + high // 2.
			candidate := middle.
			[ candidate < high and: [ (self is: (values at: candidate) like: aValue) not ] ] whileTrue: [ candidate := candidate + 1 ].
			candidate = high
				ifTrue: [ high := middle ]
				ifFalse: [
						(conventions is: (values at: candidate) equalTo: aValue) ifTrue: [ ^ self lastEqualAfter: candidate to: aValue ].
						(aBlock value: (values at: candidate))
							ifTrue: [ low := candidate ]
							ifFalse: [ high := middle ] ] ].
	^ low
]

{ #category : 'searching' }
SFVector >> lastIndexUpTo: aValue [
	"The last index with a value that is not larger, in values that go up. 0 when all are larger. The search halves the values, so in values without this order the answer has no meaning."

	^ self lastIndexSuchThat: [ :value | (conventions compare: value with: aValue) <= 0 ] like: aValue
]

{ #category : 'searching' }
SFVector >> setValues: aMatrix conventions: someConventions [

	values := aMatrix.
	conventions := someConventions.
	hasCells := aMatrix sfType == #reference.
	size := aMatrix rows = 1
		        ifTrue: [ aMatrix usedColumns ]
		        ifFalse: [ aMatrix usedRows ]
]

{ #category : 'accessing' }
SFVector >> size [
	"The number of values down to the last one that is not empty."

	^ size
]

{ #category : 'searching' }
SFVector >> textOrValueAt: index [
	"What a text is compared with."

	| value |
	value := values at: index.
	^ hasCells
		  ifTrue: [ conventions valueFoundByText: value ]
		  ifFalse: [ value ]
]
