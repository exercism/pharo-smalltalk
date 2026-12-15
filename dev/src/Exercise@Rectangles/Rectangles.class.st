"
Mentor notes:

- this solution identifies potential rectangles, by searching for + corners in a matrix, deriving valid rectangle permuations from them, and then checking if those derived rectangles actually have lines joining the corners
- this solution had to use a new Region object, as Rectangles optimise their coordinates
"
Class {
	#name : 'Rectangles',
	#superclass : 'Object',
	#category : 'Exercise@Rectangles',
	#package : 'Exercise@Rectangles'
}

{ #category : 'helper' }
Rectangles >> getAllRectangleCornersIn: matrix [

	^ (1 to: matrix size) flatCollect: [ :r |

		| row |
		row := matrix at: r.
		(1 to: row size)
			select: [ :c | (row at: c) = $+ ]
			thenCollect: [ :c | r @ c ] ]
]

{ #category : 'helper' }
Rectangles >> possibleRectangleRegionsIn: matrix [
	"Answer all possible Regions in the matrix, where there could be a rectangle"

	| corners |
	corners := self getAllRectangleCornersIn: matrix.

	^ (corners flatCollect: [ :corner |
		(self potentialLowerCornersFor: corner given: corners)
			collect: [ :lc | corner region: lc ]
			thenSelect: [ :region | region isValid ] ]) asSet
]

{ #category : 'helper' }
Rectangles >> potentialLowerCornersFor: topLeftCorner given: corners [
	^ corners
		reject: [ :corner | 
			corner = topLeftCorner | (corner x < topLeftCorner x)
				| (corner y < topLeftCorner y) ]
]

{ #category : 'exercism' }
Rectangles >> rectanglesFromStrings: aCollection [
	"Answer the number of rectangles recognized in aCollection of Strings"

	aCollection ifEmpty: [ ^ 0 ].
		
	^(self possibleRectangleRegionsIn: aCollection) count: [ :region | 
		region definesRectangleIn: aCollection ]
		
]
