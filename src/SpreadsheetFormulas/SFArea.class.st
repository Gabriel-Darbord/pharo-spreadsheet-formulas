"
I am a rectangle of cells of one sheet.

	book := SFWorkbook new.
	sheet := book addSheet: 'Data'.
	sheet at: 'A1' put: 5.
	(SFArea sheet: sheet top: 1 left: 1 bottom: 2 right: 1) asSFArray asRows. ""#( #( 5.0 ) #( nil ) )""
"
Class {
	#name : 'SFArea',
	#superclass : 'SFReference',
	#instVars : [
		'sheet',
		'top',
		'left',
		'bottom',
		'right'
	],
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'instance creation' }
SFArea class >> sheet: aSheet top: top left: left bottom: bottom right: right [

	^ self new
		  setSheet: aSheet
		  top: top
		  left: left
		  bottom: bottom
		  right: right
]

{ #category : 'comparing' }
SFArea >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ sheet == anObject sheet and: [
		  top = anObject top and: [ left = anObject left and: [ bottom = anObject bottom and: [ right = anObject right ] ] ] ]
]

{ #category : 'accessing' }
SFArea >> areas [

	^ { self }
]

{ #category : 'converting' }
SFArea >> asSFArray [
	"A copy of my values. The rows after the end of the sheet are empty."

	| contents columns |
	columns := self columns.
	self rows * columns > 20000000 ifTrue: [ ^ SFError calculation signal: 'the area is too large for an array' ].
	contents := Array new: self rows * columns.
	self demand.
	self cellsDo: [ :row :column :value | contents at: row - top * columns + (column - left) + 1 put: value ].
	^ SFArray rows: self rows columns: columns contents: contents
]

{ #category : 'accessing' }
SFArea >> at: index [
	"The value at an index that counts along the rows."

	| zeroBased |
	zeroBased := index - 1.
	^ self atRow: zeroBased // self columns + 1 column: zeroBased \\ self columns + 1
]

{ #category : 'accessing' }
SFArea >> atRow: row column: column [

	^ sheet valueAtRow: top + row - 1 column: left + column - 1
]

{ #category : 'accessing' }
SFArea >> bottom [

	^ bottom
]

{ #category : 'accessing' }
SFArea >> broadcastRow: row column: column [

	| ownRow ownColumn |
	ownRow := top = bottom
		          ifTrue: [ 1 ]
		          ifFalse: [ row ].
	ownColumn := left = right
		             ifTrue: [ 1 ]
		             ifFalse: [ column ].
	^ (ownRow <= self rows and: [ ownColumn <= self columns ])
		  ifTrue: [ self atRow: ownRow column: ownColumn ]
		  ifFalse: [ SFError notAvailable ]
]

{ #category : 'enumerating' }
SFArea >> cellsDo: aBlock [
	"Give the row, the column and the value of the cells that are not empty. The numbers are those of the sheet."

	| lastColumn |
	lastColumn := right min: sheet columnCount.
	top to: (bottom min: sheet rowCount) do: [ :row |
			left to: lastColumn do: [ :column |
			(sheet valueAtRow: row column: column) ifNotNil: [ :value | aBlock value: row value: column value: value ] ] ]
]

{ #category : 'accessing' }
SFArea >> columnAt: column [

	^ (1 to: self rows) collect: [ :row | self atRow: row column: column ]
]

{ #category : 'accessing' }
SFArea >> columns [

	^ right - left + 1
]

{ #category : 'evaluating' }
SFArea >> demand [
	"Make sure that my cells have their values. It is faster than to find it out cell by cell."

	sheet workbook engine needArea: self
]

{ #category : 'accessing' }
SFArea >> errorFor: conventions [
	"The error that wins when several of my cells have one."

	| found column |
	self cellsDo: [ :eachRow :eachColumn :value |
			value sfType == #error ifTrue: [
					conventions readsAlongColumns ifFalse: [ ^ value ].
					(found isNil or: [ eachColumn < column ]) ifTrue: [
							found := value.
							column := eachColumn ] ] ].
	^ found
]

{ #category : 'computing' }
SFArea >> firstRow: row column: column rows: rowCount columns: columnCount [
	"The part of me that begins at a place. It is a reference too."

	^ self class
		  sheet: sheet
		  top: top + row - 1
		  left: left + column - 1
		  bottom: top + row + rowCount - 2
		  right: left + column + columnCount - 2
]

{ #category : 'comparing' }
SFArea >> hash [

	^ ((sheet identityHash bitXor: top * 31 + left) bitXor: bottom * 131 + right) hash
]

{ #category : 'testing' }
SFArea >> includesArea: anArea [

	^ sheet == anArea sheet and: [
		  (self includesRow: anArea top column: anArea left) and: [ self includesRow: anArea bottom column: anArea right ] ]
]

{ #category : 'testing' }
SFArea >> includesRow: row column: column [

	^ (row between: top and: bottom) and: [ column between: left and: right ]
]

{ #category : 'converting' }
SFArea >> intersectionIn: anEvaluation [

	(left = right and: [ anEvaluation row between: top and: bottom ]) ifTrue: [ ^ sheet valueAtRow: anEvaluation row column: left ].
	(top = bottom and: [ anEvaluation column between: left and: right ]) ifTrue: [
		^ sheet valueAtRow: top column: anEvaluation column ].
	^ SFError value withDetail: 'an area is no single value'
]

{ #category : 'computing' }
SFArea >> intersectionWith: anArea [
	"The common part, or nil."

	| newTop newLeft newBottom newRight |
	sheet == anArea sheet ifFalse: [ ^ nil ].
	newTop := top max: anArea top.
	newLeft := left max: anArea left.
	newBottom := bottom min: anArea bottom.
	newRight := right min: anArea right.
	^ (newTop <= newBottom and: [ newLeft <= newRight ])
		  ifTrue: [
				  self class
					  sheet: sheet
					  top: newTop
					  left: newLeft
					  bottom: newBottom
					  right: newRight ]
		  ifFalse: [ nil ]
]

{ #category : 'testing' }
SFArea >> isSingleCell [

	^ top = bottom and: [ left = right ]
]

{ #category : 'testing' }
SFArea >> isVector [

	^ top = bottom or: [ left = right ]
]

{ #category : 'accessing' }
SFArea >> left [

	^ left
]

{ #category : 'printing' }
SFArea >> printOn: aStream [

	aStream << sheet name << '!' << (SFAddress textForRow: top column: left).
	self isSingleCell ifFalse: [ aStream << ':' << (SFAddress textForRow: bottom column: right) ]
]

{ #category : 'accessing' }
SFArea >> right [

	^ right
]

{ #category : 'accessing' }
SFArea >> rowAt: row [

	^ (1 to: self columns) collect: [ :column | self atRow: row column: column ]
]

{ #category : 'accessing' }
SFArea >> rows [

	^ bottom - top + 1
]

{ #category : 'initialization' }
SFArea >> setSheet: aSheet top: topRow left: leftColumn bottom: bottomRow right: rightColumn [

	sheet := aSheet.
	top := topRow min: bottomRow.
	left := leftColumn min: rightColumn.
	bottom := topRow max: bottomRow.
	right := leftColumn max: rightColumn
]

{ #category : 'converting' }
SFArea >> sfOperandIn: anEvaluation [

	self isSingleCell ifTrue: [ ^ sheet valueAtRow: top column: left ].
	^ anEvaluation isArrayMode
		  ifTrue: [ self asSFArray ]
		  ifFalse: [ self intersectionIn: anEvaluation ]
]

{ #category : 'converting' }
SFArea >> sfScalarIn: anEvaluation [
	"The value of my cell. Of several cells, the one in the row or the column of the formula, which is what spreadsheets call implicit intersection."

	self isSingleCell ifTrue: [ ^ sheet valueAtRow: top column: left ].
	anEvaluation isArrayMode ifTrue: [ ^ sheet valueAtRow: top column: left ].
	^ self intersectionIn: anEvaluation
]

{ #category : 'accessing' }
SFArea >> sheet [

	^ sheet
]

{ #category : 'accessing' }
SFArea >> size [

	^ self rows * self columns
]

{ #category : 'computing' }
SFArea >> spanWith: anArea [
	"The smallest area with both of us: the value of the operator `:`."

	^ self class
		  sheet: sheet
		  top: (top min: anArea top)
		  left: (left min: anArea left)
		  bottom: (bottom max: anArea bottom)
		  right: (right max: anArea right)
]

{ #category : 'accessing' }
SFArea >> top [

	^ top
]

{ #category : 'accessing' }
SFArea >> usedColumns [

	^ (right min: sheet columnCount) - left + 1 max: 1
]

{ #category : 'accessing' }
SFArea >> usedRows [
	"The rows of mine down to the last one of the sheet that has something. At least one."

	^ (bottom min: sheet rowCount) - top + 1 max: 1
]

{ #category : 'enumerating' }
SFArea >> valuesDo: aBlock [

	self demand.
	self cellsDo: [ :row :column :value | aBlock value: value ]
]
