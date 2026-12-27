Extension { #name : 'Date' }

{ #category : '*SpreadsheetFormulas' }
Date >> sfCellValueWith: someConventions [
	"A cell holds a date as the number of its day."

	^ (someConventions calendar serialForDate: self) asFloat
]
