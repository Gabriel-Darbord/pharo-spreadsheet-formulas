"
I am the way in which a file of Excel holds formulas. The functions that came after the first version of the format have a prefix there: `_xlfn.XLOOKUP`. Variables have one too: `_xlpm.x`.

	(SFFormula fromString: '=IFNA(A1,0)') textIn: SFSyntax excelFile ""'=_xlfn.IFNA(A1,0)'""
"
Class {
	#name : 'SFExcelFileSyntax',
	#superclass : 'SFExcelSyntax',
	#classVars : [
		'Prefixes'
	],
	#category : 'SpreadsheetFormulas-Syntax',
	#package : 'SpreadsheetFormulas',
	#tag : 'Syntax'
}

{ #category : 'constants' }
SFExcelFileSyntax class >> laterFunctions [

	^ 'ACOT ACOTH AGGREGATE ARABIC ARRAYTOTEXT BASE BETA.DIST BETA.INV BINOM.DIST BINOM.DIST.RANGE BINOM.INV BITAND BITLSHIFT BITOR BITRSHIFT BITXOR BYCOL BYROW CEILING.MATH CEILING.PRECISE CHISQ.DIST CHISQ.DIST.RT CHISQ.INV CHISQ.INV.RT CHISQ.TEST CHOOSECOLS CHOOSEROWS COMBINA CONCAT CONFIDENCE.NORM CONFIDENCE.T COT COTH COVARIANCE.P COVARIANCE.S CSC CSCH DAYS DECIMAL DROP ENCODEURL ERF.PRECISE ERFC.PRECISE EXPAND EXPON.DIST F.DIST F.DIST.RT F.INV F.INV.RT F.TEST FILTERXML FLOOR.MATH FLOOR.PRECISE FORECAST.ETS FORECAST.ETS.CONFINT FORECAST.ETS.SEASONALITY FORECAST.ETS.STAT FORECAST.LINEAR FORMULATEXT GAMMA GAMMA.DIST GAMMA.INV GAMMALN.PRECISE GAUSS GROUPBY HSTACK HYPGEOM.DIST IFNA IFS IMCOSH IMCOT IMCSC IMCSCH IMSEC IMSECH IMSINH IMTAN ISFORMULA ISO.CEILING ISOMITTED ISOWEEKNUM LAMBDA LET LOGNORM.DIST LOGNORM.INV MAKEARRAY MAP MAXIFS MINIFS MODE.MULT MODE.SNGL MUNIT NEGBINOM.DIST NETWORKDAYS.INTL NORM.DIST NORM.INV NORM.S.DIST NORM.S.INV NUMBERVALUE PDURATION PERCENTILE.EXC PERCENTILE.INC PERCENTOF PERCENTRANK.EXC PERCENTRANK.INC PERMUTATIONA PHI PIVOTBY POISSON.DIST QUARTILE.EXC QUARTILE.INC RANDARRAY RANK.AVG RANK.EQ REDUCE REGEXEXTRACT REGEXREPLACE REGEXTEST RRI SCAN SEC SECH SEQUENCE SHEET SHEETS SKEW.P SORTBY STDEV.P STDEV.S SWITCH T.DIST T.DIST.2T T.DIST.RT T.INV T.INV.2T T.TEST TAKE TEXTAFTER TEXTBEFORE TEXTJOIN TEXTSPLIT TOCOL TOROW TRIMRANGE UNICHAR UNICODE UNIQUE VALUETOTEXT VAR.P VAR.S VSTACK WEBSERVICE WEIBULL.DIST WORKDAY.INTL WRAPCOLS WRAPROWS XLOOKUP XMATCH XOR Z.TEST'
]

{ #category : 'accessing' }
SFExcelFileSyntax class >> prefixes [
	"The prefix of each function that has one, as the documentation of the file format lists them."

	^ Prefixes ifNil: [
			  Prefixes := Dictionary new.
			  (self laterFunctions substrings: ' ' , String cr , String tab , String lf) do: [ :name | Prefixes at: name put: '_xlfn.' ].
			  #( 'FILTER' 'SORT' ) do: [ :name | Prefixes at: name put: '_xlfn._xlws.' ].
			  Prefixes ]
]

{ #category : 'functions' }
SFExcelFileSyntax >> functionForOperator: aCharacter [

	aCharacter == $@ ifTrue: [ ^ '_xlfn.SINGLE' ].
	aCharacter == $# ifTrue: [ ^ '_xlfn.ANCHORARRAY' ].
	^ nil
]

{ #category : 'functions' }
SFExcelFileSyntax >> hasPrefix: aString [

	^ aString beginsWith: '_xl'
]

{ #category : 'functions' }
SFExcelFileSyntax >> nameOfFunction: aString [

	^ (self class prefixes at: aString ifAbsent: [ '' ]) , aString
]

{ #category : 'accessing' }
SFExcelFileSyntax >> optionalVariablePrefix [

	^ '_xlop.'
]

{ #category : 'writing' }
SFExcelFileSyntax >> textOfTable: aTableNode [
	"A file has the long form `[#This Row],[Price]` of `@Price`."

	^ (aTableNode text isNil or: [ aTableNode text includes: $@ ])
		  ifTrue: [ aTableNode textWithSeparator: $, ]
		  ifFalse: [ aTableNode text ]
]

{ #category : 'accessing' }
SFExcelFileSyntax >> variablePrefix [

	^ '_xlpm.'
]
