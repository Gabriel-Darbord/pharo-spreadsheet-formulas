"
I am the superclass of the values that a formula can have and that Pharo has no class for: errors, arrays, references and functions.

The other values are plain Pharo objects:

- a number is a `Float`, because spreadsheets have no other numbers;
- a text is a `String`;
- a logical value is `true` or `false`;
- the content of an empty cell is `nil`.

All of them answer to the messages whose selectors begin with `sf`. For instance, each value knows how it becomes a number:

	'12' sfNumberIn: SFEvaluation new. ""12.0""
	true sfNumberIn: SFEvaluation new. ""1.0""
"
Class {
	#name : 'SFValue',
	#superclass : 'Object',
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'converting' }
SFValue >> sfAtRow: row column: column [
	"The value for one place of a computation with arrays."

	^ self
]

{ #category : 'converting' }
SFValue >> sfCellValueWith: someConventions [

	^ self
]

{ #category : 'converting' }
SFValue >> sfLogicalIn: anEvaluation [

	^ (self sfScalarIn: anEvaluation) sfLogicalIn: anEvaluation
]

{ #category : 'converting' }
SFValue >> sfNormalized [
	"The form in which cells and arrays hold me."

	^ self
]

{ #category : 'converting' }
SFValue >> sfNumberIn: anEvaluation [

	^ (self sfScalarIn: anEvaluation) sfNumberIn: anEvaluation
]

{ #category : 'converting' }
SFValue >> sfOperandIn: anEvaluation [
	"What an operator computes with: a single value, or an array when the formula computes with arrays."

	^ self
]

{ #category : 'converting' }
SFValue >> sfScalarIn: anEvaluation [
	"The single value that I am where a function wants one."

	^ self
]

{ #category : 'converting' }
SFValue >> sfTextIn: anEvaluation [

	^ (self sfScalarIn: anEvaluation) sfTextIn: anEvaluation
]

{ #category : 'converting' }
SFValue >> sfType [
	"What I am, as a symbol: #number, #text, #logical, #empty, #error, #array, #reference or #function."

	^ self subclassResponsibility
]
