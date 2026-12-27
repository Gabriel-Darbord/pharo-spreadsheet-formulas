"
I am a part of a formula that was read. A formula is a tree of my subclasses.

I know how to compute my value (`valueIn:`), how to write myself (`writeOn:`), and which references I have (`allNodesDo:`). I keep the space that was written before me, so that a formula is written back as it was.

	(SFFormula fromString: '=1+ 2') node ""an SFBinaryNode""

Nobody changes me after the reading. What changes a formula, such as a move, makes a new tree with `rewrittenBy:`.
"
Class {
	#name : 'SFNode',
	#superclass : 'Object',
	#instVars : [
		'space'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'enumerating' }
SFNode >> allNodesDo: aBlock [
	"Give me and all the nodes below me."

	aBlock value: self.
	self children do: [ :child | child allNodesDo: aBlock ]
]

{ #category : 'enumerating' }
SFNode >> areasIn: anEvaluation isNeeded: aBoolean do: aBlock [
	"Give each area that I refer to by its address, and whether my value surely needs the values there."

	self children do: [ :child | child areasIn: anEvaluation isNeeded: aBoolean do: aBlock ]
]

{ #category : 'testing' }
SFNode >> canBeReference [
	"Whether my value may be a reference, so that a space after me may be an operator."

	^ false
]

{ #category : 'accessing' }
SFNode >> children [

	^ #(  )
]

{ #category : 'copying' }
SFNode >> forExcel [
	"The same with a function that Excel has."

	^ self
]

{ #category : 'testing' }
SFNode >> hasOpenUnion [
	"Whether I am a union that is not between parentheses."

	^ false
]

{ #category : 'testing' }
SFNode >> isCallable [
	"Whether parentheses after me call my value."

	^ false
]

{ #category : 'testing' }
SFNode >> isMissing [

	^ false
]

{ #category : 'testing' }
SFNode >> isOptionalVariable [
	"Whether I am written between brackets, as a parameter that may stay without a value."

	^ false
]

{ #category : 'testing' }
SFNode >> isSubtotal [
	"Whether I call SUBTOTAL or AGGREGATE, which leave out the cells of each other."

	^ false
]

{ #category : 'dependencies' }
SFNode >> isVolatileIn: anEvaluation [
	"Whether my value may be another one although no cell changed."

	^ self children anySatisfy: [ :child | child isVolatileIn: anEvaluation ]
]

{ #category : 'dependencies' }
SFNode >> mayAnswerArrayIn: anEvaluation [
	"Whether my value may have more than one cell. It is no error to say yes for a single value: the cell is only computed earlier."

	^ self children anySatisfy: [ :child | child mayAnswerArrayIn: anEvaluation ]
]

{ #category : 'copying' }
SFNode >> movedBy: aReferenceMove row: row column: column [
	"The node after the cells that it refers to moved. The row and the column are those of the formula."

	^ self
]

{ #category : 'printing' }
SFNode >> printOn: aStream [

	aStream
		<< self class name;
		nextPut: $(.
	aStream << (SFWriter
		 textOf: self
		 syntax: SFSyntax excelR1C1
		 row: 1
		 column: 1).
	aStream nextPut: $)
]

{ #category : 'copying' }
SFNode >> rebasedByRows: rowCount columns: columnCount [
	"The node that means the same after the formula moved so far."

	^ self
]

{ #category : 'copying' }
SFNode >> rewrittenBy: aBlock [
	"A tree where the block may have replaced nodes. The block gets each node, whose children are done, and answers that node or another."

	^ aBlock value: self
]

{ #category : 'evaluating' }
SFNode >> rootValueIn: anEvaluation [
	"My value when I am the whole formula."

	^ self valueIn: anEvaluation
]

{ #category : 'accessing' }
SFNode >> space [
	"The blank characters that were written before me."

	^ space ifNil: [ '' ]
]

{ #category : 'accessing' }
SFNode >> space: aString [

	space := aString
]

{ #category : 'evaluating' }
SFNode >> valueIn: anEvaluation [
	"My value: a number, a text, a logical value, nil, or an SFValue. A reference stays one."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
SFNode >> variableName [
	"The name when I can be a parameter of LET or LAMBDA, or nil."

	^ nil
]

{ #category : 'writing' }
SFNode >> writeOn: aWriter [

	^ self subclassResponsibility
]
