"
I am a way to write formulas. I know the separators, the names of the functions and the form of the references.

	formula := SFFormula fromString: 'of:=SUM([.A1:.B2];1)' syntax: SFSyntax openFormula.
	formula textIn: SFSyntax excel. ""'=SUM(A1:B2,1)'""

`excel` is what a person types in Excel, `excelR1C1` is the same with the other form of references, `excelFile` is what a file of Excel holds, `openFormula` is what a file of OpenDocument holds, and `calc` is what LibreOffice shows.
"
Class {
	#name : 'SFSyntax',
	#superclass : 'Object',
	#classInstVars : [
		'default'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFSyntax class >> calc [
	"What LibreOffice shows: `=SUM(A1:B2,1)`, with `$Sales.A1`."

	^ SFCalcSyntax default
]

{ #category : 'accessing' }
SFSyntax class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'instance creation' }
SFSyntax class >> excel [
	"What a person types in Excel: `=SUM(A1:B2,1)`."

	^ SFExcelSyntax default
]

{ #category : 'instance creation' }
SFSyntax class >> excelFile [
	"What a file of Excel holds."

	^ SFExcelFileSyntax default
]

{ #category : 'instance creation' }
SFSyntax class >> excelR1C1 [
	"The same with references such as `R[-1]C`."

	^ SFExcelR1C1Syntax default
]

{ #category : 'instance creation' }
SFSyntax class >> openFormula [
	"What a file of OpenDocument holds: `of:=SUM([.A1:.B2];1)`."

	^ SFOpenFormulaSyntax default
]

{ #category : 'accessing' }
SFSyntax >> acceptsErrorText: aString [
	"Whether the text of an error value, which another syntax may have read, is one here."

	^ aString first ~~ $[ and: [ SFError known keys anySatisfy: [ :code | aString endsWith: code ] ]
]

{ #category : 'accessing' }
SFSyntax >> argumentSeparator [

	^ $,
]

{ #category : 'parsing' }
SFSyntax >> callOf: aString arguments: arguments separatorSpaces: spaces [

	| name |
	name := self functionNamed: aString argumentCount: arguments size.
	(arguments size = 1 and: [ name = 'SINGLE' ]) ifTrue: [ ^ SFUnaryNode operator: $@ operand: arguments first ].
	(arguments size = 1 and: [ name = 'ANCHORARRAY' ]) ifTrue: [ ^ SFUnaryNode operator: $# operand: arguments first ].
	^ SFCallNode
		  name: name
		  written: aString
		  arguments: arguments
		  separatorSpaces: spaces
]

{ #category : 'accessing' }
SFSyntax >> columnSeparator [
	"What is between two values in a row of an array."

	^ $,
]

{ #category : 'functions' }
SFSyntax >> functionForOperator: aCharacter [
	"The function that stands for the operators `@` and `#`, or nil when they are written."

	^ nil
]

{ #category : 'functions' }
SFSyntax >> functionNamed: aString argumentCount: anInteger [
	"The name that this library has for a function that was written so."

	^ self withoutPrefix: aString asUppercase
]

{ #category : 'functions' }
SFSyntax >> hasFunctionsOfExcel [
	"Whether a formula in this syntax can call only what Excel has."

	^ false
]

{ #category : 'functions' }
SFSyntax >> hasPrefix: aString [
	"Whether a function has a prefix of this syntax."

	^ false
]

{ #category : 'accessing' }
SFSyntax >> hasWordOperators [
	"Whether AND and OR can stand between two values."

	^ false
]

{ #category : 'functions' }
SFSyntax >> nameOfFunction: aString [
	"How this syntax writes the name of a function."

	^ aString
]

{ #category : 'parsing' }
SFSyntax >> nameOn: aPrefix name: aString [

	(aString beginsWith: '_xlop.') ifTrue: [ ^ SFTableNode optionalVariable: (aString allButFirst: 6) ].
	^ SFNameNode sheets: aPrefix name: ((aString beginsWith: '_xlpm.')
			   ifTrue: [ aString allButFirst: 6 ]
			   ifFalse: [ aString ])
]

{ #category : 'functions' }
SFSyntax >> nodeOf: aFormula [
	"The tree to write. A formula that comes from LibreOffice may call a function that Excel has under another name only."

	^ (self hasFunctionsOfExcel and: [ aFormula syntax hasFunctionsOfExcel not ])
		  ifTrue: [ aFormula node rewrittenBy: [ :node | node forExcel ] ]
		  ifFalse: [ aFormula node ]
]

{ #category : 'accessing' }
SFSyntax >> optionalVariablePrefix [
	"What is before a parameter that may stay without a value, or nil when it is written between brackets."

	^ nil
]

{ #category : 'accessing' }
SFSyntax >> parserClass [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
SFSyntax >> prefix [
	"What a formula begins with."

	^ '='
]

{ #category : 'printing' }
SFSyntax >> printOn: aStream [

	aStream << self class name
]

{ #category : 'writing' }
SFSyntax >> quote: aString [

	^ String streamContents: [ :stream |
			  stream nextPut: $'.
			  aString do: [ :character |
					  stream nextPut: character.
					  character == $' ifTrue: [ stream nextPut: $' ] ].
			  stream nextPut: $' ]
]

{ #category : 'accessing' }
SFSyntax >> rowSeparator [

	^ $;
]

{ #category : 'accessing' }
SFSyntax >> textOfLogical: aBoolean [

	^ aBoolean
		  ifTrue: [ 'TRUE' ]
		  ifFalse: [ 'FALSE' ]
]

{ #category : 'writing' }
SFSyntax >> textOfNameSheets: aPrefix [
	"The sheet before a name."

	^ self textOfSheets: aPrefix
]

{ #category : 'accessing' }
SFSyntax >> textOfOperator: anOperator [

	^ anOperator symbol
]

{ #category : 'writing' }
SFSyntax >> textOfSheets: aPrefix [
	"The sheets as they are before a reference or a name."

	^ self subclassResponsibility
]

{ #category : 'writing' }
SFSyntax >> textOfTable: aTableNode [

	^ aTableNode textWithSeparator: self argumentSeparator
]

{ #category : 'accessing' }
SFSyntax >> unionNeedsParentheses [

	^ false
]

{ #category : 'accessing' }
SFSyntax >> variablePrefix [
	"What is before the name of a variable of LET or LAMBDA."

	^ ''
]

{ #category : 'functions' }
SFSyntax >> withoutPrefix: aString [

	(aString beginsWith: '_XL') ifFalse: [ ^ aString ].
	(aString beginsWith: '_XLFN._XLWS.') ifTrue: [ ^ aString allButFirst: 12 ].
	#( '_XLFN.' '_XLWS.' '_XLPM.' '_XLUDF.' '_XLETA.' )
		detect: [ :each | aString beginsWith: each ]
		ifFound: [ :each | ^ aString allButFirst: each size ].
	^ aString
]

{ #category : 'writing' }
SFSyntax >> writeArea: aNode on: aWriter [

	^ self subclassResponsibility
]

{ #category : 'functions' }
SFSyntax >> writtenNameOf: aCallNode [
	"Keep what was written when it is a name of this syntax."

	| written name |
	written := aCallNode written.
	name := self nameOfFunction: aCallNode name.
	^ ((written sameAs: name) or: [ (self hasPrefix: written) and: [ (self functionNamed: written argumentCount: aCallNode arguments size) = aCallNode name ] ])
		  ifTrue: [ written ]
		  ifFalse: [ name ]
]
