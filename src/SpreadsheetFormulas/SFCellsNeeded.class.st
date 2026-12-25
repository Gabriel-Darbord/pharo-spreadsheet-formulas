"
I stop the computation of a formula that reads cells whose values are not known yet. The engine computes these cells and starts the formula again.
"
Class {
	#name : 'SFCellsNeeded',
	#superclass : 'Exception',
	#instVars : [
		'cells'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}

{ #category : 'accessing' }
SFCellsNeeded >> cells [
	"The formula cells whose values are wanted."

	^ cells
]

{ #category : 'accessing' }
SFCellsNeeded >> cells: aCollection [

	cells := aCollection
]
