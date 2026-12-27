"
I am a parameter of a function: a name, a type, and what to take when there is no argument.

	SFParameter fromString: 'type:number=0'

One value. An array computes the function once for each value:

- `number`, `integer` (cut towards zero), `text`, `logical`, `date` (a day, as a number);
- `value`: any value; an error stops the function;
- `any`: any value, errors included.

Many values:

- `numbers`: the numbers of areas and arrays, and what converts to a number among single values;
- `values`: all values that are not empty, errors included;
- `matrix`: an `SFArray` or an `SFArea`, unchanged; `numberMatrix`: an `SFArray` of numbers;
- `areas`: like `matrix`, or an `SFAreas` when the reference has several areas.

Something else:

- `reference`: a reference, whose cells are not read;
- `operand`: a value or an array, for a function that goes through the array itself;
- `raw`: whatever comes, a reference or an array included;
- `lazy`: an `SFArgument`, which is computed only when the function asks;
- `function`: an `SFLambda`.
"
Class {
	#name : 'SFParameter',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'converter',
		'isOptional',
		'default',
		'takesDefaultWhenEmpty',
		'isRepeated'
	],
	#classVars : [
		'Converters'
	],
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFParameter class >> converters [
	"The message that converts an argument, by type."

	^ Converters ifNil: [
			  Converters := Dictionary new.
			  #( #number #integer #text #logical #date #value #any #numbers #values #matrix #numberMatrix #areas #reference #function ) do: [ :type |
				  Converters at: type put: (type , 'From:in:') asSymbol ].
			  #( #raw #lazy #operand ) do: [ :type | Converters at: type put: #anyFrom:in: ].
			  Converters ]
]

{ #category : 'instance creation' }
SFParameter class >> fromString: aString [
	"Such as `number:number`, `type:number=0`, `text:text?`, `count:integer?=1` or `numbers:numbers...`."

	| colon rest parameter type |
	colon := aString indexOf: $:.
	rest := (aString allButFirst: colon) readStream.
	type := String streamContents: [ :stream |
		        [ rest atEnd not and: [ rest peek isLetter ] ] whileTrue: [ stream nextPut: rest next ] ].
	parameter := self new setName: (aString first: colon - 1) trimBoth type: type asSymbol.
	rest := rest upToEnd trimBoth.
	rest isEmpty ifTrue: [ ^ parameter ].
	rest = '...' ifTrue: [
			parameter beRepeated.
			^ parameter ].
	rest = '?' ifTrue: [
			parameter beOptional.
			^ parameter ].
	rest first == $?
		ifTrue: [ parameter defaultText: (rest allButFirst: 2) whenEmpty: true ]
		ifFalse: [ parameter defaultText: rest allButFirst whenEmpty: false ].
	^ parameter
]

{ #category : 'private - converting' }
SFParameter >> addNumbersOf: aValue to: numbers in: anEvaluation [
	"In areas and arrays only the numbers count. A single value is converted."

	| type_ logicals |
	aValue == SFArgument missing ifTrue: [ ^ numbers add: 0.0 ].
	type_ := aValue sfType.
	(type_ == #text and: [ anEvaluation conventions convertsTextsInLists not ]) ifTrue: [
		^ SFError value signal: 'the function takes no text here' ].
	(type_ == #reference or: [ type_ == #array ]) ifFalse: [ ^ numbers add: (self numberFrom: aValue in: anEvaluation) ].
	logicals := anEvaluation conventions logicalsAreNumbers.
	aValue valuesDo: [ :value |
			| valueType |
			valueType := value sfType.
			valueType == #number
				ifTrue: [ numbers add: value ]
				ifFalse: [
						valueType == #error ifTrue: [ (aValue errorFor: anEvaluation conventions) signal ].
						(logicals and: [ valueType == #logical ]) ifTrue: [
								numbers add: (value
										 ifTrue: [ 1.0 ]
										 ifFalse: [ 0.0 ]) ] ] ]
]

{ #category : 'private - converting' }
SFParameter >> addValuesOf: aValue to: values in: anEvaluation [

	| type_ |
	aValue == SFArgument missing ifTrue: [ ^ values add: nil ].
	type_ := aValue sfType.
	(type_ == #reference or: [ type_ == #array ])
		ifTrue: [ aValue valuesDo: [ :value | values add: value ] ]
		ifFalse: [ values add: aValue ]
]

{ #category : 'private - converting' }
SFParameter >> anyFrom: aValue in: anEvaluation [

	^ aValue
]

{ #category : 'private - converting' }
SFParameter >> areasFrom: aValue in: anEvaluation [
	"An array or a reference, like for a matrix, but the reference can have several areas."

	(aValue sfType == #reference and: [ aValue areas size > 1 ]) ifFalse: [ ^ self matrixFrom: aValue in: anEvaluation ].
	aValue demand.
	^ aValue
]

{ #category : 'initialization' }
SFParameter >> beOptional [
	"Without an argument, or with an empty one, the function gets nil."

	isOptional := true.
	takesDefaultWhenEmpty := true
]

{ #category : 'initialization' }
SFParameter >> beRepeated [

	isRepeated := true
]

{ #category : 'converting' }
SFParameter >> collect: someValues in: anEvaluation [
	"What the function gets for all my arguments, when I am repeated."

	| parts all |
	parts := anEvaluation conventions convertAll: someValues with: [ :value | self convert: value in: anEvaluation ].
	self isCollected ifFalse: [ ^ parts ].
	parts size = 1 ifTrue: [ ^ parts first ].
	all := OrderedCollection new.
	parts do: [ :each | all addAll: each ].
	^ all
]

{ #category : 'converting' }
SFParameter >> convert: aValue in: anEvaluation [
	"What the function gets. It fails with an error value when the value does not fit."

	aValue == SFArgument missing ifFalse: [ ^ self perform: converter with: aValue with: anEvaluation ].
	^ takesDefaultWhenEmpty
		  ifTrue: [ default ]
		  ifFalse: [ self perform: converter with: nil with: anEvaluation ]
]

{ #category : 'private - converting' }
SFParameter >> dateFrom: aValue in: anEvaluation [

	| day |
	day := (self numberFrom: aValue in: anEvaluation) floor.
	(anEvaluation conventions isValidDay: day) ifFalse: [ ^ SFError number signal: 'there is no such day' ].
	^ day
]

{ #category : 'accessing' }
SFParameter >> default [
	"What the function gets when there is no argument."

	^ default
]

{ #category : 'initialization' }
SFParameter >> defaultText: aString whenEmpty: aBoolean [

	isOptional := true.
	takesDefaultWhenEmpty := aBoolean.
	default := self valueFromText: aString
]

{ #category : 'private - converting' }
SFParameter >> functionFrom: aValue in: anEvaluation [

	| function |
	function := anEvaluation functionFrom: aValue.
	^ function sfType == #error
		  ifTrue: [ function signal ]
		  ifFalse: [ function ]
]

{ #category : 'private - converting' }
SFParameter >> integerFrom: aValue in: anEvaluation [

	^ (self numberFrom: aValue in: anEvaluation) truncated
]

{ #category : 'testing' }
SFParameter >> isCollected [
	"Whether the values of all my arguments go into one collection."

	^ type == #numbers or: [ type == #values ]
]

{ #category : 'testing' }
SFParameter >> isMatrix [

	^ #( #matrix #numberMatrix #areas #function ) includes: type
]

{ #category : 'testing' }
SFParameter >> isOptional [

	^ isOptional
]

{ #category : 'testing' }
SFParameter >> isRepeated [

	^ isRepeated
]

{ #category : 'testing' }
SFParameter >> isScalar [
	"Whether I want one value, so that an array computes the function once for each value."

	^ #( #number #integer #text #logical #date #value #any ) includes: type
]

{ #category : 'private - converting' }
SFParameter >> logicalFrom: aValue in: anEvaluation [

	^ aValue sfLogicalIn: anEvaluation
]

{ #category : 'private - converting' }
SFParameter >> matrixFrom: aValue in: anEvaluation [

	| type_ |
	type_ := aValue sfType.
	type_ == #array ifTrue: [ ^ aValue ].
	type_ == #reference ifTrue: [
			aValue areas size = 1 ifFalse: [ ^ SFError value signal: 'several areas are no array' ].
			aValue demand.
			^ aValue ].
	type_ == #error ifTrue: [ ^ aValue signal ].
	^ SFArray rows: 1 columns: 1 contents: { aValue }
]

{ #category : 'accessing' }
SFParameter >> name [

	^ name
]

{ #category : 'private - converting' }
SFParameter >> numberFrom: aValue in: anEvaluation [

	^ aValue sfType == #number
		  ifTrue: [ aValue asFloat ]
		  ifFalse: [ aValue sfNumberIn: anEvaluation ]
]

{ #category : 'private - converting' }
SFParameter >> numberMatrixFrom: aValue in: anEvaluation [

	| emptyIsZero |
	emptyIsZero := anEvaluation conventions emptyCellsAreZerosInMatrices.
	^ (self matrixFrom: aValue in: anEvaluation) asSFArray collect: [ :value |
			  | type_ |
			  type_ := value sfType.
			  type_ == #number
				  ifTrue: [ value ]
				  ifFalse: [
						  type_ == #error ifTrue: [ value signal ].
						  (type_ == #empty and: [ emptyIsZero ])
							  ifTrue: [ 0.0 ]
							  ifFalse: [ SFError value signal: 'the array has something else than numbers' ] ] ]
]

{ #category : 'private - converting' }
SFParameter >> numbersFrom: aValue in: anEvaluation [

	| numbers |
	numbers := OrderedCollection new.
	self addNumbersOf: aValue to: numbers in: anEvaluation.
	^ numbers
]

{ #category : 'testing' }
SFParameter >> passesArrays [
	"Whether an array in my argument may make the value of the function an array."

	^ self isScalar or: [ type == #lazy or: [ type == #operand ] ]
]

{ #category : 'printing' }
SFParameter >> printOn: aStream [

	aStream << name << ':' << type.
	isRepeated ifTrue: [ aStream << '...' ]
]

{ #category : 'converting' }
SFParameter >> rawValueOf: aNode in: anEvaluation [
	"The value of the argument before I convert it."

	type == #lazy ifTrue: [ ^ SFArgument node: aNode evaluation: anEvaluation ].
	aNode isMissing ifTrue: [ ^ SFArgument missing ].
	(type == #operand or: [ self isScalar ]) ifTrue: [ ^ (aNode valueIn: anEvaluation) sfOperandIn: anEvaluation ].
	^ self isMatrix
		  ifTrue: [ anEvaluation inArrayMode: true do: [ aNode valueIn: anEvaluation ] ]
		  ifFalse: [ aNode valueIn: anEvaluation ]
]

{ #category : 'testing' }
SFParameter >> readsAllCells [
	"Whether a computation always reads all the cells that my argument refers to."

	^ (#( #lazy #reference #raw #function ) includes: type) not
]

{ #category : 'private - converting' }
SFParameter >> referenceFrom: aValue in: anEvaluation [

	aValue sfType == #reference ifTrue: [ ^ aValue ].
	^ aValue sfType == #error
		  ifTrue: [ aValue signal ]
		  ifFalse: [ SFError value signal: 'the function needs a reference to cells' ]
]

{ #category : 'initialization' }
SFParameter >> setName: aString type: aSymbol [

	name := aString.
	type := aSymbol.
	converter := self class converters at: aSymbol.
	isOptional := false.
	isRepeated := false.
	takesDefaultWhenEmpty := false
]

{ #category : 'testing' }
SFParameter >> stopsAtErrors [
	"Whether an error in my argument is the value of the function."

	^ (#( #any #raw #lazy #operand #reference #function #values ) includes: type) not
]

{ #category : 'private - converting' }
SFParameter >> textFrom: aValue in: anEvaluation [

	^ aValue sfTextIn: anEvaluation
]

{ #category : 'accessing' }
SFParameter >> type [

	^ type
]

{ #category : 'private - converting' }
SFParameter >> valueFrom: aValue in: anEvaluation [

	^ aValue sfType == #error
		  ifTrue: [ aValue signal ]
		  ifFalse: [ aValue ]
]

{ #category : 'initialization' }
SFParameter >> valueFromText: aString [

	aString isEmpty ifTrue: [ ^ '' ].
	aString first == $" ifTrue: [ ^ aString copyFrom: 2 to: aString size - 1 ].
	(aString sameAs: 'TRUE') ifTrue: [ ^ true ].
	(aString sameAs: 'FALSE') ifTrue: [ ^ false ].
	type == #integer ifTrue: [ ^ aString asInteger ].
	^ aString asNumber asFloat
]

{ #category : 'private - converting' }
SFParameter >> valuesFrom: aValue in: anEvaluation [

	| values |
	values := OrderedCollection new.
	self addValuesOf: aValue to: values in: anEvaluation.
	^ values
]
