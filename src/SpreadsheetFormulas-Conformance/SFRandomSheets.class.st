"
I make two random sheets that refer to each other. The cells have numbers, texts, logical values, errors and formulas, and many are empty. Each cell has a rank, and a formula refers only to cells of a lower rank: so there is no circle, and the order of the computation is not the order of the cells.

A formula grows from templates such as `ROUND(%n,%i)`. The letter after the percent sign says what goes there:

- `%n` a number, `%t` a text, `%l` a logical value, `%v` one of them;
- `%i` a small integer, `%d` the number of a day, `%k` a criterion;
- `%c` a cell, `%r` an area, `%1` the last area again.

A capital letter, such as `%N`, refers to no empty cell. It stands where a function can answer the empty cell itself: LibreOffice then has an empty value in the cell of the formula, and this library has 0, as Excel.

```smalltalk
(SFRandomSheets seed: 7) workbook
```
"
Class {
	#name : 'SFRandomSheets',
	#superclass : 'Object',
	#instVars : [
		'dice',
		'names',
		'ranks',
		'contents',
		'lastRange',
		'isAvoidingEmptyCells'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'templates' }
SFRandomSheets class >> constants [
	"What a cell has that has no formula."

	^ #( 0 1 2 3 5 7 -4 12 100 2.5 0.1 -0.75 1234.5678 45351 1.0e10 'a' 'b' 'abc' 'Ab c' ' x ' '12' '3.5' 'Lyon' true false '=NA()'
	     '=1/0' )
]

{ #category : 'templates' }
SFRandomSheets class >> criteria [

	^ #( '">2"' '"<=5"' '"a*"' '"?b*"' '"<>b"' '"b"' 'TRUE' '""' '"<>"' '3' '"=12"' )
]

{ #category : 'templates' }
SFRandomSheets class >> logicalTemplates [

	^ #( '%n>%n' '%n<=%n' '%v=%v' '%v<>%v' '%v<%v' '%v>=%v' 'AND(%l,%l)' 'OR(%l,%l)' 'XOR(%l,%l)' 'NOT(%l)' 'AND(%r)' 'ISNUMBER(%c)'
	     'ISTEXT(%c)' 'ISBLANK(%c)' 'ISERROR(%c)' 'ISERR(%c)' 'ISNA(%c)' 'EXACT(%t,%t)' 'ISEVEN(%i)' )
]

{ #category : 'templates' }
SFRandomSheets class >> numberTemplates [

	^ #( '%n+%n' '%n-%n' '%n*%n' '%n/%n' '-%n' '%n%' '(%n+%n)*%n' '%n^2' 'SUM(%r)' 'SUM(%r)' 'SUM(%r,%n)' 'AVERAGE(%r)' 'MIN(%r)'
	     'MAX(%r)' 'COUNT(%r)' 'COUNTA(%r)' 'COUNTBLANK(%r)' 'PRODUCT(%r)' 'MEDIAN(%r)' 'STDEV(%r)' 'VAR(%r)' 'LARGE(%r,%i)'
	     'SMALL(%r,%i)' 'SUMSQ(%r)' 'SUBTOTAL(9,%r)' 'ROUND(%n,%i)' 'ROUNDUP(%n,1)' 'ROUNDDOWN(%n,-1)' 'TRUNC(%n,1)' 'INT(%n)'
	     'ABS(%n)' 'MOD(%n,%i)' 'SIGN(%n)' 'SQRT(ABS(%n))' 'EVEN(%n)' 'ODD(%n)' 'POWER(%n,2)' 'EXP(%i)' 'LN(ABS(%n)+1)'
	     'SIN(%i)' 'GCD(%i,%i)' 'IF(%l,%N,%N)' 'IF(%l,%N)' 'IFERROR(%N,%N)' 'IFNA(%N,%N)' 'CHOOSE(%i,%N,%N,%N)' 'LEN(%t)' 'COUNTIF(%r,%k)'
	     'SUMIF(%r,%k)' 'SUMIF(%r,%k,%1)' 'AVERAGEIF(%r,%k)' 'SUMIFS(%r,%1,%k)' 'COUNTIFS(%r,%k,%1,%k)' 'SUMPRODUCT(%r)'
	     'SUMPRODUCT(%r,%1)' 'SUMPRODUCT((%r>%i)*1)' 'INDEX(%R,1,1)' 'INDEX(%R,%i,%i)' 'MATCH(%v,%r,0)' 'VLOOKUP(%v,%R,1,FALSE)'
	     'FIND("a",%t)' 'SEARCH("B",%t)' 'VALUE(%t)' 'YEAR(%d)' 'MONTH(%d)' 'DAY(%d)' 'WEEKDAY(%d)' 'DATE(2000+%i,%i,%i)*1'
	     'RANK(%n,%r)' 'ROUND(PMT(%i%,%i,%n),6)' 'N(%c)' 'ROW(%c)' 'COLUMN(%c)' 'ROWS(%r)' )
]

{ #category : 'instance creation' }
SFRandomSheets class >> seed: anInteger [

	^ self new setSeed: anInteger
]

{ #category : 'templates' }
SFRandomSheets class >> textTemplates [

	^ #( '%t&%t' '%t&%n' '%v&%v' 'LEFT(%t,%i)' 'RIGHT(%t,%i)' 'MID(%t,%i,%i)' 'UPPER(%t)' 'LOWER(%t)' 'PROPER(%t)' 'TRIM(%t)'
	     'REPT(%t,%i)' 'SUBSTITUTE(%t,"a","b")' 'REPLACE(%t,%i,%i,"x")' 'TEXT(%n,"0.00")' 'TEXT(%n,"#,##0")' 'T(%c)' 'TEXTJOIN("-",TRUE,%r)'
	     'CONCAT(%r)' 'IF(%l,%T,%T)' 'IFERROR(%T,%T)' )
]

{ #category : 'private' }
SFRandomSheets >> addressOf: aPlace from: anotherPlace [

	^ aPlace first = anotherPlace first
		  ifTrue: [ self localAddressOf: aPlace ]
		  ifFalse: [ String streamContents: [ :stream | stream << (names at: aPlace first) << '!' << (self localAddressOf: aPlace) ] ]
]

{ #category : 'private' }
SFRandomSheets >> areaFor: aPlace [
	"An area whose cells all have a lower rank."

	| places |
	places := self lowerPlacesThan: aPlace.
	places isEmpty ifTrue: [ ^ 'INDEX(1,1)' ].
	10 timesRepeat: [
			| first last |
			first := dice pick: places.
			last := {
				        first first.
				        (first second + (dice next: 4) - 1 min: self rows).
				        (first third + (dice next: 3) - 1 min: self columns) }.
			(self isFrom: first to: last below: aPlace) ifTrue: [ ^ self areaFrom: first to: last for: aPlace ] ].
	places := { (dice pick: places) }.
	^ self areaFrom: places first to: places first for: aPlace
]

{ #category : 'private' }
SFRandomSheets >> areaFrom: first to: last for: aPlace [

	^ String streamContents: [ :stream | stream << (self addressOf: first from: aPlace) << ':' << (self localAddressOf: last) ]
]

{ #category : 'private' }
SFRandomSheets >> cellFor: aPlace [
	"A cell of a lower rank. When all of them are empty, and must not be, it is a number."

	| places |
	places := self lowerPlacesThan: aPlace.
	places isEmpty ifTrue: [ ^ '1' ].
	^ self addressOf: (dice pick: places) from: aPlace
]

{ #category : 'accessing' }
SFRandomSheets >> columns [

	^ 6
]

{ #category : 'accessing' }
SFRandomSheets >> contentAt: aPlace [

	^ contents at: aPlace
]

{ #category : 'accessing' }
SFRandomSheets >> conventions [
	"The same that the file for LibreOffice asks for."

	^ SFConventions libreOffice
		  usesRegularExpressions: false;
		  usesWildcards: true;
		  yourself
]

{ #category : 'editing' }
SFRandomSheets >> editIn: aWorkbook [
	"Change one cell, here and in the workbook. Now and then the formula may refer to any cell, and so make a circle."

	| place |
	place := dice pick: self places.
	(dice next: 10) = 1 ifTrue: [ ranks at: place put: ranks size + 1 ].
	contents at: place put: (self newContentAt: place).
	self put: (contents at: place) at: place into: aWorkbook.
	^ place
]

{ #category : 'accessing' }
SFRandomSheets >> expectedWorkbook [
	"A new workbook that has the right values."

	^ self workbook
]

{ #category : 'private' }
SFRandomSheets >> fill: aTemplate at: aPlace depth: depth [

	| source |
	source := aTemplate readStream.
	^ String streamContents: [ :stream |
			  [ source atEnd ] whileFalse: [
					  | character |
					  character := source next.
					  (character == $% and: [ source atEnd not and: [ source peek isAlphaNumeric ] ])
						  ifTrue: [ stream << (self write: source next at: aPlace depth: depth + 1) ]
						  ifFalse: [ stream nextPut: character ] ] ]
]

{ #category : 'private' }
SFRandomSheets >> isFrom: first to: last below: aPlace [

	^ (first second to: last second) allSatisfy: [ :row |
			  (first third to: last third) allSatisfy: [ :column |
					  | place |
					  place := {
						           first first.
						           row.
						           column }.
					  (ranks at: place) < (ranks at: aPlace) and: [ isAvoidingEmptyCells not or: [ (contents at: place) isNotNil ] ] ] ]
]

{ #category : 'private' }
SFRandomSheets >> leaf: aLetter at: aPlace [

	(dice next: 10) <= 7 ifTrue: [ ^ self cellFor: aPlace ].
	aLetter == $n ifTrue: [ ^ dice pick: #( '0' '1' '2' '10' '0.5' '1.25' '3E2' ) ].
	aLetter == $t ifTrue: [ ^ dice pick: #( '""' '"a"' '"abc"' '"B c"' '"7"' ) ].
	^ dice pick: #( 'TRUE' 'FALSE' )
]

{ #category : 'private' }
SFRandomSheets >> localAddressOf: aPlace [

	^ (dice pick: #( '' '' '$' )) , (SFAddress lettersOf: aPlace third) , (dice pick: #( '' '' '$' )) , aPlace second printString
]

{ #category : 'private' }
SFRandomSheets >> lowerPlacesThan: aPlace [
	"The cells that a formula in this place can refer to."

	| rank |
	rank := ranks at: aPlace.
	^ self places select: [ :each | (ranks at: each) < rank and: [ isAvoidingEmptyCells not or: [ (contents at: each) isNotNil ] ] ]
]

{ #category : 'accessing' }
SFRandomSheets >> nameOf: aPlace [
	"The address of a cell, with its sheet."

	^ String streamContents: [ :stream |
			  stream << (names at: aPlace first) << '!' << (SFAddress lettersOf: aPlace third).
			  stream print: aPlace second ]
]

{ #category : 'accessing' }
SFRandomSheets >> names [
	"The names of the two sheets."

	^ names
]

{ #category : 'private' }
SFRandomSheets >> newContentAt: aPlace [
	"The cells of the lowest ranks have no other cell to refer to, and so no formula."

	| kind |
	kind := dice next: 100.
	kind <= 15 ifTrue: [ ^ nil ].
	(kind <= 50 or: [ (ranks at: aPlace) <= 5 ]) ifTrue: [ ^ dice pick: self class constants ].
	^ '=' , (self write: (dice pick: #( $n $n $n $t $l )) at: aPlace depth: 1)
]

{ #category : 'accessing' }
SFRandomSheets >> places [
	"The sheet, the row and the column of each cell."

	^ Array streamContents: [ :stream |
			  1 to: 2 do: [ :sheet |
					  1 to: self rows do: [ :row |
							  1 to: self columns do: [ :column |
									  stream nextPut: {
											  sheet.
											  row.
											  column } ] ] ] ]
]

{ #category : 'accessing' }
SFRandomSheets >> put: aContent at: aPlace into: aWorkbook [

	(aWorkbook sheetNamed: (names at: aPlace first)) row: aPlace second column: aPlace third put: aContent
]

{ #category : 'accessing' }
SFRandomSheets >> rows [

	^ 8
]

{ #category : 'initialization' }
SFRandomSheets >> setSeed: anInteger [

	| sheetName order |
	dice := SFDice seed: anInteger.
	isAvoidingEmptyCells := false.
	sheetName := 'S' , anInteger printString.
	names := {
		         sheetName.
		         (sheetName , 'b') }.
	contents := Dictionary new.
	ranks := Dictionary new.
	order := dice shuffled: self places.
	order doWithIndex: [ :place :rank | ranks at: place put: rank ].
	order do: [ :place | contents at: place put: (self newContentAt: place) ]
]

{ #category : 'accessing' }
SFRandomSheets >> valueAt: aPlace in: aWorkbook [

	^ (aWorkbook sheetNamed: (names at: aPlace first)) valueAtRow: aPlace second column: aPlace third
]

{ #category : 'accessing' }
SFRandomSheets >> workbook [
	"A new workbook with my cells, which has computed nothing."

	| workbook |
	workbook := SFWorkbook new.
	workbook conventions: self conventions.
	names do: [ :each | workbook addSheet: each ].
	contents keysAndValuesDo: [ :place :content | self put: content at: place into: workbook ].
	^ workbook
]

{ #category : 'private' }
SFRandomSheets >> write: aLetter at: aPlace depth: depth [
	"The text of a part of a formula."

	aLetter isUppercase ifTrue: [
			isAvoidingEmptyCells := true.
			^ [ self write: aLetter asLowercase at: aPlace depth: depth ] ensure: [ isAvoidingEmptyCells := false ] ].
	aLetter == $c ifTrue: [ ^ self cellFor: aPlace ].
	aLetter == $r ifTrue: [ ^ lastRange := self areaFor: aPlace ].
	aLetter == $1 ifTrue: [ ^ lastRange ].
	aLetter == $i ifTrue: [ ^ (dice next: 6) printString ].
	aLetter == $d ifTrue: [ ^ (40000 + (dice next: 6000)) printString ].
	aLetter == $k ifTrue: [ ^ dice pick: self class criteria ].
	aLetter == $v ifTrue: [ ^ self write: (dice pick: 'ntlc') at: aPlace depth: depth ].
	(depth > 3 or: [ depth > 1 and: [ (dice next: 10) <= 6 ] ]) ifTrue: [ ^ self leaf: aLetter at: aPlace ].
	isAvoidingEmptyCells := false.
	^ self
		  fill: (dice pick: (aLetter == $n
					    ifTrue: [ self class numberTemplates ]
					    ifFalse: [
							    aLetter == $t
								    ifTrue: [ self class textTemplates ]
								    ifFalse: [ self class logicalTemplates ] ]))
		  at: aPlace
		  depth: depth
]
