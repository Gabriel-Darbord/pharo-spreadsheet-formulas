"
I am an operator with two operands. My `level` says which operator takes its operands first, and my `selector` is the message that computes me.

	(SFOperator for: '*') level > (SFOperator for: '+') level

The operators that make references have the highest levels: the range `:`, the intersection (a space) and the union (a comma).
"
Class {
	#name : 'SFOperator',
	#superclass : 'Object',
	#instVars : [
		'symbol',
		'level',
		'selector'
	],
	#classVars : [
		'All'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
SFOperator class >> all [
	"The operators by their symbol, which is the one that Excel writes. AND and OR between two values are known to LibreOffice only."

	^ All ifNil: [
		  All := Dictionary new.
		  #( 'AND' 0 #is:and: 'OR' 0 #is:or: '=' 1 #is:equalTo: '<>' 1 #is:differentFrom: '<' 1 #is:lessThan: '<=' 1 #is:atMost:
		     '>' 1 #is:greaterThan: '>=' 1 #is:atLeast: '&' 2 #join:with: '+' 3 #add:to: '-' 3 #from:subtract: '*' 4 #multiply:by:
		     '/' 4 #divide:by: '^' 5 #raise:to: ',' 7 #uniteReference:with: ' ' 8 #intersectReference:with: ':' 9 #spanReference:to: )
			  groupsOf: 3
			  atATimeDo: [ :group | All at: group first put: (self new setSymbol: group first level: group second selector: group third) ].
		  All ]
]

{ #category : 'instance creation' }
SFOperator class >> for: aString [

	^ self all at: aString
]

{ #category : 'class initialization' }
SFOperator class >> reset [

	<script>
	All := nil
]

{ #category : 'testing' }
SFOperator >> isAdditive [

	^ level = 3
]

{ #category : 'testing' }
SFOperator >> isArithmetic [

	^ level between: 3 and: 5
]

{ #category : 'testing' }
SFOperator >> isWord [
	"Whether I am AND or OR."

	^ level = 0
]

{ #category : 'accessing' }
SFOperator >> level [

	^ level
]

{ #category : 'testing' }
SFOperator >> makesReferences [

	^ level >= 7
]

{ #category : 'printing' }
SFOperator >> printOn: aStream [

	aStream nextPutAll: symbol
]

{ #category : 'accessing' }
SFOperator >> selector [
	"The message that computes me. An evaluation understands it."

	^ selector
]

{ #category : 'initialization' }
SFOperator >> setSymbol: aString level: anInteger selector: aSymbol [

	symbol := aString.
	level := anInteger.
	selector := aSymbol
]

{ #category : 'accessing' }
SFOperator >> symbol [

	^ symbol
]
