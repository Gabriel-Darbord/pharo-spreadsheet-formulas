"
I am the set of functions that the formulas of a workbook can call.

	SFLibrary default size.
	SFLibrary default at: 'XLOOKUP'.
	SFLibrary default copy add: (SFFunction signature: 'TWICE(number:number)' do: [ :number | number * 2 ]); yourself

I find the functions of this library through the pragma `formula:` in the subclasses of `SFFunctions`. `asMarkdown` writes them as a table, which is docs/functions.md.
"
Class {
	#name : 'SFLibrary',
	#superclass : 'Object',
	#instVars : [
		'functions'
	],
	#classVars : [
		'Default'
	],
	#classInstVars : [
		'default'
	],
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFLibrary class >> default [
	"The functions of all subclasses of SFFunctions. Copy it to add your own."

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
SFLibrary >> includes: aString [

	^ functions includesKey: aString asUppercase
]

{ #category : 'initialization' }
SFLibrary >> initialize [

	super initialize.
	functions := Dictionary new
]
