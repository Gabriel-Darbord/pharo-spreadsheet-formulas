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

{ #category : 'texts' }
SFConventions >> acceptsLongSeparators [
	"Whether NUMBERVALUE takes the first character of a longer separator."

	^ true
]

{ #category : 'numbers' }
SFConventions >> acceptsNumbersOutsideDistribution [
	"Whether the share below a number that a distribution never reaches is 0, and not an error."

	^ false
]

{ #category : 'dates' }
SFConventions >> americanDaysFrom: start to: end [
	"The days that DAYS360 counts. The last day of a month is day 30 at the start."

	| first last startDay endDay |
	first := calendar yearMonthDayOf: start.
	last := calendar yearMonthDayOf: end.
	startDay := first third = (calendar daysInMonth: first second year: first first)
		            ifTrue: [ 30 ]
		            ifFalse: [ first third ].
	endDay := (last third = 31 and: [ startDay = 30 ])
		          ifTrue: [ 30 ]
		          ifFalse: [ last third ].
	^ last first - first first * 360 + (last second - first second * 30) + endDay - startDay
]

{ #category : 'computing' }
SFConventions >> angleOfZero [
	"The value of ATAN2(0,0)."

	^ SFError divisionByZero signal
]

{ #category : 'accessing' }
SFConventions >> calendar [

	^ calendar
]

{ #category : 'accessing' }
SFConventions >> calendar: aCalendar [

	calendar := aCalendar
]

{ #category : 'texts' }
SFConventions >> codeOfNoCharacter [
	"What CODE gives for an empty text."

	^ SFError value signal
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
	type == #logical ifFalse: [ ^ SFError value signal: 'a function has no order' ].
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

{ #category : 'converting' }
SFConventions >> convertAll: arguments with: aBlock [
	"The values of the block, in the order of the arguments. The first argument that fails gives the error, or the last one."

	| values |
	self convertsLastArgumentFirst ifFalse: [ ^ arguments collect: aBlock ].
	values := Array new: arguments size.
	arguments size to: 1 by: -1 do: [ :index | values at: index put: (aBlock value: (arguments at: index)) ].
	^ values
]

{ #category : 'converting' }
SFConventions >> convertsLastArgumentFirst [
	"Whether the error of the last argument wins, when several refer to cells with errors."

	^ false
]

{ #category : 'converting' }
SFConventions >> convertsTextsInLists [
	"Whether SUM(""3"",1) and AND(""TRUE"",1) convert the text. If not, it is an error."

	^ true
]

{ #category : 'comparison' }
SFConventions >> criterionOfRecords: aValue [
	"A text without an operator finds the records that begin with it, in the criteria of a database function."

	(aValue isString and: [ aValue isNotEmpty and: [ ('=<>' includes: aValue first) not ] ]) ifFalse: [ ^ aValue ].
	^ ((self numberFromText: aValue) isNil and: [ (self logicalFromText: aValue) isNil ])
		  ifTrue: [ aValue , '*' ]
		  ifFalse: [ aValue ]
]

{ #category : 'dates' }
SFConventions >> daysFrom: start to: end [
	"The days between two dates. The time of the day does not count."

	^ end floor - start floor
]

{ #category : 'searching' }
SFConventions >> does: aPattern match: aString [

	^ matchesWholeCells
		  ifTrue: [ aPattern matches: aString ]
		  ifFalse: [ aPattern isIn: aString ]
]

{ #category : 'testing' }
SFConventions >> emptyCellsAreZerosInMatrices [

	^ false
]

{ #category : 'comparison' }
SFConventions >> emptyCriteriaRowFindsAll [
	"Whether a row without any criterion finds all records, although another row has criteria."

	^ true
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

{ #category : 'numbers' }
SFConventions >> errorOfEmptyRank [
	"What RANK gives when there are no numbers."

	^ SFError notAvailable
]

{ #category : 'searching' }
SFConventions >> errorOfTableInMatch [
	"What MATCH gives when it gets several rows and several columns."

	^ SFError notAvailable
]

{ #category : 'computing' }
SFConventions >> finite: aFloat [

	^ aFloat isFinite
		  ifTrue: [ aFloat ]
		  ifFalse: [ SFError number withDetail: 'the result is too large' ]
]

{ #category : 'computing' }
SFConventions >> floor: aNumber [
	"The integer below."

	^ aNumber floor
]

{ #category : 'computing' }
SFConventions >> indexNeedsColumn [
	"Whether INDEX with a table needs a column, and does not give a whole row."

	^ true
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

{ #category : 'numbers' }
SFConventions >> isAngleTooLarge: aNumber [
	"Excel computes no sine or tangent of an angle from 2^27 on."

	^ aNumber abs >= 134217728.0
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

{ #category : 'texts' }
SFConventions >> isControlCharacter: aCharacter [
	"Whether CLEAN takes the character away."

	^ aCharacter codePoint < 32
]

{ #category : 'computing' }
SFConventions >> isOddRoot: anExponent [
	"Whether the exponent is 1/3, 1/5 and so on, which negative numbers can have."

	| root |
	root := 1.0 / anExponent.
	root abs > 1.0e9 ifTrue: [ ^ false ].
	^ root rounded odd and: [ (root - root rounded) abs < 1.0e-10 ]
]

{ #category : 'computing' }
SFConventions >> isValidDay: anInteger [
	"Whether the calendar has a day with this number. Day 0 is the 0 January 1900 of Excel."

	^ anInteger between: calendar firstSerial and: calendar lastSerial
]

{ #category : 'texts' }
SFConventions >> isWide: aCharacter [
	"Whether the character takes two bytes. Excel counts so only when the language of the computer is Chinese, Japanese or Korean."

	^ false
]

{ #category : 'private' }
SFConventions >> isZero: aNumber besides: anOperand [
	"Whether a sum is only the rounding error of its operand."

	^ aNumber ~= 0.0 and: [ aNumber abs < (anOperand abs * 1.0e-15) ]
]

{ #category : 'computing' }
SFConventions >> keepsReferences [
	"Whether +A1 and IFERROR(A1,0) are still the reference to the cell, and not its value."

	^ false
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

{ #category : 'texts' }
SFConventions >> negativeCurrencyFormat: aString [
	"The format of a negative amount, from the one of a positive amount."

	^ String streamContents: [ :stream | stream << '(' << aString << ')' ]
]

{ #category : 'texts' }
SFConventions >> numberFormatSectionClass [

	^ SFNumberFormatSection
]

{ #category : 'converting' }
SFConventions >> numberFromCriterion: aString [
	"The number after the operator of a criterion, or nil."

	^ (SFTextNumberReader calendar: calendar) numberFrom: aString
]

{ #category : 'converting' }
SFConventions >> numberFromText: aString [
	"The number that a text stands for in a computation, or nil."

	^ self numberReader numberFrom: aString
]

{ #category : 'comparing' }
SFConventions >> numberInPlaceOf: aValue [
	"What takes the place of a logical value in a comparison."

	^ aValue
]

{ #category : 'converting' }
SFConventions >> numberReader [

	^ SFTextNumberReader calendar: calendar
]

{ #category : 'searching' }
SFConventions >> numbersFindTexts [
	"Whether the number 3 as a criterion also finds the text of a 3."

	^ true
]

{ #category : 'searching' }
SFConventions >> operandOfBareOperator: aString [
	"What a criterion compares with when it is only an operator. nil is an empty cell, and no cell is greater or smaller than that."

	^ nil
]

{ #category : 'searching' }
SFConventions >> patternFrom: aString [
	"What finds a text in a criterion, or in a lookup."

	usesRegularExpressions ifTrue: [ ^ SFTextPattern regularExpression: aString ].
	^ usesWildcards
		  ifTrue: [ SFTextPattern wildcards: aString ]
		  ifFalse: [ SFTextPattern literal: aString ]
]

{ #category : 'computing' }
SFConventions >> power: aNumber exponent: anExponent [
	"For a positive number. Infinity when no float can hold the result."

	| logarithm |
	logarithm := aNumber ln * anExponent.
	logarithm > 709.7827128933841 ifTrue: [ ^ Float infinity ].
	^ logarithm < -745.2
		  ifTrue: [ 0.0 ]
		  ifFalse: [ SFNumerics raise: aNumber to: anExponent ]
]

{ #category : 'computing' }
SFConventions >> raise: aNumber awayToPlaces: places [
	"Round away from zero."

	^ ((SFDecimal fromFloat: aNumber) raisedToPlaces: places) asFloat
]

{ #category : 'computing' }
SFConventions >> raise: aNumber to: anExponent [
	"The value of `^` and POWER: a number or an error."

	aNumber = 0.0 ifTrue: [ 
			anExponent = 0.0 ifTrue: [ ^ self zeroToTheZero ].
			^ anExponent < 0.0
				  ifTrue: [ SFError divisionByZero ]
				  ifFalse: [ 0.0 ] ].
	anExponent fractionPart = 0.0 ifTrue: [ ^ self raise: aNumber toInteger: anExponent truncated ].
	aNumber > 0.0 ifTrue: [ ^ self finite: (self power: aNumber exponent: anExponent) ].
	^ (self isOddRoot: anExponent)
		  ifTrue: [ self finite: (self power: aNumber negated exponent: anExponent) negated ]
		  ifFalse: [ SFError number withDetail: 'a negative number has no such root' ]
]

{ #category : 'computing' }
SFConventions >> raise: aNumber toInteger: anInteger [
	"Exact for small powers, so that 1.1^2 is the float nearest to 1.21."

	| result |
	anInteger = 0 ifTrue: [ ^ 1.0 ].
	anInteger = 1 ifTrue: [ ^ aNumber ].
	(anInteger abs <= 64 and: [ (aNumber abs log: 2) abs * anInteger abs < 1020 ]) ifTrue: [ ^ (aNumber asTrueFraction raisedTo: anInteger) asFloat ].
	result := self power: aNumber abs exponent: anInteger asFloat.
	^ self finite: ((aNumber < 0.0 and: [ anInteger odd ])
			   ifTrue: [ result negated ]
			   ifFalse: [ result ])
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
SFConventions >> readsAlongColumns [
	"Whether the values of an area come column by column. It decides which error of the area wins."

	^ false
]

{ #category : 'computing' }
SFConventions >> remainderOf: aNumber by: aDivisor [
	"The sign is the one of the divisor."

	(aNumber / aDivisor) abs > 1125899906842624.0 ifTrue: [ ^ SFError number signal: 'the quotient is too large' ].
	^ aNumber - (aDivisor * (aNumber / aDivisor) floor)
]

{ #category : 'computing' }
SFConventions >> round: aNumber toPlaces: places [
	"Round as somebody who sees 15 digits, so that 2.675 becomes 2.68."

	^ ((SFDecimal fromFloat: aNumber) roundedToPlaces: places) asFloat
]

{ #category : 'numbers' }
SFConventions >> roundShare: aNumber toDigits: digits [
	"What PERCENTRANK does with the digits that nobody asked for. Excel cuts them."

	^ self truncate: aNumber toPlaces: digits
]

{ #category : 'computing' }
SFConventions >> rows: rowCount columns: columnCount do: aBlock [
	"Give each place of a table, in the order in which its values are read."

	self readsAlongColumns ifTrue: [
		^ 1 to: columnCount do: [ :column | 1 to: rowCount do: [ :row | aBlock value: row value: column ] ] ].
	1 to: rowCount do: [ :row | 1 to: columnCount do: [ :column | aBlock value: row value: column ] ]
]

{ #category : 'dates' }
SFConventions >> secondsOfDayIn: aNumber [
	"The seconds since midnight in the number of a day with its time."

	^ (aNumber - aNumber floor * 86400) rounded \\ 86400
]

{ #category : 'texts' }
SFConventions >> sheetPrefixFor: aString [
	"What a function writes before an address in another sheet."

	^ SFSyntax excel textOfSheets: (SFSheetPrefix named: aString)
]

{ #category : 'texts' }
SFConventions >> signsInAddresses [
	"The signs that ENCODEURL leaves as they are."

	^ '-_.~'
]

{ #category : 'computing' }
SFConventions >> standardizeByZero [
	"The value of STANDARDIZE for a deviation of zero."

	^ SFError number signal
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

{ #category : 'computing' }
SFConventions >> sumOf: numbers [
	"The sum, from the first number to the last one."

	| sum |
	sum := 0.0.
	numbers do: [ :each | sum := sum + each ].
	^ sum
]

{ #category : 'texts' }
SFConventions >> syntax [
	"The syntax of a reference that is a text, for INDIRECT."

	^ SFSyntax excel
]

{ #category : 'computing' }
SFConventions >> takesFirstCellOfArea [
	"Whether N and T read the first cell of an area. Otherwise they read it as all other functions do."

	^ true
]

{ #category : 'numbers' }
SFConventions >> takesMultiplesOfOtherSign [
	"Whether MROUND takes a multiple with another sign than the number."

	^ false
]

{ #category : 'converting' }
SFConventions >> textArgumentIsZero [
	"Whether a text that is written in the formula is 0 for STDEVA, VARA and the like, and not an error."

	^ false
]

{ #category : 'texts' }
SFConventions >> textFromError: anError [
	"What VALUETOTEXT gives for an error."

	^ anError code
]

{ #category : 'converting' }
SFConventions >> textFromLogical: aBoolean [

	^ aBoolean
		  ifTrue: [ 'TRUE' ]
		  ifFalse: [ 'FALSE' ]
]

{ #category : 'converting' }
SFConventions >> textFromNumber: aFloat [

	^ (SFDecimal fromFloat: aFloat) generalString
]

{ #category : 'computing' }
SFConventions >> truncate: aNumber toPlaces: places [

	^ ((SFDecimal fromFloat: aNumber) truncatedToPlaces: places) asFloat
]

{ #category : 'converting' }
SFConventions >> truthOfText: aString [
	"What the text says as a condition, or nil."

	^ self logicalFromText: aString
]

{ #category : 'comparing' }
SFConventions >> typeInLookupOf: aValue [
	"A lookup finds only values of the same type."

	^ aValue sfType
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

{ #category : 'searching' }
SFConventions >> valueFoundByText: aValue [
	"What MATCH and VLOOKUP compare with a text, when a cell has the value."

	^ aValue
]

{ #category : 'computing' }
SFConventions >> valueOfMissingElse [
	"What IF gives for each condition that is FALSE in an array, without a third argument."

	^ false
]

{ #category : 'searching' }
SFConventions >> valueSoughtFor: aValue [
	"What MATCH and VLOOKUP search for. An empty cell is zero."

	^ aValue ifNil: [ 0.0 ]
]

{ #category : 'dates' }
SFConventions >> weekTypeFrom: anInteger [
	"The kind of week that WEEKNUM means."

	^ anInteger
]

{ #category : 'dates' }
SFConventions >> weekendFromSunday: anArray [
	"The weekend from the fourth argument of NETWORKDAYS, which only LibreOffice has."

	anArray ifNotNil: [ SFError value signal: 'there are too many arguments' ].
	^ #( false false false false false true true )
]

{ #category : 'dates' }
SFConventions >> yearFrom: anInteger [
	"The year that DATE means. Below 1900 it counts from 1900."

	(anInteger between: 0 and: 9999) ifFalse: [ SFError number signal ].
	^ anInteger < 1900
		  ifTrue: [ anInteger + 1900 ]
		  ifFalse: [ anInteger ]
]

{ #category : 'computing' }
SFConventions >> zeroToTheZero [

	^ SFError number withDetail: '0^0 has no value'
]
