"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFDistributionFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFDistributionFunctionsTest >> testBetaNearItsEnd [
	"The exact value was computed with 50 digits. beta must keep all its digits when it is added to alpha."

	self
		assert: ((book valueOf: '=BETA.DIST(0.999999999999999,60,0.3,FALSE)') / 36060237507.147263 - 1.0) abs < 1.0e-14
		description: 'the last digits are lost'
]

{ #category : 'tests' }
SFDistributionFunctionsTest >> testDiscrete [

	self
		assert: '=BINOM.DIST(6,10,0.5,FALSE)' isNear: 0.205078125;
		assert: '=BINOM.DIST.RANGE(60,0.75,45,50)' isNear: 0.523629793471873 places: 10;
		assert: '=BINOM.INV(6,0.5,0.75)' gives: 4;
		assert: '=NEGBINOM.DIST(10,5,0.25,FALSE)' isNear: 0.0550486603751779 places: 12;
		assert: '=NEGBINOM.DIST(10,5,0.25,TRUE)' isNear: 0.313514058478176 places: 10;
		assert: '=HYPGEOM.DIST(1,4,8,20,TRUE)' isNear: 0.4654282765737874;
		assert: '=POISSON.DIST(2,5,TRUE)' isNear: 0.12465201948308113
]

{ #category : 'tests' }
SFDistributionFunctionsTest >> testGammaFamily [

	self
		assert: '=GAMMA(2.5)' isNear: 1.329340388179137;
		assert: '=GAMMALN(4)' isNear: 1.791759469228055;
		assert: '=GAMMA.DIST(10.00001131,9,2,FALSE)' isNear: 0.032639 places: 6;
		assert: '=GAMMA.DIST(10.00001131,9,2,TRUE)' isNear: 0.068094 places: 6;
		assert: '=GAMMA.INV(0.068094,9,2)' isNear: 10.0000112 places: 6;
		assert: '=CHISQ.DIST(0.5,1,TRUE)' isNear: 0.5204998778130465;
		assert: '=CHISQ.INV.RT(0.050001,10)' isNear: 18.306973 places: 6;
		assert: '=EXPON.DIST(0.2,10,TRUE)' isNear: 0.8646647167633873;
		assert: '=WEIBULL.DIST(105,20,100,TRUE)' isNear: 0.9295813900692769;
		assert: '=BETA.DIST(2,8,10,TRUE,1,3)' isNear: 0.6854705810547 places: 10;
		assert: '=BETA.INV(0.685470581,8,10,1,3)' isNear: 2 places: 7;
		assert: '=LOGNORM.DIST(4,3.5,1.2,TRUE)' isNear: 0.0390835557068005 places: 10
]

{ #category : 'tests' }
SFDistributionFunctionsTest >> testNormal [

	self
		assert: '=NORM.DIST(42,40,1.5,TRUE)' isNear: 0.9087887802741321;
		assert: '=NORM.DIST(42,40,1.5,FALSE)' isNear: 0.10934004978399577;
		assert: '=NORM.INV(0.908789,40,1.5)' isNear: 42.00000201 places: 7;
		assert: '=NORM.S.DIST(1.333333,TRUE)' isNear: 0.90878872560409 places: 10;
		assert: '=NORM.S.INV(0.9088)' isNear: 1.33340 places: 5;
		assert: '=STANDARDIZE(42,40,1.5)' isNear: 1.3333333333333333;
		assert: '=PHI(0.75)' isNear: 0.30113743215480443;
		assert: '=GAUSS(2)' isNear: 0.47724986805182079;
		assert: '=ERF(0.745)' isNear: 0.7079289200957377;
		assert: '=ERFC(1)' isNear: 0.15729920705028513
]

{ #category : 'tests' }
SFDistributionFunctionsTest >> testStudentAndFisher [

	self
		assert: '=T.DIST.2T(1.959999998,60)' isNear: 0.054644929975921 places: 9;
		assert: '=T.DIST(60,1,TRUE)' isNear: 0.99469533 places: 8;
		assert: '=T.INV(0.75,2)' isNear: 0.816496580927726;
		assert: '=T.INV.2T(0.546449,60)' isNear: 0.606533075825759 places: 9;
		assert: '=F.DIST(15.2069,6,4,TRUE)' isNear: 0.99 places: 5;
		assert: '=F.INV(0.01,6,4)' isNear: 0.10930991 places: 7;
		assert: '=F.INV.RT(0.01,6,4)' isNear: 15.20686486 places: 7
]

{ #category : 'tests' }
SFDistributionFunctionsTest >> testTests [

	self put: #( #( 58 11 10 ) #( 35 25 23 ) #( 45.35 17.56 16.09 ) #( 47.65 18.44 16.91 ) ).
	self
		assert: '=CHISQ.TEST(A1:C2,A3:C4)' isNear: 0.000308192 places: 7;
		assert: '=T.TEST({3,4,5,8,9,1,2,4,5},{6,19,3,2,14,4,5,17,1},2,1)' isNear: 0.196015785 places: 8;
		assert: '=F.TEST({6,7,9,15,21},{20,28,31,38,40})' isNear: 0.64831785 places: 7;
		assert: '=Z.TEST({3,6,7,8,6,5,4,2,1,9},4)' isNear: 0.090574197 places: 8;
		assert: '=CONFIDENCE.NORM(0.05,2.5,50)' isNear: 0.692951912 places: 8;
		assert: '=CONFIDENCE.T(0.05,1,50)' isNear: 0.284196855 places: 8;
		assert: '=FISHER(0.75)' isNear: 0.9729550745276566;
		assert: '=FISHERINV(0.972955)' isNear: 0.749999967 places: 8;
		assert: '=PROB({0,1,2,3},{0.2,0.3,0.1,0.4},1,3)' isNear: 0.8
]
