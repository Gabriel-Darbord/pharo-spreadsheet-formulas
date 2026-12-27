"
I find the coefficients of `y = m1*x1 + m2*x2 + ... + b` with the smallest sum of squared errors, by reflections of Householder.

A column that is a combination of the others gets the coefficient 0.

The errors of the line are small numbers beside y, so rounding would leave few of their digits. I compute them from the first coefficients with twice the digits, and then correct the coefficients with them.

```smalltalk
regression := SFRegression columns: #(#(1.0 2.0 3.0)) y: #(3.0 5.0 7.0) hasConstant: true.
regression coefficients.	""#(2.0)""
regression constant	""1.0""
```

"
Class {
	#name : 'SFRegression',
	#superclass : 'Object',
	#instVars : [
		'columns',
		'y',
		'hasConstant',
		'means',
		'yMean',
		'triangle',
		'rotated',
		'used',
		'coefficients',
		'xs',
		'ys',
		'constant',
		'rotatedErrors'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFRegression class >> columns: someColumns y: numbers hasConstant: aBoolean [

	^ self new setColumns: someColumns y: numbers hasConstant: aBoolean
]

{ #category : 'computing' }
SFRegression >> apply: aVector to: aColumn [

	| product |
	product := 0.0.
	1 to: aColumn size do: [ :row | product := product + ((aVector at: row) * (aColumn at: row)) ].
	product := product * 2.0.
	1 to: aColumn size do: [ :row | aColumn at: row put: (aColumn at: row) - (product * (aVector at: row)) ]
]

{ #category : 'computing' }
SFRegression >> centreOf: numbers [
	"With a constant the numbers are taken around their mean, which loses fewer digits."

	^ hasConstant
		  ifTrue: [ (SFSample on: numbers) mean ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'computing' }
SFRegression >> coefficients [

	^ coefficients
]

{ #category : 'computing' }
SFRegression >> constant [

	^ constant
]

{ #category : 'computing' }
SFRegression >> constantError [

	| length |
	length := self lengthOfSolution: (used collect: [ :index | means at: index ]).
	^ (1.0 / y size + length squared) sqrt * self standardError
]

{ #category : 'computing' }
SFRegression >> errorOfRow: row [
	"y less the value of the line, computed with twice the digits: `rest` has what each step loses."

	| sum rest add |
	sum := ys at: row.
	rest := 0.0.
	add := [ :number |
		       | next part |
		       next := sum + number.
		       part := next - sum.
		       rest := rest + (sum - (next - part)) + (number - part).
		       sum := next ].
	add value: constant negated.
	used do: [ :index |
			| coefficient x |
			coefficient := coefficients at: index.
			x := (xs at: index) at: row.
			add value: (coefficient * x) negated.
			rest := rest - (SFNumerics errorOfProduct: coefficient with: x) ].
	^ sum + rest
]

{ #category : 'computing' }
SFRegression >> errorSum [
	"The sum of the squares of the errors. What only rounding made is zero."

	| sum |
	sum := (used size + 1 to: rotatedErrors size) inject: 0.0 into: [ :all :row | all + (rotatedErrors at: row) squared ].
	^ sum <= (self explainedSum * 1.0e-26)
		  ifTrue: [ 0.0 ]
		  ifFalse: [ sum ]
]

{ #category : 'computing' }
SFRegression >> explainedSum [
	"The sum of the squares that the line explains."

	^ (1 to: used size) inject: 0.0 into: [ :sum :row | sum + (rotated at: row) squared ]
]

{ #category : 'computing' }
SFRegression >> freedom [
	"The degrees of freedom of the errors."

	^ y size - used size - (hasConstant
		   ifTrue: [ 1 ]
		   ifFalse: [ 0 ])
]

{ #category : 'accessing' }
SFRegression >> hasConstant [

	^ hasConstant
]

{ #category : 'computing' }
SFRegression >> lengthOfSolution: aVector [
	"Solve the system of the transposed triangle, and answer the length of the solution."

	| solution |
	solution := Array new: used size.
	1 to: used size do: [ :row |
			| sum |
			sum := aVector at: row.
			1 to: row - 1 do: [ :other | sum := sum - (((triangle at: row) at: other) * (solution at: other)) ].
			solution at: row put: sum / ((triangle at: row) at: row) ].
	^ (solution inject: 0.0 into: [ :all :each | all + each squared ]) sqrt
]

{ #category : 'computing' }
SFRegression >> refine [
	"Correct the line with the line through its errors."

	| errors mean |
	rotatedErrors := rotated.
	errors := (1 to: ys size) collect: [ :row | self errorOfRow: row ] as: Array.
	(errors allSatisfy: [ :each | each isFinite ]) ifFalse: [ ^ self ].
	mean := self centreOf: errors.
	rotatedErrors := errors collect: [ :each | each - mean ].
	used do: [ :index | self apply: (columns at: index) to: rotatedErrors ].
	constant := constant + mean.
	(self solutionFor: rotatedErrors) doWithIndex: [ :correction :place |
			| index |
			index := used at: place.
			coefficients at: index put: (coefficients at: index) + correction.
			constant := constant - (correction * (means at: index)) ]
]

{ #category : 'computing' }
SFRegression >> reflect: index [
	"Make the column zero below its place, unless the others explain it already."

	| column place length whole vector scale |
	column := (columns at: index) copy.
	whole := (column inject: 0.0 into: [ :sum :each | sum + each squared ]) sqrt.
	place := used size + 1.
	place > column size ifTrue: [ ^ self ].
	used do: [ :each | self apply: (columns at: each) to: column ].
	length := ((place to: column size) inject: 0.0 into: [ :sum :row | sum + (column at: row) squared ]) sqrt.
	length <= (whole * 1.0e-12) ifTrue: [ ^ self ].
	vector := column copy.
	1 to: place - 1 do: [ :row | vector at: row put: 0.0 ].
	(vector at: place) > 0.0 ifTrue: [ length := length negated ].
	vector at: place put: (vector at: place) - length.
	scale := (vector inject: 0.0 into: [ :sum :each | sum + each squared ]) sqrt.
	scale > 0.0 ifTrue: [ 1 to: vector size do: [ :row | vector at: row put: (vector at: row) / scale ] ].
	self apply: vector to: column.
	self apply: vector to: rotated.
	"The column is not needed again, its reflection is."
	columns at: index put: vector.
	triangle add: column.
	used add: index
]

{ #category : 'computing' }
SFRegression >> setColumns: someColumns y: numbers hasConstant: aBoolean [

	hasConstant := aBoolean.
	xs := someColumns.
	ys := numbers.
	means := someColumns collect: [ :each | self centreOf: each ].
	yMean := self centreOf: numbers.
	columns := (1 to: someColumns size) collect: [ :index |
		           (someColumns at: index) collect: [ :each | each - (means at: index) ] as: Array ].
	y := numbers collect: [ :each | each - yMean ] as: Array.
	self
		solve;
		refine
]

{ #category : 'computing' }
SFRegression >> solutionFor: aVector [
	"Solve the system of the triangle for the rotated vector: one number for each used column."

	| solution |
	solution := Array new: used size.
	used size to: 1 by: -1 do: [ :place |
			| sum |
			sum := aVector at: place.
			place + 1 to: used size do: [ :other | sum := sum - (((triangle at: other) at: place) * (solution at: other)) ].
			solution at: place put: sum / ((triangle at: place) at: place) ].
	^ solution
]

{ #category : 'computing' }
SFRegression >> solve [

	used := OrderedCollection new.
	triangle := OrderedCollection new.
	rotated := y copy.
	1 to: columns size do: [ :index | self reflect: index ].
	coefficients := Array new: columns size withAll: 0.0.
	(self solutionFor: rotated) doWithIndex: [ :coefficient :place | coefficients at: (used at: place) put: coefficient ].
	constant := hasConstant
		            ifTrue: [ yMean ]
		            ifFalse: [ 0.0 ].
	coefficients with: means do: [ :coefficient :mean | constant := constant - (coefficient * mean) ]
]

{ #category : 'computing' }
SFRegression >> standardError [
	"The standard error of y."

	^ self freedom <= 0
		  ifTrue: [ 0.0 ]
		  ifFalse: [ (self errorSum / self freedom) sqrt ]
]

{ #category : 'computing' }
SFRegression >> standardErrors [
	"The standard error of each coefficient."

	| errors error |
	error := self standardError.
	errors := Array new: coefficients size withAll: 0.0.
	used withIndexDo: [ :index :place |
			| unit |
			unit := (1 to: used size) collect: [ :each |
					        each = place
						        ifTrue: [ 1.0 ]
						        ifFalse: [ 0.0 ] ].
			errors at: index put: (self lengthOfSolution: unit) * error ].
	^ errors
]

{ #category : 'computing' }
SFRegression >> usedCount [

	^ used size
]

{ #category : 'computing' }
SFRegression >> valueFor: numbers [
	"The y of the line for a value of each x."

	| sum |
	sum := self constant.
	coefficients with: numbers do: [ :coefficient :x | sum := sum + (coefficient * x) ].
	^ sum
]
