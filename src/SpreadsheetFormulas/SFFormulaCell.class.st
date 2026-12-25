"
I am a cell with a formula. I keep its last value, and whether that value is still right.

The engine uses my other variables while it looks for an order in which to compute.
"
Class {
	#name : 'SFFormulaCell',
	#superclass : 'Object',
	#instVars : [
		'sheet',
		'row',
		'column',
		'formula',
		'result',
		'isDirty',
		'visit',
		'lowLink',
		'isOnStack',
		'isBlocked',
		'pending',
		'precedents',
		'dynamicPrecedents',
		'spillArea',
		'wantedArea',
		'computations'
	],
	#category : 'SpreadsheetFormulas-Engine',
	#package : 'SpreadsheetFormulas',
	#tag : 'Engine'
}
