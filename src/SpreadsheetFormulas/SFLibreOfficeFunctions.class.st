"
I hold the functions that only LibreOffice has, under the names that its formulas show.

	SFLibrary default at: 'EASTERSUNDAY'
"
Class {
	#name : 'SFLibreOfficeFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'organization' }
SFLibreOfficeFunctions class >> category [

	^ 'Only in LibreOffice'
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> ceiling: number significance: significance mode: mode [
	"Round up to a multiple. A mode other than 0 rounds a negative number away from zero. The significance has the sign of the number."

	<formula: 'CEILING.ODF(number:number, significance:number?, mode:number=0)'>
	| step |
	step := self stepFor: number from: significance.
	(number = 0.0 or: [ step = 0.0 ]) ifTrue: [ ^ 0.0 ].
	number * step < 0.0 ifTrue: [ self failNumber ].
	^ self call: 'CEILING.MATH' with: {
			  number.
			  step.
			  mode }
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> checkType: type [

	(#( 0 1 ) includes: type) ifFalse: [ self failValue ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> colorOfRed: red green: green blue: blue alpha: alpha [
	"The number of a color. Each part is from 0 to 255."

	<formula: 'COLOR(red:integer, green:integer, blue:integer, alpha:integer=0)'>
	({
		 red.
		 green.
		 blue.
		 alpha } allSatisfy: [ :each | each between: 0 and: 255 ]) ifFalse: [ self failNumber ].
	^ alpha * 256 + red * 256 + green * 256 + blue
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> convertCurrency: number from: currency to: other [
	"An amount in another currency that became the euro. The case counts."

	<formula: 'CONVERT.OOO(number:number, from:text, to:text)'>
	| first second |
	first := (self rateOf: currency) ifNil: [ self failNotAvailable ].
	second := (self rateOf: other) ifNil: [ self failNotAvailable ].
	^ number / first * second
]

{ #category : 'currencies' }
SFLibreOfficeFunctions >> convertEuro: number from: currency to: other fullPrecision: isFull digits: digits [
	"An amount in another currency that became the euro, rounded to the decimals of that currency unless full precision is asked for. The digits are those of the amount in euros between both."

	<formula: 'EUROCONVERT(number:number, from:text, to:text, fullPrecision:logical=FALSE, digits:integer?)'>
	| source target euros result |
	source := currency asUppercase.
	target := other asUppercase.
	((self rateOf: source) isNil or: [ (self rateOf: target) isNil ]) ifTrue: [ self failValue: 'no such currency' ].
	source = target ifTrue: [ ^ number ].
	euros := number / (self rateOf: source).
	digits ifNotNil: [
			digits < 3 ifTrue: [ self failValue ].
			euros := self round: euros toDigits: digits ].
	result := euros * (self rateOf: target).
	^ isFull
		  ifTrue: [ result ]
		  ifFalse: [ self conventions round: result toPlaces: (self decimalsOf: target) ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> current [
	"0. LibreOffice gives the value of the formula up to here, for STYLE."

	<formula: 'CURRENT()'>
	^ 0
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> daysInMonth: date [
	"How many days the month of the date has."

	<formula: 'DAYSINMONTH(date:date)'>
	| parts |
	parts := self calendar yearMonthDayOf: date.
	^ self calendar daysInMonth: parts second year: parts first
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> daysInYear: date [
	"How many days the year of the date has."

	<formula: 'DAYSINYEAR(date:date)'>
	^ (self calendar isLeapYear: (self calendar yearMonthDayOf: date) first)
		  ifTrue: [ 366 ]
		  ifFalse: [ 365 ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> decimalsOf: currency [
	"The decimals of an amount, as the rules of the euro give them."

	(#( 'BEF' 'LUF' 'ESP' 'ITL' 'GRD' ) includes: currency) ifTrue: [ ^ 0 ].
	^ currency = 'PTE'
		  ifTrue: [ 1 ]
		  ifFalse: [ 2 ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> easterSunday: year [
	"The date of Easter Sunday in a year."

	<formula: 'EASTERSUNDAY(year:integer)'>
	| fullYear golden century correction epact days month |
	fullYear := self conventions yearFrom: year.
	golden := fullYear \\ 19.
	century := fullYear // 100.
	correction := century - (century // 4) - (century * 8 + 13 // 25) + (19 * golden) + 15 \\ 30.
	epact := correction - (correction // 28 * (1 - (correction // 28 * (29 // (correction + 1)) * (21 - golden // 11)))).
	days := epact - (fullYear + (fullYear // 4) + epact + 2 - century + (century // 4) \\ 7).
	month := days + 40 // 44 + 3.
	^ self calendar serialForYear: fullYear month: month day: days + 28 - (month // 4 * 31)
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> errorType: value [
	"The number of an error in LibreOffice, such as 532 for a division by zero. #N/A when the value is no error."

	<formula: 'ERRORTYPE(value:any)'>
	value sfType == #error ifFalse: [ self failNotAvailable ].
	^ value libreOfficeNumber
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> floor: number significance: significance mode: mode [
	"Round down to a multiple. A mode other than 0 rounds a negative number towards zero. The significance has the sign of the number."

	<formula: 'FLOOR.ODF(number:number, significance:number?, mode:number=0)'>
	| step |
	step := self stepFor: number from: significance.
	(number = 0.0 or: [ step = 0.0 ]) ifTrue: [ ^ 0.0 ].
	number * step < 0.0 ifTrue: [ self failNumber ].
	^ self call: 'FLOOR.MATH' with: {
			  number.
			  step.
			  mode }
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> formula: reference [
	"The text of the formula in a cell. #N/A when it has none."

	<formula: 'FORMULA(reference:reference)'>
	| area formula text |
	reference areas size = 1 ifFalse: [ self failValue ].
	area := reference areas first.
	formula := (area sheet formulaAtRow: area top column: area left) ifNil: [ self failNotAvailable ].
	text := formula textIn: SFSyntax calc.
	^ formula mode == #array
		  ifTrue: [ String streamContents: [ :stream | stream << '{' << text << '}' ] ]
		  ifFalse: [ text ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> isLeapYear: date [
	"1 when the year of the date has 366 days, and 0 otherwise."

	<formula: 'ISLEAPYEAR(date:date)'>
	^ (self calendar isLeapYear: (self calendar yearMonthDayOf: date) first)
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> monthsFrom: start to: end type: type [
	"The number of months between two dates. The type 0 counts whole months, and 1 counts the first days of months."

	<formula: 'MONTHS(start:date, end:date, type:integer)'>
	| first last months |
	self checkType: type.
	first := self calendar yearMonthDayOf: start.
	last := self calendar yearMonthDayOf: end.
	months := last first - first first * 12 + last second - first second.
	(type = 1 or: [ start = end ]) ifTrue: [ ^ months ].
	(start < end and: [ first third > last third ]) ifTrue: [ ^ months - 1 ].
	^ (start > end and: [ first third < last third ])
		  ifTrue: [ months + 1 ]
		  ifFalse: [ months ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> places: places for: flags withReplacement: isReplacing [
	"The places that the flags mean."

	| index |
	flags = 'g' ifTrue: [ ^ places ].
	(flags isNil or: [ flags isString ]) ifTrue: [
			flags isEmptyOrNil ifFalse: [ self failValue ].
			^ places first: (1 min: places size) ].
	index := (flags sfNumberIn: evaluation) truncated.
	index < 0 ifTrue: [ self failValue ].
	index = 0 ifTrue: [
			^ isReplacing
				  ifTrue: [ #(  ) ]
				  ifFalse: [ places first: (1 min: places size) ] ].
	^ index > places size
		  ifTrue: [ #(  ) ]
		  ifFalse: [ { (places at: index) } ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> rateOf: currency [
	"How much of a currency one euro is, by the regulations of the Council of the European Union, or nil."

	^ Dictionary new
		  at: 'EUR' put: 1.0;
		  at: 'ATS' put: 13.7603;
		  at: 'BEF' put: 40.3399;
		  at: 'BGN' put: 1.95583;
		  at: 'CYP' put: 0.585274;
		  at: 'DEM' put: 1.95583;
		  at: 'EEK' put: 15.6466;
		  at: 'ESP' put: 166.386;
		  at: 'FIM' put: 5.94573;
		  at: 'FRF' put: 6.55957;
		  at: 'GRD' put: 340.75;
		  at: 'HRK' put: 7.5345;
		  at: 'IEP' put: 0.787564;
		  at: 'ITL' put: 1936.27;
		  at: 'LTL' put: 3.4528;
		  at: 'LUF' put: 40.3399;
		  at: 'LVL' put: 0.702804;
		  at: 'MTL' put: 0.4293;
		  at: 'NLG' put: 2.20371;
		  at: 'PTE' put: 200.482;
		  at: 'SIT' put: 239.64;
		  at: 'SKK' put: 30.126;
		  at: currency ifAbsent: [ nil ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> rawSubtract: minuend subtract: subtrahends [
	"A difference of numbers, without the correction of results that are nearly zero."

	<formula: 'RAWSUBTRACT(minuend:number, subtrahends:numbers...)'>
	subtrahends isEmpty ifTrue: [ self failValue ].
	^ subtrahends inject: minuend into: [ :difference :each | difference - each ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> regex: text expression: expression replacement: replacement flags: flags [
	"The part of the text that a regular expression describes. With a replacement, the text with this part replaced: all of them with the flag `g`. A number in place of the flag means the n-th part."

	<formula: 'REGEX(text:text, expression:text, replacement:text?, flags:value?)'>
	| finder places |
	finder := SFRegularExpression from: expression ignoringCase: false.
	finder ifNil: [ self failValue: 'the regular expression is wrong' ].
	places := self places: (finder placesIn: text) for: flags withReplacement: replacement isNotNil.
	replacement ifNotNil: [ ^ finder replace: places in: text with: replacement ].
	places isEmpty ifTrue: [ self failNotAvailable ].
	^ finder group: 0 of: places first in: text
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> rotate: text [
	"Each letter A to Z moved by 13 places in the alphabet."

	<formula: 'ROT13(text:text)'>
	^ text collect: [ :each |
			  (each between: $a and: $z)
				  ifTrue: [ Character value: each codePoint - 97 + 13 \\ 26 + 97 ]
				  ifFalse: [
						  (each between: $A and: $Z)
							  ifTrue: [ Character value: each codePoint - 65 + 13 \\ 26 + 65 ]
							  ifFalse: [ each ] ] ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> round: number toDigits: digits [
	"The number with so many significant digits."

	<formula: 'ROUNDSIG(number:number, digits:integer)'>
	digits < 1 ifTrue: [ self failNumber ].
	number = 0.0 ifTrue: [ ^ 0.0 ].
	^ (SFDecimal fromFloat: number digits: (digits min: 17)) asFloat
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> stepFor: number from: significance [
	"The step that somebody gave, or 1 with the sign of the number."

	^ significance ifNil: [
			  number sign >= 0
				  ifTrue: [ 1.0 ]
				  ifFalse: [ -1.0 ] ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> style: name seconds: seconds other: other [
	"0. In LibreOffice it changes how the cell looks."

	<formula: 'STYLE(name:text, seconds:number?, other:text?)'>
	^ 0
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> weekOf: day [
	"A number for the week, which starts on Monday."

	^ day + self calendar origin // 7
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> weeksFrom: start to: end type: type [
	"The number of weeks between two dates. The type 0 counts whole weeks, and 1 counts Mondays."

	<formula: 'WEEKS(start:date, end:date, type:integer)'>
	self checkType: type.
	type = 0 ifTrue: [ ^ end - start quo: 7 ].
	^ (self weekOf: end) - (self weekOf: start)
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> weeksInYear: date [
	"How many weeks the year of the date has: 52 or 53."

	<formula: 'WEEKSINYEAR(date:date)'>
	| year first |
	year := (self calendar yearMonthDayOf: date) first.
	first := self calendar dayOfWeek: (self calendar serialForYear: year month: 1 day: 1).
	^ (first = 5 or: [ first = 4 and: [ self calendar isLeapYear: year ] ])
		  ifTrue: [ 53 ]
		  ifFalse: [ 52 ]
]

{ #category : 'functions' }
SFLibreOfficeFunctions >> yearsFrom: start to: end type: type [
	"The number of years between two dates. The type 0 counts whole years, and 1 counts the first days of years."

	<formula: 'YEARS(start:date, end:date, type:integer)'>
	self checkType: type.
	type = 0 ifTrue: [ ^ (self monthsFrom: start to: end type: 0) quo: 12 ].
	^ (self calendar yearMonthDayOf: end) first - (self calendar yearMonthDayOf: start) first
]
