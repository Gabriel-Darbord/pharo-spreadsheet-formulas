"
I decide what the standards leave open and where spreadsheets differ: how a text becomes a number, how values compare, which date is number 1, and what a criterion such as `""a*""` finds.

I do as Excel does. My subclass does as LibreOffice does.

	SFConventions excel numberFromText: '1,234.5'. ""1234.5""
	SFConventions excel compare: 'a' with: 'B'. ""-1""
	SFWorkbook new conventions: SFConventions libreOffice
"
Class {
	#name : 'SFConventions',
	#superclass : 'Object',
	#instVars : [
		'calendar',
		'usesRegularExpressions',
		'usesWildcards',
		'matchesWholeCells',
		'isCaseSensitive'
	],
	#classVars : [
		'Default'
	],
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'instance creation' }
SFConventions class >> excel [

	^ self new
]

{ #category : 'instance creation' }
SFConventions class >> libreOffice [

	^ SFLibreOfficeConventions new
]

{ #category : 'accessing' }
SFConventions >> calendar [

	^ calendar
]

{ #category : 'accessing' }
SFConventions >> calendar: aCalendar [

	calendar := aCalendar
]

{ #category : 'comparing' }
SFConventions >> compare: aValue with: anotherValue [
	"-1, 0 or 1. Numbers come before texts, and texts before logical values. An empty value is equal to 0, to the empty text and to FALSE."

	| first second type otherType |
	first := aValue ifNil: [ self emptyLike: anotherValue ].
	second := anotherValue ifNil: [ self emptyLike: aValue ].
	type := first sfType.
	otherType := second sfType.
	type == otherType ifFalse: [ ^ ((self rankOf: type) - (self rankOf: otherType)) sign ].
	type == #number ifTrue: [ ^ self compareNumber: first with: second ].
	type == #text ifTrue: [ ^ self compareText: first with: second ].
	^ (first
		   ifTrue: [ 1 ]
		   ifFalse: [ 0 ]) - (second
		   ifTrue: [ 1 ]
		   ifFalse: [ 0 ])
]

{ #category : 'comparing' }
SFConventions >> compareNumber: aNumber with: anotherNumber [
	"Two numbers are equal when their first 15 digits are."

	| difference |
	aNumber = anotherNumber ifTrue: [ ^ 0 ].
	difference := aNumber - anotherNumber.
	difference abs > (aNumber abs * 1.0e-14) ifTrue: [ ^ difference sign asInteger ].
	^ (SFDecimal fromFloat: aNumber asFloat) asFloat = (SFDecimal fromFloat: anotherNumber asFloat) asFloat
		  ifTrue: [ 0 ]
		  ifFalse: [ difference sign asInteger ]
]

{ #category : 'comparing' }
SFConventions >> compareText: aString with: anotherString [

	| order |
	order := SFCollation compare: aString with: anotherString.
	^ (order = 0 and: [ isCaseSensitive and: [ aString ~= anotherString ] ])
		  ifTrue: [
				  aString < anotherString
					  ifTrue: [ 1 ]
					  ifFalse: [ -1 ] ]
		  ifFalse: [ order ]
]

{ #category : 'private' }
SFConventions >> emptyLike: aValue [
	"What an empty value is when it is compared with this one."

	| type |
	type := aValue sfType.
	type == #text ifTrue: [ ^ '' ].
	type == #logical ifTrue: [ ^ false ].
	^ 0.0
]

{ #category : 'initialization' }
SFConventions >> initialize [

	super initialize.
	calendar := SFCalendar from1900.
	usesWildcards := true.
	usesRegularExpressions := false.
	matchesWholeCells := true.
	isCaseSensitive := false
]

{ #category : 'comparing' }
SFConventions >> is: aValue equalTo: anotherValue [

	(aValue isString and: [ anotherValue isString and: [ isCaseSensitive not ] ]) ifTrue: [
		^ SFCollation is: aValue sameAs: anotherValue ].
	^ (self compare: aValue with: anotherValue) = 0
]

{ #category : 'accessing' }
SFConventions >> isCaseSensitive [
	"Whether `=` finds a difference between `a` and `A`."

	^ isCaseSensitive
]

{ #category : 'accessing' }
SFConventions >> isCaseSensitive: aBoolean [

	isCaseSensitive := aBoolean
]

{ #category : 'private' }
SFConventions >> isZero: aNumber besides: anOperand [
	"Whether a sum is only the rounding error of its operand."

	^ aNumber ~= 0.0 and: [ aNumber abs < (anOperand abs * 1.0e-15) ]
]

{ #category : 'converting' }
SFConventions >> logicalFromText: aString [
	"The logical value that a text stands for, or nil."

	(aString sameAs: 'TRUE') ifTrue: [ ^ true ].
	(aString sameAs: 'FALSE') ifTrue: [ ^ false ].
	^ nil
]

{ #category : 'testing' }
SFConventions >> logicalsAreNumbers [
	"Whether a logical value in a cell is a number for SUM and the like."

	^ false
]

{ #category : 'accessing' }
SFConventions >> matchesWholeCells [
	"Whether the criterion `a` finds only the text `a`, and not `cat`."

	^ matchesWholeCells
]

{ #category : 'accessing' }
SFConventions >> matchesWholeCells: aBoolean [

	matchesWholeCells := aBoolean
]

{ #category : 'converting' }
SFConventions >> numberFromText: aString [
	"The number that a text stands for in a computation, or nil."

	^ (SFTextNumberReader calendar: calendar) numberFrom: aString
]

{ #category : 'private' }
SFConventions >> rankOf: aSymbol [

	^ aSymbol == #number
		  ifTrue: [ 1 ]
		  ifFalse: [
				  aSymbol == #text
					  ifTrue: [ 2 ]
					  ifFalse: [ 3 ] ]
]

{ #category : 'computing' }
SFConventions >> sum: aNumber and: anotherNumber isLast: isLast [
	"The sum. When the addition is the last operation of the formula, a result that is almost zero is zero, so that =1.1-1-0.1 gives 0."

	| sum |
	sum := aNumber + anotherNumber.
	^ (isLast and: [ self isZero: sum besides: aNumber ])
		  ifTrue: [ 0.0 ]
		  ifFalse: [ sum ]
]

{ #category : 'converting' }
SFConventions >> textFromNumber: aFloat [

	^ (SFDecimal fromFloat: aFloat) generalString
]

{ #category : 'accessing' }
SFConventions >> usesRegularExpressions [
	"Whether a criterion is a regular expression, a setting of LibreOffice."

	^ usesRegularExpressions
]

{ #category : 'accessing' }
SFConventions >> usesRegularExpressions: aBoolean [

	usesRegularExpressions := aBoolean
]

{ #category : 'accessing' }
SFConventions >> usesWildcards [
	"Whether `*` and `?` in a criterion stand for other characters."

	^ usesWildcards
]

{ #category : 'accessing' }
SFConventions >> usesWildcards: aBoolean [

	usesWildcards := aBoolean
]
