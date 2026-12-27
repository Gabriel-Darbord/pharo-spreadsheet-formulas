"
I put a fault into a method of the library, run a check, and put the method back. A check that does not find me is worth nothing.

```smalltalk
SFPlantedFault all first during: [ (SFEditCheck new runFrom: 1 to: 10 edits: 20) isGood ]
```
"
Class {
	#name : 'SFPlantedFault',
	#superclass : 'Object',
	#instVars : [
		'name',
		'method',
		'oldText',
		'newText'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'accessing' }
SFPlantedFault class >> all [

	^ {
		  (self
			   named: 'a lost dependency'
			   in: SFSheet >> #addDependent:to:
			   replace: 'anArea isSingleCell ifTrue: ['
			   by: 'anArea left = 3 ifTrue: [ ^ self ]. anArea isSingleCell ifTrue: [').
		  (self
			   named: 'a wrong order of errors'
			   in: SFEvaluation >> #errorOf:and:
			   replace: 'convertsLastArgumentFirst'
			   by: 'convertsLastArgumentFirst not').
		  (self
			   named: 'no 29 February 1900 for Excel'
			   in: SFConventions >> #initialize
			   replace: 'from1900'
			   by: 'from1899').
		  (self
			   named: 'a 29 February 1900 for LibreOffice'
			   in: SFLibreOfficeConventions >> #initialize
			   replace: 'from1899'
			   by: 'from1900').
		  (self
			   named: 'an array that keeps its old size'
			   in: SFEngine >> #repeatCells
			   replace: 'repeatedCells ifEmpty: [ ^ self ]'
			   by: 'true ifTrue: [ ^ self ]').
		  (self
			   named: 'a change in another workbook that nobody sees'
			   in: SFEngine >> #followLinks
			   replace: 'state = seenLinks ifTrue: [ ^ self ]'
			   by: 'state = seenLinks ifFalse: [ ^ self ]') }
]

{ #category : 'instance creation' }
SFPlantedFault class >> named: aString in: aMethod replace: oldText by: newText [

	^ self new
		  setName: aString
		  method: aMethod
		  oldText: oldText
		  newText: newText
]

{ #category : 'running' }
SFPlantedFault >> during: aBlock [
	"Answer the value of the block, which runs while the fault is in the library."

	| source |
	source := method sourceCode.
	(source includesSubstring: oldText) ifFalse: [ self error: 'the method has changed, and the fault does not fit into it' ].
	^ [
		  method methodClass compile: (source copyReplaceAll: oldText with: newText) classified: method protocolName.
		  aBlock value ] ensure: [ method methodClass compile: source classified: method protocolName ]
]

{ #category : 'accessing' }
SFPlantedFault >> name [

	^ name
]

{ #category : 'initialization' }
SFPlantedFault >> setName: aString method: aMethod oldText: anOldText newText: aNewText [

	name := aString.
	method := aMethod.
	oldText := anOldText.
	newText := aNewText
]
