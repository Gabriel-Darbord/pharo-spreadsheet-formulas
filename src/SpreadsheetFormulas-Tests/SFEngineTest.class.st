"
I check what is computed after a change, and in which order.
"
Class {
	#name : 'SFEngineTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Engine',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Engine'
}

{ #category : 'private' }
SFEngineTest >> assertSameAsNew [
	"A new workbook with the same contents shows the same values."

	| other |
	other := SFWorkbook new addSheet: sheet name.
	sheet cells contentsDo: [ :row :column :content | other row: row column: column put: content ].
	1 to: 12 do: [ :row |
		1 to: 8 do: [ :column | self assert: (sheet valueAtRow: row column: column) equals: (other valueAtRow: row column: column) ] ]
]

{ #category : 'tests' }
SFEngineTest >> computationsDuring: aBlock [
	"How many formulas the block computes."

	| before |
	before := book engine computationCount.
	aBlock value.
	^ book engine computationCount - before
]

{ #category : 'tests' }
SFEngineTest >> testAreaDependency [

	sheet at: 'C1' put: '=SUM(A1:B100)'.
	self assert: (sheet valueAt: 'C1') equals: 0.
	sheet at: 'B77' put: 5.
	self assert: (sheet valueAt: 'C1') equals: 5.
	sheet at: 'B101' put: 5.
	self assert: (sheet valueAt: 'C1') equals: 5
]

{ #category : 'tests' }
SFEngineTest >> testArrayMayNameItsOwnCells [
	"ROW does not read the cells, so there is no circle."

	sheet at: 'A1' put: '=ROW(A1:A3)*B1'.
	sheet at: 'B1' put: 2.
	self assert: (sheet valueAt: 'A3') equals: 6.
	sheet at: 'B1' put: 3.
	self assert: (sheet valueAt: 'A3') equals: 9
]

{ #category : 'tests' }
SFEngineTest >> testArrayThatChangesWhatItReads [
	"D7 reads the second value of E3. When that value is not there any more, no circle is left."

	sheet
		at: 'C1' put: 2;
		at: 'E3' put: '=SEQUENCE(C1)+0*D7';
		at: 'D7' put: '=E4+1'.
	self assert: (sheet valueAt: 'E3') code equals: '#CIRCULAR!'.
	sheet at: 'C1' put: 1.
	self assert: (sheet valueAt: 'E3') equals: 1.
	self assert: (sheet valueAt: 'D7') equals: 1.
	self assertSameAsNew
]

{ #category : 'tests' }
SFEngineTest >> testArrayThatReachesItselfIsACircle [
	"The array of E3 fills E4, which D7 reads, which E3 reads. It is the same whatever was typed first."

	sheet at: 'E3' put: '=SORT(D7:D8)'.
	book compute.
	sheet at: 'D7' put: '=E4:E7*2'.
	self assert: (sheet valueAt: 'E3') code equals: '#CIRCULAR!'.
	self assert: (sheet valueAt: 'D7') code equals: '#CIRCULAR!'.
	self assertSameAsNew.
	sheet at: 'D7' put: 4.
	self assert: (sheet valueAt: 'E3') equals: 4.
	self assertSameAsNew
]

{ #category : 'tests' }
SFEngineTest >> testArrayThatReachesItselfThroughABranch [

	sheet at: 'E1' put: '=SORT(B2:B5)'.
	book compute.
	sheet at: 'B2' put: '=IF(N(E2)>2,B5,C1)'.
	self assertSameAsNew.
	self assert: (sheet valueAt: 'E1') code equals: '#CIRCULAR!'
]

{ #category : 'tests' }
SFEngineTest >> testBranchThatIsNotTakenIsNoCircle [

	sheet
		at: 'A1' put: true;
		at: 'B1' put: '=IF(A1,1,B2)';
		at: 'B2' put: '=B1+1'.
	self assert: (sheet valueAt: 'B2') equals: 2.
	sheet at: 'A1' put: false.
	self assert: (sheet valueAt: 'B2') code equals: '#CIRCULAR!'
]

{ #category : 'tests' }
SFEngineTest >> testCellThatNeedsItself [

	sheet at: 'A1' put: '=A1+1'.
	self assert: (sheet valueAt: 'A1') code equals: '#CIRCULAR!'.
	sheet at: 'A2' put: '=SUM(A1:A3)'.
	self assert: (sheet valueAt: 'A2') code equals: '#CIRCULAR!'
]

{ #category : 'tests' }
SFEngineTest >> testChangeOfConventionsComputesAll [

	sheet at: 'A1' put: '=0^0'.
	self assert: (sheet valueAt: 'A1') code equals: '#NUM!'.
	book conventions: SFConventions libreOffice.
	self assert: (sheet valueAt: 'A1') equals: 1
]

{ #category : 'tests' }
SFEngineTest >> testChangedFormula [

	sheet
		at: 'A1' put: 1;
		at: 'A2' put: 2;
		at: 'B1' put: '=A1';
		at: 'C1' put: '=B1*2'.
	self assert: (sheet valueAt: 'C1') equals: 2.
	sheet at: 'B1' put: '=A2'.
	self assert: (sheet valueAt: 'C1') equals: 4.
	sheet at: 'A1' put: 100.
	self assert: (sheet valueAt: 'C1') equals: 4.
	sheet at: 'B1' put: 7.
	self assert: (sheet valueAt: 'C1') equals: 14.
	sheet at: 'B1' put: nil.
	self assert: (sheet valueAt: 'C1') equals: 0
]

{ #category : 'tests' }
SFEngineTest >> testCircle [

	sheet
		at: 'A1' put: '=B1+1';
		at: 'B1' put: '=C1+1';
		at: 'C1' put: '=A1+1';
		at: 'D1' put: '=A1*2';
		at: 'E1' put: 3.
	#( 'A1' 'B1' 'C1' 'D1' ) do: [ :each | self assert: (sheet valueAt: each) code equals: '#CIRCULAR!' ].
	sheet at: 'C1' put: '=E1+1'.
	self assert: (sheet valueAt: 'D1') equals: 12
]

{ #category : 'tests' }
SFEngineTest >> testClockAndRandomNumbersComeFromTheHost [

	sheet
		at: 'A1' put: '=TODAY()';
		at: 'A2' put: '=NOW()';
		at: 'A3' put: '=RAND()'.
	self assert: (sheet valueAt: 'A1') equals: 45351.
	self assert: (sheet valueAt: 'A2') equals: 45351.5.
	self assert: (sheet valueAt: 'A3') equals: (Random seed: 42) next
]

{ #category : 'tests' }
SFEngineTest >> testIteration [
	"The interest is paid from a profit that the interest makes smaller."

	sheet
		at: 'A1' put: 1000;
		at: 'A2' put: '=A3*10%';
		at: 'A3' put: '=A1-A2'.
	book
		isIterative: true;
		maximumIterations: 100;
		maximumChange: 1.0e-9.
	self assert: ((sheet valueAt: 'A3') closeTo: 1000 / 1.1 precision: 1.0e-6)
]

{ #category : 'tests' }
SFEngineTest >> testIterationBeginsAgainAfterAWait [
	"In the middle of the circle, the first cell asks for one that was not computed. The rounds before do not count then."

	book
		isIterative: true;
		maximumIterations: 7;
		maximumChange: 0.
	sheet at: 'C1' put: '=IF(C1>5,D1,0)+C1+1'.
	#( 2 '=1+1' ) do: [ :content |
			sheet at: 'D1' put: content.
			book recalculateAll.
			self assert: (sheet valueAt: 'C1') equals: 9 ]
]

{ #category : 'tests' }
SFEngineTest >> testIterationMayHaveManyRounds [
	"The largest number that Excel accepts."

	sheet at: 'A1' put: '=A1+1'.
	book
		isIterative: true;
		maximumIterations: 32767.
	self assert: (sheet valueAt: 'A1') equals: 32767
]

{ #category : 'tests' }
SFEngineTest >> testIterationStopsAtTheMaximum [

	sheet at: 'A1' put: '=A1+1'.
	book
		isIterative: true;
		maximumIterations: 10.
	self assert: (sheet valueAt: 'A1') equals: 10
]

{ #category : 'tests' }
SFEngineTest >> testLongChain [
	"Each cell needs the one before. The last one is asked first, so that all others are computed for it."

	| size |
	size := 100000.
	sheet row: 1 column: 1 put: 1.
	2 to: size do: [ :row |
	sheet row: row column: 1 put: (String streamContents: [ :stream | stream << '=A' << (row - 1) printString << '+1' ]) ].
	self assert: (sheet valueAtRow: size column: 1) equals: size.
	sheet row: 1 column: 1 put: 2.
	self assert: (sheet valueAtRow: size column: 1) equals: size + 1
]

{ #category : 'tests' }
SFEngineTest >> testOffsetFollowsItsCells [

	self put: #( #( 1 ) #( 2 ) #( 3 ) #( 4 ) ).
	sheet
		at: 'C1' put: '=SUM(OFFSET(A1,1,0,B1,1))';
		at: 'B1' put: 2.
	self assert: (sheet valueAt: 'C1') equals: 5.
	sheet at: 'B1' put: 3.
	self assert: (sheet valueAt: 'C1') equals: 9.
	sheet at: 'A4' put: 10.
	self assert: (sheet valueAt: 'C1') equals: 15
]

{ #category : 'tests' }
SFEngineTest >> testOnlyWhatDependsIsComputedAgain [

	sheet
		at: 'A1' put: 1;
		at: 'A2' put: 2;
		at: 'B1' put: '=A1*10';
		at: 'B2' put: '=A2*10';
		at: 'C1' put: '=B1+1';
		at: 'C2' put: '=B2+1'.
	book compute.
	self
		assert: (self computationsDuring: [
					 sheet at: 'A1' put: 5.
					 book compute ])
		equals: 2.
	self assert: (sheet valueAt: 'C1') equals: 51.
	self assert: (sheet valueAt: 'C2') equals: 21
]

{ #category : 'tests' }
SFEngineTest >> testRandomEditsGiveTheSameAsComputingAll [
	"After each change, computing what changed gives the same as computing everything."

	| random formulas other otherSheet |
	random := Random seed: 100.
	formulas := #( '=SUM(A1:C4)' '=A1+B2' '=IF(A1>5,B1,C2)' '=INDEX(A1:C5,B1,1)' '=MAX(A:A)' '=A3&"x"' '=COUNTIF(A1:C5,">3")'
	               '=INDIRECT("A"&B2)' ).
	other := SFWorkbook new.
	otherSheet := other addSheet: 'Data'.
	300 timesRepeat: [
			| row column content |
			row := random nextInteger: 8.
			column := random nextInteger: 6.
			content := column > 3
				           ifTrue: [ formulas atRandom: random ]
				           ifFalse: [ random nextInteger: 5 ].
			sheet row: row column: column put: content.
			otherSheet row: row column: column put: content.
			other recalculateAll.
			1 to: 8 do: [ :r |
			4 to: 6 do: [ :c | self assert: (sheet valueAtRow: r column: c) equals: (otherSheet valueAtRow: r column: c) ] ] ]
]

{ #category : 'tests' }
SFEngineTest >> testReferenceFromText [
	"The cells of INDIRECT are known only during the computation."

	sheet
		at: 'A1' put: 'B1';
		at: 'B1' put: '=C1*2';
		at: 'C1' put: 4;
		at: 'B2' put: 100;
		at: 'D1' put: '=INDIRECT(A1)'.
	self assert: (sheet valueAt: 'D1') equals: 8.
	sheet at: 'C1' put: 5.
	self assert: (sheet valueAt: 'D1') equals: 10.
	sheet at: 'A1' put: 'B2'.
	self assert: (sheet valueAt: 'D1') equals: 100.
	sheet at: 'B2' put: 101.
	self assert: (sheet valueAt: 'D1') equals: 101
]

{ #category : 'tests' }
SFEngineTest >> testSameValueComputesNothing [

	sheet
		at: 'A1' put: 1;
		at: 'A2' put: '=A1'.
	book compute.
	self assert: (self computationsDuring: [ book compute ]) equals: 0
]

{ #category : 'tests' }
SFEngineTest >> testTwoArraysThatWantTheSpaceOfEachOther [

	sheet
		at: 'C3' put: 1;
		at: 'A3' put: '=IF(ISERROR(B2),SEQUENCE(1,3),1)';
		at: 'B2' put: '=SEQUENCE(3)'.
	book compute.
	self assertSameAsNew.
	sheet at: 'C3' put: nil.
	self assertSameAsNew.
	sheet at: 'B3' put: 1.
	self assertSameAsNew.
	sheet at: 'B3' put: nil.
	self assertSameAsNew
]

{ #category : 'tests' }
SFEngineTest >> testVolatileCellsAreComputedAgain [

	| first |
	sheet
		at: 'A1' put: '=RAND()';
		at: 'A2' put: '=A1+1';
		at: 'A3' put: '=1+1'.
	book compute.
	first := sheet valueAt: 'A2'.
	self assert: (sheet valueAt: 'A2') equals: first.
	self
		assert: (self computationsDuring: [
					 book
						 recalculate;
						 compute ])
		equals: 2.
	self deny: (sheet valueAt: 'A2') equals: first
]

{ #category : 'tests' }
SFEngineTest >> testWholeColumnDependency [

	sheet at: 'C1' put: '=SUM(A:A)'.
	self assert: (sheet valueAt: 'C1') equals: 0.
	sheet at: 'A1000000' put: 5.
	self assert: (sheet valueAt: 'C1') equals: 5
]
