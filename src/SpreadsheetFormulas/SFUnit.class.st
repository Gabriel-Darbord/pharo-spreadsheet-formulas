"
I am a unit of the function CONVERT. My factor gives the size of one of me in the basic unit of my group, as an exact fraction where the definition is exact. Temperatures have an offset too.

	(SFUnit named: 'km') factor >>> 1000
"
Class {
	#name : 'SFUnit',
	#superclass : 'Object',
	#instVars : [
		'group',
		'factor',
		'offset',
		'power',
		'prefixes'
	],
	#classInstVars : [
		'units',
		'prefixes',
		'binaryPrefixes'
	],
	#category : 'SpreadsheetFormulas-Computing',
	#package : 'SpreadsheetFormulas',
	#tag : 'Computing'
}

{ #category : 'private' }
SFUnit class >> add: aString group: aSymbol factor: aNumber [
	"Several names of the same unit are separated by spaces."

	self
		add: aString
		group: aSymbol
		factor: aNumber
		prefixes: nil
]

{ #category : 'private' }
SFUnit class >> add: aString group: aSymbol factor: aNumber power: anInteger prefixes: aSymbolOrNil [

	| unit |
	unit := self new
		        setGroup: aSymbol
		        factor: aNumber
		        offset: 0
		        power: anInteger
		        prefixes: aSymbolOrNil.
	(aString substrings: ' ') do: [ :label | units at: label put: unit ]
]

{ #category : 'private' }
SFUnit class >> add: aString group: aSymbol factor: aNumber prefixes: aSymbolOrNil [

	self
		add: aString
		group: aSymbol
		factor: aNumber
		power: 1
		prefixes: aSymbolOrNil
]

{ #category : 'units' }
SFUnit class >> addAreas [
	"The square metre."

	self
		addPower: 2 of: 'm ang in ft yd mi Nmi ly Pica Picapt picapt' group: #area;
		add: 'ar'
		group: #area
		factor: 100
		prefixes: #decimal;
		add: 'ha' group: #area factor: 10000;
		add: 'Morgen' group: #area factor: 2500;
		add: 'uk_acre' group: #area factor: (self inch * 36 raisedTo: 2) * 4840;
		add: 'us_acre' group: #area factor: self surveyMile * self surveyMile / 640
]

{ #category : 'units' }
SFUnit class >> addEnergies [
	"The joule."

	self
		add: 'J'
		group: #energy
		factor: 1
		prefixes: #decimal;
		add: 'e'
		group: #energy
		factor: 1 / (10 raisedTo: 7)
		prefixes: #decimal;
		add: 'c'
		group: #energy
		factor: 4184 / 1000
		prefixes: #decimal;
		add: 'cal'
		group: #energy
		factor: 41868 / 10000
		prefixes: #decimal;
		add: 'eV ev'
		group: #energy
		factor: 1602176634 / (10 raisedTo: 28)
		prefixes: #decimal;
		add: 'Wh wh'
		group: #energy
		factor: 3600
		prefixes: #decimal;
		add: 'HPh hh' group: #energy factor: self horsepower * 3600;
		add: 'flb' group: #energy factor: self poundOfForce * self inch * 12;
		add: 'BTU btu' group: #energy factor: 105505585262 / (10 raisedTo: 8)
]

{ #category : 'units' }
SFUnit class >> addForces [
	"The newton."

	self
		add: 'N'
		group: #force
		factor: 1
		prefixes: #decimal;
		add: 'dyn dy'
		group: #force
		factor: 1 / 100000
		prefixes: #decimal;
		add: 'pond'
		group: #force
		factor: self gravity / 1000
		prefixes: #decimal;
		add: 'lbf' group: #force factor: self poundOfForce
]

{ #category : 'units' }
SFUnit class >> addInformation [
	"The bit."

	self
		add: 'bit'
		group: #information
		factor: 1
		prefixes: #binary;
		add: 'byte'
		group: #information
		factor: 8
		prefixes: #binary
]

{ #category : 'units' }
SFUnit class >> addLengths [
	"The metre."

	self
		add: 'm'
		group: #length
		factor: 1
		prefixes: #decimal;
		add: 'ang'
		group: #length
		factor: 1 / (10 raisedTo: 10)
		prefixes: #decimal;
		add: 'in' group: #length factor: self inch;
		add: 'ft' group: #length factor: self inch * 12;
		add: 'yd' group: #length factor: self inch * 36;
		add: 'mi' group: #length factor: self inch * 63360;
		add: 'Nmi' group: #length factor: 1852;
		add: 'survey_mi' group: #length factor: self surveyMile;
		add: 'ell' group: #length factor: self inch * 45;
		add: 'ly'
		group: #length
		factor: 9460730472580800
		prefixes: #decimal;
		add: 'parsec pc'
		group: #length
		factor: 30856775814671900
		prefixes: #decimal;
		add: 'Pica Picapt picapt' group: #length factor: self inch / 72;
		add: 'pica' group: #length factor: self inch / 6
]

{ #category : 'units' }
SFUnit class >> addMagnetism [
	"The tesla."

	self
		add: 'T'
		group: #magnetism
		factor: 1
		prefixes: #decimal;
		add: 'ga'
		group: #magnetism
		factor: 1 / 10000
		prefixes: #decimal
]

{ #category : 'units' }
SFUnit class >> addMasses [
	"The gram."

	self
		add: 'g'
		group: #mass
		factor: 1
		prefixes: #decimal;
		add: 'u'
		group: #mass
		factor: 166053906660 / (10 raisedTo: 35)
		prefixes: #decimal;
		add: 'grain' group: #mass factor: self pound / 7000;
		add: 'ozm' group: #mass factor: self pound / 16;
		add: 'lbm' group: #mass factor: self pound;
		add: 'stone' group: #mass factor: self pound * 14;
		add: 'cwt shweight' group: #mass factor: self pound * 100;
		add: 'uk_cwt lcwt hweight' group: #mass factor: self pound * 112;
		add: 'ton' group: #mass factor: self pound * 2000;
		add: 'uk_ton LTON brton' group: #mass factor: self pound * 2240;
		add: 'sg' group: #mass factor: self pound * self gravity / (self inch * 12)
]

{ #category : 'private' }
SFUnit class >> addPower: anInteger of: aString group: aSymbol [
	"Square metres from metres: `m2` and `m^2`."

	(aString substrings: ' ') do: [ :label |
			| unit |
			unit := units at: label.
			self
				add: (String streamContents: [ :stream |
						 stream
							 << label;
							 print: anInteger;
							 << ' ';
							 << label;
							 << '^';
							 print: anInteger ])
				group: aSymbol
				factor: (unit factor raisedTo: anInteger)
				power: anInteger
				prefixes: ((unit takesPrefix: 'k') ifTrue: [ #decimal ]) ]
]

{ #category : 'units' }
SFUnit class >> addPowers [
	"The watt."

	self
		add: 'W w'
		group: #power
		factor: 1
		prefixes: #decimal;
		add: 'HP h' group: #power factor: self horsepower;
		add: 'PS' group: #power factor: self gravity * 75
]

{ #category : 'units' }
SFUnit class >> addPressures [
	"The pascal."

	self
		add: 'Pa p'
		group: #pressure
		factor: 1
		prefixes: #decimal;
		add: 'atm at'
		group: #pressure
		factor: 101325
		prefixes: #decimal;
		add: 'mmHg Torr'
		group: #pressure
		factor: 101325 / 760
		prefixes: #decimal;
		add: 'psi' group: #pressure factor: self poundOfForce / (self inch raisedTo: 2)
]

{ #category : 'units' }
SFUnit class >> addSpeeds [
	"The metre per second."

	self
		add: 'm/s m/sec'
		group: #speed
		factor: 1
		prefixes: #decimal;
		add: 'm/h m/hr'
		group: #speed
		factor: 1 / 3600
		prefixes: #decimal;
		add: 'mph' group: #speed factor: self inch * 63360 / 3600;
		add: 'kn' group: #speed factor: 1852 / 3600;
		add: 'admkn' group: #speed factor: self inch * 12 * 6080 / 3600
]

{ #category : 'units' }
SFUnit class >> addTemperatures [
	"The kelvin."

	#( #( 'K kel' 1 1 0 1 ) #( 'C cel' 1 1 5463 20 ) #( 'F fah' 5 9 45967 180 ) #( 'Rank' 5 9 0 1 ) #( 'Reau' 5 4 5463 20 ) ) do: [
			:row |
			| unit |
			unit := self new
				        setGroup: #temperature
				        factor: row second / row third
				        offset: row fourth / row fifth
				        power: 1
				        prefixes: (row first = 'K kel' ifTrue: [ #decimal ]).
			(row first substrings: ' ') do: [ :label | units at: label put: unit ] ]
]

{ #category : 'units' }
SFUnit class >> addTimes [
	"The second."

	self
		add: 'sec s'
		group: #time
		factor: 1
		prefixes: #decimal;
		add: 'mn min' group: #time factor: 60;
		add: 'hr' group: #time factor: 3600;
		add: 'day d' group: #time factor: 86400;
		add: 'yr' group: #time factor: 31557600
]

{ #category : 'units' }
SFUnit class >> addVolumes [
	"The cubic metre."

	| gallon imperial |
	gallon := (self inch raisedTo: 3) * 231.
	imperial := 454609 / (10 raisedTo: 8).
	self
		addPower: 3 of: 'm ang in ft yd mi Nmi ly Pica Picapt picapt pica' group: #volume;
		add: 'l L lt'
		group: #volume
		factor: 1 / 1000
		prefixes: #decimal;
		add: 'tsp' group: #volume factor: gallon / 768;
		add: 'tspm' group: #volume factor: 5 / 1000000;
		add: 'tbs' group: #volume factor: gallon / 256;
		add: 'oz' group: #volume factor: gallon / 128;
		add: 'cup' group: #volume factor: gallon / 16;
		add: 'pt us_pt' group: #volume factor: gallon / 8;
		add: 'qt' group: #volume factor: gallon / 4;
		add: 'gal' group: #volume factor: gallon;
		add: 'uk_pt' group: #volume factor: imperial / 8;
		add: 'uk_qt' group: #volume factor: imperial / 4;
		add: 'uk_gal' group: #volume factor: imperial;
		add: 'barrel' group: #volume factor: gallon * 42;
		add: 'bushel' group: #volume factor: (self inch raisedTo: 3) * 215042 / 100;
		add: 'GRT regton' group: #volume factor: (self inch * 12 raisedTo: 3) * 100;
		add: 'MTON' group: #volume factor: (self inch * 12 raisedTo: 3) * 40
]

{ #category : 'accessing' }
SFUnit class >> binaryPrefixes [

	^ binaryPrefixes ifNil: [
			  binaryPrefixes := Dictionary new.
			  #( 'ki' 'Mi' 'Gi' 'Ti' 'Pi' 'Ei' 'Zi' 'Yi' ) withIndexDo: [ :prefix :index |
				  binaryPrefixes at: prefix put: (1024 raisedTo: index) ].
			  binaryPrefixes ]
]

{ #category : 'constants' }
SFUnit class >> gravity [
	"The standard acceleration, in metres per square second."

	^ 980665 / 100000
]

{ #category : 'constants' }
SFUnit class >> horsepower [
	"Watts: 550 foot-pounds per second."

	^ self poundOfForce * self inch * 12 * 550
]

{ #category : 'constants' }
SFUnit class >> inch [
	"Metres."

	^ 254 / 10000
]

{ #category : 'accessing' }
SFUnit class >> named: aString [
	"The unit, also with a prefix such as `km`, or nil. The case counts."

	| table |
	table := self units.
	table at: aString ifPresent: [ :unit | ^ unit ].
	(1 to: (aString size - 1 min: 2)) do: [ :size |
			| prefix |
			prefix := aString first: size.
			table at: (aString allButFirst: size) ifPresent: [ :unit |
					(self prefixes at: prefix ifAbsent: [ self binaryPrefixes at: prefix ifAbsent: [ nil ] ]) ifNotNil: [ :number |
						(unit takesPrefix: prefix) ifTrue: [ ^ unit withPrefix: number ] ] ] ].
	^ nil
]

{ #category : 'constants' }
SFUnit class >> pound [
	"Grams."

	^ 45359237 / 100000
]

{ #category : 'constants' }
SFUnit class >> poundOfForce [
	"Newtons."

	^ self pound / 1000 * self gravity
]

{ #category : 'accessing' }
SFUnit class >> prefixes [

	^ prefixes ifNil: [
			  prefixes := Dictionary new.
			  'YZEPTGMk' reversed withIndexDo: [ :letter :index | prefixes at: letter asString put: (1000 raisedTo: index) ].
			  'munpfazy' withIndexDo: [ :letter :index | prefixes at: letter asString put: (1000 raisedTo: index negated) ].
			  prefixes
				  at: 'h' put: 100;
				  at: 'e' put: 10;
				  at: 'da' put: 10;
				  at: 'd' put: 1 / 10;
				  at: 'c' put: 1 / 100.
			  prefixes ]
]

{ #category : 'class initialization' }
SFUnit class >> reset [

	<script>
	units := prefixes := binaryPrefixes := nil
]

{ #category : 'constants' }
SFUnit class >> surveyMile [
	"Metres. 39.37 inches of the survey are one metre."

	^ 6336000 / 3937
]

{ #category : 'accessing' }
SFUnit class >> units [

	^ units ifNil: [
			  units := Dictionary new.
			  self
				  addLengths;
				  addAreas;
				  addVolumes;
				  addMasses;
				  addTimes;
				  addSpeeds;
				  addForces;
				  addPressures;
				  addEnergies;
				  addPowers;
				  addMagnetism;
				  addInformation;
				  addTemperatures.
			  units ]
]

{ #category : 'converting' }
SFUnit >> convert: aNumber to: aUnit [
	"Nil when we do not measure the same."

	group == aUnit group ifFalse: [ ^ nil ].
	(offset = 0 and: [ aUnit offset = 0 ]) ifTrue: [
			| ratio |
			ratio := factor / aUnit factor.
			^ ratio >= 1
				  ifTrue: [ aNumber * ratio asFloat ]
				  ifFalse: [ aNumber / (aUnit factor / factor) asFloat ] ].
	^ (aNumber asFraction * factor + offset - aUnit offset / aUnit factor) asFloat
]

{ #category : 'accessing' }
SFUnit >> factor [

	^ factor
]

{ #category : 'accessing' }
SFUnit >> group [
	"What I measure, such as #length."

	^ group
]

{ #category : 'accessing' }
SFUnit >> offset [
	"Where my zero is, in the basic unit. Only temperatures have one."

	^ offset
]

{ #category : 'printing' }
SFUnit >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< $(;
		<< group;
		space;
		print: factor asFloat;
		<< $)
]

{ #category : 'initialization' }
SFUnit >> setGroup: aSymbol factor: aNumber offset: anotherNumber power: anInteger prefixes: aSymbolOrNil [

	group := aSymbol.
	factor := aNumber.
	offset := anotherNumber.
	power := anInteger.
	prefixes := aSymbolOrNil
]

{ #category : 'testing' }
SFUnit >> takesPrefix: aString [
	"The binary prefixes, such as `Ki`, are for bits and bytes only."

	prefixes ifNil: [ ^ false ].
	^ prefixes == #binary or: [ (self class binaryPrefixes includesKey: aString) not ]
]

{ #category : 'converting' }
SFUnit >> withPrefix: aNumber [
	"A thousand metres, or a million square metres."

	^ self class new
		  setGroup: group
		  factor: factor * (aNumber raisedTo: power)
		  offset: offset
		  power: power
		  prefixes: nil
]
