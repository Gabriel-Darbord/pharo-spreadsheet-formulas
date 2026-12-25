"
I decide what is computed, and when.

A change makes dirty the cells that depend on it, directly or not. Before I compute a cell, I compute the dirty cells that it reads. I keep that work in a list and not on the stack, so a chain of formulas may be as long as the sheet.

Some cells are known only while a formula is computed, such as those of `INDIRECT(A1)` or of the branch that IF takes. When a formula reads a dirty cell, `SFCellsNeeded` stops it. I compute what it needs, and start it again.

The search is the one of Tarjan for strongly connected components. A cell that needs itself is in a component with a circle: it gets `#CIRCULAR!`, or is computed again and again when the workbook allows iteration.

	book engine computationCount ""how many formulas were computed until now""
"
Class {
	#name : 'SFEngine',
	#superclass : 'Object',
	#instVars : [
		'workbook',
		'volatileCells',
		'spillingCells',
		'component',
		'counter',
		'isComputing',
		'isConnected',
		'isSettled',
		'computationCount'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}

{ #category : 'instance creation' }
SFEngine class >> on: aWorkbook [

	^ self new setWorkbook: aWorkbook
]

{ #category : 'spilling' }
SFEngine >> areaFrom: aFormulaCell rows: rows columns: columns [

	^ SFArea
		  sheet: aFormulaCell sheet
		  top: aFormulaCell row
		  left: aFormulaCell column
		  bottom: aFormulaCell row + rows - 1
		  right: aFormulaCell column + columns - 1
]

{ #category : 'circles' }
SFEngine >> changeFrom: before to: after [

	(before sfType == #number and: [ after sfType == #number ]) ifTrue: [ ^ (after - before) abs ].
	^ before = after
		  ifTrue: [ 0.0 ]
		  ifFalse: [ Float infinity ]
]

{ #category : 'changes' }
SFEngine >> changedArea: anArea [
	"The contents of these cells changed. What depends on them is computed again when somebody asks for it."

	isConnected ifFalse: [ ^ self ].
	anArea sheet dependentsOfArea: anArea do: [ :cell | self makeDirty: cell ].
	self makeDirtyWhatWasBlockedIn: anArea.
	self makeVolatileCellsDirty
]

{ #category : 'accessing' }
SFEngine >> computationCount [
	"How many formulas were computed until now. A cell that had to wait for others counts more than once."

	^ computationCount
]

{ #category : 'private' }
SFEngine >> compute: cells [
	"The search for strongly connected components of Tarjan, with a list of open cells in place of recursion."

	| open |
	cells isEmpty ifTrue: [ ^ self ].
	component := OrderedCollection new.
	counter := 0.
	open := OrderedCollection new.
	[ cells do: [ :cell | (cell isDirty and: [ cell isVisited not ]) ifTrue: [ self searchFrom: cell with: open ] ] ] ensure: [
			component do: [ :cell | cell endVisit ].
			component := nil ]
]

{ #category : 'computing' }
SFEngine >> computeAll [
	"Compute every cell that has no value yet, or an old one."

	| rounds |
	self prepare.
	rounds := 0.
	workbook sheets do: [ :sheet | self compute: sheet allDirtyCells ].
	[
		self settleSpills.
		(workbook sheets anySatisfy: [ :sheet | sheet hasDirtyCells ]) and: [ rounds < self maximumRounds ] ] whileTrue: [
			rounds := rounds + 1.
			workbook sheets do: [ :sheet | self compute: sheet allDirtyCells ] ]
]

{ #category : 'dependencies' }
SFEngine >> connect: aFormulaCell [
	"Find out which cells a formula reads, and compute it when somebody asks."

	| all needed evaluation formula |
	all := OrderedCollection new.
	needed := OrderedCollection new.
	formula := aFormulaCell formula.
	evaluation := SFEvaluation cell: aFormulaCell.
	formula node areasIn: evaluation isNeeded: true do: [ :area :isNeeded |
			all add: area.
			(isNeeded and: [ self does: aFormulaCell surelyRead: area ]) ifTrue: [ needed add: area ] ].
	aFormulaCell precedents: all asArray needed: needed asArray.
	all do: [ :area | area sheet addDependent: aFormulaCell to: area ].
	((formula node isVolatileIn: evaluation) or: [ all anySatisfy: [ :area | area sheet workbook ~~ workbook ] ]) ifTrue: [
		volatileCells add: aFormulaCell ].
	(formula mode == #dynamic and: [ formula node mayAnswerArrayIn: evaluation ]) ifTrue: [ spillingCells add: aFormulaCell ].
	formula area ifNotNil: [ :size | spillingCells add: aFormulaCell ].
	self makeDirty: aFormulaCell
]

{ #category : 'dependencies' }
SFEngine >> connect: aFormulaCell to: anArea [
	"The formula computed an area, and reads it now."

	anArea sheet addDependent: aFormulaCell to: anArea
]

{ #category : 'dependencies' }
SFEngine >> connectAll [
	"Find out which cells each formula reads."

	isConnected := true.
	volatileCells := OrderedCollection new.
	spillingCells := OrderedCollection new.
	workbook sheets do: [ :sheet | sheet forgetDependencies ].
	workbook sheets do: [ :sheet | sheet formulaCellsDo: [ :cell | self connect: cell ] ]
]

{ #category : 'dependencies' }
SFEngine >> definitionsChanged [
	"A name, a table, a sheet or a function is another one: every formula may refer to other cells now."

	isConnected := false
]

{ #category : 'dependencies' }
SFEngine >> disconnect: aFormulaCell [
	"Forget a formula that is no more in its cell."

	self forgetDynamicPrecedentsOf: aFormulaCell.
	aFormulaCell precedents do: [ :area | area sheet removeDependent: aFormulaCell from: area ].
	volatileCells remove: aFormulaCell ifAbsent: [ ].
	spillingCells remove: aFormulaCell ifAbsent: [ ].
	self removeSpillOf: aFormulaCell.
	aFormulaCell sheet unblock: aFormulaCell.
	aFormulaCell sheet removeDirty: aFormulaCell
]

{ #category : 'dependencies' }
SFEngine >> does: aFormulaCell surelyRead: anArea [
	"A formula that gives one value reads only one cell of an area in many places, so an area around the formula is no circle yet."

	^ aFormulaCell formula mode ~~ #single or: [
			  anArea isSingleCell or: [
				  anArea sheet ~~ aFormulaCell sheet or: [ (anArea includesRow: aFormulaCell row column: aFormulaCell column) not ] ] ]
]

{ #category : 'private' }
SFEngine >> evaluate: aFormulaCell [
	"Compute the cell. Answer the cells that it needs first, or nil when it has its value."

	aFormulaCell countAttempt > self maximumAttempts ifTrue: [
			self setCircular: aFormulaCell.
			^ nil ].
	computationCount := computationCount + 1.
	self forgetDynamicPrecedentsOf: aFormulaCell.
	^ self neededBy: [ self store: ((SFEvaluation cell: aFormulaCell) cellValueOfFormula: aFormulaCell formula) in: aFormulaCell ]
]

{ #category : 'circles' }
SFEngine >> evaluateCircle: cells [
	"Answer nil, or the cells that are needed first."

	workbook isIterative ifTrue: [ ^ self iterateOver: (cells sorted: [ :a :b | a comesBefore: b ]) ].
	cells do: [ :cell | self setCircular: cell ].
	^ nil
]

{ #category : 'spilling' }
SFEngine >> fill: anArea of: aFormulaCell with: anArray [

	| old |
	aFormulaCell sheet unblock: aFormulaCell.
	aFormulaCell result: anArray.
	old := aFormulaCell spillArea.
	old = anArea ifTrue: [ ^ self ].
	self removeSpillOf: aFormulaCell.
	aFormulaCell sheet addSpill: anArea of: aFormulaCell.
	self makeDirtyAround: aFormulaCell in: anArea
]

{ #category : 'private' }
SFEngine >> finish: aFormulaCell [
	"Compute the cell, or all the cells of its circle. Answer false when it needs other cells first."

	| needed members |
	aFormulaCell lowLink < aFormulaCell visit ifTrue: [ ^ true ].
	(component last == aFormulaCell and: [ aFormulaCell isInCircle not ])
		ifTrue: [
				members := { aFormulaCell }.
				needed := self evaluate: aFormulaCell ]
		ifFalse: [
				members := component copyFrom: (component lastIndexOf: aFormulaCell) to: component size.
				needed := self evaluateCircle: members ].
	needed ifNotNil: [
			aFormulaCell pending: needed.
			^ false ].
	members do: [ :cell |
			cell endVisit.
			cell sheet removeDirty: cell ].
	component removeLast: members size.
	^ true
]

{ #category : 'private' }
SFEngine >> follow: next from: aFormulaCell in: open [

	next == aFormulaCell ifTrue: [ ^ aFormulaCell needsItself ].
	next isVisited
		ifTrue: [ aFormulaCell reach: next visit ]
		ifFalse: [ self open: next in: open ]
]

{ #category : 'dependencies' }
SFEngine >> forgetDynamicPrecedentsOf: aFormulaCell [

	aFormulaCell dynamicPrecedents do: [ :area | area sheet removeDependent: aFormulaCell from: area ].
	aFormulaCell dynamicPrecedents: nil
]

{ #category : 'changes' }
SFEngine >> formulaAdded: aFormulaCell [

	isConnected ifTrue: [ self connect: aFormulaCell ]
]

{ #category : 'changes' }
SFEngine >> formulaRemoved: aFormulaCell [

	isConnected ifTrue: [ self disconnect: aFormulaCell ]
]

{ #category : 'computing' }
SFEngine >> giveUpOn: cells [
	"These arrays need cells that they fill themselves."

	cells do: [ :cell |
			self removeSpillOf: cell.
			self setCircular: cell.
			cell sheet removeDirty: cell ]
]

{ #category : 'initialization' }
SFEngine >> initialize [

	super initialize.
	volatileCells := OrderedCollection new.
	spillingCells := OrderedCollection new.
	isComputing := false.
	isConnected := false.
	isSettled := false.
	computationCount := 0
]

{ #category : 'spilling' }
SFEngine >> is: anArea freeFor: aFormulaCell [
	"Whether no contents are in the area. Of two arrays that want the same cell, the first one in the order of the sheet gets it."

	| others |
	(anArea sheet hasContentsIn: anArea besides: aFormulaCell) ifTrue: [ ^ false ].
	others := anArea sheet anchors select: [ :cell |
		          cell ~~ aFormulaCell and: [ (cell spillArea intersectionWith: anArea) isNotNil ] ].
	(others anySatisfy: [ :cell | cell formula area isNotNil or: [ cell comesBefore: aFormulaCell ] ]) ifTrue: [ ^ false ].
	others do: [ :cell |
			self removeSpillOf: cell.
			self makeDirty: cell ].
	^ true
]

{ #category : 'accessing' }
SFEngine >> isComputing [

	^ isComputing
]

{ #category : 'circles' }
SFEngine >> iterateOver: cells [
	"Compute the cells in the order of the sheet, each with the last values of the others, until the values change no more."

	cells do: [ :cell |
			cell isDirty: false.
			cell result ifNil: [ cell result: 0.0 ] ].
	^ [ self neededInIterationOver: cells ] ensure: [ cells do: [ :cell | cell isDirty: true ] ]
]

{ #category : 'changes' }
SFEngine >> makeDirty: aFormulaCell [
	"Mark the cell and all that depend on it. The dependents of a dirty cell are dirty already."

	| waiting |
	aFormulaCell isDirty ifTrue: [ ^ self ].
	isSettled := false.
	waiting := OrderedCollection with: aFormulaCell.
	aFormulaCell sheet addDirty: aFormulaCell.
	[ waiting isEmpty ] whileFalse: [
			| cell mark |
			cell := waiting removeLast.
			mark := [ :dependent |
				        dependent isDirty ifFalse: [
						        dependent sheet addDirty: dependent.
						        waiting addLast: dependent ] ].
			cell spillArea
				ifNil: [ cell sheet dependentsOfRow: cell row column: cell column do: mark ]
				ifNotNil: [ :area | cell sheet dependentsOfArea: area do: mark ] ]
]

{ #category : 'spilling' }
SFEngine >> makeDirtyAround: aFormulaCell in: anArea [
	"The cells of the area have other values now. The formula itself is being computed."

	anArea sheet dependentsOfArea: anArea do: [ :cell | cell == aFormulaCell ifFalse: [ self makeDirty: cell ] ]
]

{ #category : 'changes' }
SFEngine >> makeDirtyWhatWasBlockedIn: anArea [
	"A formula that had no space for its values may have it now."

	anArea sheet blockedCells do: [ :cell | (cell wantedArea intersectionWith: anArea) ifNotNil: [ self makeDirty: cell ] ]
]

{ #category : 'changes' }
SFEngine >> makeVolatileCellsDirty [

	volatileCells do: [ :cell | self makeDirty: cell ]
]

{ #category : 'private' }
SFEngine >> maximumAttempts [
	"How often a cell may stop because it needs others. Each stop finds at least one of them, so only arrays that push each other around come so far."

	^ 10000
]

{ #category : 'computing' }
SFEngine >> maximumRounds [
	"How often the arrays may push each other around."

	^ 50
]

{ #category : 'computing' }
SFEngine >> needArea: anArea [
	"Make sure that the cells of an area have their values. A formula that is being computed stops here when they do not."

	| cells |
	isComputing ifFalse: [ self prepare ].
	cells := anArea sheet dirtyCellsIn: anArea.
	cells isEmpty ifTrue: [ ^ self ].
	isComputing ifTrue: [
			SFCellsNeeded new
				cells: cells;
				signal ].
	self compute: cells.
	"A computed formula may have filled cells of the area, or freed them."
	self settleSpills
]

{ #category : 'private' }
SFEngine >> neededBy: aBlock [
	"The cells that the block could not read, or nil when it went to its end."

	| before |
	before := isComputing.
	isComputing := true.
	^ [
		  [
			  aBlock value.
			  nil ]
			  on: SFCellsNeeded
			  do: [ :needed | needed return: needed cells ] ] ensure: [ isComputing := before ]
]

{ #category : 'circles' }
SFEngine >> neededInIterationOver: cells [

	workbook maximumIterations timesRepeat: [
			| change |
			change := 0.0.
			cells do: [ :cell |
					| before |
					before := cell value.
					(self evaluate: cell) ifNotNil: [ :needed | ^ needed ].
					change := change max: (self changeFrom: before to: cell value) ].
			change < workbook maximumChange ifTrue: [ ^ nil ] ].
	^ nil
]

{ #category : 'private' }
SFEngine >> open: aFormulaCell in: open [

	| pending |
	counter := counter + 1.
	aFormulaCell beginVisit: counter.
	component addLast: aFormulaCell.
	open addLast: aFormulaCell.
	pending := OrderedCollection new.
	aFormulaCell neededPrecedents do: [ :area | area sheet addDirtyCellsIn: area to: pending ].
	aFormulaCell pending: pending
]

{ #category : 'computing' }
SFEngine >> prepare [
	"Before the first cell is read, find out who depends on whom, and which cells the arrays fill."

	isConnected ifFalse: [ self connectAll ].
	self settleSpills
]

{ #category : 'spilling' }
SFEngine >> removeSpillOf: aFormulaCell [

	| old |
	old := aFormulaCell spillArea ifNil: [ ^ self ].
	aFormulaCell sheet removeSpillOf: aFormulaCell.
	self makeDirtyAround: aFormulaCell in: old.
	self makeDirtyWhatWasBlockedIn: old
]

{ #category : 'private' }
SFEngine >> searchFrom: aFormulaCell with: open [

	self open: aFormulaCell in: open.
	[ open isEmpty ] whileFalse: [
			| cell next |
			cell := open last.
			next := cell nextPending.
			next
				ifNil: [
						(self finish: cell) ifTrue: [
								open removeLast.
								(cell isOnStack and: [ open isNotEmpty ]) ifTrue: [ open last reach: cell lowLink ] ] ]
				ifNotNil: [ next isDirty ifTrue: [ self follow: next from: cell in: open ] ] ]
]

{ #category : 'circles' }
SFEngine >> setCircular: aFormulaCell [

	self store: (SFError circular withDetail: 'the cell needs its own value') in: aFormulaCell
]

{ #category : 'initialization' }
SFEngine >> setWorkbook: aWorkbook [

	workbook := aWorkbook
]

{ #category : 'computing' }
SFEngine >> settleSpills [
	"Compute the formulas that may fill other cells until no one changes the space of another."

	| cells rounds |
	rounds := 0.
	[ isSettled ] whileFalse: [
			isSettled := true.
			cells := spillingCells select: [ :cell | cell isDirty ].
			cells ifNotEmpty: [
					rounds := rounds + 1.
					rounds > self maximumRounds ifTrue: [ ^ self giveUpOn: cells ].
					isSettled := false.
					self compute: (cells sorted: [ :a :b | a comesBefore: b ]) ] ]
]

{ #category : 'spilling' }
SFEngine >> store: aValue in: aFormulaCell [
	"Keep the value. An array fills the cells below and to the right, when they are free."

	| size wanted |
	size := aFormulaCell formula area.
	(size isNil and: [ aValue sfType ~~ #array or: [ aValue size = 1 ] ]) ifTrue: [
			self removeSpillOf: aFormulaCell.
			aFormulaCell sheet unblock: aFormulaCell.
			^ aFormulaCell result: (aValue sfType == #array
					   ifTrue: [ aValue at: 1 ]
					   ifFalse: [ aValue ]) ].
	size ifNotNil: [
			^ self
				  fill: (self areaFrom: aFormulaCell rows: size y columns: size x)
				  of: aFormulaCell
				  with: (SFArray rows: size y columns: size x collect: [ :row :column | aValue sfAtRow: row column: column ]) ].
	wanted := self areaFrom: aFormulaCell rows: aValue rows columns: aValue columns.
	((SFAddress isValidRow: wanted bottom column: wanted right) and: [ self is: wanted freeFor: aFormulaCell ]) ifFalse: [
			self removeSpillOf: aFormulaCell.
			aFormulaCell sheet block: aFormulaCell from: wanted.
			^ aFormulaCell result: (SFError spill withDetail: 'other cells are in the way') ].
	self fill: wanted of: aFormulaCell with: aValue
]

{ #category : 'computing' }
SFEngine >> valueOfFormula: aFormula in: anEvaluation [
	"The value of a formula that is in no cell: what a cell with it shows."

	self prepare.
	[
		| needed |
		needed := self neededBy: [ ^ anEvaluation cellValueOfFormula: aFormula ].
		self compute: needed.
		self settleSpills ] repeat
]
