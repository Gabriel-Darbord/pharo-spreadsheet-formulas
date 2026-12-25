"
I am a name that a workbook, or one of its sheets, gives to a formula.

	book define: 'Rate' as: '=Data!$B$1'.
	book define: 'Twice' as: '=LAMBDA(x,2*x)'
"
Class {
	#name : 'SFName',
	#superclass : 'Object',
	#instVars : [
		'name',
		'formula',
		'scope'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}

{ #category : 'instance creation' }
SFName class >> name: aString formula: aFormula scope: aSheet [

	^ self new setName: aString formula: aFormula scope: aSheet
]

{ #category : 'accessing' }
SFName >> formula [

	^ formula
]

{ #category : 'accessing' }
SFName >> name [

	^ name
]

{ #category : 'accessing' }
SFName >> node [

	^ formula node
]

{ #category : 'printing' }
SFName >> printOn: aStream [

	aStream << name << ' ' << formula text
]

{ #category : 'accessing' }
SFName >> scope [
	"The sheet that sees me, or nil when all sheets do."

	^ scope
]

{ #category : 'initialization' }
SFName >> setName: aString formula: aFormula scope: aSheet [

	name := aString.
	formula := aFormula.
	scope := aSheet
]
