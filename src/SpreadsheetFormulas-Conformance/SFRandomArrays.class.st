"
I make random sheets with much space, where arrays fill other cells. The formulas also find cells with OFFSET, INDIRECT, a name or `A1#`. So an array often fills a cell that another formula reads, takes the space of another array, or reaches itself.

They are for the check of the edits only. LibreOffice has no arrays that fill cells by themselves, so nobody can compare them with it.

```smalltalk
(SFRandomArrays seed: 7) workbook
```
"
Class {
	#name : 'SFRandomArrays',
	#superclass : 'SFRandomSheets',
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'templates' }
SFRandomArrays class >> arrayTemplates [

	^ #( 'SORT(%r)' 'UNIQUE(%r)' 'FILTER(%r,%1<>"",0)' 'TRANSPOSE(%r)' '%r*2' '%r&"x"' 'SEQUENCE(%i)' 'SEQUENCE(1,%i)'
	     'SEQUENCE(2,%i)' 'SEQUENCE(COUNT(%r)+1)' 'SEQUENCE(1,COUNTA(%r)+1)' 'IF(ISBLANK(%c),1,SEQUENCE(%i))'
	     'IF(ISERROR(%c),SEQUENCE(1,%i),%c)' 'IF(%l,%r,%n)' 'OFFSET(%c,1,0,%i,1)' 'INDIRECT("A1:B"&%i)' 'Block' 'Block+1' 'Cell'
	     '%c#' '%c#+1' 'ROW(%r)' )
]

{ #category : 'templates' }
SFRandomArrays class >> readerTemplates [
	"One value from cells that the text of the formula does not name, or from many of them."

	^ #( 'SUM(%r)' 'COUNTA(%r)' 'SUM(%c#)' 'SUM(OFFSET(%c,%i-1,0,%i,1))' 'INDIRECT("B"&%i)' 'SUM(INDIRECT("A1:D"&%i))'
	     'SUM(Block)' 'Cell+1' 'INDEX(%r,%i,1)' 'IF(%l,%c,%c)' '%c+%c' )
]

{ #category : 'accessing' }
SFRandomArrays >> conventions [

	^ SFConventions excel
]

{ #category : 'private' }
SFRandomArrays >> newContentAt: aPlace [
	"More than half of the cells are empty, so that the arrays have space."

	| kind |
	kind := dice next: 100.
	kind <= 60 ifTrue: [ ^ nil ].
	(kind <= 72 or: [ (ranks at: aPlace) <= 5 ]) ifTrue: [ ^ dice pick: self class constants ].
	^ '=' , (self
		   fill: (dice pick: (kind <= 88
					     ifTrue: [ self class arrayTemplates ]
					     ifFalse: [ self class readerTemplates ]))
		   at: aPlace
		   depth: 2)
]

{ #category : 'accessing' }
SFRandomArrays >> workbook [
	"`Block` is an area, and `Cell` is the cell to the left of the formula."

	^ super workbook
		  define: 'Block' as: '=' , names first , '!$B$2:$C$4';
		  define: 'Cell' asFormula: (SFFormula fromString: '=A1' at: 'B1') onSheet: nil;
		  yourself
]
