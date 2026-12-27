"
I check the checks. I put each planted fault into the library and run the comparisons until one of them fails. A fault that no comparison finds is my failure, and so is a comparison that already fails without a fault.

```smalltalk
| check |
check := SFFaultCheck on: { (#edits -> [ SFEditCheck new runFrom: 1 to: 10 edits: 20 ]) }.
check run: SFPlantedFault all.
check report
```

"
Class {
	#name : 'SFFaultCheck',
	#superclass : 'Object',
	#instVars : [
		'checks',
		'found'
	],
	#category : 'SpreadsheetFormulas-Conformance',
	#package : 'SpreadsheetFormulas-Conformance'
}

{ #category : 'instance creation' }
SFFaultCheck class >> on: associations [
	"The name of each comparison, and a block that runs it. The quick ones come first."

	^ self new setChecks: associations
]

{ #category : 'private' }
SFFaultCheck >> failingCheck [
	"The name of the first comparison that fails, or nil."

	^ checks detect: [ :each | each value value isGood not ] ifFound: [ :each | each key ] ifNone: [ nil ]
]

{ #category : 'testing' }
SFFaultCheck >> isGood [

	^ found size > 1 and: [ found associations allSatisfy: [ :each | each key = 'no fault' = each value isNil ] ]
]

{ #category : 'reporting' }
SFFaultCheck >> report [

	^ String streamContents: [ :stream |
			  found keysAndValuesDo: [ :name :check |
					  stream << '- ' << name << ': '.
					  check
						  ifNil: [ stream << 'all comparisons pass' ]
						  ifNotNil: [ stream << 'the comparison "' << check << '" fails' ].
					  stream lf ] ]
]

{ #category : 'running' }
SFFaultCheck >> run: faults [

	found at: 'no fault' put: self failingCheck.
	faults do: [ :fault | found at: fault name put: (fault during: [ self failingCheck ]) ]
]

{ #category : 'initialization' }
SFFaultCheck >> setChecks: associations [

	checks := associations.
	found := OrderedDictionary new
]
