"
I show Pharo objects as cells: one row for each object, one column for each selector or block. The first row has the names of the columns.

	SFObjectCells on: Collection allSubclasses columns: { #name. 'methods' -> [ :class | class methods size ] }

I read the objects each time somebody asks. When an object changes, send `changed` to the sheet.
"
Class {
	#name : 'SFObjectCells',
	#superclass : 'SFCells',
	#instVars : [
		'objects',
		'columns',
		'headers'
	],
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}
