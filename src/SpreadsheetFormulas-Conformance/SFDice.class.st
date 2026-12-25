"
I give numbers that look random. For the same seed they are the same in every version of Pharo, which the class `Random` does not promise. My numbers are those of Park and Miller: each one is the one before, multiplied by 48271, modulo 2^31 - 1.

```smalltalk
(SFDice seed: 1) next: 6.
(SFDice seed: 1) pick: #( 'a' 'b' )
```
"
Class {
	#name : 'SFDice',
	#superclass : 'Object',
	#instVars : [
		'state'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'instance creation' }
SFDice class >> seed: anInteger [

	^ self new setSeed: anInteger
]

{ #category : 'accessing' }
SFDice >> next: aLimit [
	"An integer from 1 to the limit."

	state := state * 48271 \\ 2147483647.
	^ state \\ aLimit + 1
]

{ #category : 'accessing' }
SFDice >> pick: aCollection [

	^ aCollection at: (self next: aCollection size)
]

{ #category : 'initialization' }
SFDice >> setSeed: anInteger [
	"The first numbers of seeds that are close to each other are alike: throw them away."

	state := anInteger \\ 2147483646 + 1.
	5 timesRepeat: [ self next: 2 ]
]

{ #category : 'accessing' }
SFDice >> shuffled: aCollection [

	| rest |
	rest := aCollection asOrderedCollection.
	^ (1 to: rest size) collect: [ :each | rest removeAt: (self next: rest size) ]
]
