"
# Etl

# Introduction

You work for a company that makes an online multiplayer game called Lexiconia.

To play the game, each player is given 13 letters, which they must rearrange to create words.
Different letters have different point values, since it's easier to create words with some letters than others.

The game was originally launched in English, but it is very popular, and now the company wants to expand to other languages as well.

Different languages need to support different point values for letters.
The point values are determined by how often letters are used, compared to other letters in that language.

For example, the letter 'C' is quite common in English, and is only worth 3 points.
But in Norwegian it's a very rare letter, and is worth 10 points.

To make it easier to add new languages, your team needs to change the way letters and their point values are stored in the game.

# Instructions

Your task is to change the data format of letters and their point values in the game.

Currently, letters are stored in groups based on their score, in a one-to-many mapping.

- 1 point: ""A"", ""E"", ""I"", ""O"", ""U"", ""L"", ""N"", ""R"", ""S"", ""T"",
- 2 points: ""D"", ""G"",
- 3 points: ""B"", ""C"", ""M"", ""P"",
- 4 points: ""F"", ""H"", ""V"", ""W"", ""Y"",
- 5 points: ""K"",
- 8 points: ""J"", ""X"",
- 10 points: ""Q"", ""Z"",

This needs to be changed to store each individual letter with its score in a one-to-one mapping.

- ""a"" is worth 1 point.
- ""b"" is worth 3 points.
- ""c"" is worth 3 points.
- ""d"" is worth 2 points.
- etc.

As part of this change, the team has also decided to change the letters to be lower-case rather than upper-case.

~~~~exercism/note
If you want to look at how the data was previously structured and how it needs to change, take a look at the examples in the test suite.
~~~~

## Instructions append

While readability is preferred over efficiency, there is a solution that avoids multiple input looksups when solving this.

"
Class {
	#name : 'EtlTest',
	#superclass : 'ExercismTest',
	#instVars : [
		'etl'
	],
	#category : 'Exercise@Etl',
	#package : 'Exercise@Etl'
}

{ #category : 'config' }
EtlTest class >> exercise [
	"Answer the configured exercise meta data for this exercise, an ExercismExercise"
	
	^(self createExerciseAfter: ReverseStringTest)
		difficulty: 2;
		topics: #('maps' 'iteration' 'transforming');
		yourself

]

{ #category : 'config' }
EtlTest class >> exerciseTitle [
	"Answer a title of this exercise"
	^ 'ETL'
]

{ #category : 'config' }
EtlTest class >> uuid [
	"Answer a unique id for this exercise"
	^'40fc7a5a-297f-46b0-8b3d-741ba8cdbff3'
]

{ #category : 'config' }
EtlTest class >> version [
	"Generated from specification: 14 December 2026"
	^ '2.0.0'
]

{ #category : 'running' }
EtlTest >> setUp [
	super setUp.
	etl := Etl new
]

{ #category : 'tests' }
EtlTest >> test01_SingleLetter [
	"Tip: Remember to review the class [Comment] tab"
	<exeTestName: 'single letter'>
	<exeTestUUID: '78a7a9f9-4490-4a47-8ee9-5a38bb47d28f'>

	| result |

	result := etl transformLegacy: ((Dictionary new) add: ('1'->#('A')); yourself) .
	self assert: result equals: ((Dictionary new) add: ('a'->1); yourself)
]

{ #category : 'tests' }
EtlTest >> test02_SingleScoreWithMultipleLetters [
	<exeTestName: 'single score with multiple letters'>
	<exeTestUUID: '60dbd000-451d-44c7-bdbb-97c73ac1f497'>

	| result |

	result := etl transformLegacy: ((Dictionary new) add: ('1'->#('A' 'E' 'I' 'O' 'U')); yourself) .
	self assert: result equals: ((Dictionary new) add: ('i'->1); add: ('e'->1); add: ('a'->1); add: ('u'->1); add: ('o'->1); yourself)
]

{ #category : 'tests' }
EtlTest >> test03_MultipleScoresWithMultipleLetters [
	<exeTestName: 'multiple scores with multiple letters'>
	<exeTestUUID: 'f5c5de0c-301f-4fdd-a0e5-df97d4214f54'>

	| result |

	result := etl transformLegacy: ((Dictionary new) add: ('1'->#('A' 'E')); add: ('2'->#('D' 'G')); yourself) .
	self assert: result equals: ((Dictionary new) add: ('g'->2); add: ('a'->1); add: ('d'->2); add: ('e'->1); yourself)
]

{ #category : 'tests' }
EtlTest >> test04_MultipleScoresWithDifferingNumbersOfLetters [
	<exeTestName: 'multiple scores with differing numbers of letters'>
	<exeTestUUID: '5db8ea89-ecb4-4dcd-902f-2b418cc87b9d'>

	| result |

	result := etl transformLegacy: ((Dictionary new) add: ('8'->#('J' 'X')); add: ('4'->#('F' 'H' 'V' 'W' 'Y')); add: ('2'->#('D' 'G')); add: ('5'->#('K')); add: ('3'->#('B' 'C' 'M' 'P')); add: ('1'->#('A' 'E' 'I' 'O' 'U' 'L' 'N' 'R' 'S' 'T')); add: ('10'->#('Q' 'Z')); yourself) .
	self assert: result equals: ((Dictionary new) add: ('g'->2); add: ('z'->10); add: ('s'->1); add: ('l'->1); add: ('e'->1); add: ('x'->8); add: ('q'->10); add: ('j'->8); add: ('c'->3); add: ('v'->4); add: ('o'->1); add: ('h'->4); add: ('a'->1); add: ('t'->1); add: ('m'->3); add: ('f'->4); add: ('y'->4); add: ('r'->1); add: ('k'->5); add: ('d'->2); add: ('w'->4); add: ('p'->3); add: ('i'->1); add: ('b'->3); add: ('u'->1); add: ('n'->1); yourself)
]
