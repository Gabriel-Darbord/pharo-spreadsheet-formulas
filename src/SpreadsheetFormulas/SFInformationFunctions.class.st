"
I hold the functions that ask what a value or a cell is.

	SFLibrary default at: 'ISNUMBER'
"
Class {
	#name : 'SFInformationFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFInformationFunctions class >> category [

	^ 'Information'
]

{ #category : 'functions' }
SFInformationFunctions >> about: name [
	"Something about the program. Only the answers that do not depend on the machine are given: `recalc`, `numfile`, `release` and `system`."

	<formula: 'INFO(name:text)'>
	| key |
	key := name asLowercase.
	key = 'recalc' ifTrue: [ ^ 'Automatic' ].
	key = 'numfile' ifTrue: [ ^ evaluation workbook sheets size ].
	key = 'release' ifTrue: [ ^ 'SpreadsheetFormulas' ].
	key = 'system' ifTrue: [ ^ 'Pharo' ].
	self failValue: name printString , ' is not known here'
]

{ #category : 'functions' }
SFInformationFunctions >> about: name cell: reference [
	"Something about a cell: `address`, `col`, `row`, `contents`, `type`, `sheet`. What only a format can tell is no part of this library."

	<formula: 'CELL(name:text, reference:reference?)'>
	| key area row column value type |
	key := name asLowercase.
	area := reference ifNotNil: [ reference areas first ].
	row := area ifNil: [ evaluation row ] ifNotNil: [ area top ].
	column := area ifNil: [ evaluation column ] ifNotNil: [ area left ].
	key = 'row' ifTrue: [ ^ row ].
	key = 'col' ifTrue: [ ^ column ].
	key = 'sheet' ifTrue: [ ^ (area ifNil: [ evaluation sheet ] ifNotNil: [ area sheet ]) position ].
	key = 'address' ifTrue: [ ^ self addressOfRow: row column: column sheet: (area ifNotNil: [ area sheet ]) ].
	area ifNil: [ self failValue ].
	value := area sheet valueAtRow: row column: column.
	key = 'contents' ifTrue: [ ^ value ifNil: [ 0 ] ].
	key = 'type' ifTrue: [
			type := value sfType.
			^ type == #empty
				  ifTrue: [ 'b' ]
				  ifFalse: [
						  type == #text
							  ifTrue: [ 'l' ]
							  ifFalse: [ 'v' ] ] ].
	self failValue: name printString , ' is not known here'
]

{ #category : 'private' }
SFInformationFunctions >> addressOfRow: row column: column sheet: aSheet [

	| address |
	address := String streamContents: [ :stream | stream << '$' << (SFAddress lettersOf: column) << '$' << row printString ].
	^ (aSheet isNil or: [ aSheet == evaluation sheet ])
		  ifTrue: [ address ]
		  ifFalse: [ self conventions sheetPrefixFor: aSheet name , address ]
]

{ #category : 'functions' }
SFInformationFunctions >> errorType: value [
	"The number of an error: 1 for #NULL!, 2 for #DIV/0!, 3 for #VALUE!, 4 for #REF!, 5 for #NAME?, 6 for #NUM!, 7 for #N/A. #N/A when the value is no error."

	<formula: 'ERROR.TYPE(value:any)'>
	value sfType == #error ifFalse: [ self failNotAvailable ].
	^ value number
]

{ #category : 'functions' }
SFInformationFunctions >> isBlank: value [
	"Whether a cell has no content. A formula with an empty text is a content."

	<formula: 'ISBLANK(value:any)'>
	^ value isNil
]

{ #category : 'functions' }
SFInformationFunctions >> isError: value [
	"Whether the value is an error."

	<formula: 'ISERROR(value:any)'>
	^ value sfType == #error
]

{ #category : 'functions' }
SFInformationFunctions >> isEven: number [
	"Whether the integer part of the number is even."

	<formula: 'ISEVEN(number:number)'>
	^ number truncated even
]

{ #category : 'functions' }
SFInformationFunctions >> isFormula: reference [
	"Whether the cell has a formula."

	<formula: 'ISFORMULA(reference:reference) -> array'>
	^ self mapCellsOf: reference do: [ :row :column | (reference areas first sheet formulaAtRow: row column: column) isNotNil ]
]

{ #category : 'functions' }
SFInformationFunctions >> isLogical: value [
	"Whether the value is TRUE or FALSE."

	<formula: 'ISLOGICAL(value:any)'>
	^ value sfType == #logical
]

{ #category : 'functions' }
SFInformationFunctions >> isNoText: value [
	"Whether the value is anything but a text. An empty cell is no text."

	<formula: 'ISNONTEXT(value:any)'>
	^ value sfType ~= #text
]

{ #category : 'functions' }
SFInformationFunctions >> isNotAvailable: value [
	"Whether the value is #N/A."

	<formula: 'ISNA(value:any)'>
	^ value sfType == #error and: [ value code = '#N/A' ]
]

{ #category : 'functions' }
SFInformationFunctions >> isNumber: value [
	"Whether the value is a number. A date is one."

	<formula: 'ISNUMBER(value:any)'>
	^ value isNumber or: [ self conventions logicalsAreNumbers and: [ value sfType == #logical ] ]
]

{ #category : 'functions' }
SFInformationFunctions >> isOdd: number [
	"Whether the integer part of the number is odd."

	<formula: 'ISODD(number:number)'>
	^ number truncated odd
]

{ #category : 'functions' }
SFInformationFunctions >> isOtherError: value [
	"Whether the value is an error, but not #N/A."

	<formula: 'ISERR(value:any)'>
	^ value sfType == #error and: [ value code ~= '#N/A' ]
]

{ #category : 'functions' }
SFInformationFunctions >> isReference: value [
	"Whether the argument is a reference to cells."

	<formula: 'ISREF(value:raw)'>
	^ value sfType == #reference
]

{ #category : 'functions' }
SFInformationFunctions >> isText: value [
	"Whether the value is a text."

	<formula: 'ISTEXT(value:any)'>
	^ value sfType == #text
]

{ #category : 'functions' }
SFInformationFunctions >> mapCellsOf: aReference do: aBlock [
	"Give the block the row and the column of each cell."

	| area |
	area := aReference areas first.
	(area isSingleCell or: [ evaluation isArrayMode not ]) ifTrue: [ ^ aBlock value: area top value: area left ].
	^ SFArray
		  rows: area rows
		  columns: area columns
		  collect: [ :row :column | aBlock value: area top + row - 1 value: area left + column - 1 ]
]

{ #category : 'functions' }
SFInformationFunctions >> notAvailable [
	"The error #N/A."

	<formula: 'NA()'>
	^ SFError notAvailable
]

{ #category : 'functions' }
SFInformationFunctions >> numberIn: value [
	"The number, 1 for TRUE, and 0 for a text or an empty cell. Of an area it is the first cell."

	<formula: 'N(value:raw)'>
	^ self mapFirstOf: value do: [ :each |
			  | type |
			  type := each sfType.
			  type == #error ifTrue: [ each signal ].
			  type == #number
				  ifTrue: [ each ]
				  ifFalse: [
						  each == true
							  ifTrue: [ 1.0 ]
							  ifFalse: [ 0.0 ] ] ]
]

{ #category : 'functions' }
SFInformationFunctions >> sheetCountOf: reference [
	"How many sheets the reference has. Without an argument, how many the workbook has."

	<formula: 'SHEETS(reference:reference?)'>
	reference ifNil: [ ^ evaluation workbook sheets size ].
	^ (reference areas collect: [ :area | area sheet ] as: IdentitySet) size
]

{ #category : 'functions' }
SFInformationFunctions >> sheetOf: value [
	"The number of the sheet of a reference, or of the sheet with this name. Without an argument, of the sheet with the formula."

	<formula: 'SHEET(value:raw?)'>
	value ifNil: [ ^ evaluation sheet position ].
	value sfType == #reference ifTrue: [ ^ value areas first sheet position ].
	^ (evaluation workbook sheetNamed: (value sfTextIn: evaluation) ifAbsent: [ self failNotAvailable ]) position
]

{ #category : 'functions' }
SFInformationFunctions >> typeOf: value [
	"1 for a number, 2 for a text, 4 for a logical value, 16 for an error, 64 for an array and 128 for a LAMBDA."

	<formula: 'TYPE(value:raw)'>
	| single type |
	single := (value sfType == #reference and: [ value isSingleCell ])
		          ifTrue: [ value sfScalarIn: evaluation ]
		          ifFalse: [ value ].
	single == SFArgument missing ifTrue: [ ^ 1 ].
	type := single sfType.
	(type == #reference and: [ evaluation isArrayMode not ]) ifTrue: [ type := (single sfScalarIn: evaluation) sfType ].
	(type == #logical and: [ self conventions logicalsAreNumbers ]) ifTrue: [ ^ 1 ].
	^ (Dictionary newFromPairs: #( number 1 empty 1 text 2 logical 4 error 16 array 64 reference 64 function 128 )) at: type
]
