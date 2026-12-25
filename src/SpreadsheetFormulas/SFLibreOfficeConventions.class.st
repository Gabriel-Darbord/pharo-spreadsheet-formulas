"
I decide as LibreOffice does with the settings of a new document. docs/differences.md lists what differs from Excel, and each difference is one of my methods.

	SFConventions libreOffice compare: true with: 1.0 ""0, because a logical value is a number""
"
Class {
	#name : 'SFLibreOfficeConventions',
	#superclass : 'SFConventions',
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'accessing' }
SFLibreOfficeConventions class >> errorNumbered: anInteger [
	"The error value for a number of LibreOffice, such as the 502 of `Err:502`. LibreOffice has more numbers than Excel has values."

	| codes |
	codes := Dictionary newFromPairs:
		         #( 503 '#NUM!' 521 '#NULL!' 522 '#CIRCULAR!' 523 '#CIRCULAR!' 524 '#REF!' 525 '#NAME?' 532 '#DIV/0!' 32767 '#N/A' ).
	^ SFError fromString: (codes at: anInteger ifAbsent: [ '#VALUE!' ])
]

{ #category : 'texts' }
SFLibreOfficeConventions >> acceptsLongSeparators [

	^ false
]

{ #category : 'numbers' }
SFLibreOfficeConventions >> acceptsNumbersOutsideDistribution [

	^ true
]

{ #category : 'computing' }
SFLibreOfficeConventions >> angleOfZero [

	^ 0.0
]

{ #category : 'texts' }
SFLibreOfficeConventions >> codeOfNoCharacter [

	^ 0
]

{ #category : 'comparing' }
SFLibreOfficeConventions >> compare: aValue with: anotherValue [
	"TRUE is 1 and FALSE is 0."

	^ super compare: (self numberInPlaceOf: aValue) with: (self numberInPlaceOf: anotherValue)
]

{ #category : 'comparing' }
SFLibreOfficeConventions >> compareNumber: aNumber with: anotherNumber [

	^ (self isNumber: aNumber near: anotherNumber)
		  ifTrue: [ 0 ]
		  ifFalse: [ (aNumber - anotherNumber) sign asInteger ]
]

{ #category : 'comparison' }
SFLibreOfficeConventions >> criterionOfRecords: aValue [

	^ aValue
]

{ #category : 'dates' }
SFLibreOfficeConventions >> daysFrom: start to: end [

	^ end - start
]

{ #category : 'testing' }
SFLibreOfficeConventions >> emptyCellsAreZerosInMatrices [

	^ true
]

{ #category : 'comparison' }
SFLibreOfficeConventions >> emptyCriteriaRowFindsAll [

	^ false
]

{ #category : 'computing' }
SFLibreOfficeConventions >> floor: aNumber [
	"The integer below, as somebody who sees 15 digits."

	^ (SFDecimal fromFloat: aNumber) asFloat floor
]

{ #category : 'computing' }
SFLibreOfficeConventions >> indexNeedsColumn [

	^ false
]

{ #category : 'initialization' }
SFLibreOfficeConventions >> initialize [

	super initialize.
	calendar := SFCalendar from1899.
	usesRegularExpressions := true
]

{ #category : 'numbers' }
SFLibreOfficeConventions >> isAngleTooLarge: aNumber [

	^ aNumber abs >= 9.2233720368547758e18
]

{ #category : 'texts' }
SFLibreOfficeConventions >> isControlCharacter: aCharacter [
	"The control characters of Unicode, and the numbers that are no character."

	| code |
	code := aCharacter codePoint.
	^ code < 32 or: [
		  (code between: 127 and: 159) or: [ (code between: 16rFDD0 and: 16rFDEF) or: [ (code bitAnd: 16rFFFE) = 16rFFFE ] ] ]
]

{ #category : 'computing' }
SFLibreOfficeConventions >> isNumber: aNumber near: anotherNumber [
	"Two numbers are equal when their difference is smaller than 2^-48 of them."

	| difference |
	aNumber = anotherNumber ifTrue: [ ^ true ].
	(aNumber = 0.0 or: [ anotherNumber = 0.0 ]) ifTrue: [ ^ false ].
	difference := (aNumber - anotherNumber) abs.
	^ difference < (aNumber abs * 3.552713678800501e-15) and: [ difference < (anotherNumber abs * 3.552713678800501e-15) ]
]

{ #category : 'texts' }
SFLibreOfficeConventions >> isWide: aCharacter [

	^ aCharacter codePoint > 16r10FF
]

{ #category : 'testing' }
SFLibreOfficeConventions >> logicalsAreNumbers [

	^ true
]

{ #category : 'texts' }
SFLibreOfficeConventions >> negativeCurrencyFormat: aString [

	^ '-' , aString
]

{ #category : 'converting' }
SFLibreOfficeConventions >> numberFromText: aString [
	"Only a text that means the same in all languages is a number: 12, 1E3, 2020-12-31 or 10:30."

	| trimmed shape |
	trimmed := aString trimBoth.
	shape := self shapeOf: trimmed.
	(#( '9' '+9' '-9' '9e9' '9e+9' '9e-9' '+9e9' '+9e+9' '+9e-9' '-9e9' '-9e+9' '-9e-9' ) includes: shape) ifTrue: [
		^ (SFTextNumberReader calendar: calendar) plainNumberFrom: trimmed ].
	(#( '9:9' '9:9:9' '9:9:9.9' '9-9-9' '9-9-9t9:9' '9-9-9t9:9:9' '9-9-9t9:9:9.9' '9-9-9 9:9' '9-9-9 9:9:9' '9-9-9 9:9:9.9' )
		 includes: shape) ifFalse: [ ^ nil ].
	((shape at: 2) = $- and: [ (trimmed indexOf: $-) < 4 ]) ifTrue: [ ^ nil ].
	^ (SFTextNumberReader calendar: calendar) dateAndTimeFrom: (trimmed copyReplaceAll: 'T' with: ' ')
]

{ #category : 'comparing' }
SFLibreOfficeConventions >> numberInPlaceOf: aValue [

	aValue == true ifTrue: [ ^ 1.0 ].
	^ aValue == false
		ifTrue: [ 0.0 ]
		ifFalse: [ aValue ]
]

{ #category : 'searching' }
SFLibreOfficeConventions >> operandOfBareOperator: aString [
	"The other operators find texts, by comparing them with the empty text."

	^ (#( '=' '<>' ) includes: aString)
		ifTrue: [ nil ]
		ifFalse: [ '' ]
]

{ #category : 'computing' }
SFLibreOfficeConventions >> plusKeepsReferences [

	^ true
]

{ #category : 'computing' }
SFLibreOfficeConventions >> remainderOf: aNumber by: aDivisor [

	| result |
	result := (aNumber asFraction - (aDivisor asFraction * (self floor: aNumber / aDivisor))) asFloat.
	^ (aDivisor > 0
		   ifTrue: [ result < 0 or: [ result >= aDivisor ] ]
		   ifFalse: [ result > 0 or: [ result <= aDivisor ] ])
		  ifTrue: [ 0.0 ]
		  ifFalse: [ result ]
]

{ #category : 'numbers' }
SFLibreOfficeConventions >> roundShare: aNumber toDigits: digits [
	"Round to so many digits, counted from the first one that is not 0."

	aNumber = 0.0 ifTrue: [ ^ 0.0 ].
	^ self round: aNumber toPlaces: digits - 1 - (aNumber abs log: 10) floor
]

{ #category : 'conversion' }
SFLibreOfficeConventions >> shapeOf: aString [
	"The text with 9 in the place of each row of digits."

	^ String streamContents: [ :stream |
			  | isAfterDigit |
			  isAfterDigit := false.
			  aString do: [ :each |
					  (isAfterDigit and: [ each isDigit ]) ifFalse: [
							  stream nextPut: (each isDigit
									   ifTrue: [ $9 ]
									   ifFalse: [ each asLowercase ]) ].
					  isAfterDigit := each isDigit ] ]
]

{ #category : 'texts' }
SFLibreOfficeConventions >> sheetPrefixFor: aString [

	^ (super sheetPrefixFor: aString) allButLast , '.'
]

{ #category : 'texts' }
SFLibreOfficeConventions >> signsInAddresses [

	^ '-_~'
]

{ #category : 'computing' }
SFLibreOfficeConventions >> standardizeByZero [

	^ SFError divisionByZero signal
]

{ #category : 'computing' }
SFLibreOfficeConventions >> sum: aNumber and: anotherNumber isLast: isLast [
	"A sum that is almost zero is zero everywhere in a formula."

	| sum |
	sum := aNumber + anotherNumber.
	^ (aNumber ~= 0.0 and: [ anotherNumber ~= 0.0 and: [ self isNumber: aNumber near: anotherNumber negated ] ])
		  ifTrue: [ 0.0 ]
		  ifFalse: [ sum ]
]

{ #category : 'computing' }
SFLibreOfficeConventions >> sumOf: numbers [
	"The sum, with the digits that each addition loses kept apart until the end."

	| sum lost |
	sum := lost := 0.0.
	numbers do: [ :each |
			| next |
			next := sum + each.
			lost := lost + (sum abs >= each abs
				         ifTrue: [ sum - next + each ]
				         ifFalse: [ each - next + sum ]).
			sum := next ].
	^ sum isFinite
		  ifTrue: [ sum + lost ]
		  ifFalse: [ sum ]
]

{ #category : 'texts' }
SFLibreOfficeConventions >> syntax [

	^ SFSyntax calc
]

{ #category : 'computing' }
SFLibreOfficeConventions >> takesFirstCellOfArea [

	^ false
]

{ #category : 'numbers' }
SFLibreOfficeConventions >> takesMultiplesOfOtherSign [

	^ true
]

{ #category : 'converting' }
SFLibreOfficeConventions >> textArgumentIsZero [

	^ true
]

{ #category : 'texts' }
SFLibreOfficeConventions >> textFromError: anError [

	^ anError signal
]

{ #category : 'comparing' }
SFLibreOfficeConventions >> typeInLookupOf: aValue [

	| type |
	type := aValue sfType.
	^ type == #logical
		ifTrue: [ #number ]
		ifFalse: [ type ]
]

{ #category : 'computing' }
SFLibreOfficeConventions >> valueOfMissingElse [
	"An empty value, which does not count in MEDIAN and the like."

	^ nil
]

{ #category : 'dates' }
SFLibreOfficeConventions >> weekTypeFrom: anInteger [
	"150 is the week of ISO 8601 in old files."

	^ anInteger = 150
		  ifTrue: [ 21 ]
		  ifFalse: [ anInteger ]
]

{ #category : 'dates' }
SFLibreOfficeConventions >> weekendFromSunday: anArray [

	| days |
	anArray ifNil: [ ^ super weekendFromSunday: nil ].
	days := OrderedCollection new.
	anArray valuesDo: [ :each |
			each sfType == #number ifFalse: [ SFError value signal ].
			days add: each ~= 0 ].
	days size = 7 ifFalse: [ SFError value signal ].
	^ days allButFirst asArray copyWith: days first
]

{ #category : 'dates' }
SFLibreOfficeConventions >> yearFrom: anInteger [
	"A year of one or two digits is between 1930 and 2029. The Gregorian calendar starts in 1582."

	(anInteger between: 0 and: 29) ifTrue: [ ^ anInteger + 2000 ].
	(anInteger between: 30 and: 99) ifTrue: [ ^ anInteger + 1900 ].
	(anInteger between: 1583 and: 9999) ifFalse: [ SFError value signal ].
	^ anInteger
]

{ #category : 'computing' }
SFLibreOfficeConventions >> zeroToTheZero [

	^ 1.0
]
