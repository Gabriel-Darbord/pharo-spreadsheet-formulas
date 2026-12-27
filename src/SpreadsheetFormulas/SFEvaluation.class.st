"
I am the computation of one formula in one cell. I know where the formula is, which variables it has, and whether it computes with arrays.

	SFEvaluation new number: '12' ""12.0""

Functions that need more than their arguments ask me: ROW asks for the row, NOW for the clock of the workbook.
"
Class {
	#name : 'SFEvaluation',
	#superclass : 'Object',
	#instVars : [
		'workbook',
		'cell',
		'sheet',
		'row',
		'column',
		'isArrayMode',
		'variables',
		'conventions',
		'depth',
		'openNames'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}

{ #category : 'instance creation' }
SFEvaluation class >> cell: aFormulaCell [
	"For the formula of a cell."

	^ (self formula: aFormulaCell formula sheet: aFormulaCell sheet)
		  cell: aFormulaCell;
		  yourself
]

{ #category : 'instance creation' }
SFEvaluation class >> formula: aFormula sheet: aSheet [
	"For a formula that is in no cell, but computed as if it were in its cell of the sheet."

	^ self new
		  setWorkbook: aSheet workbook
		  sheet: aSheet
		  row: aFormula row
		  column: aFormula column
		  isArrayMode: aFormula mode ~~ #single
]

{ #category : 'operators' }
SFEvaluation >> apply: aCharacter to: aValue [
	"The operators with one operand: `-`, `+` and `%`."

	aValue sfType == #array ifTrue: [ ^ aValue collect: [ :each | self apply: aCharacter to: each ] ].
	aCharacter == $+ ifTrue: [ ^ aValue ].
	^ self arithmeticWith: aValue with: nil do: [ :a :b |
			  aCharacter == $-
				  ifTrue: [ 0.0 - a ]
				  ifFalse: [ a / 100.0 ] ]
]

{ #category : 'operators' }
SFEvaluation >> arithmeticWith: first with: second do: aBlock [
	"The first operand is made a number, with its error, before the second one, or the other way round."

	| a b result |
	self conventions convertsLastArgumentFirst ifTrue: [
			b := self numberOrErrorFrom: second.
			b isNumber ifFalse: [ ^ b ] ].
	a := self numberOrErrorFrom: first.
	a isNumber ifFalse: [ ^ a ].
	b ifNil: [ b := self numberOrErrorFrom: second ].
	b isNumber ifFalse: [ ^ b ].
	result := aBlock value: a value: b.
	^ (result isNumber and: [ result isFinite not ])
		  ifTrue: [ SFError number withDetail: 'the result is too large' ]
		  ifFalse: [ result ]
]

{ #category : 'accessing' }
SFEvaluation >> cell [
	"The formula cell that is computed, or nil for a formula that is in no cell."

	^ cell
]

{ #category : 'accessing' }
SFEvaluation >> cell: aFormulaCell [

	cell := aFormulaCell
]

{ #category : 'computing' }
SFEvaluation >> cellValueFrom: aValue [

	aValue ifNil: [ ^ 0.0 ].
	^ aValue sfType == #function
		  ifTrue: [ aValue asError ]
		  ifFalse: [ aValue ]
]

{ #category : 'computing' }
SFEvaluation >> cellValueOfFormula: aFormula [
	"The value that a cell can keep. An empty value becomes zero."

	| value |
	value := self valueOfFormula: aFormula.
	^ value sfType == #array
		  ifTrue: [ value collect: [ :each | self cellValueFrom: each ] ]
		  ifFalse: [ self cellValueFrom: value ]
]

{ #category : 'accessing' }
SFEvaluation >> column [

	^ column
]

{ #category : 'operators' }
SFEvaluation >> commonColumnsOf: first with: second [

	^ (first sfType == #array
		   ifTrue: [ first columns ]
		   ifFalse: [ 1 ]) max: (second sfType == #array
			   ifTrue: [ second columns ]
			   ifFalse: [ 1 ])
]

{ #category : 'operators' }
SFEvaluation >> commonRowsOf: first with: second [

	^ (first sfType == #array
		   ifTrue: [ first rows ]
		   ifFalse: [ 1 ]) max: (second sfType == #array
			   ifTrue: [ second rows ]
			   ifFalse: [ 1 ])
]

{ #category : 'operators' }
SFEvaluation >> compute: anOperator with: first with: second isLast: isLast [
	"The value of an operator. With an array, compute each pair of values."

	| rows columns |
	(first sfType == #array or: [ second sfType == #array ]) ifFalse: [
			^ self
				  computeSingle: anOperator
				  with: first
				  with: second
				  isLast: isLast ].
	rows := self commonRowsOf: first with: second.
	columns := self commonColumnsOf: first with: second.
	^ SFArray rows: rows columns: columns collect: [ :r :c |
			  self
				  computeSingle: anOperator
				  with: (first sfAtRow: r column: c)
				  with: (second sfAtRow: r column: c)
				  isLast: isLast ]
]

{ #category : 'operators' }
SFEvaluation >> computeSingle: anOperator with: first with: second isLast: isLast [

	anOperator isAdditive ifTrue: [
			^ self arithmeticWith: first with: second do: [ :a :b |
					  conventions
						  sum: a
						  and: (anOperator symbol = '-'
								   ifTrue: [ b negated ]
								   ifFalse: [ b ])
						  isLast: isLast ] ].
	(self errorOf: first and: second) ifNotNil: [ :error | ^ error ].
	first sfType == #function ifTrue: [ ^ first asError ].
	second sfType == #function ifTrue: [ ^ second asError ].
	^ self perform: anOperator selector with: first with: second
]

{ #category : 'accessing' }
SFEvaluation >> conventions [

	^ conventions ifNil: [ conventions := SFConventions excel ]
]

{ #category : 'operators' }
SFEvaluation >> divide: first by: second [

	^ self arithmeticWith: first with: second do: [ :a :b |
			  b = 0.0
				  ifTrue: [ SFError divisionByZero ]
				  ifFalse: [ a / b ] ]
]

{ #category : 'operators' }
SFEvaluation >> errorOf: first and: second [
	"The error that wins, or nil. An error of the first operand comes before one of the second, or the other way round."

	self conventions convertsLastArgumentFirst ifTrue: [ second sfType == #error ifTrue: [ ^ second ] ].
	first sfType == #error ifTrue: [ ^ first ].
	^ second sfType == #error ifTrue: [ second ]
]

{ #category : 'accessing' }
SFEvaluation >> filledArea [
	"How many columns and rows the formula fills, as a Point. Only an array formula has more than one."

	cell ifNil: [ ^ 1 @ 1 ].
	^ cell formula area ifNil: [ 1 @ 1 ]
]

{ #category : 'calling' }
SFEvaluation >> functionFrom: aValue [
	"The function, or an error value."

	| type value |
	type := aValue sfType.
	type == #function ifTrue: [ ^ aValue ].
	value := aValue sfScalarIn: self.
	^ value sfType == #error
		  ifTrue: [ value ]
		  ifFalse: [ SFError value withDetail: 'this value is no function' ]
]

{ #category : 'accessing' }
SFEvaluation >> host [

	^ workbook host
]

{ #category : 'accessing' }
SFEvaluation >> inArrayMode: aBoolean do: aBlock [

	| previous |
	previous := isArrayMode.
	previous == aBoolean ifTrue: [ ^ aBlock value ].
	isArrayMode := aBoolean.
	^ aBlock ensure: [ isArrayMode := previous ]
]

{ #category : 'initialization' }
SFEvaluation >> initialize [

	super initialize.
	row := 1.
	column := 1.
	isArrayMode := true.
	depth := 0
]

{ #category : 'references' }
SFEvaluation >> intersectReference: first with: second [

	^ self referencesFrom: first with: second do: [ :one :other |
			  | common |
			  common := OrderedCollection new.
			  one areas do: [ :area | other areas do: [ :each | (area intersectionWith: each) ifNotNil: [ :found | common add: found ] ] ].
			  common isEmpty
				  ifTrue: [ SFError null withDetail: 'the areas have no common cell' ]
				  ifFalse: [
						  common size = 1
							  ifTrue: [ common first ]
							  ifFalse: [ SFAreas withAll: common ] ] ]
]

{ #category : 'calling' }
SFEvaluation >> invoke: aValue withNodes: nodes [
	"Call a function that is a value."

	| function |
	function := self functionFrom: aValue.
	function sfType == #function ifFalse: [ ^ function ].
	^ function valueWithArguments: (nodes collect: [ :node | node valueIn: self ]) in: self
]

{ #category : 'operators' }
SFEvaluation >> is: first and: second [

	^ self logicalWith: first with: second do: [ :a :b | a and: [ b ] ]
]

{ #category : 'operators' }
SFEvaluation >> is: first atLeast: second [

	^ (self conventions compare: first with: second) >= 0
]

{ #category : 'operators' }
SFEvaluation >> is: first atMost: second [

	^ (self conventions compare: first with: second) <= 0
]

{ #category : 'operators' }
SFEvaluation >> is: first differentFrom: second [

	^ (self conventions is: first equalTo: second) not
]

{ #category : 'operators' }
SFEvaluation >> is: first equalTo: second [

	^ self conventions is: first equalTo: second
]

{ #category : 'operators' }
SFEvaluation >> is: first greaterThan: second [

	^ (self conventions compare: first with: second) > 0
]

{ #category : 'operators' }
SFEvaluation >> is: first lessThan: second [

	^ (self conventions compare: first with: second) < 0
]

{ #category : 'operators' }
SFEvaluation >> is: first or: second [

	^ self logicalWith: first with: second do: [ :a :b | a or: [ b ] ]
]

{ #category : 'accessing' }
SFEvaluation >> isArrayMode [
	"Whether an operator that gets several cells computes with all of them."

	^ isArrayMode
]

{ #category : 'operators' }
SFEvaluation >> join: first with: second [

	^ [ (first sfTextIn: self) , (second sfTextIn: self) ]
		  on: SFFailure
		  do: [ :failure | failure return: failure spreadsheetError ]
]

{ #category : 'links' }
SFEvaluation >> linkedWorkbookNamed: aString [
	"The workbook, or nil. The formula is computed again after a change there."

	cell ifNotNil: [ cell sheet workbook engine addLinkFrom: cell ].
	^ workbook linkedWorkbookNamed: aString
]

{ #category : 'operators' }
SFEvaluation >> logicalWith: first with: second do: aBlock [

	^ [ aBlock value: (first sfLogicalIn: self) value: (second sfLogicalIn: self) ]
		  on: SFFailure
		  do: [ :failure | failure return: failure spreadsheetError ]
]

{ #category : 'variables' }
SFEvaluation >> maximumDepth [

	^ 2000
]

{ #category : 'operators' }
SFEvaluation >> multiply: first by: second [

	^ self arithmeticWith: first with: second do: [ :a :b | a * b ]
]

{ #category : 'operators' }
SFEvaluation >> numberOrErrorFrom: aValue [

	| type |
	type := aValue sfType.
	type == #number ifTrue: [ ^ aValue asFloat ].
	type == #error ifTrue: [ ^ aValue ].
	type == #text ifTrue: [
		^ (self conventions numberFromText: aValue) ifNil: [ SFError value withDetail: aValue printString , ' is not a number' ] ].
	^ [ aValue sfNumberIn: self ]
		  on: SFFailure
		  do: [ :failure | failure return: failure spreadsheetError ]
]

{ #category : 'links' }
SFEvaluation >> onSheet: aSheet [
	"The same computation for a name of the workbook of the sheet."

	aSheet workbook == workbook ifTrue: [ ^ self ].
	^ self copy
		  setWorkbook: aSheet workbook
		  sheet: aSheet
		  row: row
		  column: column
		  isArrayMode: isArrayMode
]

{ #category : 'operators' }
SFEvaluation >> raise: first to: second [

	^ self arithmeticWith: first with: second do: [ :a :b | conventions raise: a to: b ]
]

{ #category : 'references' }
SFEvaluation >> recordArea: aReference [
	"Remember that the formula depends on an area that it computed. Answer the reference."

	(cell isNotNil and: [ aReference sfType == #reference ]) ifTrue: [ aReference areas do: [ :area | cell addDynamicPrecedent: area ] ].
	^ aReference
]

{ #category : 'references' }
SFEvaluation >> referencesFrom: first with: second do: aBlock [
	"Compute with two references. An error in one of them is the value."

	{
		first.
		second } do: [ :each |
			each sfType == #reference ifFalse: [
					^ each sfType == #error
						  ifTrue: [ each ]
						  ifFalse: [ SFError value withDetail: 'this operator needs references' ] ] ].
	^ aBlock value: first value: second
]

{ #category : 'accessing' }
SFEvaluation >> row [

	^ row
]

{ #category : 'initialization' }
SFEvaluation >> setWorkbook: aWorkbook sheet: aSheet row: rowNumber column: columnNumber isArrayMode: aBoolean [

	workbook := aWorkbook.
	sheet := aSheet.
	row := rowNumber.
	column := columnNumber.
	isArrayMode := aBoolean.
	conventions := aWorkbook conventions
]

{ #category : 'accessing' }
SFEvaluation >> sheet [

	^ sheet
]

{ #category : 'references' }
SFEvaluation >> singleValueOf: aValue [
	"The operator `@`: of several values, the one in the row or the column of the formula."

	aValue sfType == #reference ifTrue: [
			aValue areas size = 1 ifFalse: [ ^ aValue sfScalarIn: self ].
			^ aValue isSingleCell
				  ifTrue: [ aValue ]
				  ifFalse: [ aValue intersectionIn: self ] ].
	^ aValue sfScalarIn: self
]

{ #category : 'references' }
SFEvaluation >> spanReference: first to: second [

	^ self referencesFrom: first with: second do: [ :one :other |
			  | all |
			  all := one areas , other areas.
			  (all allSatisfy: [ :area | area sheet == all first sheet ])
				  ifTrue: [ self recordArea: (all allButFirst inject: all first into: [ :area :each | area spanWith: each ]) ]
				  ifFalse: [ SFError value withDetail: 'the areas are in different sheets' ] ]
]

{ #category : 'references' }
SFEvaluation >> spillAreaOf: aValue [
	"The operator `#`: the cells that the formula in this cell fills."

	aValue sfType == #error ifTrue: [ ^ aValue ].
	(aValue sfType == #reference and: [ aValue areas size = 1 and: [ aValue isSingleCell ] ]) ifFalse: [
		^ SFError reference withDetail: 'only one cell can have a spill area' ].
	^ (aValue sheet spillAreaAtRow: aValue top column: aValue left)
		  ifNil: [ SFError reference withDetail: 'this cell fills no other cells' ]
		  ifNotNil: [ :area | self recordArea: area ]
]

{ #category : 'references' }
SFEvaluation >> uniteReference: first with: second [

	^ self referencesFrom: first with: second do: [ :one :other | SFAreas withAll: one areas , other areas ]
]

{ #category : 'computing' }
SFEvaluation >> valueOfFormula: aFormula [
	"The value, with an array in the place of an area."

	| value |
	value := (aFormula node rootValueIn: self) sfOperandIn: self.
	^ (isArrayMode
		   ifTrue: [ value ]
		   ifFalse: [ value sfScalarIn: self ]) sfNormalized
]

{ #category : 'names' }
SFEvaluation >> valueOfName: aDefinition [
	"A name is computed with arrays, and does not see the variables around it."

	^ self inArrayMode: true do: [ self withVariables: Dictionary new do: [ aDefinition node valueIn: self ] ]
]

{ #category : 'variables' }
SFEvaluation >> variableNamed: aString ifPresent: aBlock [

	variables ifNil: [ ^ nil ].
	^ variables at: aString asUppercase ifPresent: aBlock ifAbsent: [ nil ]
]

{ #category : 'variables' }
SFEvaluation >> variables [
	"The variables of LET and LAMBDA that the formula sees now. The names are in upper case."

	^ variables ifNil: [ variables := Dictionary new ]
]

{ #category : 'variables' }
SFEvaluation >> withVariables: aDictionary do: aBlock [
	"Calls may be nested deeply, because a LAMBDA can call itself."

	| previous |
	depth > self maximumDepth ifTrue: [ ^ SFError number withDetail: 'too many calls are inside of each other' ].
	previous := variables.
	variables := aDictionary.
	depth := depth + 1.
	^ aBlock ensure: [
			  variables := previous.
			  depth := depth - 1 ]
]

{ #category : 'names' }
SFEvaluation >> withoutRepeating: aDefinition do: aBlock [
	"Look into a name once, for a name that refers to itself."

	openNames ifNil: [ openNames := IdentitySet new ].
	(openNames includes: aDefinition) ifTrue: [ ^ self ].
	openNames add: aDefinition.
	aBlock ensure: [ openNames remove: aDefinition ]
]

{ #category : 'accessing' }
SFEvaluation >> workbook [

	^ workbook
]
