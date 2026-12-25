"
I check what is computed after a change, and in which order.
"
Class {
	#name : 'SFSpillTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Engine',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Engine'
}

{ #category : 'tests' }
SFSpillTest >> testArrayFormula [
	"The old kind of array formula has a size of its own."

	self put: #( #( 1 ) #( 2 ) ).
	sheet at: 'C1:C3' putArrayFormula: '=A1:A2*2'.
	self assert: (sheet valueAt: 'C1') equals: 2.
	self assert: (sheet valueAt: 'C2') equals: 4.
	self assert: (sheet valueAt: 'C3') code equals: '#N/A'
]

{ #category : 'tests' }
SFSpillTest >> testBlockedSpill [

	sheet
		at: 'A2' put: 'in the way';
		at: 'A1' put: '=SEQUENCE(3)'.
	self assert: (sheet valueAt: 'A1') code equals: '#SPILL!'.
	self assert: (sheet valueAt: 'A2') equals: 'in the way'.
	sheet at: 'A2' put: nil.
	self assert: (sheet valueAt: 'A1') equals: 1.
	self assert: (sheet valueAt: 'A3') equals: 3.
	sheet at: 'A3' put: 0.
	self assert: (sheet valueAt: 'A1') code equals: '#SPILL!'
]

{ #category : 'tests' }
SFSpillTest >> testFilterChangesItsSize [

	self put: #( #( 'Lyon' 1 ) #( 'Paris' 2 ) #( 'Lyon' 3 ) ).
	sheet at: 'D1' put: '=FILTER(B1:B3,A1:A3="Lyon")'.
	self assert: (sheet valueAt: 'D2') equals: 3.
	sheet at: 'A2' put: 'Lyon'.
	self assert: (sheet valueAt: 'D3') equals: 3.
	sheet
		at: 'A1' put: 'Nice';
		at: 'A2' put: 'Nice';
		at: 'A3' put: 'Nice'.
	self assert: (sheet valueAt: 'D1') code equals: '#CALC!'.
	self assert: (sheet valueAt: 'D2') isNil
]

{ #category : 'tests' }
SFSpillTest >> testSingleFormula [
	"Before there was spill, a formula took the cell of its own row."

	self put: #( #( 1 ) #( 2 ) ).
	sheet at: 'C2' put: (SFFormula fromString: '=A1:A2*2' at: 'C2') asSingle.
	self assert: (sheet valueAt: 'C2') equals: 4.
	self assert: (sheet valueAt: 'C3') isNil
]

{ #category : 'tests' }
SFSpillTest >> testSpill [

	sheet at: 'B2' put: '=SEQUENCE(2,3)'.
	self assert: (sheet valueAt: 'B2') equals: 1.
	self assert: (sheet valueAt: 'D3') equals: 6.
	self assert: (sheet valueAt: 'E3') isNil
]

{ #category : 'tests' }
SFSpillTest >> testSpillBecomesSmaller [

	sheet
		at: 'A1' put: 3;
		at: 'B1' put: '=SEQUENCE(A1)';
		at: 'C1' put: '=COUNT(B1:B9)'.
	self assert: (sheet valueAt: 'C1') equals: 3.
	sheet at: 'A1' put: 2.
	self assert: (sheet valueAt: 'C1') equals: 2.
	self assert: (sheet valueAt: 'B3') isNil
]

{ #category : 'tests' }
SFSpillTest >> testSpillFollowsItsSource [

	self put: #( #( 3 ) #( 1 ) #( 2 ) ).
	sheet
		at: 'C1' put: '=SORT(A1:A3)';
		at: 'D1' put: '=SUM(C1:C3)';
		at: 'E1' put: '=C3*10'.
	self assert: (sheet valueAt: 'E1') equals: 30.
	sheet at: 'A1' put: 9.
	self assert: (sheet valueAt: 'D1') equals: 12.
	self assert: (sheet valueAt: 'E1') equals: 90
]

{ #category : 'tests' }
SFSpillTest >> testSpillReference [

	sheet
		at: 'A1' put: '=SEQUENCE(4)';
		at: 'C1' put: '=SUM(A1#)';
		at: 'C2' put: '=SUM(C1#)'.
	self assert: (sheet valueAt: 'C1') equals: 10.
	self assert: (sheet valueAt: 'C2') code equals: '#REF!'
]
