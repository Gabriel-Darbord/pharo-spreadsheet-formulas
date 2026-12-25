"
I keep cells in the image. A sheet that a program makes has me.

	SFMemoryCells new row: 1 column: 2 put: 5
"
Class {
	#name : 'SFMemoryCells',
	#superclass : 'SFCells',
	#instVars : [
		'contents',
		'rowCount',
		'columnCount',
		'hiddenRows',
		'filteredRows'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}
