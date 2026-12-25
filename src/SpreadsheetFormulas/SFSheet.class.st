"
I am a sheet of a workbook. I give the cells a place and a value.

	sheet := SFWorkbook new addSheet: 'Data'.
	sheet at: 'A1' put: 10.
	sheet at: 'A2' put: '=A1*2'.
	sheet valueAt: 'A2'. ""20.0""
	sheet at: 'A1' put: 11.
	sheet valueAt: 'A2'. ""22.0""

The contents come from an `SFCells`. I add the formula cells, their values, and who depends on which cell.
"
Class {
	#name : 'SFSheet',
	#superclass : 'Object',
	#instVars : [
		'workbook',
		'name',
		'cells',
		'formulaCells',
		'spilledCells',
		'dependents',
		'areaDependents',
		'wideAreaDependents',
		'position'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}
