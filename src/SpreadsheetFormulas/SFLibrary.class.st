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

	^ default ifNil: [
		  default := self new
			             addAll;
			             yourself ]
]

{ #category : 'class initialization' }
SFLibrary class >> reset [
	"Look for the functions again, after a class with functions was loaded or changed."

	<script>
	default := nil
]

{ #category : 'adding' }
SFLibrary >> add: aFunction [
	"A function takes the place of another one with the same name."

	functions at: aFunction name asUppercase put: aFunction.
	^ aFunction
]

{ #category : 'adding' }
SFLibrary >> addAll [
	"Add the functions of all subclasses of SFFunctions."

	SFFunctions allSubclassesDo: [ :each | self addFunctionsOf: each ]
]

{ #category : 'adding' }
SFLibrary >> addFunctionsOf: aClass [

	aClass functions do: [ :function | self add: function ]
]

{ #category : 'accessing' }
SFLibrary >> at: aString [

	^ functions at: aString asUppercase
]

{ #category : 'accessing' }
SFLibrary >> functionNamed: aString [
	"The function, or nil. The name is in upper case."

	^ functions at: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
SFLibrary >> functions [
	"In the order of their names."

	^ functions keys sorted collect: [ :each | functions at: each ]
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

{ #category : 'copying' }
SFLibrary >> postCopy [

	super postCopy.
	functions := functions copy
]

{ #category : 'printing' }
SFLibrary >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< $(;
		print: functions size;
		<< ' functions)'
]

{ #category : 'accessing' }
SFLibrary >> size [

	^ functions size
]
