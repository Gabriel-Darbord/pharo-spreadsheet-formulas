"
I am a reference to several areas: the value of `(A1:A3,C1:C3)`, or of `January:March!B2`.

	SFAreas withAll: { firstArea. secondArea }
"
Class {
	#name : 'SFAreas',
	#superclass : 'SFReference',
	#instVars : [
		'areas'
	],
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'instance creation' }
SFAreas class >> withAll: aCollection [

	^ self new setAreas: aCollection asArray
]

{ #category : 'accessing' }
SFAreas >> areas [

	^ areas
]

{ #category : 'converting' }
SFAreas >> asSFArray [

	^ SFError value signal: 'several areas are no array'
]

{ #category : 'evaluating' }
SFAreas >> demand [
	"Compute the cells that are needed first."

	areas do: [ :area | area demand ]
]

{ #category : 'accessing' }
SFAreas >> errorFor: conventions [

	areas do: [ :area | (area errorFor: conventions) ifNotNil: [ :error | ^ error ] ].
	^ nil
]

{ #category : 'testing' }
SFAreas >> isSingleCell [

	^ false
]

{ #category : 'printing' }
SFAreas >> printOn: aStream [

	aStream nextPut: $(.
	areas do: [ :area | aStream print: area ] separatedBy: [ aStream nextPut: $, ].
	aStream nextPut: $)
]

{ #category : 'initialization' }
SFAreas >> setAreas: aCollection [

	areas := aCollection
]

{ #category : 'converting' }
SFAreas >> sfNormalized [

	^ self sfScalarIn: nil
]

{ #category : 'converting' }
SFAreas >> sfOperandIn: anEvaluation [

	^ self sfScalarIn: anEvaluation
]

{ #category : 'converting' }
SFAreas >> sfScalarIn: anEvaluation [

	^ SFError value withDetail: 'several areas are no single value'
]

{ #category : 'enumerating' }
SFAreas >> valuesDo: aBlock [

	areas do: [ :area | area valuesDo: aBlock ]
]
