"
I am a function that formulas can call. My signature says the name, the parameters and their types, so that I can prepare the arguments:

	function := SFFunction signature: 'TWICE(number:number)' do: [ :number | number * 2 ].
	book library: (SFLibrary default copy add: function; yourself).
	sheet at: 'A1' put: '=TWICE(21)'

`SFParameter` lists the types. A parameter with a default is written `type:number=0`, one that may be absent `type:number?`, and the last one may repeat: `numbers:numbers...`.

When a parameter wants one value and gets an array, I compute the function once for each value of the array.
"
Class {
	#name : 'SFFunction',
	#superclass : 'Object',
	#instVars : [
		'name',
		'signature',
		'receiver',
		'selector',
		'block',
		'category',
		'parameters',
		'variadicIndex',
		'isVolatile',
		'documentation',
		'isArrayFunction'
	],
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}
