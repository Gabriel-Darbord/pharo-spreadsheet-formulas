Extension { #name : 'Time' }

{ #category : '*SpreadsheetFormulas' }
Time >> sfCellValueWith: someConventions [
	"A cell holds a time as a part of a day."

	^ self asDuration asNanoSeconds / 86400000000000.0
]
