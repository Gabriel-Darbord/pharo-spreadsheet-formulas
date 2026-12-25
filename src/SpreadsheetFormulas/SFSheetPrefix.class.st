"
I am the part of a reference that names the sheet: `Sales!`, `'My sheet'!`, `January:March!` or `[Other.xlsx]Sales!`.

	(SFSheetPrefix named: 'Sales') first. ""'Sales'""
"
Class {
	#name : 'SFSheetPrefix',
	#superclass : 'Object',
	#instVars : [
		'workbook',
		'first',
		'last',
		'isFirstAbsolute',
		'isLastAbsolute'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFSheetPrefix class >> named: aString [

	^ self workbook: nil first: aString last: nil
]

{ #category : 'instance creation' }
SFSheetPrefix class >> workbook: aBookName first: aString last: anotherString [

	^ self new setWorkbook: aBookName first: aString last: anotherString
]

{ #category : 'comparing' }
SFSheetPrefix >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ workbook = anObject workbook and: [ first = anObject first and: [ last = anObject last ] ]
]

{ #category : 'accessing' }
SFSheetPrefix >> first [

	^ first
]

{ #category : 'testing' }
SFSheetPrefix >> hasOneSheet [

	^ last isNil or: [ last = first ]
]

{ #category : 'comparing' }
SFSheetPrefix >> hash [

	^ first hash
]

{ #category : 'accessing' }
SFSheetPrefix >> isFirstAbsolute [
	"Whether a dollar is before the sheet, which only OpenDocument writes."

	^ isFirstAbsolute
]

{ #category : 'initialization' }
SFSheetPrefix >> isFirstAbsolute: aBoolean isLastAbsolute: anotherBoolean [

	isFirstAbsolute := aBoolean.
	isLastAbsolute := anotherBoolean
]

{ #category : 'accessing' }
SFSheetPrefix >> isLastAbsolute [

	^ isLastAbsolute
]

{ #category : 'accessing' }
SFSheetPrefix >> last [
	"The last sheet of January:March!, or nil when there is one sheet."

	^ last
]

{ #category : 'initialization' }
SFSheetPrefix >> setWorkbook: aBookName first: aString last: anotherString [

	workbook := aBookName.
	first := aString.
	last := anotherString.
	isFirstAbsolute := true.
	isLastAbsolute := true
]

{ #category : 'evaluating' }
SFSheetPrefix >> sheetsIn: anEvaluation ifAbsent: aBlock [
	"The sheets that I name. The block gets the error when one is not there."

	| book from to |
	book := workbook ifNil: [ anEvaluation workbook ] ifNotNil: [ anEvaluation workbook linkedWorkbookNamed: workbook ].
	book ifNil: [ ^ aBlock value: (SFError reference withDetail: ('the workbook {1} is not linked' format: { workbook })) ].
	first ifNil: [ ^ { book sheets first } ].
	from := book sheetNamed: first ifAbsent: [ ^ aBlock value: (SFError reference withDetail: 'there is no sheet ' , first) ].
	self hasOneSheet ifTrue: [ ^ { from } ].
	to := book sheetNamed: last ifAbsent: [ ^ aBlock value: (SFError reference withDetail: 'there is no sheet ' , last) ].
	^ book sheets copyFrom: (from position min: to position) to: (from position max: to position)
]

{ #category : 'accessing' }
SFSheetPrefix >> workbook [
	"The name of another workbook, or nil."

	^ workbook
]
