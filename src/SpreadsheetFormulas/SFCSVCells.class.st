"
I am the cells of a CSV text. A field that reads as a number is a number, and a field that begins with `=` is a formula, as when Excel opens the file.

	SFCSVCells fromString: 'Lyon,12
	Paris,=B1*2'
"
Class {
	#name : 'SFCSVCells',
	#superclass : 'SFMemoryCells',
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}
