"
I write the page of the documentation that lists the functions of the library. What I write comes from the code: the declaration of each function and the comment of its method.

```smalltalk
SFFunctionsPage new text
```

I list only the functions of the package `SpreadsheetFormulas`, and not those that a program or a test added.
"
Class {
	#name : 'SFFunctionsPage',
	#superclass : 'Object',
	#instVars : [
		'library'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'accessing' }
SFFunctionsPage >> families [
	"The classes that define functions, each one a section of the page. They are sorted, because the order of the subclasses is not the same in every image."

	^ (SFFunctions allSubclasses select: [ :each | each package name = 'SpreadsheetFormulas' ]) sorted: #category ascending
]

{ #category : 'initialization' }
SFFunctionsPage >> initialize [

	super initialize.
	library := SFLibrary new
		           addAll;
		           yourself
]

{ #category : 'accessing' }
SFFunctionsPage >> text [

	^ String streamContents: [ :stream | self writeOn: stream ]
]

{ #category : 'writing' }
SFFunctionsPage >> writeFamily: aClass on: aStream [

	aStream
		lf;
		<< '## ';
		<< aClass category;
		lf;
		lf;
		<< '| Function | What it gives |';
		lf;
		<< '| --- | --- |';
		lf.
	(aClass functions sorted: #name ascending) do: [ :function | self writeFunction: function on: aStream ]
]

{ #category : 'writing' }
SFFunctionsPage >> writeFunction: aFunction on: aStream [

	aStream << '| `' << aFunction name << '('.
	aFunction parameters do: [ :parameter | self writeParameter: parameter on: aStream ] separatedBy: [ aStream << ', ' ].
	aStream << ')`'.
	aFunction isVolatile ifTrue: [ aStream << ' *' ].
	aStream
		<< ' | ';
		<< (aFunction documentation withSeparatorsCompacted copyReplaceAll: '|' with: '\|');
		<< ' |';
		lf
]

{ #category : 'writing' }
SFFunctionsPage >> writeOn: aStream [

	aStream
		<< '# Functions';
		lf;
		lf;
		<< 'This page is made from the code: do not change it by hand. [checks.md](checks.md) says how to make it again.';
		lf;
		lf;
		<<
			'An argument between brackets can be left out. An argument followed by `...` can be repeated. A function marked with a star is volatile: it is computed again each time something changes.';
		lf.
	self families do: [ :each | self writeFamily: each on: aStream ]
]

{ #category : 'writing' }
SFFunctionsPage >> writeParameter: aParameter on: aStream [

	aParameter isOptional ifTrue: [ aStream << '[' ].
	aStream << aParameter name.
	aParameter isRepeated ifTrue: [ aStream << '...' ].
	aParameter isOptional ifTrue: [ aStream << ']' ]
]
