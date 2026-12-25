"
I hold the functions that decide: IF, AND, SWITCH, IFERROR.

	SFLibrary default at: 'IF'
"
Class {
	#name : 'SFLogicFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFLogicFunctions class >> category [

	^ 'Logic'
]

{ #category : 'functions' }
SFLogicFunctions >> and: values [
	"TRUE when all the values are TRUE."

	<formula: 'AND(values:raw...)'>
	^ (self logicalsOf: values) allSatisfy: [ :each | each ]
]

{ #category : 'functions' }
SFLogicFunctions >> answerFalse [
	"The logical value FALSE."

	<formula: 'FALSE()'>
	^ false
]

{ #category : 'functions' }
SFLogicFunctions >> answerTrue [
	"The logical value TRUE."

	<formula: 'TRUE()'>
	^ true
]

{ #category : 'private' }
SFLogicFunctions >> arrayConditions: conditions values: values [

	| result |
	result := SFError notAvailable.
	conditions size to: 1 by: -1 do: [ :index |
			result := self
				          mapAll: {
						          (self branchOperand: (conditions at: index)).
						          (self branchOperand: (values at: index)).
						          result }
				          do: [ :test :one :other |
						          (test sfLogicalIn: evaluation)
							          ifTrue: [ one ]
							          ifFalse: [ other ] ] ].
	^ result
]

{ #category : 'functions' }
SFLogicFunctions >> branch: anArgument [
	"The value of a branch of IF. An empty one is zero."

	^ anArgument isMissing
		  ifTrue: [ 0.0 ]
		  ifFalse: [ anArgument value ]
]

{ #category : 'functions' }
SFLogicFunctions >> branchOperand: anArgument [

	^ anArgument isMissing
		  ifTrue: [ 0.0 ]
		  ifFalse: [ anArgument operand ]
]

{ #category : 'functions' }
SFLogicFunctions >> conditions: conditions values: values [
	"The value after the first condition that is TRUE."

	<formula: 'IFS(condition:lazy..., value:lazy...)'>
	conditions with: values do: [ :condition :value |
			| test |
			test := self branchOperand: condition.
			test sfType == #array ifTrue: [ ^ self arrayConditions: conditions values: values ].
			(test sfLogicalIn: evaluation) ifTrue: [ ^ self branch: value ] ].
	^ self failNotAvailable
]

{ #category : 'functions' }
SFLogicFunctions >> if: condition then: first else: second [
	"The second argument when the condition is TRUE, and the third one when it is not. Only that argument is computed."

	<formula: 'IF(condition:operand, then:lazy?, else:lazy?)'>
	condition sfType == #array ifFalse: [
			^ (condition sfLogicalIn: evaluation)
				  ifTrue: [ first ifNil: [ true ] ifNotNil: [ self branch: first ] ]
				  ifFalse: [ second ifNil: [ false ] ifNotNil: [ self branch: second ] ] ].
	^ self
		  mapAll: {
				  condition.
				  (first ifNil: [ true ] ifNotNil: [ self branchOperand: first ]).
				  (second ifNil: [ self conventions valueOfMissingElse ] ifNotNil: [ self branchOperand: second ]) }
		  do: [ :test :one :other |
				  (test sfLogicalIn: evaluation)
					  ifTrue: [ one ]
					  ifFalse: [ other ] ]
]

{ #category : 'functions' }
SFLogicFunctions >> ifError: value else: other [
	"The value, or the second argument when the value is an error."

	<formula: 'IFERROR(value:lazy, other:lazy)'>
	^ self replace: value by: other when: [ :each | each sfType == #error ]
]

{ #category : 'functions' }
SFLogicFunctions >> ifNotAvailable: value else: other [
	"The value, or the second argument when the value is #N/A."

	<formula: 'IFNA(value:lazy, other:lazy)'>
	^ self replace: value by: other when: [ :each | each = SFError notAvailable ]
]

{ #category : 'private' }
SFLogicFunctions >> isNumberAsText: aValue [

	^ aValue sfType == #text and: [ (self conventions logicalFromText: aValue) isNil and: [ (self conventions numberFromText: aValue) isNotNil ] ]
]

{ #category : 'private' }
SFLogicFunctions >> logicalsAmong: values refusingTexts: aBoolean [

	| logicals |
	logicals := OrderedCollection new.
	values valuesDo: [ :each |
			each sfType == #error ifTrue: [ (values errorFor: self conventions) signal ].
			each sfType == #text
				ifFalse: [ logicals add: (each sfLogicalIn: evaluation) ]
				ifTrue: [ aBoolean ifTrue: [ self failValue: 'the function takes no text here' ] ] ].
	^ logicals
]

{ #category : 'private' }
SFLogicFunctions >> logicalsIn: aValue [
	"In cells, texts do not count. A text in the formula must be TRUE or FALSE, but the text of a number does not count either."

	| type refusesTexts |
	type := aValue sfType.
	refusesTexts := self conventions convertsTextsInLists not.
	type == #reference ifTrue: [ ^ self logicalsAmong: aValue refusingTexts: false ].
	type == #array ifTrue: [ ^ self logicalsAmong: aValue refusingTexts: refusesTexts ].
	type == #text ifFalse: [ ^ { (aValue sfLogicalIn: evaluation) } ].
	refusesTexts ifTrue: [ ^ self failValue: 'the function takes no text here' ].
	^ (self isNumberAsText: aValue)
		  ifTrue: [ #(  ) ]
		  ifFalse: [ { (aValue sfLogicalIn: evaluation) } ]
]

{ #category : 'private' }
SFLogicFunctions >> logicalsOf: values [
	"The logical values among the arguments."

	| logicals |
	self stopAtErrorsOf: values.
	logicals := OrderedCollection new.
	(self conventions convertAll: values with: [ :value | self logicalsIn: value ]) do: [ :each | logicals addAll: each ].
	logicals isEmpty ifTrue: [ self failValue: 'there is no logical value' ].
	^ logicals
]

{ #category : 'functions' }
SFLogicFunctions >> not: value [
	"The opposite of a logical value."

	<formula: 'NOT(value:logical)'>
	^ value not
]

{ #category : 'functions' }
SFLogicFunctions >> or: values [
	"TRUE when at least one of the values is TRUE."

	<formula: 'OR(values:raw...)'>
	^ (self logicalsOf: values) anySatisfy: [ :each | each ]
]

{ #category : 'functions' }
SFLogicFunctions >> replace: value by: other when: aBlock [

	| found |
	found := self protected: [ self branchOperand: value ].
	found sfType == #array ifTrue: [
			(found contents anySatisfy: aBlock) ifFalse: [ ^ found ].
			^ self
				  mapAll: {
						  found.
						  (self branchOperand: other) }
				  do: [ :one :two |
						  (aBlock value: one)
							  ifTrue: [ two ]
							  ifFalse: [ one ] ] ].
	(aBlock value: found) ifTrue: [ ^ self branch: other ].
	^ (self conventions keepsReferences and: [ value isMissing not ])
		  ifTrue: [ value value ]
		  ifFalse: [ found ]
]

{ #category : 'functions' }
SFLogicFunctions >> switch: expression cases: arguments [
	"The value that follows the first case that is equal to the expression. A last argument alone is for all others."

	<formula: 'SWITCH(expression:operand, cases:lazy...)'>
	arguments size < 2 ifTrue: [ self failValue: 'SWITCH needs a case and its value' ].
	expression sfType == #array ifTrue: [ ^ self mapAll: { expression } do: [ :each | self switch: each cases: arguments ] ].
	expression sfType == #error ifTrue: [ ^ expression ].
	1 to: arguments size - 1 by: 2 do: [ :index |
			| case |
			case := self branchOperand: (arguments at: index).
			case sfType == #error ifTrue: [ ^ case ].
			(self conventions is: expression equalTo: (case sfScalarIn: evaluation)) ifTrue: [ ^ self branch: (arguments at: index + 1) ] ].
	^ arguments size odd
		  ifTrue: [ self branch: arguments last ]
		  ifFalse: [ self failNotAvailable ]
]

{ #category : 'functions' }
SFLogicFunctions >> xor: values [
	"TRUE when an odd number of the values are TRUE."

	<formula: 'XOR(values:raw...)'>
	^ ((self logicalsOf: values) count: [ :each | each ]) odd
]
