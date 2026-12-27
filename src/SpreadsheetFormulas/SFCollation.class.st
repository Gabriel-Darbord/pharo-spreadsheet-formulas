"
I compare texts as spreadsheets sort them: signs, then digits, then letters, and `a` before `B`. An accent counts only when the letters are the same.

	SFCollation compare: 'Zoe' with: 'anna' ""1""
"
Class {
	#name : 'SFCollation',
	#superclass : 'Object',
	#classVars : [
		'Weights'
	],
	#category : 'SpreadsheetFormulas-Conventions',
	#package : 'SpreadsheetFormulas',
	#tag : 'Conventions'
}

{ #category : 'private' }
SFCollation class >> accentedLetters [

	^ Dictionary new
		  at: $a put: #( 224 225 226 227 228 229 257 259 261 );
		  at: $c put: #( 231 263 265 267 269 );
		  at: $d put: #( 271 );
		  at: $e put: #( 232 233 234 235 275 277 279 281 283 );
		  at: $g put: #( 285 287 289 291 );
		  at: $h put: #( 293 );
		  at: $i put: #( 236 237 238 239 297 299 301 303 );
		  at: $j put: #( 309 );
		  at: $k put: #( 311 );
		  at: $l put: #( 314 316 318 );
		  at: $n put: #( 241 324 326 328 );
		  at: $o put: #( 242 243 244 245 246 333 335 337 );
		  at: $r put: #( 341 343 345 );
		  at: $s put: #( 347 349 351 353 );
		  at: $t put: #( 355 357 );
		  at: $u put: #( 249 250 251 252 361 363 365 367 369 371 );
		  at: $w put: #( 373 );
		  at: $y put: #( 253 255 375 );
		  at: $z put: #( 378 380 382 );
		  collect: [ :codes | codes collect: [ :code | Character codePoint: code ] ]
]

{ #category : 'comparing' }
SFCollation class >> compare: aString with: anotherString [
	"-1, 0 or 1. Upper and lower case are the same."

	| first second difference |
	aString = anotherString ifTrue: [ ^ 0 ].
	1 to: (aString size min: anotherString size) do: [ :index |
			first := aString at: index.
			second := anotherString at: index.
			first == second ifFalse: [
					difference := (self weightOf: first) - (self weightOf: second).
					difference = 0 ifFalse: [ ^ difference sign ] ] ].
	aString size = anotherString size ifFalse: [ ^ (aString size - anotherString size) sign ].
	^ self compareAccentsOf: aString with: anotherString
]

{ #category : 'private' }
SFCollation class >> compareAccentsOf: aString with: anotherString [

	aString with: anotherString do: [ :first :second |
			| difference |
			difference := first asLowercase codePoint - second asLowercase codePoint.
			difference = 0 ifFalse: [ ^ difference sign ] ].
	^ 0
]

{ #category : 'private' }
SFCollation class >> computeWeights [
	"Signs come first, in the order of the root collation of Unicode, then the digits, then the letters. A letter with an accent weighs as the letter."

	| weights |
	weights := (0 to: 383) collect: [ :code | (Character codePoint: code) asLowercase codePoint + 5000 ].
	' _-,;:!?.''"()[]{}@*/\&#%`^+<=>|~$0123456789abcdefghijklmnopqrstuvwxyz' withIndexDo: [ :character :index |
			weights at: character codePoint + 1 put: 100 + index.
			weights at: character asUppercase codePoint + 1 put: 100 + index ].
	self accentedLetters keysAndValuesDo: [ :letter :accented |
			accented do: [ :character |
					weights at: character codePoint + 1 put: (weights at: letter codePoint + 1).
					character asUppercase codePoint < 384 ifTrue: [
						weights at: character asUppercase codePoint + 1 put: (weights at: letter codePoint + 1) ] ] ].
	^ weights
]

{ #category : 'comparing' }
SFCollation class >> is: aString sameAs: anotherString [

	aString size = anotherString size ifFalse: [ ^ false ].
	aString
		with: anotherString
		do: [ :first :second | first == second ifFalse: [ first asLowercase == second asLowercase ifFalse: [ ^ false ] ] ].
	^ true
]

{ #category : 'private' }
SFCollation class >> weightOf: aCharacter [

	| code |
	code := aCharacter codePoint.
	^ code < 384
		  ifTrue: [ self weights at: code + 1 ]
		  ifFalse: [ aCharacter asLowercase codePoint + 10000 ]
]

{ #category : 'private' }
SFCollation class >> weights [

	^ Weights ifNil: [ Weights := self computeWeights ]
]
