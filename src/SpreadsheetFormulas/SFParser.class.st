"
I read the text of a formula and answer its tree. My subclasses read the references, which differ from one syntax to another.

	SFSyntax excel parserClass new parse: '=A1+1' syntax: SFSyntax excel row: 1 column: 1

I descend from the operators that bind the least to those that bind the most. As in every spreadsheet, a minus sign binds more than `^`, so that `=-2^2` is 4.
"
Class {
	#name : 'SFParser',
	#superclass : 'Object',
	#instVars : [
		'syntax',
		'text',
		'position',
		'baseRow',
		'baseColumn',
		'isUnionAllowed'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'addresses' }
SFParser >> addressForRow: row isRelative: isRowRelative column: column isRelative: isColumnRelative [

	^ SFAddress
		  row: (isRowRelative
				   ifTrue: [ row - baseRow ]
				   ifFalse: [ row ])
		  isRelative: isRowRelative
		  column: (isColumnRelative
				   ifTrue: [ column - baseColumn ]
				   ifFalse: [ column ])
		  isRelative: isColumnRelative
]

{ #category : 'addresses' }
SFParser >> addressFrom: aString [
	"The address that `$A$1` means, or nil when the text is no address."

	| index size isColumnRelative isRowRelative column row start |
	index := 1.
	size := aString size.
	size < 2 ifTrue: [ ^ nil ].
	isColumnRelative := aString first ~~ $$.
	isColumnRelative ifFalse: [ index := 2 ].
	column := 0.
	start := index.
	[ index <= size and: [ (aString at: index) isLetter and: [ (aString at: index) codePoint < 128 ] ] ] whileTrue: [
			column := column * 26 + (aString at: index) asUppercase codePoint - 64.
			index := index + 1 ].
	(index = start or: [ index - start > 3 or: [ column > SFAddress lastColumn or: [ index > size ] ] ]) ifTrue: [ ^ nil ].
	isRowRelative := (aString at: index) ~~ $$.
	isRowRelative ifFalse: [ index := index + 1 ].
	row := self rowFrom: aString at: index.
	row ifNil: [ ^ nil ].
	^ self
		  addressForRow: row
		  isRelative: isRowRelative
		  column: column
		  isRelative: isColumnRelative
]

{ #category : 'calls' }
SFParser >> argument [

	| start next |
	start := position.
	self spaces.
	next := self peek.
	position := start.
	^ (next == $) or: [ next == syntax argumentSeparator ])
		  ifTrue: [ SFMissingNode new ]
		  ifFalse: [ self expression: 0 ]
]

{ #category : 'calls' }
SFParser >> argumentsWithSpaces: aCollection [
	"Read the arguments between parentheses. The collection gets the spaces before each separator and before the last parenthesis."

	| wasAllowed found isDone |
	self expect: $(.
	wasAllowed := isUnionAllowed.
	isUnionAllowed := false.
	found := OrderedCollection new.
	isDone := (self try: [
			           | space |
			           space := self spaces.
			           (self skip: $))
				           ifTrue: [ aCollection add: space ]
				           ifFalse: [ nil ] ]) isNotNil.
	[ isDone ] whileFalse: [
			found add: self argument.
			aCollection add: self spaces.
			isDone := self skip: $).
			isDone ifFalse: [ (self skip: syntax argumentSeparator) ifFalse: [ self fail: 'A separator or a parenthesis is missing' ] ] ].
	isUnionAllowed := wasAllowed.
	^ found asArray
]

{ #category : 'arrays' }
SFParser >> array [

	| rows row closing |
	self expect: ${.
	rows := OrderedCollection with: (row := OrderedCollection new).
	[
		row add: self arrayElement.
		closing := self spaces.
		self skip: $} ] whileFalse: [
			(self skip: syntax rowSeparator)
				ifTrue: [ rows add: (row := OrderedCollection new) ]
				ifFalse: [ self expect: syntax columnSeparator ] ].
	(rows allSatisfy: [ :each | each size = rows first size ]) ifFalse: [ self fail: 'The rows of the array have different sizes' ].
	^ SFArrayNode array: (SFArray withRows: rows) closingSpace: closing
]

{ #category : 'arrays' }
SFParser >> arrayElement [

	| space start sign node value |
	space := self spaces.
	start := position.
	sign := (self skip: $-)
		        ifTrue: [ -1 ]
		        ifFalse: [
				        (self skip: $+)
					        ifTrue: [ 1 ]
					        ifFalse: [ nil ] ].
	self spaces.
	node := self constant.
	value := node value.
	sign ifNotNil: [
			value sfType == #number ifFalse: [ self fail: 'Only a number has a sign' ].
			value := value * sign ].
	^ (SFLiteralNode value: value text: (value sfType == #logical ifFalse: [ text copyFrom: start to: position - 1 ])) space: space
]

{ #category : 'tables' }
SFParser >> bracketed [
	"Go over brackets and what is between them. Answer the text between them. A quote takes the meaning from the character after it."

	| start depth |
	start := position + 1.
	depth := 0.
	[
		| next |
		next := self peek ifNil: [ self fail: '] is missing' ].
		position := position + 1.
		next == $' ifTrue: [ position := position + 1 ].
		next == $[ ifTrue: [ depth := depth + 1 ].
		next == $] ifTrue: [ depth := depth - 1 ].
		depth = 0 ] whileFalse.
	^ text copyFrom: start to: position - 2
]

{ #category : 'calls' }
SFParser >> callOf: aString [

	| spaces arguments |
	spaces := OrderedCollection new.
	arguments := self argumentsWithSpaces: spaces.
	^ syntax callOf: aString arguments: arguments separatorSpaces: spaces asArray
]

{ #category : 'arrays' }
SFParser >> constant [
	"Read a value that needs no computation."

	| next |
	next := self peek ifNil: [ self fail: 'A value is missing' ].
	next == $" ifTrue: [ ^ self textLiteral ].
	next == $# ifTrue: [ ^ self errorLiteral ].
	next isLetter ifTrue: [ ^ self logicalElement ].
	^ self number
]

{ #category : 'operands' }
SFParser >> digits [

	| start |
	start := position.
	[ position <= text size and: [ (text at: position) isDigit ] ] whileTrue: [ position := position + 1 ].
	^ text copyFrom: start to: position - 1
]

{ #category : 'operands' }
SFParser >> errorCode [
	"The code of the error value that comes now, or nil."

	^ SFError known keys detect: [ :code | self isAt: code ] ifNone: [ nil ]
]

{ #category : 'operands' }
SFParser >> errorLiteral [

	| code |
	code := self errorCode ifNil: [ self fail: 'This is no error value' ].
	position := position + code size.
	^ SFLiteralNode value: (SFError fromString: code) text: code
]

{ #category : 'scanning' }
SFParser >> expect: aCharacter [

	(self skip: aCharacter) ifFalse: [ self fail: aCharacter asString , ' is missing' ]
]

{ #category : 'operands' }
SFParser >> exponent [

	^ (self try: [
			   (self skip: $E) | (self skip: $e)
				   ifFalse: [ nil ]
				   ifTrue: [
						   | isNegative written |
						   isNegative := self skip: $-.
						   isNegative ifFalse: [ self skip: $+ ].
						   written := self digits.
						   written isEmpty
							   ifTrue: [ nil ]
							   ifFalse: [
									   isNegative
										   ifTrue: [ written asInteger negated ]
										   ifFalse: [ written asInteger ] ] ] ]) ifNil: [ 0 ]
]

{ #category : 'operators' }
SFParser >> expression: minimumLevel [
	"Read operands and the operators between them that have at least this level."

	| node start space operator |
	node := self signed.
	[
		start := position.
		space := self spaces.
		operator := self operatorFrom: minimumLevel.
		operator isNil ] whileFalse: [
		node := (SFBinaryNode operator: operator left: node right: (self expression: operator level + 1)) space: space ].
	position := start.
	^ node
]

{ #category : 'scanning' }
SFParser >> fail: aString [

	^ SFSyntaxError new
		  formula: text;
		  position: position;
		  signal: aString
]

{ #category : 'calls' }
SFParser >> invocationOf: aNode [

	| spaces arguments |
	spaces := OrderedCollection new.
	arguments := self argumentsWithSpaces: spaces.
	^ SFInvocationNode function: aNode arguments: arguments separatorSpaces: spaces asArray
]

{ #category : 'scanning' }
SFParser >> isAt: aString [
	"Whether this text comes now."

	position + aString size - 1 > text size ifTrue: [ ^ false ].
	1 to: aString size do: [ :index | (text at: position + index - 1) == (aString at: index) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'scanning' }
SFParser >> isBlank: aCharacter [

	^ aCharacter isSeparator or: [ aCharacter codePoint = 160 ]
]

{ #category : 'operators' }
SFParser >> isPrefix: aCharacter [

	^ aCharacter == $- or: [ aCharacter == $+ ]
]

{ #category : 'scanning' }
SFParser >> isWordCharacter: aCharacter [
	"Whether names and addresses can have it."

	^ aCharacter isAlphaNumeric or: [ aCharacter codePoint > 160 or: [ '_.$\\?' includes: aCharacter ] ]
]

{ #category : 'arrays' }
SFParser >> logicalElement [

	| word |
	word := self word.
	(self skip: $() ifTrue: [ self expect: $) ].
	(word sameAs: 'TRUE') ifTrue: [ ^ SFLiteralNode value: true ].
	(word sameAs: 'FALSE') ifTrue: [ ^ SFLiteralNode value: false ].
	^ self fail: 'An array has only values'
]

{ #category : 'operands' }
SFParser >> named [
	"Read a reference, a name or a call."

	^ self subclassResponsibility
]

{ #category : 'operands' }
SFParser >> number [

	| start whole fraction exponent value |
	start := position.
	whole := self digits.
	fraction := (self skip: $.)
		            ifTrue: [ self digits ]
		            ifFalse: [ '' ].
	(whole isEmpty and: [ fraction isEmpty ]) ifTrue: [ self fail: 'This is no number' ].
	exponent := self exponent.
	value := exponent abs > 400
		         ifTrue: [ 0.0 ]
		         ifFalse: [ (SFDecimal negative: false digits: (whole , fraction) asInteger exponent: exponent - fraction size) asFloat ].
	(value isFinite and: [ exponent <= 400 ]) ifFalse: [ self fail: 'The number is too large' ].
	^ SFLiteralNode value: value text: (text copyFrom: start to: position - 1)
]

{ #category : 'operands' }
SFParser >> operand [

	| space node |
	space := self spaces.
	node := self primary space: space.
	[ self peek == $( and: [ node isCallable ] ] whileTrue: [ node := self invocationOf: node ].
	^ node
]

{ #category : 'operators' }
SFParser >> operatorFrom: minimumLevel [

	| symbol operator |
	symbol := self operatorSymbol ifNil: [ ^ nil ].
	operator := SFOperator for: symbol.
	operator level < minimumLevel ifTrue: [ ^ nil ].
	position := position + symbol size.
	^ operator
]

{ #category : 'operators' }
SFParser >> operatorSymbol [

	| next pair |
	next := self peek ifNil: [ ^ nil ].
	('=<>&+-*/^' includes: next) ifFalse: [ ^ syntax hasWordOperators ifTrue: [ self wordOperator ] ifFalse: [ nil ] ].
	position < text size ifTrue: [
			pair := text copyFrom: position to: position + 1.
			(#( '<>' '<=' '>=' ) includes: pair) ifTrue: [ ^ pair ] ].
	^ next asString
]

{ #category : 'operands' }
SFParser >> parenthesis [

	| wasAllowed expression closing |
	self expect: $(.
	wasAllowed := isUnionAllowed.
	isUnionAllowed := true.
	expression := self expression: 0.
	closing := self spaces.
	self expect: $).
	isUnionAllowed := wasAllowed.
	^ SFParenthesisNode expression: expression closingSpace: closing
]

{ #category : 'parsing' }
SFParser >> parse: aString syntax: aSyntax row: row column: column [
	"The tree of a formula that is in this cell, and the spaces after it, in an array."

	| node |
	syntax := aSyntax.
	text := aString.
	baseRow := row.
	baseColumn := column.
	position := 1.
	isUnionAllowed := true.
	self skipPrefix.
	node := self expression: 0.
	^ {
		  node.
		  self spacesAtEnd }
]

{ #category : 'scanning' }
SFParser >> peek [
	"The next character, or nil at the end."

	^ position <= text size
		  ifTrue: [ text at: position ]
		  ifFalse: [ nil ]
]

{ #category : 'operators' }
SFParser >> percentAfter: aNode [

	| node start space |
	node := aNode.
	[
		start := position.
		space := self spaces.
		self skip: $% ] whileTrue: [ node := (SFUnaryNode operator: $% operand: node) space: space ].
	position := start.
	^ node
]

{ #category : 'operands' }
SFParser >> primary [

	| next |
	next := self peek ifNil: [ self fail: 'A value is missing' ].
	next == $" ifTrue: [ ^ self textLiteral ].
	next == $( ifTrue: [ ^ self parenthesis ].
	next == ${ ifTrue: [ ^ self array ].
	next == $# ifTrue: [ ^ self errorLiteral ].
	(next isDigit or: [ next == $. ]) ifTrue: [ ^ self number ].
	^ self named
]

{ #category : 'scanning' }
SFParser >> quoted: aCharacter [
	"Read a text between two of these characters. A character that is doubled is part of the text."

	self expect: aCharacter.
	^ String streamContents: [ :stream |
			  [
				  | next |
				  next := self peek ifNil: [ self fail: aCharacter asString , ' is missing' ].
				  position := position + 1.
				  (next ~~ aCharacter or: [ self skip: aCharacter ]) and: [
						  stream nextPut: next.
						  true ] ] whileTrue ]
]

{ #category : 'operators' }
SFParser >> referenceOperatorAfter: aNode space: aString [
	"The operator that comes now, or nil."

	^ self subclassResponsibility
]

{ #category : 'operators' }
SFParser >> references: minimumLevel [
	"Read operands and the operators between them that make references."

	| node start space operator |
	node := self operand.
	[
		start := position.
		space := self spaces.
		operator := self referenceOperatorAfter: node space: space.
		operator isNotNil and: [ operator level >= minimumLevel ] ] whileTrue: [
		node := (SFBinaryNode operator: operator left: node right: (self references: operator level + 1)) space: space ].
	position := start.
	^ node
]

{ #category : 'addresses' }
SFParser >> rowFrom: aString at: start [
	"The number of a row that is the rest of the text, or nil."

	| row |
	(aString size - start between: 0 and: 6) ifFalse: [ ^ nil ].
	row := 0.
	start to: aString size do: [ :index |
			| digit |
			digit := aString at: index.
			digit isDigit ifFalse: [ ^ nil ].
			row := row * 10 + digit digitValue ].
	^ (row between: 1 and: SFAddress lastRow)
		  ifTrue: [ row ]
		  ifFalse: [ nil ]
]

{ #category : 'operators' }
SFParser >> signed [
	"A minus sign takes its operand before `^` does."

	| start space operator |
	start := position.
	space := self spaces.
	operator := self peek.
	(operator isNotNil and: [ self isPrefix: operator ]) ifTrue: [
			position := position + 1.
			^ (SFUnaryNode operator: operator operand: self signed) space: space ].
	position := start.
	^ self percentAfter: (self references: 7)
]

{ #category : 'scanning' }
SFParser >> skip: aCharacter [
	"Go over this character. Answer whether it was there."

	^ self peek == aCharacter
		  ifTrue: [
				  position := position + 1.
				  true ]
		  ifFalse: [ false ]
]

{ #category : 'private' }
SFParser >> skipPrefix [

	self skip: $=
]

{ #category : 'scanning' }
SFParser >> spaces [
	"Go over the blank characters and answer them."

	| start |
	start := position.
	[ position <= text size and: [ self isBlank: (text at: position) ] ] whileTrue: [ position := position + 1 ].
	^ start = position
		  ifTrue: [ '' ]
		  ifFalse: [ text copyFrom: start to: position - 1 ]
]

{ #category : 'private' }
SFParser >> spacesAtEnd [

	| found |
	found := self spaces.
	self peek ifNotNil: [ self fail: 'The formula should end' ].
	^ found
]

{ #category : 'tables' }
SFParser >> tableNamed: aString [

	| start content |
	start := position.
	content := self bracketed.
	^ SFTableNode table: aString content: content text: (text copyFrom: start to: position - 1)
]

{ #category : 'operands' }
SFParser >> textLiteral [

	| start value |
	start := position.
	value := self quoted: $".
	^ SFLiteralNode value: value text: (text copyFrom: start to: position - 1)
]

{ #category : 'scanning' }
SFParser >> try: aBlock [
	"The value of the block. When it is nil, go back to where I was."

	| start |
	start := position.
	^ aBlock value ifNil: [
			  position := start.
			  nil ]
]

{ #category : 'addresses' }
SFParser >> wholeColumnFrom: aString [
	"An address in the column that `$C` means, or nil."

	| isRelative letters column |
	aString isEmpty ifTrue: [ ^ nil ].
	isRelative := aString first ~~ $$.
	letters := isRelative
		           ifTrue: [ aString ]
		           ifFalse: [ aString allButFirst ].
	((letters size between: 1 and: 3) and: [ letters allSatisfy: [ :letter | letter isLetter and: [ letter codePoint < 128 ] ] ])
		ifFalse: [ ^ nil ].
	column := SFAddress columnOf: letters.
	^ column <= SFAddress lastColumn
		  ifTrue: [
				  self
					  addressForRow: 1
					  isRelative: false
					  column: column
					  isRelative: isRelative ]
		  ifFalse: [ nil ]
]

{ #category : 'addresses' }
SFParser >> wholeRowFrom: aString [
	"An address in the row that `$3` means, or nil."

	| isRelative row |
	aString isEmpty ifTrue: [ ^ nil ].
	isRelative := aString first ~~ $$.
	row := self rowFrom: aString at: (isRelative
			        ifTrue: [ 1 ]
			        ifFalse: [ 2 ]).
	^ row ifNotNil: [
			  self
				  addressForRow: row
				  isRelative: isRelative
				  column: 1
				  isRelative: false ]
]

{ #category : 'scanning' }
SFParser >> word [
	"Go over a name or an address and answer it. It may be empty."

	| start |
	start := position.
	[ position <= text size and: [ self isWordCharacter: (text at: position) ] ] whileTrue: [ position := position + 1 ].
	^ text copyFrom: start to: position - 1
]

{ #category : 'operators' }
SFParser >> wordOperator [
	"AND or OR between two values, or nil."

	| start word |
	start := position.
	word := self word.
	position := start.
	^ (#( 'AND' 'OR' ) includes: word)
		  ifTrue: [ word ]
		  ifFalse: [ nil ]
]
