"
I hold the functions on matrices, and the regressions that use them.

	SFLibrary default at: 'MMULT'
"
Class {
	#name : 'SFMatrixFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFMatrixFunctions class >> category [

	^ 'Matrices'
]

{ #category : 'matrices' }
SFMatrixFunctions >> determinant: matrix [
	"The determinant of a square matrix. An empty cell in it is an error."

	<formula: 'MDETERM(matrix:matrix)'>
	^ self eliminate: (self squareFrom: matrix) do: [ :rows :sign |
			  sign
				  ifNil: [ 0.0 ]
				  ifNotNil: [ (1 to: rows size) inject: sign into: [ :product :index | product * ((rows at: index) at: index) ] ] ]
]

{ #category : 'functions' }
SFMatrixFunctions >> eliminate: rows do: aBlock [
	"Make the rows a triangle. The block gets the rows, and the sign that the exchanges of rows give, or nil when the matrix has no inverse."

	| size sign |
	size := rows size.
	sign := 1.0.
	1 to: size do: [ :index |
			| pivot |
			pivot := index.
			index + 1 to: size do: [ :row | ((rows at: row) at: index) abs > ((rows at: pivot) at: index) abs ifTrue: [ pivot := row ] ].
			((rows at: pivot) at: index) = 0.0 ifTrue: [ ^ aBlock value: rows value: nil ].
			pivot = index ifFalse: [
					rows swap: pivot with: index.
					sign := sign negated ].
			index + 1 to: size do: [ :row | self subtract: (rows at: index) from: (rows at: row) at: index ] ].
	^ aBlock value: rows value: sign
]

{ #category : 'functions' }
SFMatrixFunctions >> exponentialCurve: y with: x hasConstant: hasConstant withStatistics: withStatistics [
	"The factors of the curve y = b * m1^x1 * m2^x2 that fits the points best, with the statistics of its logarithms."

	<formula: 'LOGEST(y:numberMatrix, x:numberMatrix?, hasConstant:logical?=TRUE, withStatistics:logical?=FALSE) -> array'>
	^ self
		  regressionOf: (self logarithmsOf: y)
		  with: x
		  hasConstant: hasConstant
		  do: [ :regression :isDown |
				  self
					  statisticsOf: regression
					  factors: (regression coefficients collect: [ :each | each exp ])
					  constant: regression constant exp
					  withStatistics: withStatistics ]
]

{ #category : 'fourier' }
SFMatrixFunctions >> fourier: array byColumns: isDown isInverse: isInverse isPolar: isPolar smallest: smallest [
	"The discrete Fourier transform of numbers in one column, or of complex numbers in two. The first column of the value has the real parts and the second one the imaginary parts, or the sizes and the angles. Excel has no such function, only a tool."

	<formula:
	'FOURIER(array:numberMatrix, byColumns:logical, isInverse:logical?=FALSE, isPolar:logical?=FALSE, smallest:number?=0) -> array'>
	| signal transformed |
	signal := isDown
		          ifTrue: [ array transposed ]
		          ifFalse: [ array ].
	signal rows > 2 ifTrue: [ self failValue ].
	transformed := self transformOf: signal asRows isInverse: isInverse.
	isPolar ifTrue: [ transformed := transformed collect: [ :each | self polarOf: each smallest: smallest ] ].
	transformed := SFArray withRows: transformed.
	^ isDown
		  ifTrue: [ transformed ]
		  ifFalse: [ transformed transposed ]
]

{ #category : 'functions' }
SFMatrixFunctions >> growth: y x: x at: new hasConstant: hasConstant [
	"The values of the exponential curve that fits the points best, for the given x or for new ones."

	<formula: 'GROWTH(y:numberMatrix, x:numberMatrix?, new:numberMatrix?, hasConstant:logical?=TRUE) -> array'>
	^ (self
		   trend: (self logarithmsOf: y)
		   with: x
		   at: new
		   hasConstant: hasConstant) collect: [ :each | each exp ]
]

{ #category : 'matrices' }
SFMatrixFunctions >> inverse: matrix [
	"The matrix that multiplied with this one gives the unit matrix."

	<formula: 'MINVERSE(matrix:matrix) -> array'>
	| size rows |
	rows := self squareFrom: matrix.
	size := rows size.
	rows := rows withIndexCollect: [ :numbers :row |
			        numbers , ((1 to: size) collect: [ :column |
					         row = column
						         ifTrue: [ 1.0 ]
						         ifFalse: [ 0.0 ] ]) ].
	self eliminate: rows do: [ :triangle :sign | (sign isNil or: [ self isNearlySingular: triangle ]) ifTrue: [ self failNumber: 'the matrix has no inverse' ] ].
	size to: 1 by: -1 do: [ :index |
			| pivotRow pivot |
			pivotRow := rows at: index.
			pivot := pivotRow at: index.
			index to: size * 2 do: [ :column | pivotRow at: column put: (pivotRow at: column) / pivot ].
			1 to: index - 1 do: [ :row | self subtract: pivotRow from: (rows at: row) at: index ] ].
	^ SFArray rows: size columns: size collect: [ :row :column | (rows at: row) at: size + column ]
]

{ #category : 'matrices' }
SFMatrixFunctions >> isNearlySingular: rows [
	"Whether a number on the diagonal is only what the rounding left. Such an inverse would have no right digit."

	| pivots |
	pivots := (1 to: rows size) collect: [ :index | ((rows at: index) at: index) abs ].
	^ pivots min < (pivots max * 1.0e-16)
]

{ #category : 'functions' }
SFMatrixFunctions >> line: y with: x hasConstant: hasConstant withStatistics: withStatistics [
	"The coefficients of the line, or of the plane, that fits the points best. The statistics are in four more rows: the errors of the coefficients; r2 and the error of y; F and the degrees of freedom; the sums of squares."

	<formula: 'LINEST(y:numberMatrix, x:numberMatrix?, hasConstant:logical?=TRUE, withStatistics:logical?=FALSE) -> array'>
	^ self
		  regressionOf: y
		  with: x
		  hasConstant: hasConstant
		  do: [ :regression :isDown |
				  self
					  statisticsOf: regression
					  factors: regression coefficients
					  constant: regression constant
					  withStatistics: withStatistics ]
]

{ #category : 'functions' }
SFMatrixFunctions >> logarithmsOf: aMatrix [

	^ aMatrix collect: [ :each |
			  each <= 0.0 ifTrue: [ self failNumber ].
			  each ln ]
]

{ #category : 'functions' }
SFMatrixFunctions >> multiply: first with: second [
	"The product of two matrices."

	<formula: 'MMULT(first:numberMatrix, second:numberMatrix) -> array'>
	first columns = second rows ifFalse: [ self failValue ].
	^ SFArray rows: first rows columns: second columns collect: [ :row :column |
			  | sum |
			  sum := 0.0.
			  1 to: first columns do: [ :index | sum := sum + ((first atRow: row column: index) * (second atRow: index column: column)) ].
			  sum ]
]

{ #category : 'fourier' }
SFMatrixFunctions >> polarOf: pair smallest: smallest [

	| size |
	size := (pair first squared + pair second squared) sqrt.
	^ size < smallest
		  ifTrue: [ #( 0.0 0.0 ) ]
		  ifFalse: [
				  {
					  size.
					  (size = 0.0
						   ifTrue: [ 0.0 ]
						   ifFalse: [ pair second arcTan: pair first ]) } ]
]

{ #category : 'functions' }
SFMatrixFunctions >> regressionOf: y with: x hasConstant: aBoolean do: aBlock [
	"The variables are the columns when y is one column, the rows when y is one row, and one single variable when both have the same form. The block gets the regression and whether the variables are the columns."

	| isDown columns |
	x ifNil: [
			^ aBlock
				  value: (SFRegression columns: { ((1 to: y size) collect: [ :each | each asFloat ]) } y: y contents hasConstant: aBoolean)
				  value: nil ].
	(x rows = y rows and: [ x columns = y columns ]) ifTrue: [
		^ aBlock value: (SFRegression columns: { x contents } y: y contents hasConstant: aBoolean) value: nil ].
	isDown := y columns = 1 and: [ x rows = y rows ].
	(isDown or: [ y rows = 1 and: [ x columns = y columns ] ]) ifFalse: [ self failReference ].
	columns := isDown
		           ifTrue: [ (1 to: x columns) collect: [ :index | x columnAt: index ] ]
		           ifFalse: [ x asRows ].
	^ aBlock value: (SFRegression columns: columns y: y contents hasConstant: aBoolean) value: isDown
]

{ #category : 'matrices' }
SFMatrixFunctions >> squareFrom: aMatrix [
	"The rows of a matrix that has only numbers, and as many rows as columns."

	aMatrix rows = aMatrix columns ifFalse: [ self failValue ].
	^ aMatrix asSFArray asRows collect: [ :row |
			  row collect: [ :value |
					  value sfType == #error ifTrue: [ value signal ].
					  value sfType == #number ifFalse: [ self failValue ].
					  value ] ]
]

{ #category : 'functions' }
SFMatrixFunctions >> statisticsOf: aRegression factors: numbers constant: aConstant withStatistics: aBoolean [
	"The coefficients come from the last one to the first one, and the constant after them."

	| first errors total freedom notAvailable |
	first := numbers reversed copyWith: aConstant.
	aBoolean ifFalse: [ ^ SFArray row: first ].
	notAvailable := SFError notAvailable.
	errors := aRegression standardErrors reversed copyWith: (aRegression hasConstant
			           ifTrue: [ aRegression constantError ]
			           ifFalse: [ notAvailable ]).
	total := aRegression explainedSum + aRegression errorSum.
	freedom := aRegression freedom.
	^ SFArray withRows: ({
			   first.
			   errors.
			   {
				   (total = 0.0
					    ifTrue: [ 1.0 ]
					    ifFalse: [ aRegression explainedSum / total ]).
				   aRegression standardError }.
			   {
				   (aRegression errorSum = 0.0
					    ifTrue: [ SFError number ]
					    ifFalse: [ aRegression explainedSum / aRegression usedCount / (aRegression errorSum / freedom) ]).
				   freedom asFloat }.
			   {
				   aRegression explainedSum.
				   aRegression errorSum } } collect: [ :row | row , (Array new: first size - row size withAll: notAvailable) ])
]

{ #category : 'functions' }
SFMatrixFunctions >> subtract: pivotRow from: aRow at: index [

	| factor |
	factor := (aRow at: index) / (pivotRow at: index).
	factor = 0.0 ifTrue: [ ^ self ].
	aRow at: index put: 0.0.
	index + 1 to: aRow size do: [ :column | aRow at: column put: (aRow at: column) - (factor * (pivotRow at: column)) ]
]

{ #category : 'fourier' }
SFMatrixFunctions >> transformOf: rows isInverse: isInverse [
	"The pairs of a real and an imaginary part. The angles come from whole numbers, so that they stay exact for many values."

	| count turns real imaginary sign scale |
	real := rows first.
	count := real size.
	imaginary := rows size = 2
		             ifTrue: [ rows second ]
		             ifFalse: [ Array new: count withAll: 0.0 ].
	turns := self turnsOf: count.
	sign := isInverse
		        ifTrue: [ 1.0 ]
		        ifFalse: [ -1.0 ].
	scale := isInverse
		         ifTrue: [ count asFloat ]
		         ifFalse: [ 1.0 ].
	^ (0 to: count - 1) collect: [ :frequency |
		  | x y |
		  x := y := 0.0.
		  1 to: count do: [ :index |
			  | turn sine |
			  turn := turns at: frequency * (index - 1) \\ count + 1.
			  sine := turn second * sign.
			  x := x + ((real at: index) * turn first) - ((imaginary at: index) * sine).
			  y := y + ((real at: index) * sine) + ((imaginary at: index) * turn first) ].
		  {
			  (x / scale).
			  (y / scale) } ]
]

{ #category : 'functions' }
SFMatrixFunctions >> transpose: array [
	"Rows become columns."

	<formula: 'TRANSPOSE(array:matrix) -> array'>
	^ array asSFArray transposed
]

{ #category : 'functions' }
SFMatrixFunctions >> trend: y with: x at: new hasConstant: hasConstant [

	^ self
		  regressionOf: y
		  with: x
		  hasConstant: hasConstant
		  do: [ :regression :isDown |
				  | points |
				  points := new ifNil: [
					            x ifNil: [ SFArray rows: y rows columns: y columns contents: ((1 to: y size) collect: [ :each | each asFloat ]) ] ].
				  self valuesOf: regression for: points isDown: isDown ]
]

{ #category : 'functions' }
SFMatrixFunctions >> trend: y x: x at: new hasConstant: hasConstant [
	"The values of the line that fits the points best, for the given x or for new ones."

	<formula: 'TREND(y:numberMatrix, x:numberMatrix?, new:numberMatrix?, hasConstant:logical?=TRUE) -> array'>
	^ self
		  trend: y
		  with: x
		  at: new
		  hasConstant: hasConstant
]

{ #category : 'fourier' }
SFMatrixFunctions >> turnsOf: count [
	"The cosines and the sines of the angles that share a turn. A quarter of a turn has whole numbers."

	| quarter |
	quarter := #( #( 1.0 0.0 ) #( 0.0 1.0 ) #( -1.0 0.0 ) #( 0.0 -1.0 ) ).
	^ (0 to: count - 1) collect: [ :index |
		  index * 4 \\ count = 0
			  ifTrue: [ quarter at: index * 4 // count + 1 ]
			  ifFalse: [
				  | angle |
				  angle := index * 2 * Float pi / count.
				  { angle cos. angle sin } ] ]
]

{ #category : 'functions' }
SFMatrixFunctions >> unit: size [
	"A matrix with 1 on its diagonal, and 0 elsewhere."

	<formula: 'MUNIT(size:integer) -> array'>
	self checkSize: size by: size.
	^ SFArray rows: size columns: size collect: [ :row :column |
			  row = column
				  ifTrue: [ 1.0 ]
				  ifFalse: [ 0.0 ] ]
]

{ #category : 'functions' }
SFMatrixFunctions >> valuesOf: aRegression for: aMatrix isDown: isDown [
	"isDown is nil when there is one variable, and each number of the matrix is a value of it."

	isDown ifNil: [ ^ aMatrix collect: [ :x | aRegression valueFor: { x } ] ].
	(isDown
		 ifTrue: [ aMatrix columns ]
		 ifFalse: [ aMatrix rows ]) = aRegression coefficients size ifFalse: [ self failReference ].
	^ isDown
		  ifTrue: [ SFArray column: ((1 to: aMatrix rows) collect: [ :row | aRegression valueFor: (aMatrix rowAt: row) ]) ]
		  ifFalse: [ SFArray row: ((1 to: aMatrix columns) collect: [ :column | aRegression valueFor: (aMatrix columnAt: column) ]) ]
]
