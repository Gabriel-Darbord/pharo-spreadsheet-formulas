"
I hold the functions that find a value in cells, or make a reference.

	SFLibrary default at: 'XLOOKUP'
"
Class {
	#name : 'SFLookupFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFLookupFunctions class >> category [

	^ 'Lookup and references'
]

{ #category : 'functions' }
SFLookupFunctions >> address: row column: column kind: kind isA1: isA1 sheet: sheet [
	"The text of an address. The kind is 1 for $A$1, 2 for A$1, 3 for $A1 and 4 for A1."

	<formula: 'ADDRESS(row:integer, column:integer, kind:integer?=1, isA1:logical?=TRUE, sheet:text?)'>
	| isRowFixed isColumnFixed address |
	((kind between: 1 and: 4) and: [ SFAddress isValidRow: row column: column ]) ifFalse: [ self failValue ].
	isRowFixed := kind <= 2.
	isColumnFixed := kind odd.
	address := isA1
		           ifTrue: [
				           (isColumnFixed
					            ifTrue: [ '$' ]
					            ifFalse: [ '' ]) , (SFAddress lettersOf: column) , (isRowFixed
					            ifTrue: [ '$' ]
					            ifFalse: [ '' ]) , row printString ]
		           ifFalse: [
				           String streamContents: [ :stream |
					           stream << 'R' << (self indexText: row isFixed: isRowFixed) << 'C'
					           << (self indexText: column isFixed: isColumnFixed) ] ].
	sheet ifNil: [ ^ address ].
	^ (isA1
		   ifTrue: [ self conventions sheetPrefixFor: sheet ]
		   ifFalse: [ SFSyntax excel textOfSheets: (SFSheetPrefix named: sheet) ]) , address
]

{ #category : 'functions' }
SFLookupFunctions >> areas: reference [
	"How many areas a reference has."

	<formula: 'AREAS(reference:reference)'>
	^ reference areas size
]

{ #category : 'functions' }
SFLookupFunctions >> choose: index from: values [
	"One of the values, by its place. Only this value is computed."

	<formula: 'CHOOSE(index:operand, values:lazy...) -> array'>
	^ index sfType == #array
		  ifTrue: [
				  | operands |
				  operands := values collect: [ :each | each operand ].
				  SFArray rows: index rows columns: index columns collect: [ :row :column |
						  self protected: [
							  ((self valueAt: (index atRow: row column: column) in: operands) sfAtRow: row column: column) sfScalarIn: evaluation ] ] ]
		  ifFalse: [ (self valueAt: index in: values) value ]
]

{ #category : 'references' }
SFLookupFunctions >> columnOf: reference [
	"The number of the column. Of several columns an array of all numbers. Without an argument, the column of the formula."

	<formula: 'COLUMN(reference:reference?) -> array'>
	| first count |
	reference
		ifNil: [
				first := evaluation column.
				count := evaluation filledArea x ]
		ifNotNil: [
				| area |
				area := self singleAreaOf: reference.
				first := area left.
				count := area columns ].
	^ count = 1
		  ifTrue: [ first ]
		  ifFalse: [ SFArray rows: 1 columns: count collect: [ :row :column | (first + column - 1) asFloat ] ]
]

{ #category : 'functions' }
SFLookupFunctions >> columns: array [
	"How many columns an area or an array has."

	<formula: 'COLUMNS(array:raw)'>
	^ self sizeOf: array as: #columns
]

{ #category : 'functions' }
SFLookupFunctions >> find: value in: vector result: result [
	"Search a sorted row or column, and give the value at the same place of the result. In a table, search the longer side, and give the value of its last row or column."

	<formula: 'LOOKUP(value:value, vector:matrix, result:matrix?)'>
	| isDown searched answers index |
	isDown := vector columns <= vector rows.
	searched := isDown
		            ifTrue: [
				            vector
					            firstRow: 1
					            column: 1
					            rows: vector rows
					            columns: 1 ]
		            ifFalse: [
				            vector
					            firstRow: 1
					            column: 1
					            rows: 1
					            columns: vector columns ].
	answers := result ifNil: [
			           isDown
				           ifTrue: [
						           vector
							           firstRow: 1
							           column: vector columns
							           rows: vector rows
							           columns: 1 ]
				           ifFalse: [
						           vector
							           firstRow: vector rows
							           column: 1
							           rows: 1
							           columns: vector columns ] ].
	index := self indexOf: value in: searched sorted: true.
	answers isVector ifFalse: [ self failNotAvailable ].
	^ (answers sfType == #array and: [ index > answers size ])
		  ifTrue: [ SFError notAvailable ]
		  ifFalse: [ answers at: index ]
]

{ #category : 'functions' }
SFLookupFunctions >> find: value in: vector result: result otherwise: otherwise match: matchMode search: searchMode [
	"Search a row or a column, and give the row or the column of the result at the same place. The other numbers are those of XMATCH."

	<formula: 'XLOOKUP(value:any, vector:matrix, result:matrix, otherwise:lazy?, match:integer?=0, search:integer?=1) -> array'>
	| index isDown |
	value sfType == #error ifTrue: [ value signal ].
	vector isVector ifFalse: [ self failValue ].
	isDown := vector columns = 1 and: [ vector rows > 1 or: [ result rows = 1 ] ].
	(isDown
		 ifTrue: [ result rows = vector rows ]
		 ifFalse: [ result columns = vector columns ]) ifFalse: [ self failValue ].
	index := self
		         indexOf: value
		         in: vector
		         match: matchMode
		         search: searchMode.
	index = 0 ifTrue: [
			(otherwise isNil or: [ otherwise isMissing ]) ifTrue: [ self failNotAvailable ].
			^ otherwise value ].
	^ self singleOrAll: (isDown
			   ifTrue: [
					   result
						   firstRow: index
						   column: 1
						   rows: 1
						   columns: result columns ]
			   ifFalse: [
					   result
						   firstRow: 1
						   column: index
						   rows: result rows
						   columns: 1 ])
]

{ #category : 'functions' }
SFLookupFunctions >> find: value inColumnOf: table index: index sorted: isSorted [
	"Search the first column of a table, and give the value of another column in the same row."

	<formula: 'VLOOKUP(value:value, table:matrix, index:integer, isSorted:logical=TRUE)'>
	index < 1 ifTrue: [ self failValue ].
	index > table columns ifTrue: [ self failReference ].
	^ table
		  atRow: (self
				   indexOf: value
				   in: (table
						    firstRow: 1
						    column: 1
						    rows: table rows
						    columns: 1)
				   sorted: isSorted)
		  column: index
]

{ #category : 'functions' }
SFLookupFunctions >> find: value inRowOf: table index: index sorted: isSorted [
	"Search the first row of a table, and give the value of another row in the same column."

	<formula: 'HLOOKUP(value:value, table:matrix, index:integer, isSorted:logical=TRUE)'>
	index < 1 ifTrue: [ self failValue ].
	index > table rows ifTrue: [ self failReference ].
	^ table atRow: index column: (self
			   indexOf: value
			   in: (table
					    firstRow: 1
					    column: 1
					    rows: 1
					    columns: table columns)
			   sorted: isSorted)
]

{ #category : 'functions' }
SFLookupFunctions >> formulaIn: reference [
	"The text of the formula in a cell, #N/A when it has none."

	<formula: 'FORMULATEXT(reference:reference)'>
	| area formula |
	area := self singleAreaOf: reference.
	formula := area sheet formulaAtRow: area top column: area left.
	^ formula ifNil: [ self failNotAvailable ] ifNotNil: [ formula textIn: SFSyntax excel ]
]

{ #category : 'functions' }
SFLookupFunctions >> indexFrom: aValue [

	(aValue isNil or: [ aValue == SFArgument missing ]) ifTrue: [ ^ 0 ].
	^ (aValue sfNumberIn: evaluation) truncated
]

{ #category : 'functions' }
SFLookupFunctions >> indexOf: aValue in: aMatrix match: matchMode search: searchMode [
	"The place for XMATCH and XLOOKUP, or 0."

	| vector size start stop step |
	((matchMode between: -1 and: 3) and: [ #( 1 -1 2 -2 ) includes: searchMode ]) ifFalse: [ self failValue ].
	vector := SFVector on: aMatrix conventions: self conventions.
	size := vector size.
	searchMode abs = 2 ifTrue: [
			^ self
				  indexOf: aValue
				  inSorted: vector
				  match: matchMode
				  goesUp: searchMode = 2 ].
	start := searchMode = 1
		         ifTrue: [ 1 ]
		         ifFalse: [ size ].
	stop := searchMode = 1
		        ifTrue: [ size ]
		        ifFalse: [ 1 ].
	step := searchMode.
	(matchMode >= 2 and: [ aValue isString ]) ifTrue: [
			^ vector
				  indexMatching: (matchMode = 2
						   ifTrue: [ SFTextPattern wildcards: aValue ]
						   ifFalse: [ SFTextPattern regularExpression: aValue ])
				  from: start
				  to: stop
				  by: step ].
	matchMode abs = 1 ifTrue: [
			^ vector
				  indexNextTo: aValue
				  isLarger: matchMode = 1
				  from: start
				  to: stop
				  by: step ].
	^ vector
		  indexOf: aValue
		  from: start
		  to: stop
		  by: step
]

{ #category : 'functions' }
SFLookupFunctions >> indexOf: aValue in: aVector sorted: isSorted [
	"The place of a value, #N/A when there is none."

	| sought index vector |
	sought := self conventions valueSoughtFor: aValue.
	vector := SFVector on: aVector conventions: self conventions.
	index := isSorted
		         ifTrue: [ vector lastIndexUpTo: sought ]
		         ifFalse: [ vector indexFinding: sought ].
	index = 0 ifTrue: [ self failNotAvailable ].
	^ index
]

{ #category : 'functions' }
SFLookupFunctions >> indexOf: aValue inSorted: aVector match: matchMode goesUp: isUp [
	"Halve the values. Of the two neighbours, take the equal one, or the one on the side that is asked for. Wildcards have no order."

	| index isEqual isNeighbour |
	matchMode >= 2 ifTrue: [ self failValue ].
	index := isUp
		         ifTrue: [ aVector lastIndexUpTo: aValue ]
		         ifFalse: [ aVector lastIndexDownTo: aValue ].
	isEqual := index > 0 and: [ self conventions is: (aVector at: index) equalTo: aValue ].
	isEqual ifTrue: [
			^ isUp
				  ifTrue: [ aVector firstEqualBefore: index to: aValue ]
				  ifFalse: [ index ] ].
	matchMode abs = 1 ifFalse: [ ^ 0 ].
	isNeighbour := matchMode = -1 = isUp.
	isNeighbour ifTrue: [ ^ index ].
	^ index < aVector size
		  ifTrue: [ index + 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'functions' }
SFLookupFunctions >> indexText: index isFixed: aBoolean [

	^ aBoolean
		  ifTrue: [ index printString ]
		  ifFalse: [ String streamContents: [ :stream | stream << '[' << index printString << ']' ] ]
]

{ #category : 'references' }
SFLookupFunctions >> link: address text: text [
	"The text of a link, or its address when it has no text."

	<formula: 'HYPERLINK(address:text, text:lazy?)'>
	text ifNil: [ ^ address ].
	^ (text value sfScalarIn: evaluation) ifNil: [ 0.0 ]
]

{ #category : 'functions' }
SFLookupFunctions >> offset: reference rows: rows columns: columns height: height width: width [
	"The area that is some rows and columns away from another one. It may have another size."

	<formula: 'OFFSET(reference:reference, rows:integer, columns:integer, height:integer?, width:integer?) -> array'>
	| area top left rowCount columnCount |
	area := self singleAreaOf: reference.
	top := area top + rows.
	left := area left + columns.
	rowCount := height ifNil: [ area rows ].
	columnCount := width ifNil: [ area columns ].
	(rowCount = 0 or: [ columnCount = 0 ]) ifTrue: [ self failReference ].
	rowCount < 0 ifTrue: [
			top := top + rowCount + 1.
			rowCount := rowCount negated ].
	columnCount < 0 ifTrue: [
			left := left + columnCount + 1.
			columnCount := columnCount negated ].
	((SFAddress isValidRow: top column: left) and: [ SFAddress isValidRow: top + rowCount - 1 column: left + columnCount - 1 ])
		ifFalse: [ self failReference ].
	^ evaluation recordArea: (SFArea
			   sheet: area sheet
			   top: top
			   left: left
			   bottom: top + rowCount - 1
			   right: left + columnCount - 1)
]

{ #category : 'functions' }
SFLookupFunctions >> position: value in: vector kind: kind [
	"The place of a value: 0 for an equal one, 1 for the largest that is not larger in values that go up, -1 for the smallest that is not smaller in values that go down."

	<formula: 'MATCH(value:value, vector:matrix, kind:number=1)'>
	| index |
	vector isVector ifFalse: [ self conventions errorOfTableInMatch signal ].
	kind >= 0.0 ifTrue: [ ^ self indexOf: value in: vector sorted: kind > 0.0 ].
	index := (SFVector on: vector conventions: self conventions) lastIndexDownTo: (self conventions valueSoughtFor: value).
	index = 0 ifTrue: [ self failNotAvailable ].
	^ index
]

{ #category : 'functions' }
SFLookupFunctions >> position: value in: vector match: matchMode search: searchMode [
	"The place of a value. The match is 0 for an equal value, -1 for the next smaller, 1 for the next larger and 2 for wildcards. The search is 1 from the first, -1 from the last, 2 or -2 in sorted values."

	<formula: 'XMATCH(value:any, vector:matrix, match:integer?=0, search:integer?=1)'>
	| index |
	value sfType == #error ifTrue: [ value signal ].
	vector isVector ifFalse: [ self failValue ].
	index := self
		         indexOf: value
		         in: vector
		         match: matchMode
		         search: searchMode.
	index = 0 ifTrue: [ self failNotAvailable ].
	^ index
]

{ #category : 'private' }
SFLookupFunctions >> referenceFrom: aString in: aSyntax [
	"The reference, or nil when the text is none."

	| formula value |
	aString isEmpty ifTrue: [ ^ nil ].
	formula := [
		           SFFormula
			           fromString: aString
			           syntax: aSyntax
			           row: evaluation row
			           column: evaluation column ]
		           on: SFSyntaxError
		           do: [ ^ nil ].
	
	value := formula node valueIn: evaluation.
	^ value sfType == #reference
		  ifTrue: [ value ]
		  ifFalse: [ nil ]
]

{ #category : 'functions' }
SFLookupFunctions >> referenceFrom: text isA1: isA1 [
	"The cells that a text such as `Data!B3` names."

	<formula: 'INDIRECT(text:text, isA1:logical?=TRUE) -> array'>
	| syntaxes |
	syntaxes := isA1
		            ifTrue: [
				            {
					            self conventions syntax.
					            SFSyntax excel } ]
		            ifFalse: [ { SFSyntax excelR1C1 } ].
	syntaxes do: [ :syntax | (self referenceFrom: text in: syntax) ifNotNil: [ :found | ^ evaluation recordArea: found ] ].
	self failReference
]

{ #category : 'references' }
SFLookupFunctions >> rowOf: reference [
	"The number of the row. Of several rows an array of all numbers. Without an argument, the row of the formula."

	<formula: 'ROW(reference:reference?) -> array'>
	| first count |
	reference
		ifNil: [
				first := evaluation row.
				count := evaluation filledArea y ]
		ifNotNil: [
				| area |
				area := self singleAreaOf: reference.
				first := area top.
				count := area rows ].
	^ count = 1
		  ifTrue: [ first ]
		  ifFalse: [ SFArray rows: count columns: 1 collect: [ :row :column | (first + row - 1) asFloat ] ]
]

{ #category : 'functions' }
SFLookupFunctions >> rows: array [
	"How many rows an area or an array has."

	<formula: 'ROWS(array:raw)'>
	^ self sizeOf: array as: #rows
]

{ #category : 'functions' }
SFLookupFunctions >> singleAreaOf: aReference [

	aReference areas size = 1 ifFalse: [ self failReference ].
	^ aReference areas first
]

{ #category : 'functions' }
SFLookupFunctions >> singleOrAll: anArray [

	^ (anArray sfType == #array and: [ anArray size = 1 ])
		  ifTrue: [ anArray at: 1 ]
		  ifFalse: [ anArray ]
]

{ #category : 'functions' }
SFLookupFunctions >> sizeOf: aValue as: aSymbol [

	| type |
	type := aValue sfType.
	type == #error ifTrue: [ aValue signal ].
	type == #reference ifTrue: [ ^ (self singleAreaOf: aValue) perform: aSymbol ].
	^ type == #array
		  ifTrue: [ aValue perform: aSymbol ]
		  ifFalse: [ 1 ]
]

{ #category : 'functions' }
SFLookupFunctions >> valueAt: anIndex in: values [

	| place |
	place := (anIndex sfNumberIn: evaluation) truncated.
	^ values at: place ifAbsent: [ self failValue ]
]

{ #category : 'functions' }
SFLookupFunctions >> valueIn: array atIndexes: indexes [

	| source |
	source := array.
	array sfType == #reference ifTrue: [ source := array areas at: (self indexFrom: indexes third) ifAbsent: [ self failReference ] ].
	(#( #reference #array ) includes: source sfType) ifFalse: [ source := SFArray row: { source } ].
	^ self
		  valueIn: source
		  row: (self indexFrom: indexes first)
		  column: (indexes second ifNotNil: [ :column | self indexFrom: column ])
]

{ #category : 'functions' }
SFLookupFunctions >> valueIn: aMatrix row: rowIndex column: columnIndex [
	"With one index only, it is the place in a row or in a column."

	| row column |
	row := rowIndex.
	column := columnIndex ifNil: [ 0 ].
	(columnIndex isNil and: [ aMatrix rows = 1 ]) ifTrue: [
			column := row.
			row := 1 ].
	(row < 0 or: [ column < 0 ]) ifTrue: [ self failValue ].
	(row > aMatrix rows or: [ column > aMatrix columns ]) ifTrue: [ self failReference ].
	(columnIndex isNil and: [ aMatrix rows > 1 and: [ aMatrix columns > 1 and: [ row > 0 ] ] ]) ifTrue: [
		self conventions indexNeedsColumn ifTrue: [ self failReference ] ].
	^ self singleOrAll: (aMatrix
			   firstRow: (row max: 1)
			   column: (column max: 1)
			   rows: (row = 0
					    ifTrue: [ aMatrix rows ]
					    ifFalse: [ 1 ])
			   columns: (column = 0
					    ifTrue: [ aMatrix columns ]
					    ifFalse: [ 1 ]))
]

{ #category : 'functions' }
SFLookupFunctions >> valueIn: array row: row column: columnArgument area: area [
	"The value at a row and a column of an area or an array. With 0, all rows or all columns. A reference can have several areas."

	<formula: 'INDEX(array:raw, row:operand?, column:raw?, area:operand?=1) -> array'>
	| indexes |
	array sfType == #error ifTrue: [ array signal ].
	indexes := {
		           row.
		           (columnArgument ifNotNil: [ (columnArgument sfOperandIn: evaluation) ifNil: [ 0.0 ] ]).
		           area }.
	^ (indexes anySatisfy: [ :each | each sfType == #array ])
		  ifTrue: [
				  self mapAll: indexes do: [ :oneRow :oneColumn :oneArea |
						  (self valueIn: array atIndexes: {
								   oneRow.
								   oneColumn.
								   oneArea }) sfScalarIn: evaluation ] ]
		  ifFalse: [ self valueIn: array atIndexes: indexes ]
]
