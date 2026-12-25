"
I hold the functions that make arrays: FILTER, SORT, SEQUENCE.

	SFLibrary default at: 'SEQUENCE'
"
Class {
	#name : 'SFArrayFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFArrayFunctions class >> category [

	^ 'Dynamic arrays'
]

{ #category : 'functions' }
SFArrayFunctions >> chooseColumns: array indexes: indexes [
	"Only these columns, in this order."

	<formula: 'CHOOSECOLS(array:matrix, indexes:numbers...) -> array'>
	^ self nonEmpty: (array asSFArray selectColumns: (self placesFrom: indexes in: array columns))
]

{ #category : 'functions' }
SFArrayFunctions >> chooseRows: array indexes: indexes [
	"Only these rows, in this order."

	<formula: 'CHOOSEROWS(array:matrix, indexes:numbers...) -> array'>
	^ self nonEmpty: (array asSFArray selectRows: (self placesFrom: indexes in: array rows))
]

{ #category : 'functions' }
SFArrayFunctions >> column: array ignore: ignored isDown: isDown [
	"All values in one column, along the rows, or down the columns."

	<formula: 'TOCOL(array:matrix, ignore:integer?=0, isDown:logical?=FALSE) -> array'>
	^ SFArray column: (self valuesOf: array ignoring: ignored isAcross: isDown)
]

{ #category : 'functions' }
SFArrayFunctions >> compare: one with: other byArrays: keys descending: descending [

	keys with: descending do: [ :key :isDescending |
			| order |
			order := self compareToSort: (key at: one) with: (key at: other) descending: isDescending.
			order = 0 ifFalse: [ ^ order ] ].
	^ 0
]

{ #category : 'functions' }
SFArrayFunctions >> compareRows: one with: other by: keys descending: descending in: anArray [

	keys with: descending do: [ :key :isDescending |
			| order |
			order := self compareToSort: (anArray atRow: one column: key) with: (anArray atRow: other column: key) descending: isDescending.
			order = 0 ifFalse: [ ^ order ] ].
	^ 0
]

{ #category : 'functions' }
SFArrayFunctions >> compareToSort: aValue with: anotherValue descending: aBoolean [
	"Empty values are always the last ones. Errors come after all other values."

	| isError isOtherError |
	aValue ifNil: [ ^ anotherValue ifNil: [ 0 ] ifNotNil: [ 1 ] ].
	anotherValue ifNil: [ ^ -1 ].
	isError := aValue sfType == #error.
	isOtherError := anotherValue sfType == #error.
	(isError or: [ isOtherError ]) ifTrue: [
			(isError and: [ isOtherError ]) ifTrue: [ ^ 0 ].
			^ isError = aBoolean
				  ifTrue: [ -1 ]
				  ifFalse: [ 1 ] ].
	^ (self conventions compare: aValue with: anotherValue) * (aBoolean
		   ifTrue: [ -1 ]
		   ifFalse: [ 1 ])
]

{ #category : 'functions' }
SFArrayFunctions >> drop: array rows: rows columns: columns [
	"The array without the first rows and columns, or without the last ones when the number is negative."

	<formula: 'DROP(array:matrix, rows:integer?, columns:integer?) -> array'>
	(rows isNil and: [ columns isNil ]) ifTrue: [ self failValue ].
	^ self
		  partOf: array
		  rows: (self placesOf: rows in: array rows isDropped: true)
		  columns: (self placesOf: columns in: array columns isDropped: true)
]

{ #category : 'functions' }
SFArrayFunctions >> expand: array rows: rows columns: columns pad: pad [
	"The array with more rows and columns. The new values are #N/A, or another value."

	<formula: 'EXPAND(array:matrix, rows:integer?, columns:integer?, pad:any?) -> array'>
	| rowCount columnCount source filling |
	source := array asSFArray.
	filling := pad ifNil: [ SFError notAvailable ].
	rowCount := rows ifNil: [ source rows ].
	columnCount := columns ifNil: [ source columns ].
	(rowCount < source rows or: [ columnCount < source columns ]) ifTrue: [ self failValue ].
	self checkSize: rowCount by: columnCount.
	^ SFArray rows: rowCount columns: columnCount collect: [ :row :column |
			  (row <= source rows and: [ column <= source columns ])
				  ifTrue: [ source atRow: row column: column ]
				  ifFalse: [ filling ] ]
]

{ #category : 'functions' }
SFArrayFunctions >> filter: array include: include otherwise: otherwise [
	"The rows, or the columns, for which the condition is true."

	<formula: 'FILTER(array:matrix, include:matrix, otherwise:lazy?) -> array'>
	| source isDown indexes |
	source := array asSFArray.
	isDown := include columns = 1 and: [ include rows = source rows ].
	(isDown or: [ include rows = 1 and: [ include columns = source columns ] ]) ifFalse: [ self failValue ].
	indexes := (1 to: include size) select: [ :index | (include at: index) sfLogicalIn: evaluation ].
	indexes isEmpty ifTrue: [
			^ (otherwise isNil or: [ otherwise isMissing ])
				  ifTrue: [ self failCalculation: 'no value fits the condition' ]
				  ifFalse: [ otherwise value ] ].
	^ isDown
		  ifTrue: [ source selectRows: indexes ]
		  ifFalse: [ source selectColumns: indexes ]
]

{ #category : 'functions' }
SFArrayFunctions >> isDescending: aValue [

	| order |
	order := aValue ifNil: [ 1 ] ifNotNil: [ (aValue sfNumberIn: evaluation) truncated ].
	order abs = 1 ifFalse: [ self failValue ].
	^ order = -1
]

{ #category : 'functions' }
SFArrayFunctions >> keyOf: aValue [
	"Equal values have the same key."

	^ aValue isString
		  ifTrue: [ aValue asLowercase ]
		  ifFalse: [ aValue ifNil: [ 0.0 ] ]
]

{ #category : 'functions' }
SFArrayFunctions >> nonEmpty: anArray [
	"An array has at least one value."

	^ (anArray rows = 0 or: [ anArray columns = 0 ])
		  ifTrue: [ self failCalculation: 'the array has no values' ]
		  ifFalse: [ anArray ]
]

{ #category : 'functions' }
SFArrayFunctions >> partOf: array rows: rows columns: columns [

	^ array
		  firstRow: rows first
		  column: columns first
		  rows: rows size
		  columns: columns size
]

{ #category : 'functions' }
SFArrayFunctions >> placesFrom: numbers in: size [
	"A negative number counts from the end."

	^ numbers
		  collect: [ :number |
				  | place |
				  place := number truncated.
				  place < 0 ifTrue: [ place := size + place + 1 ].
				  (place between: 1 and: size) ifFalse: [ self failValue ].
				  place ]
		  as: Array
]

{ #category : 'functions' }
SFArrayFunctions >> placesOf: count in: size isDropped: isDropped [
	"The first and the last place that stay. A negative count is one from the end, and nil means all."

	| number |
	count ifNil: [ ^ 1 to: size ].
	isDropped ifFalse: [ count = 0 ifTrue: [ self failCalculation: 'the array has no values' ] ].
	number := isDropped
		          ifTrue: [
				          size - count abs * (count < 0
					           ifTrue: [ 1 ]
					           ifFalse: [ -1 ]) ]
		          ifFalse: [ count ].
	(isDropped and: [ count abs >= size ]) ifTrue: [ self failCalculation: 'the array has no values' ].
	(isDropped and: [ count = 0 ]) ifTrue: [ ^ 1 to: size ].
	^ number > 0
		  ifTrue: [ 1 to: (number min: size) ]
		  ifFalse: [ (size + number + 1 max: 1) to: size ]
]

{ #category : 'functions' }
SFArrayFunctions >> randomRows: rows columns: columns from: lowest to: highest areIntegers: areIntegers [
	"Random numbers between two limits."

	<formula:
	'RANDARRAY(rows:integer?=1, columns:integer?=1, lowest:number?=0, highest:number?=1, areIntegers:logical?=FALSE) -> array'>
	<volatile>
	(rows < 1 or: [ columns < 1 or: [ lowest > highest ] ]) ifTrue: [ self failValue ].
	(areIntegers and: [ lowest fractionPart ~= 0.0 or: [ highest fractionPart ~= 0.0 ] ]) ifTrue: [ self failValue ].
	self checkSize: rows by: columns.
	^ SFArray rows: rows columns: columns collect: [ :row :column |
			  | random |
			  random := evaluation host nextRandom.
			  lowest + (areIntegers
				   ifTrue: [ (random * (highest - lowest + 1.0)) floor ]
				   ifFalse: [ random * (highest - lowest) ]) ]
]

{ #category : 'functions' }
SFArrayFunctions >> row: array ignore: ignored isDown: isDown [
	"All values in one row, along the rows, or down the columns."

	<formula: 'TOROW(array:matrix, ignore:integer?=0, isDown:logical?=FALSE) -> array'>
	^ SFArray row: (self valuesOf: array ignoring: ignored isAcross: isDown)
]

{ #category : 'functions' }
SFArrayFunctions >> rows: rows columns: columns from: start by: step [
	"Numbers that go up by the same step, along the rows."

	<formula: 'SEQUENCE(rows:integer?=1, columns:integer?=1, start:number?=1, step:number?=1) -> array'>
	(rows < 1 or: [ columns < 1 ]) ifTrue: [ self failValue ].
	self checkSize: rows by: columns.
	^ SFArray rows: rows columns: columns collect: [ :row :column | start + (step * (row - 1 * columns + column - 1)) ]
]

{ #category : 'functions' }
SFArrayFunctions >> sort: array by: indexes orders: orders isAcross: isAcross [
	"The rows, sorted by one or more columns. The order is 1 for up and -1 for down. Or the columns, sorted by rows."

	<formula: 'SORT(array:matrix, indexes:matrix?, orders:matrix?, isAcross:logical?=FALSE) -> array'>
	| source keys descending sorted |
	source := isAcross
		          ifTrue: [ array asSFArray transposed ]
		          ifFalse: [ array asSFArray ].
	keys := indexes ifNil: [ #( 1 ) ] ifNotNil: [
			        (1 to: indexes size) collect: [ :index |
				        ((indexes at: index) ifNil: [ 1.0 ] ifNotNil: [ :key | key sfNumberIn: evaluation ]) truncated ] ].
	(keys allSatisfy: [ :key | key between: 1 and: source columns ]) ifFalse: [ self failValue ].
	(orders isNil or: [ orders size = 1 or: [ orders size = keys size ] ]) ifFalse: [ self failValue ].
	descending := (1 to: keys size) collect: [ :index |
		              self isDescending: (orders ifNotNil: [ orders at: (index min: orders size) ]) ].
	sorted := source selectRows: (self sortedIndexesUpTo: source rows by: [ :one :other |
				           self
					           compareRows: one
					           with: other
					           by: keys
					           descending: descending
					           in: source ]).
	^ isAcross
		  ifTrue: [ sorted transposed ]
		  ifFalse: [ sorted ]
]

{ #category : 'functions' }
SFArrayFunctions >> sort: array byArrays: keysAndOrders [
	"The rows, or the columns, sorted by the values of other arrays. After each array comes its order, 1 for up and -1 for down."

	<formula: 'SORTBY(array:matrix, keysAndOrders:matrix...) -> array'>
	| source isDown keys descending indexes |
	source := array asSFArray.
	keys := (1 to: keysAndOrders size by: 2) collect: [ :index | (keysAndOrders at: index) asSFArray ].
	keys isEmpty ifTrue: [ self failValue ].
	isDown := keys first columns = 1 and: [ keys first rows = source rows ].
	(keys allSatisfy: [ :key |
			 isDown
				 ifTrue: [ key columns = 1 and: [ key rows = source rows ] ]
				 ifFalse: [ key rows = 1 and: [ key columns = source columns ] ] ]) ifFalse: [ self failValue ].
	descending := (1 to: keys size) collect: [ :index |
		              self isDescending: (keysAndOrders size >= (index * 2) ifTrue: [ (keysAndOrders at: index * 2) sfAtRow: 1 column: 1 ]) ].
	indexes := self sortedIndexesUpTo: keys first size by: [ :one :other |
			           self
				           compare: one
				           with: other
				           byArrays: keys
				           descending: descending ].
	^ isDown
		  ifTrue: [ source selectRows: indexes ]
		  ifFalse: [ source selectColumns: indexes ]
]

{ #category : 'functions' }
SFArrayFunctions >> sortedIndexesUpTo: count by: aBlock [
	"The block compares two indexes. Equal ones keep their order."

	^ (1 to: count) asArray sorted: [ :one :other |
			  | order |
			  order := aBlock value: one value: other.
			  order < 0 or: [ order = 0 and: [ one <= other ] ] ]
]

{ #category : 'functions' }
SFArrayFunctions >> stack: arrays [
	"The missing columns are #N/A."

	| columns rows |
	arrays isEmpty ifTrue: [ self failValue ].
	columns := arrays inject: 0 into: [ :most :each | most max: each columns ].
	rows := OrderedCollection new.
	arrays do: [ :each | each rowsDo: [ :row | rows add: row , (Array new: columns - row size withAll: SFError notAvailable) ] ].
	^ SFArray withRows: rows asArray
]

{ #category : 'functions' }
SFArrayFunctions >> stackAcross: arrays [
	"The arrays beside each other."

	<formula: 'HSTACK(arrays:matrix...) -> array'>
	^ (self stack: (arrays collect: [ :each | each asSFArray transposed ])) transposed
]

{ #category : 'functions' }
SFArrayFunctions >> stackDown: arrays [
	"The arrays below each other."

	<formula: 'VSTACK(arrays:matrix...) -> array'>
	^ self stack: (arrays collect: [ :each | each asSFArray ])
]

{ #category : 'functions' }
SFArrayFunctions >> take: array rows: rows columns: columns [
	"The first rows and columns, or the last ones when the number is negative."

	<formula: 'TAKE(array:matrix, rows:integer?, columns:integer?) -> array'>
	(rows isNil and: [ columns isNil ]) ifTrue: [ self failValue ].
	^ self
		  partOf: array
		  rows: (self placesOf: rows in: array rows isDropped: false)
		  columns: (self placesOf: columns in: array columns isDropped: false)
]

{ #category : 'functions' }
SFArrayFunctions >> unique: array isAcross: isAcross comeOnce: comeOnce [
	"The different rows, or the different columns. Or only those that come once."

	<formula: 'UNIQUE(array:matrix, isAcross:logical?=FALSE, comeOnce:logical?=FALSE) -> array'>
	| source found result |
	source := isAcross
		          ifTrue: [ array asSFArray transposed ]
		          ifFalse: [ array asSFArray ].
	found := OrderedDictionary new.
	1 to: source rows do: [ :row |
	(found at: ((source rowAt: row) collect: [ :each | self keyOf: each ]) ifAbsentPut: [ OrderedCollection new ]) add: row ].
	result := found values.
	comeOnce ifTrue: [ result := result select: [ :rows | rows size = 1 ] ].
	result := self nonEmpty: (source selectRows: (result collect: [ :rows | rows first ])).
	^ isAcross
		  ifTrue: [ result transposed ]
		  ifFalse: [ result ]
]

{ #category : 'functions' }
SFArrayFunctions >> valuesOf: array ignoring: ignored isAcross: isAcross [
	"1 leaves out empty values, 2 errors, and 3 both."

	| source values |
	(ignored between: 0 and: 3) ifFalse: [ self failValue ].
	source := isAcross
		          ifTrue: [ array asSFArray transposed ]
		          ifFalse: [ array asSFArray ].
	values := source contents reject: [ :each |
		          (each isNil and: [ ignored odd ]) or: [ ignored >= 2 and: [ each sfType == #error ] ] ].
	values isEmpty ifTrue: [ self failCalculation: 'the array has no values' ].
	^ values
]

{ #category : 'functions' }
SFArrayFunctions >> wrapColumns: vector count: count pad: pad [
	"Cut a row or a column into columns with so many values."

	<formula: 'WRAPCOLS(vector:matrix, count:integer, pad:any?) -> array'>
	^ (self wrapRows: vector count: count pad: pad) transposed
]

{ #category : 'functions' }
SFArrayFunctions >> wrapRows: vector count: count pad: pad [
	"Cut a row or a column into rows with so many values."

	<formula: 'WRAPROWS(vector:matrix, count:integer, pad:any?) -> array'>
	| source filling |
	vector isVector ifFalse: [ self failValue ].
	count < 1 ifTrue: [ self failNumber ].
	source := vector asSFArray.
	filling := pad ifNil: [ SFError notAvailable ].
	^ SFArray rows: (source size / count) ceiling columns: (count min: source size) collect: [ :row :column |
			  | index |
			  index := row - 1 * count + column.
			  index <= source size
				  ifTrue: [ source at: index ]
				  ifFalse: [ filling ] ]
]
