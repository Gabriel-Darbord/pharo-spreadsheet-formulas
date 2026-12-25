"
I am what the engine asks for the cells of a sheet. Whoever has cells makes a subclass of me, or answers the same messages: a file of Excel, a CSV file, a list of objects.

A subclass must answer:

- `contentAtRow:column:` with a number, a text, `true`, `false`, a date, an `SFError`, an `SFFormula`, or nil for an empty cell;
- `rowCount` and `columnCount`, the last row and the last column that have something.

A subclass may answer:

- `row:column:put:`, when somebody can change a cell;
- `isRowHidden:` and `isRowFiltered:`, which SUBTOTAL and AGGREGATE ask;
- `contentsDo:`, when there is a faster way to go through the cells.

	book addSheet: 'Data' cells: (SFCSVCells fromString: 'a,1')
"
Class {
	#name : 'SFCells',
	#superclass : 'Object',
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}
