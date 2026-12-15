Extension { #name : 'SequenceableCollection' }

{ #category : '*Exercise@Rectangles' }
SequenceableCollection >> isLineAt: aLineSegment [
	"Answer true, if a LineSegment identifies a valid line in my space.
	Lines can be composed of +,-,| characters, anything else is invalid"

	| expectedChar |
	expectedChar := aLineSegment isRow ifTrue: [ $- ] ifFalse: [ $| ].
	^ aLineSegment points allSatisfy: [ :point |

		| char |
		char := (self at: point x) at: point y.
		char = $+ or: [ char = expectedChar ] ]
]
