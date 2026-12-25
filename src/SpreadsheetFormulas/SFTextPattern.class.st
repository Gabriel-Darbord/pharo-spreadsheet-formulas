"
I find a text with the wildcards `*`, `?` and `~`, with a regular expression, or as it is. Upper and lower case are the same.

	(SFTextPattern wildcards: 'b?t') indexIn: 'A bat' from: 1
"
Class {
	#name : 'SFTextPattern',
	#superclass : 'Object',
	#instVars : [
		'elements',
		'matcher',
		'matchEnd'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFTextPattern class >> literal: aString [

	^ self new setElements: aString asLowercase asArray
]

{ #category : 'instance creation' }
SFTextPattern class >> regularExpression: aString [
	"A text that is no regular expression stands for itself."

	^ [ self new setMatcher: (SFRegularExpression matcherFrom: aString ignoringCase: true) ]
		  on: RegexSyntaxError
		  do: [ :error | error return: (self literal: aString) ]
]

{ #category : 'instance creation' }
SFTextPattern class >> wildcards: aString [
	"`*` stands for any characters, `?` for one, and `~` before them for the sign itself."

	| elements source |
	elements := OrderedCollection new.
	source := aString readStream.
	[ source atEnd ] whileFalse: [
			| next |
			next := source next.
			elements add: (next == $*
					 ifTrue: [ #many ]
					 ifFalse: [
							 next == $?
								 ifTrue: [ #one ]
								 ifFalse: [
										 (next == $~ and: [ source atEnd not and: [ '*?~' includes: source peek ] ])
											 ifTrue: [ source next ]
											 ifFalse: [ next asLowercase ] ] ]) ].
	^ self new setElements: elements
]

{ #category : 'private' }
SFTextPattern >> endFrom: start in: aString element: first [
	"The index of the last character when my elements from this one on match here, or nil."

	| index |
	index := start.
	first to: elements size do: [ :position |
			| element |
			element := elements at: position.
			element == #many ifTrue: [
					position = elements size ifTrue: [ ^ aString size ].
					index to: aString size + 1 do: [ :next | (self endFrom: next in: aString element: position + 1) ifNotNil: [ :end | ^ end ] ].
					^ nil ].
			index > aString size ifTrue: [ ^ nil ].
			(element == #one or: [ (aString at: index) asLowercase == element ]) ifFalse: [ ^ nil ].
			index := index + 1 ].
	^ index - 1
]

{ #category : 'testing' }
SFTextPattern >> hasWildcards [

	^ matcher isNotNil or: [ (elements includes: #many) or: [ elements includes: #one ] ]
]

{ #category : 'searching' }
SFTextPattern >> indexIn: aString from: start [
	"Where I begin in the text, or 0."

	matcher ifNotNil: [ ^ self regularIndexIn: aString from: start ].
	start to: aString size + 1 do: [ :index |
			(self endFrom: index in: aString element: 1) ifNotNil: [ :end |
					matchEnd := end.
					^ index ] ].
	^ 0
]

{ #category : 'testing' }
SFTextPattern >> isIn: aString [

	^ (self indexIn: aString from: 1) > 0
]

{ #category : 'testing' }
SFTextPattern >> isText: aString [
	"Whether I only find the text itself. The sign `~` is no part of what I find."

	^ matcher isNil and: [ elements size = aString size and: [ self hasWildcards not ] ]
]

{ #category : 'accessing' }
SFTextPattern >> matchEnd [
	"The index of the last character of what I found last."

	^ matchEnd
]

{ #category : 'testing' }
SFTextPattern >> matches: aString [
	"Whether I match the whole text."

	matcher ifNotNil: [ ^ matcher matches: aString ].
	^ self matchesWhole: aString
]

{ #category : 'private' }
SFTextPattern >> matchesWhole: aString [
	"When a sign does not fit, let the last `*` take one more character."

	| index position lastMany lastIndex |
	index := position := 1.
	lastMany := 0.
	[ index <= aString size ] whileTrue: [
			| element |
			element := elements at: position ifAbsent: [ nil ].
			element == #many
				ifTrue: [
						lastMany := position.
						lastIndex := index.
						position := position + 1 ]
				ifFalse: [
						(element == #one or: [ (aString at: index) asLowercase == element ])
							ifTrue: [
									index := index + 1.
									position := position + 1 ]
							ifFalse: [
									lastMany = 0 ifTrue: [ ^ false ].
									lastIndex := lastIndex + 1.
									index := lastIndex.
									position := lastMany + 1 ] ] ].
	^ (elements copyFrom: position to: elements size) allSatisfy: [ :element | element == #many ]
]

{ #category : 'finding' }
SFTextPattern >> regularIndexIn: aString from: start [

	| stream |
	stream := aString readStream.
	stream position: start - 1.
	(matcher searchStream: stream) ifFalse: [ ^ 0 ].
	matchEnd := (matcher subEnd: 1) last.
	^ (matcher subBeginning: 1) last + 1
]

{ #category : 'initialization' }
SFTextPattern >> setElements: aCollection [

	elements := aCollection asArray
]

{ #category : 'initialization' }
SFTextPattern >> setMatcher: aRegex [

	matcher := aRegex
]
