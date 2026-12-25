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
