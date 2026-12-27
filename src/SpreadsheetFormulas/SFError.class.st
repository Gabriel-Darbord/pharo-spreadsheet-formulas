"
I am an error value of a spreadsheet, such as `#DIV/0!`. I am a value like the others: a cell can hold me, and most functions answer me when they receive me.

	SFError divisionByZero code. ""'#DIV/0!'""
	SFError fromString: '#N/A'

My `detail` tells a person what happened. It takes no part in comparisons.

	(SFFormula fromString: '=NOFUNCTION(1)') value detail

My `number` is what the function ERROR.TYPE answers.
"
Class {
	#name : 'SFError',
	#superclass : 'SFValue',
	#instVars : [
		'code',
		'number',
		'detail'
	],
	#classVars : [
		'Known'
	],
	#category : 'SpreadsheetFormulas-Values',
	#package : 'SpreadsheetFormulas',
	#tag : 'Values'
}

{ #category : 'instance creation' }
SFError class >> calculation [

	^ self fromString: '#CALC!'
]

{ #category : 'instance creation' }
SFError class >> circular [
	"The value of a cell that needs itself. Excel has no such error: it warns, and shows zero."

	^ self fromString: '#CIRCULAR!'
]

{ #category : 'instance creation' }
SFError class >> divisionByZero [

	^ self fromString: '#DIV/0!'
]

{ #category : 'instance creation' }
SFError class >> fromString: aString [

	^ self known at: aString
]

{ #category : 'accessing' }
SFError class >> known [
	"The errors by their code. The numbers are those of ERROR.TYPE."

	^ Known ifNil: [
			  Known := Dictionary new.
			  #( '#NULL!' 1 '#DIV/0!' 2 '#VALUE!' 3 '#REF!' 4 '#NAME?' 5 '#NUM!' 6 '#N/A' 7 '#GETTING_DATA' 8 '#SPILL!' 9 '#CONNECT!'
			     10 '#BLOCKED!' 11 '#UNKNOWN!' 12 '#FIELD!' 13 '#CALC!' 14 ) pairsDo: [ :code :number |
				  Known at: code put: (self new setCode: code number: number) ].
			  Known at: '#CIRCULAR!' put: (self new setCode: '#CIRCULAR!' number: nil).
			  Known ]
]

{ #category : 'instance creation' }
SFError class >> notAvailable [

	^ self fromString: '#N/A'
]

{ #category : 'instance creation' }
SFError class >> null [

	^ self fromString: '#NULL!'
]

{ #category : 'instance creation' }
SFError class >> number [

	^ self fromString: '#NUM!'
]

{ #category : 'instance creation' }
SFError class >> reference [

	^ self fromString: '#REF!'
]

{ #category : 'instance creation' }
SFError class >> spill [

	^ self fromString: '#SPILL!'
]

{ #category : 'instance creation' }
SFError class >> unknownName [

	^ self fromString: '#NAME?'
]

{ #category : 'evaluating' }
SFError class >> value [

	^ self fromString: '#VALUE!'
]

{ #category : 'comparing' }
SFError >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ code = anObject code
]

{ #category : 'accessing' }
SFError >> code [

	^ code
]

{ #category : 'accessing' }
SFError >> description [

	^ self detail ifEmpty: [ code ] ifNotEmpty: [ String streamContents: [ :stream | stream << code << ': ' << detail ] ]
]

{ #category : 'accessing' }
SFError >> detail [
	"What happened, for a person to read, or an empty text."

	^ detail ifNil: [ '' ]
]

{ #category : 'comparing' }
SFError >> hash [

	^ code hash
]

{ #category : 'accessing' }
SFError >> libreOfficeNumber [
	"The number that ERRORTYPE of LibreOffice gives."

	| index |
	index := #( '#NULL!' '#DIV/0!' '#VALUE!' '#REF!' '#NAME?' '#NUM!' '#N/A' '#CIRCULAR!' ) indexOf: self code.
	^ #( 502 521 532 519 524 525 503 32767 522 ) at: index + 1
]

{ #category : 'accessing' }
SFError >> number [

	^ number
]

{ #category : 'printing' }
SFError >> printOn: aStream [

	aStream nextPutAll: code
]

{ #category : 'initialization' }
SFError >> setCode: aString number: anInteger [

	code := aString.
	number := anInteger
]

{ #category : 'initialization' }
SFError >> setDetail: aString [

	detail := aString
]

{ #category : 'converting' }
SFError >> sfLogicalIn: anEvaluation [

	^ self signal
]

{ #category : 'converting' }
SFError >> sfNumberIn: anEvaluation [

	^ self signal
]

{ #category : 'converting' }
SFError >> sfTextIn: anEvaluation [

	^ self signal
]

{ #category : 'converting' }
SFError >> sfType [

	^ #error
]

{ #category : 'signaling' }
SFError >> signal [
	"Stop the function that is computed. It answers me."

	^ SFFailure new
		  spreadsheetError: self;
		  signal: self description
]

{ #category : 'signaling' }
SFError >> signal: aString [

	^ (self withDetail: aString) signal
]

{ #category : 'copying' }
SFError >> withDetail: aString [
	"The same error, which says what happened."

	^ self copy setDetail: aString
]
