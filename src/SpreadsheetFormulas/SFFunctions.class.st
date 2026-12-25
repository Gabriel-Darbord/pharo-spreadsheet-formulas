"
I am the superclass of the classes that hold functions. A method with the pragma `formula:` is a function:

	twice: number
		""Twice the number.""
		<formula: 'TWICE(number:number)'>
		^ number * 2

The pragma has the signature that `SFFunction` describes, and the comment is the documentation. To add your own functions, make a subclass of me. A new library finds it: `SFLibrary new addAll; yourself`.

A method stops with an error value by `self failNumber`, `self failValue`, and the others of the protocol ""failing"". It knows the evaluation, for what is not in its arguments.
"
Class {
	#name : 'SFFunctions',
	#superclass : 'Object',
	#instVars : [
		'evaluation'
	],
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}
