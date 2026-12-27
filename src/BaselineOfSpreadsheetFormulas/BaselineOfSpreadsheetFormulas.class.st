"
I say how to load the library. The groups are:

- `Core`: the library, which needs nothing else;
- `Tests`: the library and its tests;
- `Conformance`: the library and the comparisons with LibreOffice and Apache POI. They need data that the scripts of the repository fetch, see `docs/checks.md`.

`default` is `Core`.
"
Class {
	#name : 'BaselineOfSpreadsheetFormulas',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfSpreadsheetFormulas',
	#package : 'BaselineOfSpreadsheetFormulas'
}

{ #category : 'baselines' }
BaselineOfSpreadsheetFormulas >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'SpreadsheetFormulas';
				package: 'SpreadsheetFormulas-Conformance' with: [ spec requires: 'SpreadsheetFormulas' ];
				package: 'SpreadsheetFormulas-Tests' with: [ spec requires: #( 'SpreadsheetFormulas' 'SpreadsheetFormulas-Conformance' ) ].
			spec
				group: 'Core' with: #( 'SpreadsheetFormulas' );
				group: 'Conformance' with: #( 'Core' 'SpreadsheetFormulas-Conformance' );
				group: 'Tests' with: #( 'Conformance' 'SpreadsheetFormulas-Tests' );
				group: 'default' with: #( 'Core' ) ]
]
