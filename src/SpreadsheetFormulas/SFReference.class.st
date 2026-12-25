"
I am a reference that a formula computed: I know where values are, and read them when somebody asks.

My subclasses are one rectangle of one sheet, and several of them.
"
Class {
	#name : 'SFReference',
	#superclass : 'SFValue',
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'accessing' }
SFReference >> areas [

	^ self subclassResponsibility
]

{ #category : 'converting' }
SFReference >> asSFArray [
	"The values of my cells."

	^ self subclassResponsibility
]

{ #category : 'converting' }
SFReference >> sfNormalized [

	^ self asSFArray sfNormalized
]

{ #category : 'converting' }
SFReference >> sfType [

	^ #reference
]

{ #category : 'enumerating' }
SFReference >> valuesDo: aBlock [
	"Give the values of the cells that are not empty, along the rows."

	^ self subclassResponsibility
]
