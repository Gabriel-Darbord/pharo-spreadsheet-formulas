"
I run the examples of the documentation. An example is a block of Smalltalk code in a Markdown page. The blocks of one page are run together, as in one playground. When a line ends with a comment, such as `6 * 7. ""42""`, the comment is what the expression before it prints. A comment that ends with three points gives only the beginning. I leave out the blocks that load the library.

I also compute the tables of a page. A table that begins with `| Cell | Content |` fills the sheet, and one that begins with `| Formula | Excel | LibreOffice |` has the value under each of the two conventions.

```smalltalk
SFExamplesCheck new
	runPage: 'README' text: 'README.md' asFileReference contents;
	report
```

"
Class {
	#name : 'SFExamplesCheck',
	#superclass : 'Object',
	#instVars : [
		'count',
		'failures',
		'cells'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'private - code' }
SFExamplesCheck >> addVariableOf: aLine to: variables [
	"The name before := at the beginning of a line."

	| name |
	(aLine includesSubstring: ' := ') ifFalse: [ ^ self ].
	name := aLine copyUpTo: Character space.
	(name isNotEmpty and: [ name first isLowercase and: [ name allSatisfy: [ :each | each isAlphaNumeric ] ] ]) ifTrue: [
		variables add: name ]
]

{ #category : 'private - tables' }
SFExamplesCheck >> codeIn: aField [
	"The text between the marks of code."

	^ aField trimBoth: [ :each | each isSeparator or: [ each = $` ] ]
]

{ #category : 'private - code' }
SFExamplesCheck >> codeOf: aPage [
	"The lines of the blocks of Smalltalk code, without those that load the library."

	| lines block isCode |
	lines := OrderedCollection new.
	block := OrderedCollection new.
	isCode := false.
	aPage linesDo: [ :line |
			(line beginsWith: '```')
				ifTrue: [
						isCode ifTrue: [
								(block anySatisfy: [ :each | each beginsWith: 'Metacello' ]) ifFalse: [ lines addAll: block ].
								block := OrderedCollection new ].
						isCode := isCode not and: [ line endsWith: 'smalltalk' ] ]
				ifFalse: [ isCode ifTrue: [ block add: line trimRight ] ] ].
	^ lines
]

{ #category : 'private' }
SFExamplesCheck >> compare: aText with: anExpectedText on: aName [

	| isSame |
	count := count + 1.
	isSame := (anExpectedText endsWith: '...')
		          ifTrue: [ aText beginsWith: (anExpectedText allButLast: 3) ]
		          ifFalse: [ aText = anExpectedText ].
	isSame ifFalse: [
		failures add: (String streamContents: [ :stream | stream << aName << ': ' << aText << ' and not ' << anExpectedText ]) ]
]

{ #category : 'private - tables' }
SFExamplesCheck >> compute: aFormula with: conventions expecting: aText on: aName [

	| book sheet value |
	book := SFWorkbook new.
	book conventions: conventions.
	sheet := book addSheet: 'Sheet1'.
	cells do: [ :each |
			sheet at: each key put: ((each value beginsWith: '=')
					 ifTrue: [ each value ]
					 ifFalse: [ book valueOf: '=' , each value ]) ].
	value := book valueOf: aFormula.
	self
		compare: (String streamContents: [ :stream | stream << aFormula << ' ' << (self textOf: value) ])
		with: (String streamContents: [ :stream | stream << aFormula << ' ' << aText ])
		on: aName
]

{ #category : 'accessing' }
SFExamplesCheck >> failures [

	^ failures
]

{ #category : 'initialization' }
SFExamplesCheck >> initialize [

	super initialize.
	count := 0.
	failures := OrderedCollection new
]

{ #category : 'testing' }
SFExamplesCheck >> isGood [

	^ count > 0 and: [ failures isEmpty ]
]

{ #category : 'private - code' }
SFExamplesCheck >> moveLinesOf: statement to: aStream [

	statement do: [ :each |
			aStream
				<< each;
				lf ].
	statement removeAll
]

{ #category : 'reporting' }
SFExamplesCheck >> report [

	^ String streamContents: [ :stream |
			  stream print: count.
			  stream << ' results in the documentation, '.
			  stream print: failures size.
			  stream << ' are not what the page says'.
			  stream lf.
			  failures do: [ :line |
					  stream << '- ' << line.
					  stream lf ] ]
]

{ #category : 'private - code' }
SFExamplesCheck >> runCodeOf: aName text: aString [

	| code expected results |
	expected := OrderedCollection new.
	code := self scriptOf: (self codeOf: aString) expecting: expected.
	results := OrderedCollection new.
	[
		self class compiler
			source: code;
			receiver: results;
			evaluate ]
		on: Error
		do: [ :error |
				^ failures add: (String streamContents: [ :stream |
						   stream << aName << ': ' << error description << ' after ' << results size printString << ' results' ]) ].
	expected with: results do: [ :text :value | self compare: value printString with: text on: aName ]
]

{ #category : 'running' }
SFExamplesCheck >> runPage: aName text: aString [

	self runCodeOf: aName text: aString.
	self runTablesOf: aName text: aString
]

{ #category : 'private - tables' }
SFExamplesCheck >> runTablesOf: aName text: aString [

	| kind |
	cells := OrderedCollection new.
	aString linesDo: [ :line |
			(line beginsWith: '|')
				ifFalse: [ kind := nil ]
				ifTrue: [
						| fields |
						fields := (line allButFirst substrings: '|') collect: [ :field | self codeIn: field ].
						kind ifNil: [ kind := line ] ifNotNil: [
								((kind beginsWith: '| Cell | Content |') and: [ (fields first beginsWith: '-') not ]) ifTrue: [
									cells add: fields first -> fields second ].
								((kind beginsWith: '| Formula | Excel | LibreOffice |') and: [ fields first beginsWith: '=' ]) ifTrue: [
										self
											compute: fields first
											with: SFConventions excel
											expecting: fields second
											on: aName.
										self
											compute: fields first
											with: SFConventions libreOffice
											expecting: fields third
											on: aName ] ] ] ]
]

{ #category : 'private - code' }
SFExamplesCheck >> scriptOf: lines expecting: expected [
	"One script that adds each value with a comment to its receiver. The variables are declared at the beginning."

	| variables statement body |
	variables := Set new.
	statement := OrderedCollection new.
	body := String streamContents: [ :stream |
			        lines do: [ :line |
					        (line isEmpty or: [ line beginsWith: '"' ]) ifFalse: [
							        self addVariableOf: line to: variables.
							        statement add: line.
							        (line endsWith: '"') ifTrue: [ expected add: (self takeResultFrom: statement) ].
							        ('."' includes: line last) ifTrue: [ self moveLinesOf: statement to: stream ] ] ].
			        self moveLinesOf: statement to: stream ].
	^ String streamContents: [ :stream |
			  stream << '| '.
			  variables do: [ :each |
					  stream
						  << each;
						  space ].
			  stream
				  << '|';
				  lf;
				  << body ]
]

{ #category : 'private - code' }
SFExamplesCheck >> takeResultFrom: statement [
	"The text of the comment that ends the statement. The statement then adds its value to the receiver."

	| line start |
	line := statement last.
	start := line allButLast lastIndexOf: $".
	statement removeLast.
	statement add: (line first: start - 1) trimRight allButLast.
	statement addFirst: 'self add: ('.
	statement add: ').'.
	^ line copyFrom: start + 1 to: line size - 1
]

{ #category : 'private - tables' }
SFExamplesCheck >> textOf: aValue [

	aValue sfType == #error ifTrue: [ ^ aValue code ].
	aValue sfType == #text ifTrue: [ ^ String streamContents: [ :stream | stream << '"' << aValue << '"' ] ].
	^ SFConventions excel in: [ :conventions |
			  aValue isNumber
				  ifTrue: [ conventions textFromNumber: aValue ]
				  ifFalse: [ conventions textFromLogical: aValue ] ]
]
