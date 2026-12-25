"
I am one section of a number format, such as `#,##0.00` or `[Red]-0.0%`. I am a list of tokens: digits, texts, parts of a date.
"
Class {
	#name : 'SFNumberFormatSection',
	#superclass : 'Object',
	#instVars : [
		'tokens',
		'condition',
		'color',
		'isGeneral'
	],
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}
