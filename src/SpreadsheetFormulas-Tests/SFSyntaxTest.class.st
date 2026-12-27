"
I test that formulas are read, and written back the same.
"
Class {
	#name : 'SFSyntaxTest',
	#superclass : 'TestCase',
	#category : 'SpreadsheetFormulas-Tests-Syntax',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Syntax'
}

{ #category : 'asserting' }
SFSyntaxTest >> assert: aString in: aSyntax reads: anotherString in: anotherSyntax [
	"The same formula of the cell D5 in two syntaxes. Each is written back as it was."

	| formula other |
	formula := SFFormula fromString: aString syntax: aSyntax at: 'D5'.
	other := SFFormula fromString: anotherString syntax: anotherSyntax at: 'D5'.
	self assert: formula text equals: aString.
	self assert: other text equals: anotherString.
	self assert: (formula textIn: anotherSyntax) equals: anotherString.
	self assert: (other textIn: aSyntax) equals: aString
]

{ #category : 'asserting' }
SFSyntaxTest >> assertWrittenBack: aString [

	self assert: (SFFormula fromString: aString at: 'D5') text equals: aString
]

{ #category : 'asserting' }
SFSyntaxTest >> denyReads: aString at: anInteger [

	self
		should: [ SFFormula fromString: aString ]
		raise: SFSyntaxError
		withExceptionDo: [ :error | self assert: error position equals: anInteger ]
]

{ #category : 'tests - openformula' }
SFSyntaxTest >> testCalc [

	self
		assert: '=SUM($Sales.A1:B2,$''My sheet''.C3)'
		in: SFSyntax calc
		reads: 'of:=SUM([$Sales.A1:.B2];[$''My sheet''.C3])'
		in: SFSyntax openFormula.
	self
		assert: '=$Jan.B2:$Mar.C3+''Other.ods''#$Sales.A1'
		in: SFSyntax calc
		reads: 'of:=[$Jan.B2:$Mar.C3]+[''Other.ods''#$Sales.A1]'
		in: SFSyntax openFormula
]

{ #category : 'tests - excel' }
SFSyntaxTest >> testFormulasAreWrittenBack [

	#( '=A1+1' '=SUM(A1:B2, $C$3 ,"a""b")' '=-2^2%' '=Sheet1!A1:B2' '=''My sheet''!A:C' '=''It''''s''!A1' '=Jan:Mar!B2' '=[Book.xlsx]S!A1'
	   '=''C:\d\[B.xlsx]S 1''!$A$1' '=(A1:A3,C1)' '=A1:A3  B2:B9' '={1,2;-3,"x"}' '={TRUE,#N/A}' '=@A1:A3' '=A1#' '=3:4' '=$A:A'
	   '=Sheet1!#REF!' '=1.50+1E3+.5' '=IF(A1,,2)' '=TRUE' '=  A1 + 1 ' '=LOG10(5)' '=A1:INDEX(B:B,3)' '=#N/A' '=1<>2' '="a"&B1>=3'
	   '=PI()' '=(1+2)*3%%' '=Rate*Sales!Tax' '=sum(1,2)' '=NOFUNCTION(1)' ) do: [ :text | self assertWrittenBack: text ]
]

{ #category : 'tests - openformula' }
SFSyntaxTest >> testLostReference [

	self assert: ((SFFormula fromString: 'of:=[.#REF!]+1' syntax: SFSyntax openFormula) textIn: SFSyntax excel) equals: '=#REF!+1'.
	self assert: ((SFFormula fromString: '=Sales!#REF!+1') textIn: SFSyntax openFormula) equals: 'of:=#REF!+1'
]

{ #category : 'tests - tree' }
SFSyntaxTest >> testMinusBindsMoreThanPower [

	| node |
	node := (SFFormula fromString: '=-2^3^4') node.
	self assert: node right value equals: 4.0.
	self assert: node left left operator equals: $-
]

{ #category : 'tests - openformula' }
SFSyntaxTest >> testNamesWithAnotherMeaning [
	"FDIST has the upper tail in Excel and the lower one in OpenFormula."

	self
		assert: '=FDIST(1,2,3)'
		in: SFSyntax excel
		reads: 'of:=LEGACY.FDIST(1;2;3)'
		in: SFSyntax openFormula.
	self
		assert: ((SFFormula fromString: 'of:=FDIST(1;2;3;1)' syntax: SFSyntax openFormula) textIn: SFSyntax excel)
		equals: '=F.DIST(1,2,3,1)'
]

{ #category : 'tests' }
SFSyntaxTest >> testOldNameForExcel [
	"Excel has CHISQDIST only under its new name, and with a third argument."

	{
		('of:=CHISQDIST(3;2;FALSE())' -> '=CHISQ.DIST(3,2,FALSE())').
		('of:=1+CHISQDIST( [.A1] ;2 )' -> '=1+CHISQ.DIST( A1 ,2 ,TRUE)') } do: [ :each |
			| formula |
			formula := SFFormula fromString: each key syntax: SFSyntax openFormula.
			self assert: (formula textIn: SFSyntax excel) equals: each value.
			self assert: (formula textIn: SFSyntax excelFile) equals: (each value copyReplaceAll: 'CHISQ' with: '_xlfn.CHISQ') ].
	self
		assert: ((SFFormula fromString: '=CHISQDIST(1,2)' syntax: SFSyntax calc) textIn: SFSyntax excel)
		equals: '=CHISQ.DIST(1,2,TRUE)'
]

{ #category : 'tests' }
SFSyntaxTest >> testOldNameIsKept [
	"LibreOffice has CHISQDIST and CHISQ.DIST, which are not the same. A formula that is written back does not change."

	{
		SFSyntax excel.
		SFSyntax excelFile.
		SFSyntax excelR1C1.
		SFSyntax calc } do: [ :syntax |
			| formula |
			formula := SFFormula fromString: '=CHISQDIST(1,2)' syntax: syntax.
			self assert: formula text equals: '=CHISQDIST(1,2)'.
			self assert: (formula textIn: SFSyntax calc) equals: '=CHISQDIST(1,2)'.
			self assert: (formula textIn: SFSyntax openFormula) equals: 'of:=CHISQDIST(1;2)' ].
	self
		assert: ((SFFormula fromString: 'of:=CHISQDIST([.A1];2)' syntax: SFSyntax openFormula) textIn: SFSyntax calc)
		equals: '=CHISQDIST(A1,2)'
]

{ #category : 'tests - openformula' }
SFSyntaxTest >> testOpenFormula [

	self
		assert: '=SUM(A1:B2,Sales!$C$3)'
		in: SFSyntax excel
		reads: 'of:=SUM([.A1:.B2];[$Sales.$C$3])'
		in: SFSyntax openFormula.
	self
		assert: '={1,2;3,4}'
		in: SFSyntax excel
		reads: 'of:={1;2|3;4}'
		in: SFSyntax openFormula.
	self
		assert: '=(A1:A3,C1)'
		in: SFSyntax excel
		reads: 'of:=([.A1:.A3]~[.C1])'
		in: SFSyntax openFormula.
	self
		assert: '=A:A+Jan:Mar!B2'
		in: SFSyntax excel
		reads: 'of:=[.A:.A]+[$Jan.B2:$Mar.B2]'
		in: SFSyntax openFormula.
	self
		assert: '=XLOOKUP(1,2,3)'
		in: SFSyntax excel
		reads: 'of:=COM.MICROSOFT.XLOOKUP(1;2;3)'
		in: SFSyntax openFormula
]

{ #category : 'tests - tree' }
SFSyntaxTest >> testOrderOfOperators [

	| node |
	node := (SFFormula fromString: '=1+2*3=4&5') node.
	self assert: node operator symbol equals: '='.
	self assert: node left operator symbol equals: '+'.
	self assert: node left right operator symbol equals: '*'.
	self assert: node right operator symbol equals: '&'
]

{ #category : 'tests - excel' }
SFSyntaxTest >> testPrefixesOfFiles [

	self
		assert: '=XLOOKUP(1,A:A,B:B)'
		in: SFSyntax excel
		reads: '=_xlfn.XLOOKUP(1,A:A,B:B)'
		in: SFSyntax excelFile.
	self
		assert: '=FILTER(A1#,@B:B)'
		in: SFSyntax excel
		reads: '=_xlfn._xlws.FILTER(_xlfn.ANCHORARRAY(A1),_xlfn.SINGLE(B:B))'
		in: SFSyntax excelFile.
	self assert: (SFFormula fromString: '=_xlfn.XLOOKUP(1,2,3)') text equals: '=XLOOKUP(1,2,3)'
]

{ #category : 'tests - excel' }
SFSyntaxTest >> testR1C1 [

	self
		assert: '=A1+$B$2+D$5+D6'
		in: SFSyntax excel
		reads: '=R[-4]C[-3]+R2C2+R5C+R[1]C'
		in: SFSyntax excelR1C1.
	self
		assert: '=SUM(A1:$B$2,C:C,$2:3)'
		in: SFSyntax excel
		reads: '=SUM(R[-4]C[-3]:R2C2,C[-1],R2:R[-2])'
		in: SFSyntax excelR1C1
]

{ #category : 'tests - tree' }
SFSyntaxTest >> testSameFormula [

	self assert: (SFFormula fromString: '=A1+1') equals: (SFFormula fromString: '=A1+1').
	self assert: (SFFormula fromString: '=A1+1') hash equals: (SFFormula fromString: '=A1+1') hash.
	self deny: (SFFormula fromString: '=A1+1') equals: (SFFormula fromString: '=A1+2')
]

{ #category : 'tests' }
SFSyntaxTest >> testTableOfOpenFormulaForExcel [
	"OpenFormula separates the parts with a semicolon, Excel with a comma."

	| formula |
	formula := SFFormula fromString: 'of:=SUM(Cities[[#Data];[Rate]])' syntax: SFSyntax openFormula.
	self assert: (formula textIn: SFSyntax excel) equals: '=SUM(Cities[[#Data],[Rate]])'.
	self assert: (formula textIn: SFSyntax excelFile) equals: '=SUM(Cities[[#Data],[Rate]])'.
	self assert: (formula textIn: SFSyntax openFormula) equals: 'of:=SUM(Cities[[#Data];[Rate]])'.
	self assert: ((SFFormula fromString: '=SUM(Cities[[a;b]:[c]])') textIn: SFSyntax excel) equals: '=SUM(Cities[[a;b]:[c]])'
]

{ #category : 'tests - excel' }
SFSyntaxTest >> testTables [

	#( '=Sales[@Price]*2' '=[@Price]' '=Sales[[#Headers],[a b]:[c]]' '=Sales[]' '=Sales[#Totals]' '=Sales[a''[b'']]' ) do: [ :text |
		self assertWrittenBack: text ].
	self assert: (SFFormula fromString: '=Sales[a''[b'']]') node firstColumn equals: 'a[b]'.
	self assert: ((SFFormula fromString: '=Sales[@Price]') textIn: SFSyntax excelFile) equals: '=Sales[[#This Row],[Price]]'
]

{ #category : 'tests - openformula' }
SFSyntaxTest >> testUnionAsArgumentGetsParentheses [

	self
		assert: ((SFFormula fromString: 'of:=SUM([.A1]~[.B2];1)' syntax: SFSyntax openFormula) textIn: SFSyntax excel)
		equals: '=SUM((A1,B2),1)'
]

{ #category : 'tests - excel' }
SFSyntaxTest >> testVariables [

	self
		assert: '=LET(x,1,LAMBDA(y,x+y)(2))'
		in: SFSyntax excel
		reads: '=_xlfn.LET(_xlpm.x,1,_xlfn.LAMBDA(_xlpm.y,_xlpm.x+_xlpm.y)(2))'
		in: SFSyntax excelFile.
	self
		assert: '=LAMBDA(x,[y],x)(1)'
		in: SFSyntax excel
		reads: '=_xlfn.LAMBDA(_xlpm.x,_xlop.y,_xlpm.x)(1)'
		in: SFSyntax excelFile
]

{ #category : 'tests - errors' }
SFSyntaxTest >> testWhatIsNoFormula [

	self denyReads: '=1+' at: 4.
	self denyReads: '=SUM(1' at: 7.
	self denyReads: '=(1' at: 4.
	self denyReads: '="a' at: 4.
	self denyReads: '=1 2' at: 4.
	self denyReads: '={1,2;3}' at: 9.
	self denyReads: '={A1}' at: 5.
	self denyReads: '=#NOERROR!' at: 2.
	self denyReads: '' at: 1
]

{ #category : 'tests - openformula' }
SFSyntaxTest >> testWordOperators [
	"LibreOffice accepts AND between two values."

	| formula |
	formula := SFFormula fromString: 'of:=([.A1]=1)AND([.B1]=2)' syntax: SFSyntax openFormula.
	self assert: formula text equals: 'of:=([.A1]=1)AND([.B1]=2)'.
	self assert: (formula textIn: SFSyntax excel) equals: '=AND((A1=1),(B1=2))'
]
