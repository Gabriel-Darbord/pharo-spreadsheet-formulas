"
I am a call of a function by its name: `SUM(A1:A3,5)`.

My `name` is the one that this library uses. `written` is the name as the text had it, such as `_xlfn.XLOOKUP` or `COM.MICROSOFT.XLOOKUP`.

	(SFFormula fromString: '=sum(1,2)') node name ""'SUM'""
"
Class {
	#name : 'SFCallNode',
	#superclass : 'SFNode',
	#instVars : [
		'name',
		'written',
		'arguments',
		'separatorSpaces'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFCallNode class >> name: aString written: originalName arguments: aCollection separatorSpaces: spaces [

	^ self new
		  setName: aString
		  written: originalName
		  arguments: aCollection
		  separatorSpaces: spaces
]

{ #category : 'enumerating' }
SFCallNode >> areasIn: anEvaluation isNeeded: aBoolean do: aBlock [

	| function |
	function := anEvaluation workbook library functionNamed: name.
	arguments withIndexDo: [ :node :index |
		node areasIn: anEvaluation isNeeded: (aBoolean and: [ function isNotNil and: [ function needsArgument: index ] ]) do: aBlock ].
	function ifNil: [
			(anEvaluation workbook definitionNamed: name onSheet: anEvaluation sheet) ifNotNil: [ :definition |
				anEvaluation withoutRepeating: definition do: [ definition node areasIn: anEvaluation isNeeded: false do: aBlock ] ] ]
]

{ #category : 'accessing' }
SFCallNode >> arguments [

	^ arguments
]

{ #category : 'testing' }
SFCallNode >> canBeReference [

	^ true
]

{ #category : 'accessing' }
SFCallNode >> children [

	^ arguments
]

{ #category : 'accessing' }
SFCallNode >> declaredVariables [
	"The names of the variables that my last argument may use: those of LET and LAMBDA."

	| nodes |
	arguments isEmpty ifTrue: [ ^ #(  ) ].
	nodes := name = 'LET'
		         ifTrue: [ (1 to: arguments size - 1 by: 2) collect: [ :index | arguments at: index ] ]
		         ifFalse: [
				         name = 'LAMBDA'
					         ifTrue: [ arguments allButLast ]
					         ifFalse: [ #(  ) ] ].
	^ (nodes collect: [ :node | node variableName ] as: Array) reject: [ :each | each isNil ]
]

{ #category : 'copying' }
SFCallNode >> forExcel [
	"Excel has `CHISQDIST` as `CHISQ.DIST`, which always needs its third argument."

	| isShort |
	name = 'CHISQDIST' ifFalse: [ ^ self ].
	isShort := arguments size = 2.
	^ (self class
		   name: 'CHISQ.DIST'
		   written: 'CHISQ.DIST'
		   arguments: (isShort
				    ifTrue: [ arguments copyWith: (SFLiteralNode value: true) ]
				    ifFalse: [ arguments ])
		   separatorSpaces: (isShort
				    ifTrue: [ separatorSpaces copyWith: '' ]
				    ifFalse: [ separatorSpaces ])) space: self space
]

{ #category : 'testing' }
SFCallNode >> isCallable [

	^ true
]

{ #category : 'testing' }
SFCallNode >> isSubtotal [

	^ name = 'SUBTOTAL' or: [ name = 'AGGREGATE' ]
]

{ #category : 'dependencies' }
SFCallNode >> isVolatileIn: anEvaluation [

	| function found |
	(super isVolatileIn: anEvaluation) ifTrue: [ ^ true ].
	function := anEvaluation workbook library functionNamed: name.
	function ifNotNil: [ ^ function isVolatile ].
	found := false.
	(anEvaluation workbook definitionNamed: name onSheet: anEvaluation sheet) ifNotNil: [ :definition |
		anEvaluation withoutRepeating: definition do: [ found := definition node isVolatileIn: anEvaluation ] ].
	^ found
]

{ #category : 'dependencies' }
SFCallNode >> mayAnswerArrayIn: anEvaluation [

	| function |
	function := anEvaluation workbook library functionNamed: name.
	^ function isNil or: [ function mayAnswerArrayWithNodes: arguments in: anEvaluation ]
]

{ #category : 'accessing' }
SFCallNode >> name [

	^ name
]

{ #category : 'copying' }
SFCallNode >> rewrittenBy: aBlock [

	^ aBlock value: ((self class
			    name: name
			    written: written
			    arguments: (arguments collect: [ :node | node rewrittenBy: aBlock ])
			    separatorSpaces: separatorSpaces) space: self space)
]

{ #category : 'accessing' }
SFCallNode >> separatorSpaces [
	"The spaces before each separator, and before the closing parenthesis."

	^ separatorSpaces
]

{ #category : 'initialization' }
SFCallNode >> setName: aString written: originalName arguments: aCollection separatorSpaces: spaces [

	name := aString.
	written := originalName.
	arguments := aCollection.
	separatorSpaces := spaces
]

{ #category : 'evaluating' }
SFCallNode >> valueIn: anEvaluation [

	| function definition |
	function := anEvaluation workbook library functionNamed: name.
	function ifNotNil: [ ^ function valueWithNodes: arguments in: anEvaluation ].
	anEvaluation variableNamed: name ifPresent: [ :value | ^ anEvaluation invoke: value withNodes: arguments ].
	definition := anEvaluation workbook definitionNamed: name onSheet: anEvaluation sheet.
	definition ifNotNil: [ ^ anEvaluation invoke: (anEvaluation valueOfName: definition) withNodes: arguments ].
	^ SFError unknownName withDetail: name , ' is not a function of this library'
]

{ #category : 'accessing' }
SFCallNode >> variableName [

	| prefix |
	prefix := '_xlpm.'.
	^ (written beginsWith: prefix)
		  ifTrue: [ written allButFirst: prefix size ]
		  ifFalse: [ written ]
]

{ #category : 'writing' }
SFCallNode >> writeOn: aWriter [

	aWriter writeCall: self
]

{ #category : 'accessing' }
SFCallNode >> written [

	^ written
]
