"
I read formulas whose references have the form `R1C1` or `R[-1]C[2]`.
"
Class {
	#name : 'SFR1C1Parser',
	#superclass : 'SFExcelParser',
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'references' }
SFR1C1Parser >> addressWith: row and: column [

	^ SFAddress
		  row: row key
		  isRelative: row value
		  column: column key
		  isRelative: column value
]

{ #category : 'references' }
SFR1C1Parser >> areaOn: aPrefix [

	^ self try: [
			  self corner ifNotNil: [ :first |
					  | second |
					  second := self try: [
							            (self skip: $:)
								            ifTrue: [ self corner ifNotNil: [ :other | other key = first key ifTrue: [ other ] ] ]
								            ifFalse: [ nil ] ].
					  self
						  areaOn: aPrefix
						  extent: first key
						  from: first value
						  to: (second ifNotNil: [ second value ]) ] ]
]

{ #category : 'references' }
SFR1C1Parser >> areaOn: aPrefix extent: aSymbol from: first to: last [

	aSymbol == #columns ifTrue: [ ^ SFAreaNode columns: first to: (last ifNil: [ first ]) sheets: aPrefix ].
	aSymbol == #rows ifTrue: [ ^ SFAreaNode rows: first to: (last ifNil: [ first ]) sheets: aPrefix ].
	^ SFAreaNode
		  sheets: aPrefix
		  first: first
		  last: last
		  extent: #cells
]

{ #category : 'references' }
SFR1C1Parser >> coordinate [
	"Read the 3 of `R3`, or the [-1] of `R[-1]`. Answer an association from the number to whether it is relative."

	| digits |
	^ (self try: [
			   (self skip: $[)
				   ifTrue: [
						   | isNegative |
						   isNegative := self skip: $-.
						   digits := self digits.
						   (digits isEmpty not and: [ self skip: $] ])
							   ifTrue: [
									   (isNegative
										    ifTrue: [ digits asInteger negated ]
										    ifFalse: [ digits asInteger ]) -> true ]
							   ifFalse: [ nil ] ]
				   ifFalse: [ nil ] ]) ifNil: [
			  digits := self digits.
			  digits isEmpty
				  ifTrue: [ 0 -> true ]
				  ifFalse: [ digits asInteger -> false ] ]
]

{ #category : 'references' }
SFR1C1Parser >> corner [
	"Read `R1C1`, or the row `R1`, or the column `C1`. Answer an association from the extent to the address, or nil."

	^ self try: [
			  | row column |
			  row := (self skipLetter: $R) ifTrue: [ self coordinate ].
			  column := (self skipLetter: $C) ifTrue: [ self coordinate ].
			  ((row isNil and: [ column isNil ]) or: [
				   self peek isNotNil and: [ (self isWordCharacter: self peek) or: [ '([!' includes: self peek ] ] ])
				  ifTrue: [ nil ]
				  ifFalse: [
						  (column isNil
							   ifTrue: [ #rows ]
							   ifFalse: [
									   row isNil
										   ifTrue: [ #columns ]
										   ifFalse: [ #cells ] ]) -> (self addressWith: (row ifNil: [ 1 -> false ]) and: (column ifNil: [ 1 -> false ])) ] ]
]

{ #category : 'references' }
SFR1C1Parser >> skipLetter: aCharacter [

	^ (self skip: aCharacter) or: [ self skip: aCharacter asLowercase ]
]
