"
I keep the number and time formats where LibreOffice differs from Excel. For example, General keeps more digits.

```smalltalk
(SFLibreOfficeFormatSection fromString: 'General') textOf: 1.0e11 isNegative: false calendar: SFCalendar from1900. "" '100000000000' ""
```
"
Class {
	#name : 'SFLibreOfficeFormatSection',
	#superclass : 'SFNumberFormatSection',
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'writing' }
SFLibreOfficeFormatSection >> blankPlaces: field [

	^ String streamContents: [ :stream | field do: [ :token | token value = '?' ifTrue: [ stream nextPut: self digitSpace ] ] ]
]

{ #category : 'writing' }
SFLibreOfficeFormatSection >> digitSpace [
	"LibreOffice writes a figure space for an unused question mark."

	^ Character value: 16r2007
]

{ #category : 'writing' }
SFLibreOfficeFormatSection >> exponentSignPosition [
	"LibreOffice puts the sign immediately after the letter."

	^ 1
]

{ #category : 'writing' }
SFLibreOfficeFormatSection >> generalText: aNumber [

	^ (SFDecimal fromFloat: aNumber asFloat) generalString
]

{ #category : 'writing' }
SFLibreOfficeFormatSection >> textOfHalf: aString hours: anInteger [

	| text |
	text := super textOfHalf: aString hours: anInteger.
	^ aString size = 3
		  ifTrue: [ text asLowercase ]
		  ifFalse: [ text ]
]

{ #category : 'writing' }
SFLibreOfficeFormatSection >> zeroMantissa [

	^ '0'
]
