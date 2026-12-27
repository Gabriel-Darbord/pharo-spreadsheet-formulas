"
I am a host for tests. My clock stands still, and my random numbers are the same each time.

	SFFixedHost now: (DateAndTime fromString: '2024-02-29T12:00:00') seed: 42
"
Class {
	#name : 'SFFixedHost',
	#superclass : 'SFHost',
	#instVars : [
		'now'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}

{ #category : 'instance creation' }
SFFixedHost class >> now: aDateAndTime seed: anInteger [

	^ self new setNow: aDateAndTime seed: anInteger
]

{ #category : 'accessing' }
SFFixedHost >> now [

	^ now
]

{ #category : 'initialization' }
SFFixedHost >> setNow: aDateAndTime seed: anInteger [

	now := aDateAndTime.
	random := Random seed: anInteger
]
