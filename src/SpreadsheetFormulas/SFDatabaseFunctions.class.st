"
I hold the functions that read an area as a table with headers, and a second area as criteria.

	SFLibrary default at: 'DSUM'
"
Class {
	#name : 'SFDatabaseFunctions',
	#superclass : 'SFFunctions',
	#category : 'SpreadsheetFormulas-Functions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Functions'
}

{ #category : 'accessing' }
SFDatabaseFunctions class >> category [

	^ 'Databases'
]

{ #category : 'private' }
SFDatabaseFunctions >> alternativesFrom: criteria in: database [
	"For each row below the headers of the criteria, the column and the criterion of each cell that is not empty. A record must meet all criteria of one of the rows."

	| alternatives written |
	alternatives := (2 to: criteria rows) collect: [ :row | self conditionsFrom: criteria row: row in: database ].
	self conventions emptyCriteriaRowFindsAll ifTrue: [ ^ alternatives ].
	written := alternatives reject: [ :each | each isEmpty ].
	^ written ifEmpty: [ alternatives ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> averageOf: database field: field criteria: criteria [
	"The mean of a field over the records that meet the criteria."

	<formula: 'DAVERAGE(database:matrix, field:value, criteria:matrix)'>
	^ (self sampleOf: field in: database meeting: criteria) mean
]

{ #category : 'functions' }
SFDatabaseFunctions >> columnOf: header in: database [
	"The column with this header, or nil."

	1 to: database columns do: [ :column |
			| own |
			own := database atRow: 1 column: column.
			(own isNotNil and: [ own sfType ~~ #error and: [ self conventions is: own equalTo: header ] ]) ifTrue: [ ^ column ] ].
	^ nil
]

{ #category : 'private' }
SFDatabaseFunctions >> conditionsFrom: criteria row: row in: database [

	| conditions |
	conditions := OrderedCollection new.
	1 to: criteria columns do: [ :column |
		(criteria atRow: row column: column) ifNotNil: [ :value |
			(self columnOf: (criteria atRow: 1 column: column) in: database) ifNotNil: [ :index |
				conditions add: index -> (self criterionFrom: value) ] ] ].
	^ conditions
]

{ #category : 'functions' }
SFDatabaseFunctions >> countAllOf: database field: field criteria: criteria [
	"How many records that meet the criteria have something in a field. Without a field, how many records."

	<formula: 'DCOUNTA(database:matrix, field:value?, criteria:matrix)'>
	^ (self isNoField: field)
		  ifTrue: [ (self rowsOf: database meeting: criteria) size ]
		  ifFalse: [ (self valuesOf: field in: database meeting: criteria) count: [ :each | each isNotNil ] ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> countOf: database field: field criteria: criteria [
	"How many records that meet the criteria have a number in a field. Without a field, how many records."

	<formula: 'DCOUNT(database:matrix, field:value?, criteria:matrix)'>
	^ (self isNoField: field)
		  ifTrue: [ (self rowsOf: database meeting: criteria) size ]
		  ifFalse: [ (self valuesOf: field in: database meeting: criteria) count: [ :each | each sfType == #number ] ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> criterionFrom: aValue [

	^ SFCriterion from: (self conventions criterionOfRecords: aValue) conventions: self conventions
]

{ #category : 'functions' }
SFDatabaseFunctions >> deviationOf: database field: field criteria: criteria [
	"The standard deviation of a field, when the records that meet the criteria are a sample."

	<formula: 'DSTDEV(database:matrix, field:value, criteria:matrix)'>
	^ (self sampleOf: field in: database meeting: criteria) deviation
]

{ #category : 'functions' }
SFDatabaseFunctions >> does: database meet: conditions atRow: row [

	^ conditions allSatisfy: [ :each | each value matches: (database atRow: row column: each key) ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> indexOf: field in: database [
	"The column of a field, by its header or by its number."

	| index |
	index := field isString
		         ifTrue: [ self columnOf: field in: database ]
		         ifFalse: [ (field sfNumberIn: evaluation) truncated ].
	((index ifNil: [ 0 ]) between: 1 and: database columns) ifFalse: [ self failValue: 'the table has no such field' ].
	^ index
]

{ #category : 'functions' }
SFDatabaseFunctions >> isNoField: field [

	^ field isNil or: [ field = 0.0 ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> largestOf: database field: field criteria: criteria [
	"The largest number of a field in the records that meet the criteria. 0 when there is none."

	<formula: 'DMAX(database:matrix, field:value, criteria:matrix)'>
	^ (self numbersOf: field in: database meeting: criteria) ifEmpty: [ 0.0 ] ifNotEmpty: [ :numbers | numbers max ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> numbersOf: field in: database meeting: criteria [

	| numbers |
	numbers := OrderedCollection new.
	(self valuesOf: field in: database meeting: criteria) do: [ :value |
			| type |
			type := value sfType.
			type == #error ifTrue: [ value signal ].
			type == #number ifTrue: [ numbers add: value ] ].
	^ numbers
]

{ #category : 'functions' }
SFDatabaseFunctions >> ownDeviationOf: database field: field criteria: criteria [
	"The standard deviation of a field, when the records that meet the criteria are the whole."

	<formula: 'DSTDEVP(database:matrix, field:value, criteria:matrix)'>
	^ (self sampleOf: field in: database meeting: criteria) ownDeviation
]

{ #category : 'functions' }
SFDatabaseFunctions >> ownVarianceOf: database field: field criteria: criteria [
	"The variance of a field, when the records that meet the criteria are the whole."

	<formula: 'DVARP(database:matrix, field:value, criteria:matrix)'>
	^ (self sampleOf: field in: database meeting: criteria) ownVariance
]

{ #category : 'functions' }
SFDatabaseFunctions >> productOf: database field: field criteria: criteria [
	"The product of a field over the records that meet the criteria."

	<formula: 'DPRODUCT(database:matrix, field:value, criteria:matrix)'>
	^ (self numbersOf: field in: database meeting: criteria)
		  ifEmpty: [ 0.0 ]
		  ifNotEmpty: [ :numbers | numbers inject: 1.0 into: [ :product :each | product * each ] ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> rowsOf: database meeting: criteria [
	"The rows of the records that the criteria let through."

	| alternatives |
	criteria rows < 2 ifTrue: [ self failValue: 'the criteria need a header and a row' ].
	alternatives := self alternativesFrom: criteria in: database.
	^ (2 to: database usedRows) select: [ :row |
		  alternatives anySatisfy: [ :conditions | self does: database meet: conditions atRow: row ] ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> sampleOf: field in: database meeting: criteria [

	^ SFSample on: (self numbersOf: field in: database meeting: criteria)
]

{ #category : 'functions' }
SFDatabaseFunctions >> smallestOf: database field: field criteria: criteria [
	"The smallest number of a field in the records that meet the criteria. 0 when there is none."

	<formula: 'DMIN(database:matrix, field:value, criteria:matrix)'>
	^ (self numbersOf: field in: database meeting: criteria) ifEmpty: [ 0.0 ] ifNotEmpty: [ :numbers | numbers min ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> sumOf: database field: field criteria: criteria [
	"The sum of a field over the records that meet the criteria."

	<formula: 'DSUM(database:matrix, field:value, criteria:matrix)'>
	^ self conventions sumOf: (self numbersOf: field in: database meeting: criteria)
]

{ #category : 'functions' }
SFDatabaseFunctions >> valueOf: database field: field criteria: criteria [
	"The value of a field in the only record that meets the criteria. #VALUE! when there is none, and #NUM! when there are several."

	<formula: 'DGET(database:matrix, field:value, criteria:matrix) -> array'>
	| values |
	values := self valuesOf: field in: database meeting: criteria.
	values isEmpty ifTrue: [ self failValue ].
	values size > 1 ifTrue: [ self failNumber ].
	^ values first
]

{ #category : 'functions' }
SFDatabaseFunctions >> valuesOf: field in: database meeting: criteria [

	| index |
	index := self indexOf: field in: database.
	^ (self rowsOf: database meeting: criteria) collect: [ :row | database atRow: row column: index ]
]

{ #category : 'functions' }
SFDatabaseFunctions >> varianceOf: database field: field criteria: criteria [
	"The variance of a field, when the records that meet the criteria are a sample."

	<formula: 'DVAR(database:matrix, field:value, criteria:matrix)'>
	^ (self sampleOf: field in: database meeting: criteria) variance
]
