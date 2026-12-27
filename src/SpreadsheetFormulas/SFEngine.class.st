"
I decide what is computed, and when.

A change makes dirty the cells that depend on it, directly or not. Before I compute a cell, I compute the dirty cells that it reads. I keep that work in a list and not on the stack, so a chain of formulas may be as long as the sheet.

Some cells are known only while a formula is computed, such as those of `INDIRECT(A1)` or of the branch that IF takes. When a formula reads a dirty cell, `SFCellsNeeded` stops it. I compute what it needs, and start it again.

The search is the one of Tarjan for strongly connected components. A cell that needs itself is in a component with a circle: it gets `#CIRCULAR!`, or is computed again and again when the workbook allows iteration.

An array that fills other cells may change what it reads itself. Then the values could depend on the edits that came before. So I forget all values, and compute from scratch: what a new workbook shows is always the right answer. An array that needs a cell that it fills is a circle.

Workbooks that read each other, directly or not, share one engine. I compute them as if their sheets were in one workbook.

Any other workbook has an engine of its own. I count my changes, and an engine that reads my workbooks compares the count with the one that it saw last.

	book engine computationCount ""how many formulas were computed until now""

"
Class {
	#name : 'SFEngine',
	#superclass : 'Object',
	#instVars : [
		'volatileCells',
		'spillingCells',
		'component',
		'counter',
		'isComputing',
		'isConnected',
		'isSettled',
		'computationCount',
		'linkedCells',
		'seenLinks',
		'changeCount',
		'circularCells',
		'isFromScratch',
		'storingCell',
		'repeatedCells',
		'circle',
		'workbooks'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}

{ #category : 'instance creation' }
SFEngine class >> on: aWorkbook [

	^ self onAll: { aWorkbook }
]

{ #category : 'instance creation' }
SFEngine class >> onAll: someWorkbooks [
	"For workbooks that read each other."

	^ self new setWorkbooks: someWorkbooks
]

{ #category : 'links' }
SFEngine >> addLinkFrom: aFormulaCell [
	"The formula reads another workbook, or tries to."

	linkedCells ifEmpty: [ seenLinks := self linkState ].
	linkedCells add: aFormulaCell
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

{ #category : 'links' }
SFEngine >> changeCount [
	"How often my workbook changed. Whoever reads it from outside sees that its values are old."

	^ changeCount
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

	changeCount := changeCount + 1.
	isConnected ifFalse: [ ^ self ].
	circularCells ifNotEmpty: [ ^ isConnected := false ].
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
			component := nil.
			self repeatCells ]
]

{ #category : 'computing' }
SFEngine >> computeAll [
	"Compute every cell that has no value yet, or an old one."

	| rounds |
	self prepare.
	rounds := 0.
	self sheets do: [ :sheet | self compute: sheet allDirtyCells ].
	[
		self settleSpills.
		(self sheets anySatisfy: [ :sheet | sheet hasDirtyCells ]) and: [ rounds < self maximumRounds ] ] whileTrue: [
			rounds := rounds + 1.
			self sheets do: [ :sheet | self compute: sheet allDirtyCells ] ]
]

{ #category : 'dependencies' }
SFEngine >> connect: aFormulaCell [
	"Find out which cells a formula reads, and compute it when somebody asks. The cells of other workbooks are the work of their engines."

	| all needed evaluation formula |
	all := OrderedCollection new.
	needed := OrderedCollection new.
	formula := aFormulaCell formula.
	evaluation := SFEvaluation cell: aFormulaCell.
	formula node areasIn: evaluation isNeeded: true do: [ :area :isNeeded |
			(self isLocal: area) ifTrue: [
					all add: area.
					(isNeeded and: [ self does: aFormulaCell surelyRead: area ]) ifTrue: [ needed add: area ] ] ].
	aFormulaCell precedents: all asArray needed: needed asArray.
	all do: [ :area | area sheet addDependent: aFormulaCell to: area ].
	(formula node isVolatileIn: evaluation) ifTrue: [ volatileCells add: aFormulaCell ].
	(formula mode == #dynamic and: [ formula node mayAnswerArrayIn: evaluation ]) ifTrue: [ spillingCells add: aFormulaCell ].
	formula area ifNotNil: [ :size | spillingCells add: aFormulaCell ].
	self makeDirty: aFormulaCell
]

{ #category : 'dependencies' }
SFEngine >> connect: aFormulaCell to: anArea [
	"The formula computed an area, and reads it now."

	(self isLocal: anArea) ifTrue: [ anArea sheet addDependent: aFormulaCell to: anArea ]
]

{ #category : 'dependencies' }
SFEngine >> connectAll [
	"Forget all values, and find out which cells each formula reads."

	isConnected := true.
	isFromScratch := true.
	isSettled := false.
	volatileCells := OrderedCollection new.
	spillingCells := OrderedCollection new.
	linkedCells := IdentitySet new.
	circularCells := IdentitySet new.
	self sheets do: [ :sheet | sheet forgetDependencies ].
	self sheets do: [ :sheet | sheet formulaCellsDo: [ :cell | self connect: cell ] ]
]

{ #category : 'dependencies' }
SFEngine >> definitionsChanged [
	"A name, a table, a sheet or a function is another one: every formula may refer to other cells now."

	changeCount := changeCount + 1.
	isConnected := false
]

{ #category : 'dependencies' }
SFEngine >> disconnect: aFormulaCell [
	"Forget a formula that is no more in its cell."

	self forgetDynamicPrecedentsOf: aFormulaCell.
	aFormulaCell precedents do: [ :area | area sheet removeDependent: aFormulaCell from: area ].
	volatileCells remove: aFormulaCell ifAbsent: [ ].
	spillingCells remove: aFormulaCell ifAbsent: [ ].
	linkedCells remove: aFormulaCell ifAbsent: [ ].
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
	^ self evaluateAgain: aFormulaCell
]

{ #category : 'private' }
SFEngine >> evaluateAgain: aFormulaCell [
	"The same, for a cell that may be computed as often as somebody wants."

	(circularCells includes: aFormulaCell) ifTrue: [
			self setCircular: aFormulaCell.
			^ nil ].
	computationCount := computationCount + 1.
	self forgetDynamicPrecedentsOf: aFormulaCell.
	^ self neededBy: [
			  | value |
			  value := (SFEvaluation cell: aFormulaCell) cellValueOfFormula: aFormulaCell formula.
			  storingCell := aFormulaCell.
			  [ self store: value in: aFormulaCell ] ensure: [ storingCell := nil ] ]
]

{ #category : 'circles' }
SFEngine >> evaluateCircle: cells [
	"Answer nil, or the cells that are needed first. A circle through the cells that an array fills is one for good: without its values the array would only begin again."

	(self iterativeWorkbookOf: cells) ifNotNil: [ ^ self iterateOver: (cells sorted: [ :a :b | a comesBefore: b ]) ].
	(cells anySatisfy: [ :cell | cell spillArea isNotNil and: [ cell formula area isNil ] ]) ifTrue: [
			self startFromScratch.
			circularCells addAll: cells ].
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

{ #category : 'links' }
SFEngine >> followLinks [
	"When another workbook changed, compute again the formulas that read one."

	| state |
	linkedCells ifEmpty: [ ^ self ].
	state := self linkState.
	state = seenLinks ifTrue: [ ^ self ].
	seenLinks := state.
	self makeDirtyAgain: linkedCells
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
	"These arrays come to no rest."

	self startFromScratch.
	circularCells addAll: cells.
	cells do: [ :cell |
			self setCircular: cell.
			cell sheet removeDirty: cell ]
]

{ #category : 'initialization' }
SFEngine >> initialize [

	super initialize.
	volatileCells := OrderedCollection new.
	spillingCells := OrderedCollection new.
	linkedCells := IdentitySet new.
	circularCells := IdentitySet new.
	repeatedCells := IdentitySet new.
	isComputing := false.
	isConnected := false.
	isSettled := false.
	isFromScratch := true.
	changeCount := 0.
	computationCount := 0
]

{ #category : 'accessing' }
SFEngine >> is: aWorkbook before: anotherWorkbook [

	^ (workbooks indexOf: aWorkbook) < (workbooks indexOf: anotherWorkbook)
]

{ #category : 'spilling' }
SFEngine >> is: anArea freeFor: aFormulaCell [
	"Whether no contents are in the area. Of two arrays that want the same cell, the first one in the order of the sheet gets it."

	| others stronger |
	(anArea sheet hasContentsIn: anArea besides: aFormulaCell) ifTrue: [ ^ false ].
	others := anArea sheet anchors select: [ :cell |
		          cell ~~ aFormulaCell and: [ (cell spillArea intersectionWith: anArea) isNotNil ] ].
	stronger := others select: [ :cell | cell formula area isNotNil or: [ cell comesBefore: aFormulaCell ] ].
	stronger ifNotEmpty: [ "One that is not computed yet may want the space only because this one does not have it."
			(stronger anySatisfy: [ :cell | cell isDirty ]) ifTrue: [ self startFromScratch ].
			^ false ].
	others do: [ :cell |
			self removeSpillOf: cell.
			self makeDirty: cell ].
	^ true
]

{ #category : 'accessing' }
SFEngine >> isComputing [

	^ isComputing
]

{ #category : 'links' }
SFEngine >> isLocal: anArea [

	^ anArea sheet workbook engine == self
]

{ #category : 'circles' }
SFEngine >> iterateOver: cells [
	"Compute the cells in the order of the sheet, each with the last values of the others, until the values change no more. When another cell must be computed first, start later with the same values."

	| before needed isFinished |
	cells first countAttempt > self maximumAttempts ifTrue: [
			cells do: [ :cell | self setCircular: cell ].
			^ nil ].
	cells do: [ :cell |
			cell isDirty: false.
			cell result ifNil: [ cell result: 0.0 ] ].
	before := cells collect: [ :cell | cell result ].
	circle := cells asIdentitySet.
	isFinished := false.
	[
		needed := self neededInIterationOver: cells.
		isFinished := needed isNil ] ensure: [
			isFinished ifFalse: [ cells with: before do: [ :cell :value | cell result == value ifFalse: [ self store: value in: cell ] ] ].
			circle := nil.
			cells do: [ :cell | cell isDirty: true ] ].
	^ needed
]

{ #category : 'circles' }
SFEngine >> iterativeWorkbookOf: cells [
	"The one that says how often the circle is computed, or nil when none of its workbooks allows it."

	^ workbooks
		  detect: [ :book | book isIterative and: [ cells anySatisfy: [ :cell | cell sheet workbook == book ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'links' }
SFEngine >> linkState [
	"The workbooks of other engines that mine can reach, each engine with the count of its changes."

	^ Array streamContents: [ :stream |
			  workbooks first reachableWorkbooks do: [ :book |
					  book engine == self ifFalse: [
							  stream
								  nextPut: book engine;
								  nextPut: book engine changeCount ] ] ]
]

{ #category : 'links' }
SFEngine >> linksChanged [
	"A workbook of mine reads another one now, or no more. Workbooks that read each other get one engine. The others get one each."

	| waiting |
	self definitionsChanged.
	waiting := OrderedCollection withAll: workbooks.
	[ waiting isEmpty ] whileFalse: [
			| books |
			books := waiting first workbooksInCircle.
			waiting removeAllFoundIn: books.
			(books hasEqualElements: workbooks) ifFalse: [
					| engine |
					engine := self class onAll: books.
					books do: [ :book | book engine: engine ] ] ]
]

{ #category : 'changes' }
SFEngine >> makeDirty: aFormulaCell [
	"Mark the cell and all that depend on it. The dependents of a dirty cell are dirty already."

	| waiting |
	(self mark: aFormulaCell) ifFalse: [ ^ self ].
	isSettled := false.
	waiting := OrderedCollection with: aFormulaCell.
	[ waiting isEmpty ] whileFalse: [
			| cell follow |
			cell := waiting removeLast.
			follow := [ :dependent | (self mark: dependent) ifTrue: [ waiting addLast: dependent ] ].
			cell spillArea
				ifNil: [ cell sheet dependentsOfRow: cell row column: cell column do: follow ]
				ifNotNil: [ :area | cell sheet dependentsOfArea: area do: follow ] ]
]

{ #category : 'changes' }
SFEngine >> makeDirtyAgain: cells [
	"These cells have an old value now. When an array is in a circle, only a computation from scratch says whether it still is."

	circularCells ifNotEmpty: [ ^ isConnected := false ].
	cells do: [ :cell | self makeDirty: cell ]
]

{ #category : 'spilling' }
SFEngine >> makeDirtyAround: aFormulaCell in: anArea [
	"The cells of the area have other values now."

	anArea sheet
		dependentsOfArea: anArea
		do: [ :cell | (cell == aFormulaCell and: [ cell ~~ storingCell ]) ifFalse: [ self makeDirty: cell ] ]
]

{ #category : 'changes' }
SFEngine >> makeDirtyWhatWasBlockedIn: anArea [
	"A formula that had no space for its values may have it now."

	anArea sheet blockedCells do: [ :cell | (cell wantedArea intersectionWith: anArea) ifNotNil: [ self makeDirty: cell ] ]
]

{ #category : 'changes' }
SFEngine >> makeVolatileCellsDirty [

	volatileCells ifEmpty: [ ^ self ].
	changeCount := changeCount + 1.
	self makeDirtyAgain: volatileCells
]

{ #category : 'changes' }
SFEngine >> mark: aFormulaCell [
	"Make one cell dirty. Answer whether it was not. A cell that changes what it read itself must be computed again, when its turn is over."

	aFormulaCell == storingCell ifTrue: [
			repeatedCells add: aFormulaCell.
			^ false ].
	(aFormulaCell isDirty or: [ circle isNotNil and: [ circle includes: aFormulaCell ] ]) ifTrue: [ ^ false ].
	aFormulaCell sheet addDirty: aFormulaCell.
	^ true
]

{ #category : 'private' }
SFEngine >> maximumAttempts [
	"How often a cell may stop because it needs others. Each stop finds at least one of them, so only arrays that push each other around come so far."

	^ 10000
]

{ #category : 'computing' }
SFEngine >> maximumRounds [
	"How often the arrays may push each other around. In a chain of arrays, each round may find only the next one."

	^ 50 + spillingCells size
]

{ #category : 'computing' }
SFEngine >> needArea: anArea [
	"Make sure that the cells of an area have their values. A formula that is being computed stops here when they do not."

	| cells |
	isComputing ifTrue: [
			cells := anArea sheet dirtyCellsIn: anArea.
			cells ifEmpty: [ ^ self ].
			SFCellsNeeded new
				cells: cells;
				signal ].
	self prepare.
	"A computed formula may have filled cells of the area, or freed them."
	[ (cells := anArea sheet dirtyCellsIn: anArea) isEmpty ] whileFalse: [
			self compute: cells.
			self settleSpills ]
]

{ #category : 'private' }
SFEngine >> neededBy: aBlock [
	"The cells that the block could not read, or nil when it went to its end. They are always mine: another engine never computes a workbook that reads mine and that mine reads."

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

	| workbook |
	workbook := self iterativeWorkbookOf: cells.
	workbook maximumIterations timesRepeat: [
			| change |
			change := 0.0.
			cells do: [ :cell |
					| before |
					before := cell value.
					(self evaluateAgain: cell) ifNotNil: [ :needed | ^ needed ].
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
	self followLinks.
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

{ #category : 'spilling' }
SFEngine >> repeatCells [
	"These arrays changed what they read themselves."

	| cells |
	repeatedCells ifEmpty: [ ^ self ].
	cells := repeatedCells.
	repeatedCells := IdentitySet new.
	self startFromScratch.
	cells do: [ :cell | self makeDirty: cell ]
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
SFEngine >> setWorkbooks: someWorkbooks [

	workbooks := someWorkbooks
]

{ #category : 'computing' }
SFEngine >> settleSpills [
	"Compute the formulas that may fill other cells until no one changes the space of another."

	| cells rounds |
	(isSettled and: [ isConnected ]) ifTrue: [ ^ self ].
	rounds := 0.
	[
		isConnected ifFalse: [
				self connectAll.
				rounds := 0 ].
		cells := spillingCells select: [ :cell | cell isDirty ].
		cells isEmpty ] whileFalse: [
			rounds := rounds + 1.
			rounds > self maximumRounds
				ifTrue: [ self giveUpOn: cells ]
				ifFalse: [ self compute: (cells sorted: [ :a :b | a comesBefore: b ]) ] ].
	isSettled := true.
	isFromScratch := false
]

{ #category : 'accessing' }
SFEngine >> sheets [

	^ workbooks flatCollect: [ :book | book sheets ] as: Array
]

{ #category : 'spilling' }
SFEngine >> startFromScratch [
	"The values may depend on the edits that came before. Forget them, unless there were none. With iteration they always depend on what was there."

	(isFromScratch or: [ workbooks anySatisfy: [ :book | book isIterative ] ]) ifFalse: [ isConnected := false ]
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

{ #category : 'accessing' }
SFEngine >> workbooks [
	"One workbook, or several that read each other."

	^ workbooks
]
