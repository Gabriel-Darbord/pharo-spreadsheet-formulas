"
I find the parts of a text that a regular expression describes, with the regular expressions of Pharo. A place is an array: the first and the last index of the part, and then of each group in parentheses.

	(SFRegularExpression from: '[0-9]+' ignoringCase: false) placesIn: '10 and 20'
"
Class {
	#name : 'SFRegularExpression',
	#superclass : 'Object',
	#instVars : [
		'matcher'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFRegularExpression class >> from: aString ignoringCase: aBoolean [
	"nil when the expression is wrong."

	^ [ self new setMatcher: (self matcherFrom: aString ignoringCase: aBoolean) ]
		  on: RegexSyntaxError
		  do: [ :error | error return: nil ]
]

{ #category : 'instance creation' }
SFRegularExpression class >> matcherFrom: aString ignoringCase: aBoolean [
	"A dot stands for no end of a line. `(?i)` and `(?-i)` at the beginning say whether the case counts."

	| source ignoresCase |
	source := aString.
	ignoresCase := aBoolean.
	(source beginsWith: '(?i)') ifTrue: [
			ignoresCase := true.
			source := source allButFirst: 4 ].
	(source beginsWith: '(?-i)') ifTrue: [
			ignoresCase := false.
			source := source allButFirst: 5 ].
	source := self withoutDots: source.
	^ ignoresCase
		  ifTrue: [ source asRegexIgnoringCase ]
		  ifFalse: [ source asRegex ]
]

{ #category : 'private' }
SFRegularExpression class >> withoutDots: aString [

	| isInSet source |
	(aString includes: $.) ifFalse: [ ^ aString ].
	isInSet := false.
	source := aString readStream.
	^ String streamContents: [ :stream |
			  [ source atEnd ] whileFalse: [
					  | next |
					  next := source next.
					  (next == $. and: [ isInSet not ])
						  ifTrue: [
								  stream
									  << '[^';
									  nextPut: Character lf;
									  nextPut: Character cr;
									  << ']' ]
						  ifFalse: [ stream nextPut: next ].
					  next == $[ ifTrue: [ isInSet := true ].
					  next == $] ifTrue: [ isInSet := false ].
					  (next == $\ and: [ source atEnd not ]) ifTrue: [ stream nextPut: source next ] ] ]
]

{ #category : 'finding' }
SFRegularExpression >> group: number of: aPlace in: aString [
	"The text of a group. Group 0 is the whole part."

	| index |
	index := number * 2 + 1.
	^ index < aPlace size
		  ifTrue: [ aString copyFrom: (aPlace at: index) to: (aPlace at: index + 1) ]
		  ifFalse: [ '' ]
]

{ #category : 'finding' }
SFRegularExpression >> groupsOf: aPlace in: aString [
	"The texts of the groups in parentheses."

	^ (1 to: aPlace size // 2 - 1) collect: [ :each | self group: each of: aPlace in: aString ]
]

{ #category : 'private' }
SFRegularExpression >> lastPlace [
	"The place of the last search. A group that took no part has the place 1 to 0."

	| place |
	place := Array new: matcher subexpressionCount * 2.
	1 to: matcher subexpressionCount do: [ :index |
			| starts ends |
			starts := matcher subBeginning: index.
			ends := matcher subEnd: index.
			place at: index * 2 - 1 put: (starts isEmpty ifTrue: [ 0 ] ifFalse: [ starts last ]) + 1.
			place at: index * 2 put: (ends isEmpty ifTrue: [ 0 ] ifFalse: [ ends last ]) ].
	^ place
]

{ #category : 'finding' }
SFRegularExpression >> placesIn: aString [
	"The places in the order of the text. Two places do not share a character."

	| places stream |
	places := OrderedCollection new.
	stream := aString readStream.
	[ matcher searchStream: stream ] whileTrue: [
			| place |
			place := self lastPlace.
			places add: place.
			place first > place second ifTrue: [
					stream atEnd ifTrue: [ ^ places ].
					stream next ] ].
	^ places
]

{ #category : 'finding' }
SFRegularExpression >> replace: places in: aString with: replacement [
	"Put the replacement in these places. `$1` in it stands for the first group."

	^ String streamContents: [ :stream |
			  | position |
			  position := 1.
			  places do: [ :place |
					  stream << (aString copyFrom: position to: place first - 1).
					  self
						  write: replacement
						  for: place
						  in: aString
						  on: stream.
					  position := place second + 1 ].
			  stream << (aString allButFirst: position - 1) ]
]

{ #category : 'finding' }
SFRegularExpression >> setMatcher: aMatcher [

	matcher := aMatcher
]

{ #category : 'finding' }
SFRegularExpression >> write: replacement for: aPlace in: aString on: aStream [

	| source |
	source := replacement readStream.
	[ source atEnd ] whileFalse: [
			| next |
			next := source next.
			(next == $$ and: [ source atEnd not and: [ source peek isDigit ] ])
				ifTrue: [ aStream << (self group: source next digitValue of: aPlace in: aString) ]
				ifFalse: [
						aStream nextPut: ((next == $\ and: [ source atEnd not ])
								 ifTrue: [ source next ]
								 ifFalse: [ next ]) ] ]
]
