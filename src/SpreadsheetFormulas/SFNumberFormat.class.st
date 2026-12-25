"
I write a number as a format says, for the function TEXT.

	(SFNumberFormat fromString: '#,##0.00') format: 1234.5 in: SFConventions excel. ""'1,234.50'""
	(SFNumberFormat fromString: 'yyyy-mm-dd') format: 45351 in: SFConventions excel. ""'2024-02-29'""

A format has up to four sections, separated by semicolons: positive numbers, negative numbers, zero, and texts.
"
Class {
	#name : 'SFNumberFormat',
	#superclass : 'Object',
	#instVars : [
		'sections',
		'source'
	],
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}
