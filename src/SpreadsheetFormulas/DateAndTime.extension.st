Extension { #name : 'DateAndTime' }

{ #category : '*SpreadsheetFormulas' }
DateAndTime >> sfCellValueWith: someConventions [

	^ someConventions calendar serialForDateAndTime: self
]
