"
I write sheets as a flat OpenDocument file (`.fods`), without any value beside the formulas: LibreOffice has to compute them.

```smalltalk
String streamContents: [ :stream | (SFFlatFile on: stream) writeAll: { SFRandomSheets seed: 7 } ]
```
"
Class {
	#name : 'SFFlatFile',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'instance creation' }
SFFlatFile class >> on: aStream [

	^ self new setStream: aStream
]

{ #category : 'private' }
SFFlatFile >> cellOfText: aString [

	(aString beginsWith: '=') ifTrue: [
			^ '<table:table-cell table:formula="{1}"/>' format:
				  { (self escape: ((SFFormula fromString: aString) textIn: SFSyntax openFormula)) } ].
	^ '<table:table-cell office:value-type="string"><text:p>{1}</text:p></table:table-cell>' format:
		  { ((self escape: aString) copyReplaceAll: ' ' with: '<text:s/>') }
]

{ #category : 'private' }
SFFlatFile >> escape: aString [

	^ String streamContents: [ :output |
			  aString do: [ :each |
					  each
						  caseOf: {
								  ([ $& ] -> [ output << '&amp;' ]).
								  ([ $< ] -> [ output << '&lt;' ]).
								  ([ $> ] -> [ output << '&gt;' ]).
								  ([ $" ] -> [ output << '&quot;' ]) }
						  otherwise: [ output nextPut: each ] ] ]
]

{ #category : 'initialization' }
SFFlatFile >> setStream: aStream [

	stream := aStream
]

{ #category : 'writing' }
SFFlatFile >> writeAll: someRandomSheets [
	"The settings are those of `SFRandomSheets>>#conventions`. LibreOffice reads a logical value as a number when its cell has no format for logical values, so the file has a style for them."

	self writeLine: '<?xml version="1.0" encoding="UTF-8"?>'.
	self writeLine:
		'<office:document xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:table="urn:oasis:names:tc:opendocument:xmlns:table:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" xmlns:number="urn:oasis:names:tc:opendocument:xmlns:datastyle:1.0" xmlns:of="urn:oasis:names:tc:opendocument:xmlns:of:1.2" office:version="1.3" office:mimetype="application/vnd.oasis.opendocument.spreadsheet">'.
	self writeLine:
		'<office:automatic-styles><number:boolean-style style:name="N1"><number:boolean/></number:boolean-style><style:style style:name="logical" style:family="table-cell" style:data-style-name="N1"/></office:automatic-styles>'.
	self writeLine: '<office:body><office:spreadsheet>'.
	self writeLine:
		'<table:calculation-settings table:case-sensitive="false" table:automatic-find-labels="false" table:use-regular-expressions="false" table:use-wildcards="true"/>'.
	someRandomSheets do: [ :each | self writeSheetsOf: each ].
	self writeLine: '</office:spreadsheet></office:body></office:document>'
]

{ #category : 'writing' }
SFFlatFile >> writeCell: aContent [

	stream << (aContent sfType
		 caseOf: {
				 ([ #empty ] -> [ '<table:table-cell/>' ]).
				 ([ #number ] -> [ '<table:table-cell office:value-type="float" office:value="{1}"/>' format: { aContent printString } ]).
				 ([ #logical ] -> [
					  '<table:table-cell table:style-name="logical" office:value-type="boolean" office:boolean-value="{1}"/>' format:
						  { aContent printString } ]) }
		 otherwise: [ self cellOfText: aContent ])
]

{ #category : 'writing' }
SFFlatFile >> writeLine: aString [

	stream
		<< aString;
		lf
]

{ #category : 'writing' }
SFFlatFile >> writeSheetsOf: aRandomSheets [

	aRandomSheets names withIndexDo: [ :name :sheet |
			stream << '<table:table table:name="' << name << '">'.
			stream lf.
			1 to: aRandomSheets rows do: [ :row |
					stream << '<table:table-row>'.
					1 to: aRandomSheets columns do: [ :column |
							self writeCell: (aRandomSheets contentAt: {
										 sheet.
										 row.
										 column }) ].
					self writeLine: '</table:table-row>' ].
			self writeLine: '</table:table>' ]
]
