"
I am a set of sheets whose formulas refer to each other.

	book := SFWorkbook new.
	sheet := book addSheet: 'Loan'.
	sheet at: 'A1' put: 200000; at: 'A2' put: 0.03; at: 'A3' put: '=PMT(A2/12,240,-A1)'.
	sheet valueAt: 'A3'. ""1109.19...""

A value is computed when somebody asks for it. After a change, only what depends on the change is computed again.

I also have the names (`define:as:`), the tables (`defineTable:area:`), the conventions of the spreadsheet that I follow, and the functions that formulas can call (`library`).
"
Class {
	#name : 'SFWorkbook',
	#superclass : 'Object',
	#instVars : [
		'sheets',
		'sheetsByName',
		'names',
		'tables',
		'linkedWorkbooks',
		'conventions',
		'host',
		'library',
		'engine',
		'isIterative',
		'maximumIterations',
		'maximumChange'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}
