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
		'dirtyCells',
		'volatileCells',
		'spillingCells',
		'counter',
		'work',
		'component',
		'isComputing',
		'computationCount',
		'circularCells'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}
