"
I say how to load the library. The groups are:

- `Core`: the library, which needs nothing else;
- `Tests`: the library and its tests.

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
				package: 'SpreadsheetFormulas-Tests' with: [ spec requires: 'SpreadsheetFormulas' ].
			spec
				group: 'Core' with: #( 'SpreadsheetFormulas' );
				group: 'Tests' with: #( 'Core' 'SpreadsheetFormulas-Tests' );
				group: 'default' with: #( 'Core' ) ]
]
