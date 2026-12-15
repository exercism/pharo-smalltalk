Class {
	#name : 'ExercismHintRule',
	#superclass : 'ReAbstractRule',
	#category : 'ExercismTools',
	#package : 'ExercismTools'
}

{ #category : 'accessing' }
ExercismHintRule class >> ruleName [

	^ self name asString
]

{ #category : 'accessing' }
ExercismHintRule >> group [
	^'Exercism Hint'
]

{ #category : 'accessing' }
ExercismHintRule >> severity [
	^ #warning

]
