"
The TwoFer exercise introduces you to calling between methods.
For practice, your '#who'  method should reuse your  '#who:'  method. 
"
Class {
	#name : 'ExercismHintTwoFerReuseRule',
	#superclass : 'ExercismHintRule',
	#category : 'ExercismTools',
	#package : 'ExercismTools'
}

{ #category : 'testing-interest' }
ExercismHintTwoFerReuseRule class >> checksMethod [
	^true
]

{ #category : 'running' }
ExercismHintTwoFerReuseRule >> basicCheck: aCompiledMethod [

^ aCompiledMethod methodClass name = #TwoFer
        and: [ aCompiledMethod selector = #who
        and: [ (aCompiledMethod sendsSelector: #who:) not ] ]
]

{ #category : 'accessing' }
ExercismHintTwoFerReuseRule >> name [
	^ 'Exercism: Method #who should reuse method #who: '
]
