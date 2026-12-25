"
I read a number from a text as Excel does when a formula computes with a text: `""1,234""`, `""$5""`, `""(3)""`, `""12%""`, `""1 1/2""`, `""2024-02-29""`, `""3:30 PM""`. I answer nil when the text is no number.

	(SFTextNumberReader calendar: SFCalendar from1900) numberFrom: '12%' ""0.12""

I know the forms of the English language of the United States.
"
Class {
	#name : 'SFTextNumberReader',
	#superclass : 'Object',
	#instVars : [
		'calendar',
		'currentYear',
		'source',
		'tokens'
	],
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'instance creation' }
SFTextNumberReader class >> calendar: aCalendar [

	^ self calendar: aCalendar year: Date today year
]

{ #category : 'instance creation' }
SFTextNumberReader class >> calendar: aCalendar year: anInteger [
	"A date without a year is in the given year."

	^ self new setCalendar: aCalendar year: anInteger
]

{ #category : 'reading' }
SFTextNumberReader >> dateAndTimeFrom: aString [
	"Read a date, a time, or both."

	| timeStart day time |
	tokens := self tokensOf: aString.
	timeStart := self indexOfTime.
	timeStart = 1 ifTrue: [ ^ self timeFrom: tokens ].
	timeStart ifNil: [ ^ self dateFrom: tokens ].
	time := self timeFrom: (tokens copyFrom: timeStart to: tokens size).
	day := self dateFrom: (self withoutLink: (tokens copyFrom: 1 to: timeStart - 1)).
	^ (time isNil or: [ day isNil ])
		  ifTrue: [ nil ]
		  ifFalse: [ day + time ]
]

{ #category : 'private' }
SFTextNumberReader >> dateFrom: someTokens [

	| pattern numbers month |
	someTokens isEmpty ifTrue: [ ^ nil ].
	pattern := self patternOf: someTokens.
	numbers := someTokens select: [ :token | token first isDigit ].
	month := someTokens detect: [ :token | token first isLetter ] ifFound: [ :token | self monthNamed: token ] ifNone: [ nil ].
	(#( '9/9/9' '9-9-9' ) includes: pattern) ifTrue: [
			^ numbers first size > 2
				  ifTrue: [ self serialForYear: numbers first month: numbers second day: numbers third ]
				  ifFalse: [ self serialForYear: numbers third month: numbers first day: numbers second ] ].
	(#( '9/9' '9-9' ) includes: pattern) ifTrue: [ ^ self serialForMonth: numbers first andNumber: numbers second ].
	month ifNil: [ ^ nil ].
	(#( '9-w-9' '9 w 9' '9w9' '9/w/9' '9 w,9' ) includes: pattern) ifTrue: [
		^ self serialForYear: numbers second month: month day: numbers first ].
	(#( 'w 9,9' 'w 9 9' 'w-9-9' 'w9,9' ) includes: pattern) ifTrue: [
		^ self serialForYear: numbers second month: month day: numbers first ].
	(#( '9-w' '9 w' '9w' '9/w' 'w-9' 'w 9' 'w9' 'w/9' 'w,9' ) includes: pattern) ifTrue: [
		^ self serialForMonth: month andNumber: numbers first ].
	^ nil
]

{ #category : 'private' }
SFTextNumberReader >> digits [

	^ String streamContents: [ :stream |
		  [ source atEnd not and: [ source peek isDigit ] ] whileTrue: [ stream nextPut: source next ] ]
]

{ #category : 'private' }
SFTextNumberReader >> exponent [
	"The power of ten, 0 when there is none, or nil when something else follows the letter E."

	| isNegative written |
	((source peekFor: $E) or: [ source peekFor: $e ]) ifFalse: [ ^ 0 ].
	isNegative := source peekFor: $-.
	isNegative ifFalse: [ source peekFor: $+ ].
	written := self digits.
	written isEmpty ifTrue: [ ^ nil ].
	^ isNegative
		  ifTrue: [ written asInteger negated ]
		  ifFalse: [ written asInteger ]
]

{ #category : 'private' }
SFTextNumberReader >> fractionAfter: anInteger [
	"Read the 1/2 of 1 1/2, when it is there."

	| position numerator denominator |
	position := source position.
	source skipSeparators.
	numerator := self digits.
	(numerator isNotEmpty and: [ source peekFor: $/ ]) ifTrue: [
			denominator := self digits.
			(denominator isNotEmpty and: [ denominator asInteger > 0 ]) ifTrue: [
				^ anInteger + (numerator asInteger / denominator asInteger) ] ].
	source position: position.
	^ anInteger
]

{ #category : 'private' }
SFTextNumberReader >> groupedDigits [
	"Digits with commas between groups of three, or nil when a group has another size."

	| groups |
	groups := OrderedCollection with: self digits.
	[ source peekFor: $, ] whileTrue: [ groups add: self digits ].
	groups size = 1 ifTrue: [ ^ groups first ].
	(groups first isNotEmpty and: [ groups allButFirst allSatisfy: [ :group | group size = 3 ] ]) ifFalse: [ ^ nil ].
	^ String new join: groups
]

{ #category : 'private' }
SFTextNumberReader >> indexOfTime [
	"The index of the token with the hours, or nil when there is no time. An hour alone is `4PM`, `4 PM` or `4 P`, but not `4P`."

	| colon |
	colon := tokens indexOf: ':'.
	colon > 1 ifTrue: [ ^ colon - 1 ].
	(tokens size >= 2 and: [ self isHalfOfDay: tokens last ]) ifFalse: [ ^ nil ].
	(tokens at: tokens size - 1) = ' ' ifTrue: [ ^ tokens size - 2 ].
	^ tokens last size = 2 ifTrue: [ tokens size - 1 ]
]

{ #category : 'private' }
SFTextNumberReader >> isHalfOfDay: aString [

	^ #( 'AM' 'PM' 'A' 'P' ) includes: aString asUppercase
]

{ #category : 'private' }
SFTextNumberReader >> monthNamed: aString [
	"The number of a month, from its name or from its first three letters."

	| lowercase |
	lowercase := aString asLowercase.
	lowercase size < 3 ifTrue: [ ^ nil ].
	^ #( 'january' 'february' 'march' 'april' 'may' 'june' 'july' 'august' 'september' 'october' 'november' 'december' )
		  detectIndex: [ :name | name = lowercase or: [ (name first: 3) = lowercase ] ]
		  ifNone: [ nil ]
]

{ #category : 'reading' }
SFTextNumberReader >> numberFrom: aString [
	"The number, or nil when the text is none."

	| trimmed |
	trimmed := aString trimBoth: [ :character | character isSeparator or: [ character codePoint = 160 ] ].
	(trimmed size <= 255 and: [ trimmed anySatisfy: [ :character | character isDigit ] ]) ifFalse: [ ^ nil ].
	^ (self plainNumberFrom: trimmed) ifNil: [ self dateAndTimeFrom: trimmed ]
]

{ #category : 'private' }
SFTextNumberReader >> patternOf: someTokens [
	"A character for each token: 9 for a number, w for a word, and each sign for itself."

	^ someTokens
		  collect: [ :token |
				  token first isDigit
					  ifTrue: [ $9 ]
					  ifFalse: [
							  token first isLetter
								  ifTrue: [ $w ]
								  ifFalse: [ token first ] ] ]
		  as: String
]

{ #category : 'reading' }
SFTextNumberReader >> plainNumberFrom: aString [
	"Read 1,234.5 with its sign, currency, parentheses, percent and power of ten, and fractions such as 1 1/2."

	| isNegative hasParenthesis number |
	source := aString readStream.
	isNegative := false.
	hasParenthesis := source peekFor: $(.
	source skipSeparators.
	[ '+-$ ' includes: (source peek ifNil: [ ^ nil ]) ] whileTrue: [
			source next = $- ifTrue: [
					(isNegative or: [ hasParenthesis ]) ifTrue: [ ^ nil ].
					isNegative := true ] ].
	number := self unsignedNumber ifNil: [ ^ nil ].
	source skipSeparators.
	(source peekFor: $%) ifTrue: [
			number := number / 100.
			source skipSeparators ].
	(hasParenthesis and: [ (source peekFor: $)) not ]) ifTrue: [ ^ nil ].
	source atEnd ifFalse: [ ^ nil ].
	number := number asFloat.
	^ (isNegative or: [ hasParenthesis ])
		  ifTrue: [ number negated ]
		  ifFalse: [ number ]
]

{ #category : 'private' }
SFTextNumberReader >> serialForMonth: month andNumber: aString [
	"1/15 is a day of this year, and 1/2024 is the first day of a month."

	| number monthNumber |
	number := aString asInteger.
	monthNumber := month asInteger.
	(monthNumber between: 1 and: 12) ifFalse: [ ^ nil ].
	(aString size <= 2 and: [ number between: 1 and: (calendar daysInMonth: monthNumber year: currentYear) ]) ifTrue: [
		^ self serialForYear: currentYear printString month: month day: aString ].
	^ self serialForYear: aString month: month day: '1'
]

{ #category : 'private' }
SFTextNumberReader >> serialForYear: yearText month: monthText day: dayText [

	| year month day |
	year := yearText asInteger.
	yearText size <= 2 ifTrue: [
			year := year + (year < 30
				         ifTrue: [ 2000 ]
				         ifFalse: [ 1900 ]) ].
	month := monthText asInteger.
	day := dayText asInteger.
	((year between: calendar firstYear and: 9999) and: [
		 (month between: 1 and: 12) and: [ day between: 1 and: (calendar daysInMonth: month year: year) ] ]) ifFalse: [ ^ nil ].
	^ (calendar serialForYear: year month: month day: day) asFloat
]

{ #category : 'initialization' }
SFTextNumberReader >> setCalendar: aCalendar year: anInteger [

	calendar := aCalendar.
	currentYear := anInteger
]

{ #category : 'private' }
SFTextNumberReader >> timeFrom: someTokens [
	"The part of a day, from the tokens of 10:30:15.5 PM."

	| parts half pattern hours |
	parts := someTokens asOrderedCollection.
	(self isHalfOfDay: parts last) ifTrue: [
			half := parts removeLast asUppercase first.
			(parts isNotEmpty and: [ parts last = ' ' ]) ifTrue: [ parts removeLast ] ].
	pattern := self patternOf: parts.
	pattern = '9:9.9' ifTrue: [
			parts addAllFirst: #( '0' ':' ).
			pattern := '9:9:9.9' ].
	pattern = '9' ifTrue: [
			half ifNil: [ ^ nil ].
			parts addAll: #( ':' '0' ).
			pattern := '9:9' ].
	pattern = '9:9' ifTrue: [
			parts addAll: #( ':' '0' ).
			pattern := '9:9:9' ].
	pattern = '9:' ifTrue: [
			parts addAll: #( '0' ':' '0' ).
			pattern := '9:9:9' ].
	pattern = '9:9:9' ifTrue: [
			parts addAll: #( '.' '0' ).
			pattern := '9:9:9.9' ].
	pattern = '9:9:9.9' ifFalse: [ ^ nil ].
	hours := parts first asInteger.
	half ifNotNil: [
			hours > 12 ifTrue: [ ^ nil ].
			hours := hours \\ 12.
			half = $P ifTrue: [ hours := hours + 12 ] ].
	((parts at: 3) asInteger < 60 and: [ (parts at: 5) asInteger < 60 and: [ hours < 10000 ] ]) ifFalse: [ ^ nil ].
	^ (hours * 3600 + ((parts at: 3) asInteger * 60) + (parts at: 5) asInteger
	   + ((parts at: 7) asInteger / (10 raisedTo: (parts at: 7) size)) / 86400) asFloat
]

{ #category : 'private' }
SFTextNumberReader >> tokensOf: aString [
	"Numbers, words and signs. Spaces count only between two numbers or words."

	| found |
	found := OrderedCollection new.
	source := aString readStream.
	[ source atEnd ] whileFalse: [
			source peek isDigit
				ifTrue: [ found add: self digits ]
				ifFalse: [
						source peek isLetter
							ifTrue: [
									found add:
										(String streamContents: [ :stream |
											 [ source atEnd not and: [ source peek isLetter ] ] whileTrue: [ stream nextPut: source next ] ]) ]
							ifFalse: [
									source peek isSeparator
										ifTrue: [
												source skipSeparators.
												(found isNotEmpty and: [ found last last isAlphaNumeric and: [ source atEnd not and: [ source peek isAlphaNumeric ] ] ])
													ifTrue: [ found add: ' ' ] ]
										ifFalse: [ found add: (String with: source next) ] ] ] ].
	^ found
]

{ #category : 'private' }
SFTextNumberReader >> unsignedNumber [

	| whole fraction digits exponent |
	whole := self groupedDigits ifNil: [ ^ nil ].
	fraction := (source peekFor: $.)
		            ifTrue: [ self digits ]
		            ifFalse: [ '' ].
	(whole isEmpty and: [ fraction isEmpty ]) ifTrue: [ ^ nil ].
	digits := (whole , fraction) asInteger.
	exponent := self exponent ifNil: [ ^ nil ].
	(fraction isEmpty and: [ exponent = 0 and: [ source peek = Character space ] ]) ifTrue: [ ^ self fractionAfter: digits ].
	exponent < -400 ifTrue: [ ^ 0 ].
	"No float is larger than 1.8E308."
	exponent + whole size > 309 ifTrue: [ ^ nil ].
	^ digits * (10 raisedTo: exponent - fraction size)
]

{ #category : 'private' }
SFTextNumberReader >> withoutLink: someTokens [
	"Drop the space or the letter T between a date and a time."

	^ (someTokens last = ' ' or: [ someTokens last = 'T' ])
		  ifTrue: [ someTokens allButLast ]
		  ifFalse: [ #(  ) ]
]
