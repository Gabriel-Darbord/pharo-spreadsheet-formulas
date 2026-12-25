"
I am a name that a workbook, or one of its sheets, gives to a formula.

	book define: 'Rate' as: '=Data!$B$1'.
	book define: 'Twice' as: '=LAMBDA(x,2*x)'
"
Class {
	#name : 'SFName',
	#superclass : 'Object',
	#instVars : [
		'name',
		'formula',
		'scope'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}
