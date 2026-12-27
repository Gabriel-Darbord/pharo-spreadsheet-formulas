"
I write a formula in one syntax, as it reads in one cell.

	(SFFormula fromString: '=A1') textIn: SFSyntax excel row: 2 column: 2 ""'=B2'""
"
Class {
	#name : 'SFWriter',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'syntax',
		'baseRow',
		'baseColumn',
		'variables'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'writing' }
SFWriter class >> textOf: aNode syntax: aSyntax row: row column: column [
	"The text of the tree in a formula of this cell, without the equal sign."

	^ String streamContents: [ :stream |
		  (self new setStream: stream syntax: aSyntax row: row column: column) writeNode: aNode ]
]

{ #category : 'accessing' }
SFWriter >> baseColumn [

	^ baseColumn
]

{ #category : 'accessing' }
SFWriter >> baseRow [

	^ baseRow
]

{ #category : 'private' }
SFWriter >> isVariable: aString [

	^ variables anySatisfy: [ :name | name sameAs: aString ]
]

{ #category : 'private' }
SFWriter >> isVariableCall: aNode [
	"Whether the call is one of a variable. A function of the library has the same name first."

	^ (self isVariable: aNode variableName) and: [
		  (aNode written beginsWith: '_xlpm.') or: [ (SFLibrary default includes: aNode name) not ] ]
]

{ #category : 'initialization' }
SFWriter >> setStream: aStream syntax: aSyntax row: row column: column [

	stream := aStream.
	syntax := aSyntax.
	baseRow := row.
	baseColumn := column.
	variables := #(  )
]

{ #category : 'private' }
SFWriter >> textOfLiteral: aNode [

	| value type |
	value := aNode value.
	type := value sfType.
	type == #logical ifTrue: [
			^ (aNode text isNotNil and: [ aNode text sameAs: (syntax textOfLogical: value) ])
				  ifTrue: [ aNode text ]
				  ifFalse: [ syntax textOfLogical: value ] ].
	type == #error ifTrue: [
			^ (aNode text isNotNil and: [ syntax acceptsErrorText: aNode text ])
				  ifTrue: [ aNode text ]
				  ifFalse: [ value code ] ].
	aNode text ifNotNil: [ :text | ^ text ].
	type == #text ifTrue: [ ^ String streamContents: [ :output | output << '"' << (value copyReplaceAll: '"' with: '""') << '"' ] ].
	^ value ifNil: [ '' ] ifNotNil: [ self textOfNumber: value asFloat ]
]

{ #category : 'private' }
SFWriter >> textOfNumber: aFloat [
	"Fifteen digits when they are enough to read the same number again, else seventeen."

	| decimal |
	decimal := SFDecimal fromFloat: aFloat.
	^ decimal asFloat = aFloat
		  ifTrue: [ decimal generalString ]
		  ifFalse: [ (SFDecimal fromFloat: aFloat digits: 17) generalString ]
]

{ #category : 'writing' }
SFWriter >> write: aString [

	stream nextPutAll: aString
]

{ #category : 'writing' }
SFWriter >> writeArea: aNode [

	self write: aNode space.
	syntax writeArea: aNode on: self
]

{ #category : 'private' }
SFWriter >> writeArguments: aCollection separatorSpaces: spaces [

	self write: '('.
	aCollection isEmpty ifTrue: [ self write: (spaces at: 1 ifAbsent: [ '' ]) ].
	aCollection withIndexDo: [ :node :index |
			index > 1 ifTrue: [ stream nextPut: syntax argumentSeparator ].
			(syntax unionNeedsParentheses and: [ node hasOpenUnion ])
				ifTrue: [
						self
							write: '(';
							writeNode: node;
							write: ')' ]
				ifFalse: [ self writeNode: node ].
			self write: (spaces at: index ifAbsent: [ '' ]) ].
	self write: ')'
]

{ #category : 'writing' }
SFWriter >> writeArray: aNode [

	| array |
	array := aNode array.
	self
		write: aNode space;
		write: '{'.
	1 to: array rows do: [ :row |
			row > 1 ifTrue: [ stream nextPut: syntax rowSeparator ].
			(array rowAt: row) do: [ :node | self writeNode: node ] separatedBy: [ stream nextPut: syntax columnSeparator ] ].
	self
		write: aNode closingSpace;
		write: '}'
]

{ #category : 'writing' }
SFWriter >> writeBinary: aNode [

	| operator |
	(aNode operator isWord and: [ syntax hasWordOperators not ]) ifTrue: [ ^ self writeWordOperator: aNode ].
	operator := syntax textOfOperator: aNode operator.
	self
		writeNode: aNode left;
		write: aNode space.
	(operator = ' ' and: [ aNode space isNotEmpty ]) ifFalse: [ self write: operator ].
	self writeNode: aNode right
]

{ #category : 'writing' }
SFWriter >> writeCall: aNode [

	| known |
	self
		write: aNode space;
		write: ((self isVariableCall: aNode)
				 ifTrue: [ syntax variablePrefix , aNode variableName ]
				 ifFalse: [ syntax writtenNameOf: aNode ]).
	known := variables.
	variables := known , aNode declaredVariables.
	self writeArguments: aNode arguments separatorSpaces: aNode separatorSpaces.
	variables := known
]

{ #category : 'writing' }
SFWriter >> writeInvocation: aNode [

	self writeNode: aNode function.
	self writeArguments: aNode arguments separatorSpaces: aNode separatorSpaces
]

{ #category : 'writing' }
SFWriter >> writeLiteral: aNode [

	self
		write: aNode space;
		write: (self textOfLiteral: aNode)
]

{ #category : 'writing' }
SFWriter >> writeName: aNode [

	self write: aNode space.
	aNode sheets ifNotNil: [ :sheets | self write: (syntax textOfNameSheets: sheets) ].
	(aNode sheets isNil and: [ self isVariable: aNode name ]) ifTrue: [ self write: syntax variablePrefix ].
	self write: aNode name
]

{ #category : 'writing' }
SFWriter >> writeNode: aNode [

	aNode writeOn: self
]

{ #category : 'writing' }
SFWriter >> writeParenthesis: aNode [

	self
		write: aNode space;
		write: '(';
		writeNode: aNode expression;
		write: aNode closingSpace;
		write: ')'
]

{ #category : 'writing' }
SFWriter >> writeTable: aNode [

	self write: aNode space.
	(syntax optionalVariablePrefix isNotNil and: [ self isVariable: aNode variableName ]) ifTrue: [
			^ self
				  write: syntax optionalVariablePrefix;
				  write: aNode variableName ].
	aNode table ifNotNil: [ :table | self write: table ].
	self write: (syntax textOfTable: aNode)
]

{ #category : 'writing' }
SFWriter >> writeUnary: aNode [

	| sign |
	sign := aNode operator asString.
	(syntax functionForOperator: aNode operator) ifNotNil: [ :function |
			^ self
				  write: aNode space;
				  write: function;
				  write: '(';
				  writeNode: aNode operand;
				  write: ')' ].
	aNode isPostfix ifTrue: [
			^ self
				  writeNode: aNode operand;
				  write: aNode space;
				  write: sign ].
	self
		write: aNode space;
		write: sign;
		writeNode: aNode operand
]

{ #category : 'writing' }
SFWriter >> writeWordOperator: aNode [
	"Write `a AND b` as the call `AND(a,b)`."

	self
		write: aNode operator symbol;
		write: '(';
		writeNode: aNode left.
	stream nextPut: syntax argumentSeparator.
	self
		writeNode: aNode right;
		write: ')'
]
