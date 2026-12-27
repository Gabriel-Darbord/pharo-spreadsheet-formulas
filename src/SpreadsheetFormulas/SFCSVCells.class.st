"
I am the cells of a CSV text. A field that reads as a number is a number, and a field that begins with `=` is a formula, as when Excel opens the file.

	SFCSVCells fromString: 'Lyon,12
	Paris,=B1*2'
"
Class {
	#name : 'SFCSVCells',
	#superclass : 'SFMemoryCells',
	#category : 'SpreadsheetFormulas-Sheets',
	#package : 'SpreadsheetFormulas',
	#tag : 'Sheets'
}

{ #category : 'instance creation' }
SFCSVCells class >> fromString: aString [

	^ self fromString: aString separator: $,
]

{ #category : 'instance creation' }
SFCSVCells class >> fromString: aString separator: aCharacter [

	^ self new
		  readFrom: aString readStream separator: aCharacter;
		  yourself
]

{ #category : 'reading' }
SFCSVCells >> contentFrom: aString isQuoted: aBoolean row: row column: column [

	aString isEmpty ifTrue: [ ^ nil ].
	(aString first == $= and: [ aString size > 1 ]) ifTrue: [
		^ SFFormula fromString: aString syntax: SFSyntax excel row: row column: column ].
	aBoolean ifTrue: [ ^ aString ].
	^ (self conventions numberFromText: aString) ifNil: [ (self conventions logicalFromText: aString) ifNil: [ aString ] ]
]

{ #category : 'reading' }
SFCSVCells >> conventions [
	"How I read numbers and dates."

	^ SFConventions excel
]

{ #category : 'reading' }
SFCSVCells >> fieldFrom: aStream separator: aCharacter [

	^ String streamContents: [ :field |
		  [ aStream atEnd or: [ aStream peek == aCharacter or: [ aStream peek == Character cr or: [ aStream peek == Character lf ] ] ] ]
			  whileFalse: [ field nextPut: aStream next ] ]
]

{ #category : 'reading' }
SFCSVCells >> quotedFieldFrom: aStream [
	"Two quotes stand for one."

	^ String streamContents: [ :field |
		  [ aStream atEnd ] whileFalse: [
				  | next |
				  next := aStream next.
				  (next == $" and: [ (aStream peekFor: $") not ]) ifTrue: [ ^ field contents ].
				  field nextPut: next ] ]
]

{ #category : 'reading' }
SFCSVCells >> readFrom: aStream separator: aCharacter [
	"Fields may be between double quotes, as RFC 4180 says. Then they are texts, unless they are formulas."

	| row column |
	row := 1.
	column := 1.
	[ aStream atEnd ] whileFalse: [
			| isQuoted field next |
			isQuoted := aStream peekFor: $".
			field := isQuoted
				         ifTrue: [ self quotedFieldFrom: aStream ]
				         ifFalse: [ self fieldFrom: aStream separator: aCharacter ].
			self row: row column: column put: (self contentFrom: field isQuoted: isQuoted row: row column: column).
			next := aStream next.
			next == aCharacter
				ifTrue: [ column := column + 1 ]
				ifFalse: [
						next == Character cr ifTrue: [ aStream peekFor: Character lf ].
						row := row + 1.
						column := 1 ] ]
]
