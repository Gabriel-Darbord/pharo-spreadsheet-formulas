"
I am a number format such as `#,##0.00;[Red]-#,##0.00` or `yyyy-mm-dd`. The function TEXT uses me.

I have a section for each kind of value, between semicolons: positive numbers, negative ones, zero and texts. A section can have its own condition, as `[>=100]`. Colours have no effect.

```smalltalk
format := SFNumberFormat fromString: '#,##0.00'.
format textOf: 1234.5 calendar: SFCalendar from1900.	""'1,234.50'""
```
"
Class {
	#name : 'SFNumberFormat',
	#superclass : 'Object',
	#instVars : [
		'sections'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'instance creation' }
SFNumberFormat class >> fromString: aString [

	^ self new setText: aString
]

{ #category : 'writing' }
SFNumberFormat >> conditionalSectionFor: aNumber upTo: count [
	"An explicit condition takes priority. Without a fallback section use General."

	1 to: count do: [ :index |
			| section |
			section := sections at: index.
			(section hasCondition and: [ section accepts: aNumber ]) ifTrue: [ ^ index ] ].
	^ (1 to: count) detect: [ :index | (sections at: index) hasCondition not ] ifNone: [ 0 ]
]

{ #category : 'writing' }
SFNumberFormat >> indexOfSectionFor: aNumber [

	| count |
	count := sections size min: 3.
	(sections anySatisfy: #hasCondition) ifTrue: [ ^ self conditionalSectionFor: aNumber upTo: count ].
	(aNumber < 0 and: [ count >= 2 ]) ifTrue: [ ^ 2 ].
	^ (aNumber isZero and: [ count >= 3 ])
		  ifTrue: [ 3 ]
		  ifFalse: [ 1 ]
]

{ #category : 'writing' }
SFNumberFormat >> partsOf: aString [
	"The text between semicolons that are not between quotes."

	| parts part isQuoted isEscaped |
	parts := OrderedCollection new.
	part := WriteStream on: String new.
	isQuoted := isEscaped := false.
	aString do: [ :character |
			(character = $" and: [ isEscaped not ]) ifTrue: [ isQuoted := isQuoted not ].
			(character = $; and: [ isQuoted not and: [ isEscaped not ] ])
				ifTrue: [
						parts add: part contents.
						part reset ]
				ifFalse: [ part nextPut: character ].
			isEscaped := character = $\ and: [ isEscaped not and: [ isQuoted not ] ] ].
	parts add: part contents.
	^ parts
]

{ #category : 'writing' }
SFNumberFormat >> setText: aString [

	self setText: aString sectionClass: SFNumberFormatSection
]

{ #category : 'writing' }
SFNumberFormat >> setText: aString sectionClass: sectionClass [

	sections := (self partsOf: aString) collect: [ :part | sectionClass fromString: part ]
]

{ #category : 'writing' }
SFNumberFormat >> textOf: aNumber calendar: aCalendar [

	| index section isNegative |
	index := self indexOfSectionFor: aNumber.
	index = 0 ifTrue: [ ^ sections first generalText: aNumber ].
	section := sections at: index.
	isNegative := aNumber < 0.0 and: [ index = 1 or: [ section hasCondition or: [ index = 3 ] ] ].
	(section isDate and: [ aNumber < 0.0 and: [ index = 1 and: [ (section has: #elapsed) not ] ] ]) ifTrue: [
		^ SFError value signal: 'a date is not negative' ].
	^ section textOf: aNumber abs isNegative: isNegative calendar: aCalendar
]

{ #category : 'writing' }
SFNumberFormat >> textOfString: aString [
	"The fourth section is for texts, and so is a format with only @."

	| section |
	section := sections size >= 4
		           ifTrue: [ sections fourth ]
		           ifFalse: [ sections detect: [ :each | each has: #text ] ifNone: [ ^ aString ] ].
	^ section textOfString: aString
]
