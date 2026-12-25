"
I am a parameter of a function: a name, a type, and what to take when there is no argument.

	SFParameter fromString: 'type:number=0'

One value. An array computes the function once for each value:

- `number`, `integer` (cut towards zero), `text`, `logical`, `date` (a day, as a number);
- `value`: any value; an error stops the function;
- `any`: any value, errors included.

Many values:

- `numbers`: the numbers of areas and arrays, and what converts to a number among single values;
- `values`: all values that are not empty, errors included;
- `matrix`: an `SFArray` or an `SFArea`, unchanged; `numberMatrix`: an `SFArray` of numbers.

Something else:

- `reference`: a reference, whose cells are not read;
- `raw`: whatever comes, a reference or an array included;
- `lazy`: an `SFArgument`, which is computed only when the function asks;
- `function`: an `SFLambda`.
"
Class {
	#name : 'SFParameter',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'isOptional',
		'defaultText',
		'takesDefaultWhenEmpty',
		'isRepeated'
	],
	#classVars : [
		'Types'
	],
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}
