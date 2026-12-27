"
I change the references of a formula after cells were cut and pasted somewhere else: what refers to the cells that moved refers to their new place.

	move := SFReferenceMove from: 'A1:A3' to: 'C5'.
	(move appliedTo: (SFFormula fromString: '=SUM(A1:A3)+A4')) text ""'=SUM(C5:C7)+A4'""

A reference to a part of the area moves too. A reference that is only partly inside stays as it is.
"
Class {
	#name : 'SFReferenceMove',
	#superclass : 'Object',
	#instVars : [
		'sheetName',
		'area',
		'rows',
		'columns',
		'targetSheetName',
		'formulaSheetName'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
SFReferenceMove class >> from: anArea to: anAddress [
	"The areas are texts such as 'A1:B3' or 'Sales!A1:B3', and the target is the first cell."

	^ self new setFrom: anArea to: anAddress
]

{ #category : 'applying' }
SFReferenceMove >> appliedTo: aFormula [

	^ aFormula rewrittenBy: [ :node | node movedBy: self row: aFormula row column: aFormula column ]
]

{ #category : 'private' }
SFReferenceMove >> concerns: aNode row: row column: column [
	"Whether all cells of the reference moved."

	| sheet other |
	sheet := aNode sheets ifNil: [ formulaSheetName ] ifNotNil: [ :sheets |
			         (sheets hasOneSheet and: [ sheets workbook isNil ]) ifFalse: [ ^ false ].
			         sheets first ].
	(sheet = sheetName or: [ sheet isNotNil and: [ sheetName isNotNil and: [ sheet sameAs: sheetName ] ] ]) ifFalse: [ ^ false ].
	other := aNode last ifNil: [ aNode first ].
	^ {
		  aNode first.
		  other } allSatisfy: [ :address |
			  ((address rowFrom: row) between: area top and: area bottom) and: [
				  (address columnFrom: column) between: area left and: area right ] ]
]

{ #category : 'accessing' }
SFReferenceMove >> formulaSheetName: aString [
	"The sheet of the formulas, when it is not the one of the cells that moved."

	formulaSheetName := aString
]

{ #category : 'applying' }
SFReferenceMove >> nodeFor: aNode row: row column: column [
	"The reference to the new place, or the same node when its cells did not move."

	| moved |
	(self concerns: aNode row: row column: column) ifFalse: [ ^ aNode ].
	moved := aNode
		         withFirst: (aNode first movedByRows: rows columns: columns)
		         last: (aNode last ifNotNil: [ :last | last movedByRows: rows columns: columns ]).
	^ targetSheetName = sheetName
		  ifTrue: [ moved ]
		  ifFalse: [
				  moved withSheets: (targetSheetName = formulaSheetName
						   ifTrue: [ nil ]
						   ifFalse: [ SFSheetPrefix named: targetSheetName ]) ]
]

{ #category : 'private' }
SFReferenceMove >> pointOf: anAddress [
	"The cell of an address that was read in A1."

	^ (anAddress columnFrom: 1) @ (anAddress rowFrom: 1)
]

{ #category : 'initialization' }
SFReferenceMove >> setFrom: areaText to: targetText [

	| target origin other |
	origin := (SFFormula fromString: areaText) node.
	target := (SFFormula fromString: targetText) node.
	other := origin last ifNil: [ origin first ].
	sheetName := origin sheets ifNotNil: [ :sheets | sheets first ].
	targetSheetName := target sheets ifNotNil: [ :sheets | sheets first ] ifNil: [ sheetName ].
	area := Rectangle origin: (self pointOf: origin first) corner: (self pointOf: other).
	rows := (self pointOf: target first) y - area top.
	columns := (self pointOf: target first) x - area left.
	formulaSheetName := sheetName
]
