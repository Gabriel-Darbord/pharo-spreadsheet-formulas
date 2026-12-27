"
I am a name: a variable of LET or LAMBDA, a name that the workbook defines, or a table.

	book define: 'Rate' as: '=Data!$B$1'.
	sheet at: 'A1' put: '=Rate*2'
"
Class {
	#name : 'SFNameNode',
	#superclass : 'SFNode',
	#instVars : [
		'sheets',
		'name'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFNameNode class >> name: aString [

	^ self sheets: nil name: aString
]

{ #category : 'instance creation' }
SFNameNode class >> sheets: aPrefix name: aString [

	^ self new setSheets: aPrefix name: aString
]

{ #category : 'enumerating' }
SFNameNode >> areasIn: anEvaluation isNeeded: aBoolean do: aBlock [

	(self definitionIn: anEvaluation) ifNotNil: [ :definition |
			^ anEvaluation
				  withoutRepeating: definition
				  do: [ definition node areasIn: (self evaluationFrom: anEvaluation) isNeeded: aBoolean do: aBlock ] ].
	sheets ifNil: [ (anEvaluation workbook tableNamed: name) ifNotNil: [ :table | aBlock value: table dataArea value: aBoolean ] ]
]

{ #category : 'testing' }
SFNameNode >> canBeReference [

	^ true
]

{ #category : 'evaluating' }
SFNameNode >> definitionIn: anEvaluation [
	"The name that the workbook defines, or nil."

	| sheet |
	sheet := sheets ifNil: [ anEvaluation sheet ] ifNotNil: [ (sheets sheetsIn: anEvaluation ifAbsent: [ :error | ^ nil ]) first ].
	^ (sheet ifNil: [ anEvaluation workbook ] ifNotNil: [ sheet workbook ]) definitionNamed: name onSheet: sheet
]

{ #category : 'evaluating' }
SFNameNode >> evaluationFrom: anEvaluation [
	"A name of another workbook means what it means there."

	sheets ifNil: [ ^ anEvaluation ].
	^ anEvaluation onSheet: (sheets sheetsIn: anEvaluation ifAbsent: [ :error | ^ anEvaluation ]) first
]

{ #category : 'dependencies' }
SFNameNode >> isVolatileIn: anEvaluation [

	| found |
	found := false.
	(self definitionIn: anEvaluation) ifNotNil: [ :definition |
		anEvaluation withoutRepeating: definition do: [ found := definition node isVolatileIn: (self evaluationFrom: anEvaluation) ] ].
	^ found
]

{ #category : 'dependencies' }
SFNameNode >> mayAnswerArrayIn: anEvaluation [
	"A variable may be anything."

	^ true
]

{ #category : 'accessing' }
SFNameNode >> name [

	^ name
]

{ #category : 'initialization' }
SFNameNode >> setSheets: aPrefix name: aString [

	sheets := aPrefix.
	name := aString
]

{ #category : 'accessing' }
SFNameNode >> sheets [

	^ sheets
]

{ #category : 'evaluating' }
SFNameNode >> valueIn: anEvaluation [

	| definition |
	sheets ifNil: [ anEvaluation variableNamed: name ifPresent: [ :value | ^ value ] ].
	definition := self definitionIn: anEvaluation.
	definition ifNotNil: [ ^ (self evaluationFrom: anEvaluation) valueOfName: definition ].
	sheets ifNil: [
			(anEvaluation workbook tableNamed: name) ifNotNil: [ :table | ^ table dataArea ].
			(anEvaluation workbook library functionNamed: (SFSyntax openFormula withoutAnyPrefix: name asUppercase)) ifNotNil: [ :function |
				^ SFFunctionValue on: function ] ].
	^ SFError unknownName withDetail: name , ' is not a name of this workbook'
]

{ #category : 'accessing' }
SFNameNode >> variableName [

	^ sheets ifNil: [ name ]
]

{ #category : 'writing' }
SFNameNode >> writeOn: aWriter [

	aWriter writeName: self
]
