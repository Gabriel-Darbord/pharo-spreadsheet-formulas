"
I am a table of a workbook: an area with a name and a name for each column, for references such as `Sales[Amount]`.

	book defineTable: 'Sales' area: 'Data!A1:C10'
"
Class {
	#name : 'SFTable',
	#superclass : 'Object',
	#instVars : [
		'name',
		'area',
		'columnNames',
		'hasHeaders',
		'hasTotals'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}
