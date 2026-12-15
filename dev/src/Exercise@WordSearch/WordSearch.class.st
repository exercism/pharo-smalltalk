Class {
	#name : 'WordSearch',
	#superclass : 'Object',
	#instVars : [
		'wordGrid'
	],
	#category : 'Exercise@WordSearch',
	#package : 'Exercise@WordSearch'
}

{ #category : 'accessing' }
WordSearch >> characterAt: aPoint ifInvalid: aFallbackBlock [

	| row col |
	row := aPoint x.
	col := aPoint y.

	(row between: 1 and: wordGrid size) ifFalse: [ ^ aFallbackBlock value ].
	(col between: 1 and: (wordGrid at: row) size) ifFalse: [ ^ aFallbackBlock value ].

	^ (wordGrid at: row) at: col
]

{ #category : 'internal' }
WordSearch >> directions [

	^ (0 @ 0) eightNeighbors
]

{ #category : 'internal' }
WordSearch >> find: aWord at: sourcePoint bearing: bearingPoint ifPresent: aBlock [

	| currentPoint |
	currentPoint := sourcePoint.

	aWord do: [ :char |
		(self characterAt: currentPoint ifInvalid: [ nil ]) = char
			ifFalse: [ ^ self ] ]
	separatedBy: [ currentPoint := currentPoint + bearingPoint ].

	aBlock value: sourcePoint value: currentPoint
]

{ #category : 'internal' }
WordSearch >> initializeWordGridFrom: arrayOfGridRows [

	wordGrid := arrayOfGridRows asArray
]

{ #category : 'internal' }
WordSearch >> searchWordsToSearchFor: aWordCollection grid: aGridCollection [ 

	|  result |	
	self initializeWordGridFrom: aGridCollection.
	result := WordSearchResult new.

	aWordCollection do: [ :word |	
			wordGrid withIndexDo: [ :rowString :row |
				rowString withIndexDo: [ :char :column |
					self directions do: [ :directionPoint | 
					self
						find: word
						at: row @ column
						bearing: directionPoint
						ifPresent: [ :startPoint :endPoint | result at: word put: {startPoint. endPoint.}] ] ]	
					] 
	].
	^ result
]
