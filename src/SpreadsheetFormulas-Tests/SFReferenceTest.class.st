"
I test what happens to references when formulas are copied, or when cells move.
"
Class {
	#name : 'SFReferenceTest',
	#superclass : 'TestCase',
	#category : 'SpreadsheetFormulas-Tests-Syntax',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Syntax'
}

{ #category : 'tests - copy' }
SFReferenceTest >> testCopiesShareTheirTree [

	| formula |
	formula := SFFormula fromString: '=A1' at: 'B2'.
	self assert: (formula copiedTo: 'B3') node identicalTo: formula node
]

{ #category : 'tests - copy' }
SFReferenceTest >> testCopyChangesRelativeReferences [

	| formula |
	formula := SFFormula fromString: '=A1+$A1+A$1+$A$1' at: 'B2'.
	self assert: (formula copiedTo: 'C4') text equals: '=B3+$A3+B$1+$A$1'.
	self assert: (formula copiedTo: 'B2') text equals: '=A1+$A1+A$1+$A$1'
]

{ #category : 'tests - copy' }
SFReferenceTest >> testCopyOfWholeColumns [

	self assert: ((SFFormula fromString: '=SUM(A:$B,1:$2)' at: 'C3') copiedTo: 'D4') text equals: '=SUM(B:$B,2:$2)'
]

{ #category : 'tests - copy' }
SFReferenceTest >> testCopyOutsideOfTheSheet [

	self assert: ((SFFormula fromString: '=A1+B2' at: 'B2') copiedTo: 'A2') text equals: '=#REF!+A2'.
	self
		assert: (((SFFormula fromString: '=Sales!A1' at: 'B2') copiedTo: 'B1') textIn: SFSyntax openFormula)
		equals: 'of:=[$Sales.#REF!]'
]

{ #category : 'tests - move' }
SFReferenceTest >> testMoveToAnotherSheet [

	| move |
	move := SFReferenceMove from: 'Data!A1' to: 'Other!B2'.
	self assert: (move appliedTo: (SFFormula fromString: '=A1+Other!A1')) text equals: '=Other!B2+Other!A1'.
	move formulaSheetName: 'Other'.
	self assert: (move appliedTo: (SFFormula fromString: '=A1+Data!A1')) text equals: '=A1+B2'
]

{ #category : 'tests - move' }
SFReferenceTest >> testMovedFormulaRefersToTheSameCells [

	self assert: ((SFFormula fromString: '=A1+$A1+SUM(B2:B9)' at: 'B2') movedTo: 'F7') text equals: '=A1+$A1+SUM(B2:B9)'
]

{ #category : 'tests - move' }
SFReferenceTest >> testReferencesToCellsThatMoved [

	| move |
	move := SFReferenceMove from: 'A1:A3' to: 'C5'.
	self assert: (move appliedTo: (SFFormula fromString: '=SUM(A1:A3)+A4' at: 'D9')) text equals: '=SUM(C5:C7)+A4'.
	self assert: (move appliedTo: (SFFormula fromString: '=$A$2+A2:A4' at: 'D9')) text equals: '=$C$6+A2:A4'
]
