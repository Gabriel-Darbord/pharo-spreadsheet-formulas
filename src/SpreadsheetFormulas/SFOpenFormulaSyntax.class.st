"
I am the way in which a file of OpenDocument holds formulas: `of:=SUM([$Sales.A1:.B2];""text"")`. The standard is OpenFormula, part 4 of OpenDocument 1.3.
"
Class {
	#name : 'SFOpenFormulaSyntax',
	#superclass : 'SFSyntax',
	#classVars : [
		'Names'
	],
	#classInstVars : [
		'names'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
SFOpenFormulaSyntax class >> names [
	"The name in a file for each function of this library that has another one there."

	^ names ifNil: [
			  names := Dictionary new.
			  SFExcelFileSyntax prefixes keysDo: [ :each |
				  (self standardFunctions includes: each) ifFalse: [ names at: each put: 'COM.MICROSOFT.' , each ] ].
			  #( 'BAHTTEXT' 'CEILING' 'FLOOR' 'FILTER' 'SORT' ) do: [ :each | names at: each put: 'COM.MICROSOFT.' , each ].
			  #( 'CHIDIST' 'CHIINV' 'CHITEST' 'FDIST' 'FINV' 'NORMSDIST' 'NORMSINV' 'TDIST' ) do: [ :each |
				  names at: each put: 'LEGACY.' , each ].
			  #( 'COLOR' 'FORECAST.ETS.MULT' 'FORECAST.ETS.PI.MULT' 'FORECAST.ETS.STAT.MULT' 'FOURIER' 'RAWSUBTRACT' 'REGEX' 'ROUNDSIG' )
				  do: [ :each | names at: each put: 'ORG.LIBREOFFICE.' , each ].
			  #( 'CURRENT' 'DAYSINMONTH' 'DAYSINYEAR' 'EASTERSUNDAY' 'ERRORTYPE' 'ISLEAPYEAR' 'MONTHS' 'ROT13' 'STYLE' 'WEEKS' 'WEEKSINYEAR'
			     'YEARS' ) do: [ :each | names at: each put: 'ORG.OPENOFFICE.' , each ].
			  names
				  at: 'CEILING.ODF' put: 'CEILING';
				  at: 'FLOOR.ODF' put: 'FLOOR';
				  at: 'CONVERT.OOO' put: 'ORG.OPENOFFICE.CONVERT'.
			  names ]
]

{ #category : 'constants' }
SFOpenFormulaSyntax class >> openOfficeNames [
	"The functions with the prefix ORG.OPENOFFICE whose name is not enough."

	^ Dictionary newFromPairs: #( 'CONVERT' 'CONVERT.OOO' )
]

{ #category : 'constants' }
SFOpenFormulaSyntax class >> otherMeanings [
	"The functions of OpenFormula whose name Excel gives to another function, with the name that this library has for them."

	^ Dictionary newFromPairs:
		  #( 'FDIST' 'F.DIST' 'FINV' 'F.INV' 'CHISQDIST' 'CHISQ.DIST' 'CHISQINV' 'CHISQ.INV' 'CEILING' 'CEILING.ODF' 'FLOOR' 'FLOOR.ODF' )
]

{ #category : 'constants' }
SFOpenFormulaSyntax class >> prefixes [

	^ #( 'COM.MICROSOFT.' 'ORG.LIBREOFFICE.' 'ORG.OPENOFFICE.' 'LEGACY.' )
]

{ #category : 'constants' }
SFOpenFormulaSyntax class >> standardFunctions [
	"The later functions of Excel that OpenFormula has under the same name."

	^ #( 'ACOT' 'ACOTH' 'ARABIC' 'BASE' 'BITAND' 'BITLSHIFT' 'BITOR' 'BITRSHIFT' 'BITXOR' 'BINOM.DIST.RANGE' 'COMBINA' 'COT' 'COTH' 'CSC' 'CSCH' 'DAYS'
	     'DECIMAL' 'GAMMA' 'GAUSS' 'IFNA' 'IMCOSH' 'IMCOT' 'IMCSC' 'IMCSCH' 'IMSEC' 'IMSECH' 'IMSINH' 'IMTAN' 'ISFORMULA' 'ISOWEEKNUM'
	     'MUNIT' 'NUMBERVALUE' 'PDURATION' 'PERMUTATIONA' 'PHI' 'RRI' 'SEC' 'SECH' 'SHEET' 'SHEETS' 'UNICHAR' 'UNICODE' 'XOR' )
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> acceptsErrorText: aString [
	"`Sales!#REF!` is a form of Excel."

	^ aString first == $[ or: [ (aString allButLast includes: $!) not ]
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> argumentSeparator [

	^ $;
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> columnSeparator [

	^ $;
]

{ #category : 'functions' }
SFOpenFormulaSyntax >> functionForOperator: aCharacter [

	aCharacter == $@ ifTrue: [ ^ 'COM.MICROSOFT.SINGLE' ].
	aCharacter == $# ifTrue: [ ^ 'COM.MICROSOFT.ANCHORARRAY' ].
	^ nil
]

{ #category : 'functions' }
SFOpenFormulaSyntax >> functionNamed: aString argumentCount: anInteger [
	"OpenFormula gives some names of Excel another meaning. There `FDIST` has the lower tail, for instance, and `LEGACY.FDIST` is the function of Excel."

	| name |
	name := aString asUppercase.
	self class prefixes do: [ :prefix |
			(name beginsWith: prefix) ifTrue: [
					| short |
					short := name allButFirst: prefix size.
					^ prefix = 'ORG.OPENOFFICE.'
						  ifTrue: [ self class openOfficeNames at: short ifAbsent: [ short ] ]
						  ifFalse: [ short ] ] ].
	^ self class otherMeanings at: name ifAbsent: [ self withoutPrefix: name ]
]

{ #category : 'functions' }
SFOpenFormulaSyntax >> hasPrefix: aString [

	^ (self class prefixes anySatisfy: [ :prefix | aString asUppercase beginsWith: prefix ]) or: [
		  self class otherMeanings includesKey: aString asUppercase ]
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> hasWordOperators [

	^ true
]

{ #category : 'functions' }
SFOpenFormulaSyntax >> nameOfFunction: aString [

	^ self class names at: aString ifAbsent: [ aString ]
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> optionalVariablePrefix [

	^ '_xlop.'
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> parserClass [

	^ SFOpenFormulaParser
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> prefix [

	^ 'of:='
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> rowSeparator [

	^ $|
]

{ #category : 'writing' }
SFOpenFormulaSyntax >> textOfLastSheet: aPrefix [

	^ (aPrefix isNil or: [ aPrefix last isNil ])
		  ifTrue: [ '.' ]
		  ifFalse: [ (self textOfSheet: aPrefix last isAbsolute: aPrefix isLastAbsolute) , '.' ]
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> textOfLogical: aBoolean [

	^ aBoolean
		  ifTrue: [ 'TRUE()' ]
		  ifFalse: [ 'FALSE()' ]
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> textOfOperator: anOperator [

	anOperator symbol = ',' ifTrue: [ ^ '~' ].
	anOperator symbol = ' ' ifTrue: [ ^ '!' ].
	^ anOperator symbol
]

{ #category : 'writing' }
SFOpenFormulaSyntax >> textOfSheet: aString isAbsolute: aBoolean [

	| name |
	aString ifNil: [ ^ '' ].
	name := (aString allSatisfy: [ :character | character isAlphaNumeric or: [ character == $_ ] ])
		        ifTrue: [ aString ]
		        ifFalse: [ self quote: aString ].
	^ aBoolean
		  ifTrue: [ '$' , name ]
		  ifFalse: [ name ]
]

{ #category : 'writing' }
SFOpenFormulaSyntax >> textOfSheets: aPrefix [

	^ String streamContents: [ :stream |
			  aPrefix ifNotNil: [
					  aPrefix workbook ifNotNil: [ :book |
							  stream
								  << (self quote: book);
								  nextPut: $# ].
					  stream << (self textOfSheet: aPrefix first isAbsolute: aPrefix isFirstAbsolute) ].
			  stream nextPut: $. ]
]

{ #category : 'writing' }
SFOpenFormulaSyntax >> textOfTable: aTableNode [

	^ aTableNode textWithSeparator: $;
]

{ #category : 'accessing' }
SFOpenFormulaSyntax >> variablePrefix [

	^ '_xlpm.'
]

{ #category : 'functions' }
SFOpenFormulaSyntax >> withoutAnyPrefix: aString [
	"The function that a name stands for, such as `SUM` in `BYROW(A1:B9,SUM)`."

	self class prefixes detect: [ :prefix | aString beginsWith: prefix ] ifFound: [ :prefix | ^ aString allButFirst: prefix size ].
	^ self withoutPrefix: aString
]

{ #category : 'writing' }
SFOpenFormulaSyntax >> writeArea: aNode on: aWriter [

	| parts |
	parts := (aNode isValidFromRow: aWriter baseRow column: aWriter baseColumn)
		         ifTrue: [ (aNode textWithPoint: '' row: aWriter baseRow column: aWriter baseColumn) splitOn: $: ]
		         ifFalse: [ #( '#REF!' ) ].
	aWriter
		write: '[';
		write: (self textOfSheets: aNode sheets);
		write: parts first.
	(parts size = 2 or: [ aNode sheets isNotNil and: [ aNode sheets last isNotNil ] ]) ifTrue: [
			aWriter
				write: ':';
				write: (self textOfLastSheet: aNode sheets);
				write: parts last ].
	aWriter write: ']'
]
