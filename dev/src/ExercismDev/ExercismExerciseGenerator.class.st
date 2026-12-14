"
I am the source code generator for creating test class with test cases that are generated out of problem specifications. Generated tests are then used for exercism compatible source files that can be checked into the exercism/pharo project for students to download.

You need to have checked out the exercism problem-specifications to point the generator to, to get the test case definitions.

## Generate new exercises
To prompt user with choosing directory with problem specifications and generate: 
`ExercismExerciseGenerator generate`

To generate individual exercise from problem specification:
`ExercismExerciseGenerator new generateExerciseFrom: 'path-to-problem-specifications/exercises/exercise-slug' asFileReference`

## Regenerating existing exercises
Use only when need to update tests from problem specifications, existing class will be used in existing exercise package, only test methods will be overwritten (UUID and other methods will remain same).
`ExercismExerciseGenerator new regenerateExistingExercisesFrom: 'path-to-problem-specifications/exercises' asFileReference`

When working just on specific exercise - its update:
`ExercismExerciseGenerator new regenerateExerciseFrom: 'path-to-problem-specifications/exercises/exercise-slug' asFileReference`
"
Class {
	#name : 'ExercismExerciseGenerator',
	#superclass : 'Object',
	#instVars : [
		'numberGenerated',
		'exerciseDirReference',
		'testJson',
		'regenerateExisting',
		'existingAppendInfo'
	],
	#classVars : [
		'DefaultPath'
	],
	#category : 'ExercismDev-TestGenerator',
	#package : 'ExercismDev',
	#tag : 'TestGenerator'
}

{ #category : 'examples' }
ExercismExerciseGenerator class >> convertLegacyTagsToPackages [

	ExercismManager legacyExercismPackage classTags do: [ :t | t promoteAsExercismPackage ]
]

{ #category : 'examples' }
ExercismExerciseGenerator class >> defaultPath [

	^ DefaultPath ifNil: [ self defaultPath: ExercismGenerator defaultPath]
]

{ #category : 'examples' }
ExercismExerciseGenerator class >> defaultPath: pathString [
	^ DefaultPath := pathString
]

{ #category : 'examples' }
ExercismExerciseGenerator class >> generate [
	"This is the entry point for generating exercism compatible source files that can be checked into
	the exercism/pharo project. e.g. self generate"

	<example>
	| path |
	path := UIManager default
		chooseDirectory: 'Select the /exercises location in a full Exercism/problem-specifications git project'
		path: self defaultPath.
		
	path ifNotNil: [ self new generateFrom: path ]
]

{ #category : 'examples' }
ExercismExerciseGenerator class >> worldMenuCommandOn: aBuilder [
	<worldMenu>
	
	(aBuilder item: 'Generate test exercises')
		parent: #Exercism;
		order: 150.0;
		action: [ self generate ];
		"iconName: templateCommand defaultMenuIconName;"
		help: 'Generate exercises from the canonical problem-description'.
		"withSeparatorBefore"
]

{ #category : 'examples' }
ExercismExerciseGenerator class >> writeLegacyPackageBaselineNames [
	(ExercismManager legacyExercismPackage classTags collect: [ :t | t name ])
		asSortedCollection
		do: [ :n | 
			Transcript
				cr;
				show: '''Exercise@' , n , '''' ]
]

{ #category : 'internal' }
ExercismExerciseGenerator >> canOverwriteExisting [

	^ self regenerateExisting or: [self exerciseTestAlreadyExists not]
]

{ #category : 'internal' }
ExercismExerciseGenerator >> compile: sourceCode classified: protocol atClass: aClass allowUndeclared: aBool [
	"This is helper method for method generation for test class, since it should also allow 
	 generating methods with unknown globals, as this will imply solution class generation
	 E.g. setUp of test case will require 'instance := MySolution new', 
	 students will generate solution class on the fly. 
	"
	|methodInstaller method compiler|
	
	sourceCode ifEmpty: [ Error signal: 'The source code should not be empty' ].
	
	methodInstaller := aClass  methodInstaller
			   logged: aClass shouldLogSource;
			   changeStamp: DateAndTime now;
			   protocol: protocol.

	compiler := aClass compiler
		            source: sourceCode;
		            "compatibility: permit undeclared if no requestor"
		            permitUndeclared: aBool;
		            permitFaulty: false.
	method := compiler compileOrFail.
	methodInstaller install: method into: aClass compiler: compiler.
	^ method selector
]

{ #category : 'internal' }
ExercismExerciseGenerator >> defaultPackageName [
	^ 'ExercismWIP'
]

{ #category : 'generation' }
ExercismExerciseGenerator >> ensureCreateExerciseWIPPackage [
	
	"WIP package with exercises"
	(PackageOrganizer default
		includesPackageNamed: self defaultPackageName)
			ifFalse: [ PackageOrganizer default createPackageNamed: self defaultPackageName ]
]

{ #category : 'accessing' }
ExercismExerciseGenerator >> exerciseDirReference [

	^ exerciseDirReference
]

{ #category : 'accessing' }
ExercismExerciseGenerator >> exerciseDirReference: anObject [

	exerciseDirReference := anObject
]

{ #category : 'generation' }
ExercismExerciseGenerator >> exerciseDirectoriesDo: exerciseGenerateBlock [
	
	self class defaultPath entries 
		select: #isDirectory 
		thenDo: [:dirEntry | exerciseGenerateBlock value: dirEntry ]
]

{ #category : 'internal' }
ExercismExerciseGenerator >> exerciseIsDeprecated [

	^ self exerciseDirReference fileNames includes: '.deprecated'
]

{ #category : 'internal' }
ExercismExerciseGenerator >> exerciseTestAlreadyExists [

	^ Smalltalk hasClassNamed: self testClassName 
]

{ #category : 'internal' }
ExercismExerciseGenerator >> exerciseTitleString [

	| metadataContents |
	"obtain exercise title string from metadata.toml file of problem specification"
	metadataContents := (self exerciseDirReference / 'metadata.toml') contents.
	^ (metadataContents lines first splitOn: '=') second trimBoth copyWithout: $"
]

{ #category : 'internal' }
ExercismExerciseGenerator >> exerciseVariableName [

	^ self testNameCamelCased asValidSelector asString
]

{ #category : 'accessing' }
ExercismExerciseGenerator >> existingAppendInfo [

	^ existingAppendInfo ifNil: [ 'TBD' ] ifNotNil: [ existingAppendInfo ]
]

{ #category : 'accessing' }
ExercismExerciseGenerator >> existingAppendInfo: aString [

	existingAppendInfo := aString
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateExerciseCommentFor: testClass [
	| comment  |
	
	comment := String streamContents: [:outStream |
		outStream 
			<< '# ' << self testNameCamelCased; cr; cr;
			<< self testDescription; cr;
			<< ExercismExercise appendMarker; cr; cr;
			<< self existingAppendInfo; cr
	].
	"write comment to test class"
	testClass comment: comment.
	
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateExerciseFrom: aFileSystemReference [
	| testClass |
	
	"this is needed, from exercise directory all artefacts will be obtained"
	self exerciseDirReference: aFileSystemReference.
	
	self hasValidTestDecriptions ifFalse: [^ self log: 'does not contain any test descriptions (skipping).' for: aFileSystemReference basename ].
	
	self exerciseIsDeprecated 
		ifTrue: [ ^self log: 'is deprecated (skipping)' for: self testClassName  ].

	
	self canOverwriteExisting 
	 ifFalse: [ ^self log: 'exercise test class already exists (skipping).' for: self testClassName ].
	
	"before generating test class, read existing append information, in case of re-generation"
	self setupAppendInfoFromExistingTestClass.
	
	testClass := self generateTestClass.					
	self generateSetupFor: testClass.
	self generateTestMethodsFor: testClass.
	self generateMetaDataFor: testClass.
	
	self numberGenerated: self numberGenerated + 1.
	self log: 'successfully created.' for: self testClassName

]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateExerciseTitleFor: testClass [
	| source |
	
	source := String streamContents: [:outStream |
		outStream 
			<< 'exerciseTitle'; cr; tab; 
			<< '"Answer a title of this exercise"'; cr; tab;
			<< ('^ ''{1}''' format: {self exerciseTitleString}) 
	].
	
	testClass class compile: source classified: 'config'
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateFrom: filePathReference [
	
	"set default path from parameter"
	self class defaultPath: filePathReference.

	"create WIP package for exercises, if missing"
	self ensureCreateExerciseWIPPackage.
	
	self traceCr: 'Generating new TestCases from specification: ', filePathReference printString.
			
	self numberGenerated: 0.
	
	self exerciseDirectoriesDo: [:dirEntry | self generateExerciseFrom: dirEntry reference ].
		
	self 
		traceCr: ('Generation complete. Created {1} Tests!'
			format: {self numberGenerated})
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateMetaDataFor: testClass [
	
	"write commment with exercise info to class"
	self generateExerciseCommentFor: testClass.
	
	"Create UUID and version, only if creating new exercise (not regenerating existing)"
	self regenerateExisting ifTrue: [ ^ self ].
	
	"compile method with uuid"
	self generateUUIDMethodFor: testClass.
	
	"compile method with version"
	self generateVersionMethodFor: testClass.
	
	"compile method with title string"
	self generateExerciseTitleFor: testClass.
	
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateSetupFor: testClass [
	|  src |
	
	src := String streamContents: [:outStream |
		outStream 
			<< 'setUp'; cr;
			tab; << 'super setUp.'; cr; 
			tab; << self exerciseVariableName; << ' := '; << self testNameCamelCased; << ' new'.
	].

	self compile: src classified: 'running' atClass: testClass allowUndeclared: true.
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateTestClass [

	^ ExercismTest << self testClassName asSymbol
		slots: {self exerciseVariableName asSymbol};
		sharedVariables: {};
		package: self packageNameForTestClass;
		install
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateTestMethodsFor: testClass [
	| testMethodGenerator |
	
	testMethodGenerator := ExercismTestMethodGenerator uniqueInstance.
	
	"reset counter of test methods"
	testMethodGenerator resetTestCounter.
	
	"generate tests from json specification"
	(self testJson at: 'cases')
	do: [ :testCaseJson | 
		testMethodGenerator 
			testClass: testClass;
			testCaseJson: testCaseJson;
			testVariable: self exerciseVariableName;
			testPrefix: '';
			generateTests.
	]
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateUUIDMethodFor: testClass [
	| source |
	
	source := String streamContents: [:outStream |
		outStream 
			<< 'uuid'; cr; tab; 
			<< '"Answer a unique id for this exercise"'; cr; tab;
			<< ('^''{1}''' format: {self nextUUID printString}) 
	].
	testClass class compile: source classified: 'config'.
]

{ #category : 'generation' }
ExercismExerciseGenerator >> generateVersionMethodFor: testClass [
	| source |
	
	source := String streamContents: [:outStream  |
		outStream 
			<< 'version'; cr; tab; 
			<< ('"Generated from specification: {1}"' format: {Date today}); cr; tab;
			<< ('^''{1}''' format: {self versionString})
	].
	testClass class compile: source classified: 'config'		
]

{ #category : 'generation' }
ExercismExerciseGenerator >> hasValidTestDecriptions [

	"answer true, if directory with problem description contains valid test description - must contain file canonical-data.json"
	
	^ self exerciseDirReference fileNames includes: 'canonical-data.json'
]

{ #category : 'initialization' }
ExercismExerciseGenerator >> initialize [ 
	
	super initialize.
	"reset number of generated test classes"
	self numberGenerated: 0.
	
	"by default don not regenerate existing exercises, new exercise generation is default"
	self regenerateExisting: false.
]

{ #category : 'internal' }
ExercismExerciseGenerator >> log: stringMsg for: testNameString [

	self traceCr: testNameString, ' ', stringMsg
]

{ #category : 'generation' }
ExercismExerciseGenerator >> nextUUID [
	"TODO - we need version 4 UUID"
	
	^ UUID new
]

{ #category : 'accessing' }
ExercismExerciseGenerator >> numberGenerated [
	^ numberGenerated
]

{ #category : 'accessing' }
ExercismExerciseGenerator >> numberGenerated: anObject [
	numberGenerated := anObject
]

{ #category : 'internal' }
ExercismExerciseGenerator >> packageNameForTestClass [
	
	"if regenerating existing class, use exercise package like 'Exercise@SlugName', otherwise just WIP package"
	self regenerateExisting ifTrue: [	
			^ 'Exercise@{1}' format: {self testNameCamelCased}
	].
	^ self defaultPackageName 
]

{ #category : 'generation' }
ExercismExerciseGenerator >> regenerateExerciseFrom: aFileSystemReference [

	self regenerateExisting: true.
	self generateExerciseFrom: aFileSystemReference
]

{ #category : 'accessing' }
ExercismExerciseGenerator >> regenerateExisting [

	^ regenerateExisting
]

{ #category : 'accessing' }
ExercismExerciseGenerator >> regenerateExisting: aBool [	

	regenerateExisting := aBool
]

{ #category : 'generation' }
ExercismExerciseGenerator >> regenerateExistingExercisesFrom: filePathReference [
	
	"this will regenerate already existing exercises from problem specifications"
	self traceCr: 'Regenerating existing TestCases from specification: ', filePathReference printString.
			
	self numberGenerated: 0.
	ExercismExercise allExercises do: [:existingExercise | 
		filePathReference entries
		do: [ :entry | 
			entry name = existingExercise name ifTrue: [ 
				self regenerateExerciseFrom: entry reference	
			]
		]
	]. 
	self 
		traceCr: ('Existing exercises sucessfully regenerated with: {1} Tests!'
		format: {self numberGenerated})
]

{ #category : 'generation' }
ExercismExerciseGenerator >> setupAppendInfoFromExistingTestClass [
	
	|existingClass|
	
	"reset existing hint"
	self existingAppendInfo: nil.
	
	"do not setup anything, if class do not exist"
	existingClass := self class environment at: self testClassName asSymbol ifAbsent: [^ self].
	
	existingClass exercise appendText ifNotEmpty: [:aText | self existingAppendInfo: aText ]
]

{ #category : 'internal' }
ExercismExerciseGenerator >> testClassName [

	^ self testNameCamelCased, 'Test'

	
]

{ #category : 'internal' }
ExercismExerciseGenerator >> testDescription [ 
 
	| descriptionFile | 
	descriptionFile := self exerciseDirReference / 'description.md'.
	descriptionFile isFile ifTrue: [ ^ descriptionFile contents].
	
	"if description.md is missing, use introduction.md and instructions.md (new way)"
	^ String streamContents: [:aStream | 
		aStream 
			nextPutAll: (self exerciseDirReference / 'introduction.md') contents;
			cr;
			nextPutAll: (self exerciseDirReference / 'instructions.md') contents 
	]
]

{ #category : 'internal' }
ExercismExerciseGenerator >> testJson [

	^ testJson ifNil: [
		  | testSpecification |
		  testSpecification := (self exerciseDirReference
		                        / 'canonical-data.json') contents.
		  testJson := STONJSON fromString: testSpecification ]
]

{ #category : 'internal' }
ExercismExerciseGenerator >> testNameCamelCased [

	"E.g. FlattenArray"
	^ self exerciseDirReference basename kebabAsCamelCase 
	
]

{ #category : 'internal' }
ExercismExerciseGenerator >> updateCategorisation [
	"utility script to fix categorisations"
	| cm |
	ExercismTest
		allSubclassesDo: [ :c | 
			cm := c class localMethodNamed: #exercise ifAbsent: [ nil ].
			cm ifNotNil: [ cm protocol: 'config']]
]

{ #category : 'internal' }
ExercismExerciseGenerator >> updateTests [
	"utility script to fix previously generated test methods"
	
	| cm src newSrc |
	ExercismTest
		allSubclassesDo: [ :c | 
			cm := c localMethodNamed: #setUp ifAbsent: [ nil ].
			cm
				ifNotNil: [ src := cm sourceCode lines.
					newSrc := String
						streamContents: [ :s | 
							s
								nextPutAll: src first;
								cr;
								tab;
								nextPutAll: 'super setUp.'.
							src
								allButFirstDo: [ :l | 
									s
										cr;
										nextPutAll: l ] ].
								
					c compile: newSrc classified: 'running'. 
			] ]
]

{ #category : 'internal' }
ExercismExerciseGenerator >> versionString [

	^ self testJson at: 'version' ifAbsent: ['Not specified']
]
