"
I am the computation of one formula in one cell. I know where the formula is, which variables it has, and whether it computes with arrays.

	SFEvaluation new number: '12' ""12.0""

Functions that need more than their arguments ask me: ROW asks for the row, NOW for the clock of the workbook.
"
Class {
	#name : 'SFEvaluation',
	#superclass : 'Object',
	#instVars : [
		'workbook',
		'cell',
		'sheet',
		'row',
		'column',
		'isArrayMode',
		'variables',
		'conventions'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}
