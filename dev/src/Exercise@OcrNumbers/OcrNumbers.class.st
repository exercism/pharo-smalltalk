Class {
	#name : 'OcrNumbers',
	#superclass : 'Object',
	#classVars : [
		'DigitsTable'
	],
	#category : 'Exercise@OcrNumbers',
	#package : 'Exercise@OcrNumbers'
}

{ #category : 'internal' }
OcrNumbers class >> digitsStringFrom: aString [
	"Read the digits 'comments' from aString, Answer an OrderedCollection of lines containing the digits segments"

	| input |
	input := ReadStream on: aString.
	(input match: 'characters:')
		ifTrue: [ input next ]
		ifFalse: [ self error: 'character marker not found!' ].

	^ OrderedCollection streamContents: [ :result |
		  [ input atEnd ] whileFalse: [
			  input next.
			  result nextPut: (input nextLine copyUpTo: $') ] ]
]

{ #category : 'accessing' }
OcrNumbers class >> digitsTable [
	
	^ DigitsTable
]

{ #category : 'instance creation' }
OcrNumbers class >> from: aString [ 
	
	self initializeDigitsTableFrom: aString.
	^ self new
]

{ #category : 'internal' }
OcrNumbers class >> imageSize [ 
	
	"Answer a Point, representing the size of an ascii-image digit. x is width, y is height"
	^3@4
]

{ #category : 'internal' }
OcrNumbers class >> initializeDigitsTableFrom: aString [ 
	"Initialise a Dictionary of crc values for each digit character, parsed from aString"

	DigitsTable
		ifNil: [
			DigitsTable := (self parseDigitBlocksFrom: aString)
				inject: Dictionary new
				into: [ :result :digitEntry |
					result
						at: digitEntry value crc16 put: digitEntry key asCharacterDigit;
						yourself ] ]
]

{ #category : 'internal' }
OcrNumbers class >> parseDigitBlocksFrom: aString [
	"Parse aString as series of 3x4 digit ascii images, Answer a Collection of associations mapping the integer digit value, to an Array of row strings for the image"

	| digitLines digitBlocks numberOfDigits |

	numberOfDigits := 10.
	digitLines := self digitsStringFrom: aString.

	digitBlocks := self split: digitLines into: numberOfDigits by: 1.

	^ digitBlocks collectWithIndex: [ :block :i | i % numberOfDigits -> block ]
]

{ #category : 'internal' }
OcrNumbers class >> split: lineStrings into: width by: height [
	"Split row strings of 3x4 digit images into an OrderedCollection of digit blocks (left to right, top to bottom)"

	| charWidth charHeight |
	charWidth := self imageSize x.
	charHeight := self imageSize y.

	^ OrderedCollection streamContents: [ :blocks |
		  1 to: height do: [ :h |
			  | rowBand |
			  rowBand := lineStrings
				             copyFrom: (h - 1) * charHeight + 1
				             to: h * charHeight.
			  1 to: width do: [ :w |
				  | startCol endCol |
				  startCol := (w - 1) * charWidth + 1.
				  endCol := w * charWidth.
				  blocks nextPut: (rowBand collect: [ :row | row copyFrom: startCol to: endCol ]) ] ] ]
]

{ #category : 'exercism' }
OcrNumbers >> convertRows: aCollection [
	"As per exercise, convert aCollection of image line strings, into a string of numbers"
 	| dimensions horizontalGroups verticalGroups digitBlocks |
	
	dimensions := self verifyInput: aCollection.
	horizontalGroups := dimensions x / self class imageSize x.
	verticalGroups := dimensions y / self class imageSize y.

	digitBlocks := self class
		split: aCollection
		into: horizontalGroups
		by: verticalGroups.

	^ String
		streamContents: [ :stream |
			digitBlocks
				doWithIndex: [ :block :i |
					(self shouldSplit: i in: horizontalGroups)
						ifTrue: [ stream nextPut: $, ].
					stream
						nextPut: (self class digitsTable at: block crc16 ifAbsent: [ $? ]) ] ]
]

{ #category : 'exercism' }
OcrNumbers >> shouldSplit: i in: totalGroups [ 
	
	"Answer true, if the i'th image should generate a $, in its output"
	^ i > 1 and: [ i - 1 isDivisibleBy: totalGroups ]
]

{ #category : 'exercism' }
OcrNumbers >> verifyInput: aCollection [

	aCollection size % 4 ~= 0
		ifTrue: [ self error: 'Number of input lines is not a multiple of four' ].
	aCollection first size % 3 ~= 0
		ifTrue: [ self error: 'Number of input columns is not a multiple of three' ].
		
	^(aCollection first size)@(aCollection size)
]
