"
I read a number from a text as LibreOffice does in the English language of the United States. With hyphens the year is first, and I know fewer forms of dates without a day or a year.

	(SFLibreOfficeNumberReader calendar: SFCalendar from1899) numberFrom: '2-3-4' ""37319.0, the 4th of March 2002""
"
Class {
	#name : 'SFLibreOfficeNumberReader',
	#superclass : 'SFTextNumberReader',
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'private' }
SFLibreOfficeNumberReader >> dateFrom: someTokens [

	| pattern numbers |
	someTokens isEmpty ifTrue: [ ^ nil ].
	pattern := self patternOf: someTokens.
	numbers := someTokens select: [ :token | token first isDigit ].
	pattern = '9-9-9' ifTrue: [ ^ self serialForYear: numbers first month: numbers second day: numbers third ].
	(pattern = '9/9/9' and: [ numbers first size > 2 ]) ifTrue: [ ^ nil ].
	(pattern = '9/9' and: [ numbers second size > 2 ]) ifTrue: [ ^ nil ].
	^ (#( '9-9' '9-w' '9 w' '9w' '9/w' '9 w 9' '9 w,9' '9w9' ) includes: pattern) ifFalse: [ super dateFrom: someTokens ]
]

{ #category : 'reading' }
SFLibreOfficeNumberReader >> numberFrom: aString [
	"The letter T can be between a date and a time."

	| index |
	index := aString indexOf: $T.
	(index between: 2 and: aString size - 1) ifFalse: [ ^ super numberFrom: aString ].
	((aString at: index - 1) isDigit and: [ (aString at: index + 1) isDigit ]) ifFalse: [ ^ super numberFrom: aString ].
	^ super numberFrom: (aString copyReplaceAll: 'T' with: ' ')
]

{ #category : 'private' }
SFLibreOfficeNumberReader >> plainNumberFrom: aString [
	"The sign can also be at the end: 5- is -5."

	| lastIndex |
	lastIndex := (aString last = $% and: [ aString size > 1 ])
		             ifTrue: [ aString size - 1 ]
		             ifFalse: [ aString size ].
	(('+-' includes: (aString at: lastIndex)) and: [ ('+-(' includes: aString first) not ]) ifFalse: [ ^ super plainNumberFrom: aString ].
	^ super plainNumberFrom: (String streamContents: [ :stream |
			   stream
				   nextPut: (aString at: lastIndex);
				   nextPutAll: (aString first: lastIndex - 1);
				   nextPutAll: (aString allButFirst: lastIndex) ])
]
