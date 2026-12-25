"
I am a function that formulas can call. My signature says the name, the parameters and their types, so that I can prepare the arguments:

	function := SFFunction signature: 'TWICE(number:number)' do: [ :number | number * 2 ].
	book library: (SFLibrary default copy add: function; yourself).
	sheet at: 'A1' put: '=TWICE(21)'

`SFParameter` lists the types. A parameter with a default is written `type:number=0`, one that may be absent `type:number?`, and the last one may repeat: `numbers:numbers...`.

When a parameter wants one value and gets an array, I compute the function once for each value of the array.
"
Class {
	#name : 'SFFunction',
	#superclass : 'Object',
	#instVars : [
		'name',
		'signature',
		'receiver',
		'selector',
		'block',
		'category',
		'parameters',
		'groupSize',
		'isVolatile',
		'documentation',
		'isArrayFunction'
	],
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
SFFunction class >> signature: aString do: aBlock [
	"A function of your own. The block has an argument for each parameter."

	^ self new
		  setSignature: aString;
		  setBlock: aBlock;
		  yourself
]

{ #category : 'instance creation' }
SFFunction class >> signature: aString receiver: aClass selector: aSymbol documentation: aText isVolatile: aBoolean [

	^ self new
		  setSignature: aString;
		  setReceiver: aClass
		  selector: aSymbol
		  documentation: aText
		  isVolatile: aBoolean;
		  yourself
]

{ #category : 'testing' }
SFFunction >> accepts: count [
	"Whether I can be called with so many arguments. Numbers that go into one collection may be none at all."

	| required fixed |
	fixed := parameters size - groupSize.
	required := parameters count: [ :each | each isOptional not and: [ each isRepeated not ] ].
	groupSize = 0 ifTrue: [ ^ count between: required and: fixed ].
	(count >= required and: [ count <= fixed and: [ parameters last isCollected ] ]) ifTrue: [ ^ true ].
	^ count > fixed and: [ count - fixed \\ groupSize = 0 ]
]

{ #category : 'private' }
SFFunction >> argumentsFrom: rawValues in: anEvaluation [

	| fixed |
	fixed := parameters size - groupSize.
	^ anEvaluation conventions convertAll: (1 to: parameters size) with: [ :index |
			  | parameter |
			  parameter := parameters at: index.
			  index <= fixed
				  ifTrue: [
						  index <= rawValues size
							  ifTrue: [ parameter convert: (rawValues at: index) in: anEvaluation ]
							  ifFalse: [ parameter default ] ]
				  ifFalse: [
				  parameter collect: ((index to: rawValues size by: groupSize) collect: [ :each | rawValues at: each ]) in: anEvaluation ] ]
]

{ #category : 'accessing' }
SFFunction >> beVolatile [
	"Compute me again after every change, as RAND."

	isVolatile := true
]

{ #category : 'accessing' }
SFFunction >> category [

	^ category ifNil: [ 'Other' ]
]

{ #category : 'accessing' }
SFFunction >> category: aString [

	category := aString
]

{ #category : 'private' }
SFFunction >> countError [

	^ SFError value withDetail: name , ' has another number of arguments'
]

{ #category : 'accessing' }
SFFunction >> documentation [

	^ documentation ifNil: [ '' ]
]

{ #category : 'accessing' }
SFFunction >> documentation: aString [

	documentation := aString
]

{ #category : 'private' }
SFFunction >> errorFrom: anException [

	anException class == SFFailure ifTrue: [ ^ anException spreadsheetError ].
	^ anException class == ZeroDivide
		  ifTrue: [ SFError divisionByZero ]
		  ifFalse: [ SFError number withDetail: anException messageText asString ]
]

{ #category : 'private' }
SFFunction >> finite: aFloat [

	^ aFloat isFinite
		  ifTrue: [ aFloat ]
		  ifFalse: [ SFError number withDetail: name , ' has no finite result' ]
]

{ #category : 'testing' }
SFFunction >> isVolatile [

	^ isVolatile
]

{ #category : 'testing' }
SFFunction >> mayAnswerArrayWithNodes: nodes in: anEvaluation [

	isArrayFunction ifTrue: [ ^ true ].
	nodes withIndexDo: [ :node :index |
			((self parameterAt: index) isNotNil and: [ (self parameterAt: index) passesArrays and: [ node mayAnswerArrayIn: anEvaluation ] ])
				ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'accessing' }
SFFunction >> name [

	^ name
]

{ #category : 'testing' }
SFFunction >> needsArgument: index [
	"Whether every computation reads the cells that this argument refers to."

	^ (self parameterAt: index) ifNil: [ false ] ifNotNil: [ :parameter | parameter readsAllCells ]
]

{ #category : 'private' }
SFFunction >> parameterAt: index [
	"The parameter for an argument, or nil when there are too many arguments."

	| fixed |
	fixed := parameters size - groupSize.
	index <= fixed ifTrue: [ ^ parameters at: index ].
	groupSize = 0 ifTrue: [ ^ nil ].
	^ parameters at: fixed + 1 + (index - fixed - 1 \\ groupSize)
]

{ #category : 'accessing' }
SFFunction >> parameters [

	^ parameters
]

{ #category : 'initialization' }
SFFunction >> partsOf: aString [
	"The text between commas. A comma may be in a default between quotes."

	| parts part isQuoted |
	parts := OrderedCollection new.
	part := WriteStream on: String new.
	isQuoted := false.
	aString do: [ :character |
			character == $" ifTrue: [ isQuoted := isQuoted not ].
			(character == $, and: [ isQuoted not ])
				ifTrue: [
						parts add: part contents.
						part reset ]
				ifFalse: [ part nextPut: character ] ].
	part contents trimBoth isEmpty ifFalse: [ parts add: part contents ].
	^ parts
]

{ #category : 'private' }
SFFunction >> performWith: arguments in: anEvaluation [

	^ block
		  ifNil: [ (receiver on: anEvaluation) perform: selector withArguments: arguments ]
		  ifNotNil: [ block valueWithArguments: arguments ]
]

{ #category : 'printing' }
SFFunction >> printOn: aStream [

	aStream << signature
]

{ #category : 'private' }
SFFunction >> resultFrom: aValue [
	"A number of a cell is a Float, and never infinite."

	aValue isNumber ifFalse: [ ^ aValue ].
	^ self finite: aValue asFloat
]

{ #category : 'initialization' }
SFFunction >> setBlock: aBlock [

	block := aBlock
]

{ #category : 'initialization' }
SFFunction >> setReceiver: aClass selector: aSymbol documentation: aString isVolatile: aBoolean [

	receiver := aClass.
	selector := aSymbol.
	documentation := aString.
	isVolatile := aBoolean.
	category := aClass category
]

{ #category : 'initialization' }
SFFunction >> setSignature: aString [
	"Read `NAME(parameter:type, ...) -> array`."

	| open close |
	signature := aString.
	open := aString indexOf: $(.
	close := aString lastIndexOf: $).
	name := (aString first: open - 1) trimBoth.
	isArrayFunction := (aString allButFirst: close) trimBoth = '-> array'.
	isVolatile := false.
	parameters := (self partsOf: (aString copyFrom: open + 1 to: close - 1))
		              collect: [ :each | SFParameter fromString: each ]
		              as: Array.
	groupSize := parameters count: [ :each | each isRepeated ]
]

{ #category : 'accessing' }
SFFunction >> signature [

	^ signature
]

{ #category : 'private' }
SFFunction >> singleValueWith: rawValues in: anEvaluation [
	"Convert the arguments, and compute. An error value stops me, and is my value."

	^ [ self resultFrom: (self performWith: (self argumentsFrom: rawValues in: anEvaluation) in: anEvaluation) ]
		  on: SFFailure , ArithmeticError , DomainError
		  do: [ :failure | failure return: (self errorFrom: failure) ]
]

{ #category : 'computing' }
SFFunction >> valueWithArguments: values in: anEvaluation [
	"My value when I am passed to a function such as BYROW."

	(self accepts: values size) ifFalse: [ ^ self countError ].
	^ self
		  valueWithRaw: (values withIndexCollect: [ :value :index |
					   (self parameterAt: index) isScalar
						   ifTrue: [ value sfOperandIn: anEvaluation ]
						   ifFalse: [ value ] ])
		  in: anEvaluation
]

{ #category : 'computing' }
SFFunction >> valueWithNodes: nodes in: anEvaluation [
	"My value for arguments that are not computed yet."

	| stopsAtOnce rawValues |
	(self accepts: nodes size) ifFalse: [ ^ self countError ].
	stopsAtOnce := anEvaluation conventions convertsLastArgumentFirst.
	rawValues := nodes withIndexCollect: [ :node :index |
			             | parameter value |
			             parameter := self parameterAt: index.
			             value := parameter rawValueOf: node in: anEvaluation.
			             (stopsAtOnce and: [ parameter stopsAtErrors and: [ value sfType == #error and: [ node canBeReference not ] ] ])
				             ifTrue: [ "An error that is not in a cell stops the formula at once." ^ value ].
			             value ].
	^ self valueWithRaw: rawValues in: anEvaluation
]

{ #category : 'private' }
SFFunction >> valueWithRaw: rawValues in: anEvaluation [
	"When a parameter wants one value and gets an array, compute me for each value."

	| rows columns isLifted |
	rows := columns := 1.
	isLifted := false.
	rawValues withIndexDo: [ :value :index |
			((self parameterAt: index) isScalar and: [ value ~~ SFArgument missing and: [ value sfType == #array ] ]) ifTrue: [
					isLifted := true.
					rows := rows max: value rows.
					columns := columns max: value columns ] ].
	isLifted ifFalse: [ ^ self singleValueWith: rawValues in: anEvaluation ].
	^ SFArray rows: rows columns: columns collect: [ :row :column |
			  | value |
			  value := self
				           singleValueWith: (rawValues withIndexCollect: [ :raw :index |
							            ((self parameterAt: index) isScalar and: [ raw ~~ SFArgument missing ])
								            ifTrue: [ raw sfAtRow: row column: column ]
								            ifFalse: [ raw ] ])
				           in: anEvaluation.
			  (value sfScalarIn: anEvaluation) sfNormalized ]
]
