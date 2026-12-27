"
I am a set of numbers of which somebody wants the statistics.

	(SFSample on: #( 1.0 2.0 4.0 )) mean
"
Class {
	#name : 'SFSample',
	#superclass : 'Object',
	#instVars : [
		'numbers',
		'sorted'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFSample class >> on: aCollection [

	^ self new setNumbers: aCollection
]

{ #category : 'accessing' }
SFSample >> atPosition: aNumber [
	"The number at a place counted from 1. Between two places, a part of the way."

	| index rest |
	index := aNumber floor.
	rest := aNumber - index.
	^ rest = 0.0
		  ifTrue: [ self sorted at: index ]
		  ifFalse: [ (self sorted at: index) + (rest * ((self sorted at: index + 1) - (self sorted at: index))) ]
]

{ #category : 'accessing' }
SFSample >> deviation [

	^ self variance sqrt
]

{ #category : 'accessing' }
SFSample >> exactMean [
	"The mean without the rounding error of the sum."

	| mean |
	mean := self mean.
	mean isFinite ifFalse: [ ^ mean ].
	^ (numbers inject: 0.0 into: [ :sum :each | sum + (each - mean) ]) / numbers size + mean
]

{ #category : 'accessing' }
SFSample >> exclusivePercentile: aNumber [
	"The numbers divide the range from 0 to 1 in one more part than their number."

	| position |
	position := aNumber * (numbers size + 1).
	(position between: 1 and: numbers size) ifFalse: [ ^ SFError number signal ].
	^ self atPosition: position
]

{ #category : 'accessing' }
SFSample >> mean [

	numbers isEmpty ifTrue: [ ^ SFError divisionByZero signal ].
	^ self sum / numbers size
]

{ #category : 'accessing' }
SFSample >> median [

	| middle |
	numbers isEmpty ifTrue: [ ^ SFError number signal ].
	middle := numbers size + 1 / 2.
	^ (self sorted at: middle floor) + (self sorted at: middle ceiling) / 2.0
]

{ #category : 'accessing' }
SFSample >> ownDeviation [

	^ self ownVariance sqrt
]

{ #category : 'accessing' }
SFSample >> ownVariance [
	"My variance, when I am the whole."

	^ (self sumOfPowers: 2) / numbers size
]

{ #category : 'accessing' }
SFSample >> percentile: aNumber [
	"The smallest number is at 0, and the largest at 1."

	(numbers isNotEmpty and: [ aNumber between: 0.0 and: 1.0 ]) ifFalse: [ ^ SFError number signal ].
	^ self atPosition: aNumber * (numbers size - 1) + 1
]

{ #category : 'initialization' }
SFSample >> setNumbers: aCollection [

	numbers := aCollection
]

{ #category : 'accessing' }
SFSample >> size [

	^ numbers size
]

{ #category : 'accessing' }
SFSample >> sorted [

	^ sorted ifNil: [ sorted := numbers asArray sorted ]
]

{ #category : 'accessing' }
SFSample >> sum [

	^ numbers inject: 0.0 into: [ :sum :each | sum + each ]
]

{ #category : 'accessing' }
SFSample >> sumOfPowers: anInteger [
	"The sum of the differences to the mean, each raised to a power."

	| mean |
	mean := self exactMean.
	^ numbers inject: 0.0 into: [ :sum :each | sum + (each - mean raisedTo: anInteger) ]
]

{ #category : 'accessing' }
SFSample >> variance [
	"The variance of the whole, when I am a sample of it."

	numbers size < 2 ifTrue: [ ^ SFError divisionByZero signal ].
	^ (self sumOfPowers: 2) / (numbers size - 1)
]
