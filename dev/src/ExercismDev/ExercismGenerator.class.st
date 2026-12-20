"
# ExercismGenerator

I am responsible for generating kebab-cased Exercism V3 directories, each containing a seperate exercise for users (right now only practice).

Exercism requires plain text files that can be served to the website as exercises and then downloaded for a student 
to work on. We have to do it this way as Exercism conventions differ from Tonel, and so we need to output them to a 
seperate directory suitable for the Exercism command line tool.

## Collaborators

I need two other key objects to do my job: an `ExercismCodeExporter` and a `OSSUnixSubprocess` (or `OSWinSubprocess` depending on Platform being used). `ExercismCodeExporter` does the
actual job of writing Tonel format files to disk. `OSSUnix/WinSubprocess` is needed to make a external command line
call to the configlet tool. The configlet tool will be fetched automatically on the host operating system, if not present.

To grab the exercises that need to be written I use `ExercismExercise`.

## Usage

### Generating sources to output directories for all exercises 
When you have created a new exercises that you are happy with, you need to run a generation.

You can run the `ExercismGenerator class>>#generate` method and be prompted for a file location 
(where the path is one that points to where you have checked out the entire pharo project using either 
the command line or a git tool):

```
ExercismGenerator generate
```

In any other context (e.g. for testing purposes) I will need to have `exercisesDirReference` variable initialized
before `#generate` is sent to me. Following example will generate output sources to directory of memory filesystem.

```
ExercismGenerator new
	exercisesDirReference: (FileSystem memory root / 'exercises');
	generate
```

### Generating sources to output directory for given exercise (update of exercise)
When you've created just specific exercise or exercise that needs just update, you can run:

#### For using default directory - repository-root/exercises/practice path
`ExercismGenerator new generateForExercise: 'slug-name'`

#### When needed to export to specific exercise directory
```
ExercismGenerator new 
	exercisesDirReference: 'path-to-exercises/practice' asFileReference;
	generateForExercise: 'slug-name'

```

## Instance Variables

- exercismExercise: A class handle for easily getting all the implemented exercises. Defaults to `ExercismExercise`.
- exerciseDirReference: The directory reference where exercises are written to. Defaults from the class variable `DefaultPath`.
- codeExporter: `ExercismCodeExporter`; Responsible for writing objects as Tonel format source text files to the give file path.
- osSubProcess: A class handle of an operating system process, for sending external commands.

## Class Variables

- DefaultPath: The default file path that Tonel files will be written to.
"
Class {
	#name : 'ExercismGenerator',
	#superclass : 'Object',
	#instVars : [
		'codeExporter',
		'exercismExercise',
		'osSubProcess',
		'updateConfig',
		'exercisesDirReference'
	],
	#classVars : [
		'DefaultPath'
	],
	#category : 'ExercismDev-Generator',
	#package : 'ExercismDev',
	#tag : 'Generator'
}

{ #category : 'helper' }
ExercismGenerator class >> defaultPath [
	
	^ DefaultPath ifNil: [ 
		self defaultPath: (
			self exercismRepositoryPath 
				ifNil: [FileLocator home pathString]
				ifNotNil: [self exercismRepositoryPath, '/exercises/practice']
		)
	]
]

{ #category : 'helper' }
ExercismGenerator class >> defaultPath: pathString [
	^ DefaultPath := pathString
]

{ #category : 'helper' }
ExercismGenerator class >> exercismRepositoryPath [
	
	|repository|
	repository := (IceRepository repositoryNamed: 'pharo-smalltalk') ifNil: [ self traceCr: 'Could not determine location of local Pharo Exercism repository.'. ^ nil ].
	^ repository location pathString
]

{ #category : 'generation' }
ExercismGenerator class >> generate [
	"This is the entry point for generating exercism compatible source files that can be checked into
	the exercism/pharo project. e.g. self generate"

	<example>
	| dirReference |
	dirReference := UIManager default
		chooseDirectory: 'Select the /exercises/practise location in a fresh Exercism/Pharo git project'
		path: self defaultPath.
		
	dirReference ifNotNil: [
		self new 
			exercisesDirReference: dirReference;
			generate
	]
]

{ #category : 'accessing - platform' }
ExercismGenerator class >> subProcessClass [

	OSPlatform current isWindows ifTrue: [ 
		^ self class environment at: #OSWSWinProcess ].
	^ self class environment at: #OSSUnixSubprocess 
]

{ #category : 'accessing' }
ExercismGenerator >> basePathReference [
	
	"root directory of Pharo track where config.json is located, 
	 if cannot determine repository path, use parent of actually selected directory for export"
	| basePath |
	
	basePath := self class exercismRepositoryPath.
	basePath ifNil:[
		basePath := self exercisesDirReference parent
	].
	^ basePath asFileReference
]

{ #category : 'configlet update commands' }
ExercismGenerator >> checkOrUpdateConfiglet [

	(self configletRootReference / 'configlet') isFile
		ifTrue: [ ^ self ].
	self traceCr: 'Could not find configlet. Fetching configlet...'.
	self fetchConfiglet
]

{ #category : 'accessing' }
ExercismGenerator >> codeExporter: anObject [

	codeExporter := anObject
]

{ #category : 'accessing' }
ExercismGenerator >> configletRootReference [
	
	|configletPath|
	"use default bin directory where configlet is locatated (out from git repository). If not present, use parent of exercises dir."
	configletPath := self class exercismRepositoryPath.
	configletPath ifNil: [ ^ self basePathReference / 'bin' ].
	^ configletPath asFileReference / 'bin'
]

{ #category : 'helper' }
ExercismGenerator >> createTagSnapshotFor: packageOrTag [
	| parentSnapshot targetTag filtered |
	parentSnapshot := (MCPackage named: packageOrTag package name) snapshot.
	targetTag := packageOrTag name.

	filtered := parentSnapshot definitions select: [ :mc |
		(self isIncludedClassDefinition: mc inTag: targetTag)
			or: [ self isIncludedMethodDefinition: mc inTag: targetTag ] ].

	^ MCSnapshot fromDefinitions: filtered
]

{ #category : 'helper' }
ExercismGenerator >> exerciseDirReferenceFrom: exerciseName [
	"returns dir reference to exercise dir - e.g. /exercises/two-fer/"
	
	^ self exercisesDirReference asFileReference / exerciseName
]

{ #category : 'accessing' }
ExercismGenerator >> exercisesDirReference [

	^ exercisesDirReference
]

{ #category : 'accessing' }
ExercismGenerator >> exercisesDirReference: aFileReference [
 
	exercisesDirReference := aFileReference.

	"whenever new directory for exercices export is changed, setup code exporter as well"
	self setupCodeExporterFromDirReference.
]

{ #category : 'accessing' }
ExercismGenerator >> exercismExercise [

	^ exercismExercise 
		ifNotNil: [ exercismExercise ] 
		ifNil: [ 
			exercismExercise := ExercismExercise.
			ExercismExercise  
			]
]

{ #category : 'accessing' }
ExercismGenerator >> exercismExercise: anExerciseClass [

	exercismExercise := anExerciseClass 
]

{ #category : 'configlet update commands' }
ExercismGenerator >> fetchConfiglet [
	
	|result |		
	result := self osSubProcess new
		workingDirectory: self configletRootReference fullName;
		command: './fetch-configlet';
		arguments: #();
		redirectStdout;
		runAndWait.
	
	self printAndHandleProcessResult: result.
	self traceCr: 'Configlet fetching - done!'
]

{ #category : 'generation' }
ExercismGenerator >> generate [
	"this will regenerate all active exercises"
	
	"generate source files for active exercises"
	self generateSourceFilesForActiveExercises.
	
	"generate configuration config.json file"
	ExercismConfigGenerator generateTo: self basePathReference.
	
	"run configlet generation"
	self runConfigletCommandsForActiveExercices.
]

{ #category : 'helper' }
ExercismGenerator >> generateAppendInfoFor: anExercismExercise to: destinationDirectory [
	"Generate markdown instructions append information, that exercism configlet will pickup for .docs files
	see: https://exercism.org/docs/building/tracks/practice-exercises#h-file-docs-instructions-append-md"

	(destinationDirectory / 'instructions.append.md') ensureCreateFile
		writeStreamDo: [ :stream | 
			| appendInfo |
			(appendInfo := anExercismExercise appendText) = 'TBD'
				ifTrue: [ 
					self error: 'Forgot to update Exercise instructions append information for: ', anExercismExercise name ].
				
			stream nextPutAll: appendInfo ]
]

{ #category : 'helper' }
ExercismGenerator >> generateCustomDataFor: anExercismExercise to: destinationDirectory [
	"Generate markdown hints, that exercism configlet will pickup for readme.md files
	see: https://github.com/exercism/docs/blob/master/language-tracks/exercises/anatomy/readmes.md#generating-a-readme"

	(destinationDirectory / 'description.md') ensureCreateFile
		writeStreamDo: [ :stream | 
			| description |
			description := anExercismExercise descriptionText.
				
			stream nextPutAll: description ].
		
	(destinationDirectory / 'metadata.yml') ensureCreateFile
		writeStreamDo: [ :stream | 
			| data |
			data := anExercismExercise testCase customData.
				
			stream nextPutAll: '---'; lf.
			data keysAndValuesDo: [ :key :value |
				stream nextPutAll: key, ': "';
					nextPutAll: value;
					nextPut: $";
					lf ]]
]

{ #category : 'helper' }
ExercismGenerator >> generateEmptyTemplateSolutionFileFor: packageOrTag to: exerciseDirectoryRef [

	"Generate empty solution file in Tonel format, that is commented and serves for user as template"
	| exerciseClassName exercise|
	exercise := self exercismExercise find: (self exercismExercise exerciseNameFrom: packageOrTag) ifAbsent: [].
	exerciseClassName := exercise exerciseClassName.
	(exerciseDirectoryRef / exerciseClassName, 'class.st') ensureCreateFile
		writeStreamDo: [ :stream | 	
			stream 
				<< '"';cr;
				<< 'In online editor: Put your solution Pharo source code here using Tonel v3 format.'; cr;
				<< 'Note: Desired source code output format is used automatically, when submitting solution from Pharo.'; cr;
				<< 'For example: '; cr; cr;
			<< 'Class {'; cr;
			<< '#name : '''; << exerciseClassName; << ''','; cr;
			<< '#superclass : ''Object'','; cr;
			<< '#instVars : [ ],'; cr;
 			<< '#classVars : [ ],'; cr;
			<< '#category : '''; << packageOrTag name; << ''','; cr;  
			<< '#package : '''; << packageOrTag name; << ''''; cr;
			<< '}'; cr; cr;
			<< 'put your methods here...'; cr;
			<< '{ #category : ''api'' }'; cr;
			<< exerciseClassName; << ' class >> methodUsedInTest ['; cr;
			<< '    your method source code...'; cr;
			<< ']'; cr;
			<< '"'; cr.
	]
]

{ #category : 'generation' }
ExercismGenerator >> generateForExercise: slugName [

	| exerciseToGenerate |
	exerciseToGenerate := self exercismExercise	
		find: slugName
		ifAbsent: [ self error: ('Exercise {1} not found.' format: { slugName }) ].

	"generate source files for given exercise"
	self generateSourceFilesFor: exerciseToGenerate exercisePackage.

	"update configuration config.json file with exercise"
	self updateOrCreateConfigJsonFor: slugName.

	"run configlet commands for given exercise"
	self runTestSpecificationsUpdateForExercise: slugName.
	self runDocsAndMetadataUpdateForExercise: slugName.
	"update example file names in exercise configuration"
	self updateExampleFilesInConfigOfExercise: slugName.	
	self runFormatConfigForExercise: slugName.
]

{ #category : 'helper' }
ExercismGenerator >> generateSourceFilesFor: packageOrTag [
	"Generate the Tonel source files for a package (normally a tag). Answer the exercise directory reference"

	| docsDirectoryRef exerciseDirectoryRef metaDirectoryRef  solutionDirectoryRef testClass exerciseName testClasses |

	exerciseName := self exercismExercise exerciseNameFrom: packageOrTag.
	exerciseDirectoryRef := self exerciseDirReferenceFrom: exerciseName.
	metaDirectoryRef :=  exerciseDirectoryRef / '.meta'.
	solutionDirectoryRef := metaDirectoryRef / 'solution'.
	docsDirectoryRef := exerciseDirectoryRef / '.docs'.
	
	self prepareExerciseDirectory: exerciseDirectoryRef.

	codeExporter 
		directoryReference: solutionDirectoryRef;
		writeSnapshot: (self createTagSnapshotFor: packageOrTag).
	
	"move files to root solution directory and remove unnecessary package dir"
	self moveSolutionFilesOfPackage: packageOrTag to: solutionDirectoryRef. 

	"create empty solution file for solving exercise from scratch"
	self generateEmptyTemplateSolutionFileFor: packageOrTag to: exerciseDirectoryRef. 
	
	"Move the test file down to the exerciseDirectory"
	testClasses := self testClassesOfPackage: packageOrTag.	
	self moveTestClasses: testClasses from: solutionDirectoryRef to: exerciseDirectoryRef.
	
	"Generate readme instructions append text and custom metadata"
	testClass := testClasses detect: [ :tc | tc class includesSelector: #exercise ].
	self generateAppendInfoFor: testClass exercise to: docsDirectoryRef.
	testClass isCustom ifTrue: [ self generateCustomDataFor: testClass exercise to: metaDirectoryRef ].
	
	^ exerciseDirectoryRef
	
]

{ #category : 'generation' }
ExercismGenerator >> generateSourceFilesForActiveExercises [

	self exercismExercise allExercises
		select: [ :ex | ex isActive ]
		thenDo: [ :ex | 
			self generateSourceFilesFor: ex exercisePackage
		]
]

{ #category : 'initialize' }
ExercismGenerator >> initialize [ 
	
	super initialize.
	self exercisesDirReference: self class defaultPath asFileReference.

]

{ #category : 'helper' }
ExercismGenerator >> isIncludedClassDefinition: mc inTag: tagName [
	| actualClass |
	mc isClassDefinition ifFalse: [ ^ false ].
	actualClass := mc actualClass.
	actualClass ifNil: [ ^ false ].
	^ actualClass category endsWith: tagName
]

{ #category : 'helper' }
ExercismGenerator >> isIncludedMethodDefinition: mc inTag: tagName [

	mc isMethodDefinition ifFalse: [ ^ false ].

	"1. Extension method belonging to the tag (e.g. *Exercise@Rectangles)"
	"2. Instance side as well as class side methods with actual class category"
	^ mc isExtensionMethod 
	ifTrue: [ mc category endsWith: tagName]
	ifFalse: [ mc actualClass category endsWith: tagName]
]

{ #category : 'helper' }
ExercismGenerator >> moveSolutionFilesOfPackage: packageOrTag to: solutionDirectoryRef [

	"move files to root solution directory and remove unnecessary package dir"
	((solutionDirectoryRef / packageOrTag name) allChildrenMatching: '*.st') do: [:aFile |
		aFile moveTo: solutionDirectoryRef 
	].
	(solutionDirectoryRef / packageOrTag name) delete.
	
	"Remove the package file as its not needed for Exercism"
	(solutionDirectoryRef / 'package.st') delete
]

{ #category : 'helper' }
ExercismGenerator >> moveTestClasses: aClasses from: solutionDirectoryRef to: exerciseDirectoryRef [ 

	aClasses do: [ :tc |
		|testClassFilename|
		testClassFilename := '{1}.class.st' format: {tc name}.
		(solutionDirectoryRef / testClassFilename) moveTo: exerciseDirectoryRef / testClassFilename
	]
]

{ #category : 'accessing' }
ExercismGenerator >> osSubProcess [

	^ osSubProcess 
		ifNotNil: [ osSubProcess ] 
		ifNil: [ 
		  osSubProcess := self class subProcessClass.
		  osSubProcess ]
]

{ #category : 'accessing' }
ExercismGenerator >> osSubProcess: anOsSubProcess [ 

	osSubProcess := anOsSubProcess
]

{ #category : 'helper' }
ExercismGenerator >> prepareExerciseDirectory: exerciseDirReference [
	
	exerciseDirReference ensureCreateDirectory.
	exerciseDirReference deleteAll.
]

{ #category : 'generation' }
ExercismGenerator >> printAndHandleProcessResult: processResult [

[
	self traceCr: processResult.
	self traceCr: ('Command arguments: {1}' format: { processResult argVArguments asString. }).
	processResult isSuccess
		ifTrue: [
			self traceCr: 'Command exited correctly with output: '
				, processResult stdoutStream upToEndOfFile ]
		ifFalse: [
			| errString |
			errString := 'Command resulted with error: {1}.' format:
				             { processResult stderrStream upToEndOfFile }.
			self traceCr: errString.
			self error: errString ] 
] ensure: [ processResult closeAndCleanStreams ]
]

{ #category : 'configlet update commands' }
ExercismGenerator >> runConfigFormatForExercise: slugName [
	| result |

	result := self osSubProcess new
		command: './bin/configlet';
		workingDirectory: self basePathReference fullName;
		arguments: {'fmt'. '-uy'. '-e'. slugName.} asArray;
		redirectStdout;
		runAndWait.

	self printAndHandleProcessResult: result.
]

{ #category : 'configlet update commands' }
ExercismGenerator >> runConfigletCommandsForActiveExercices [
	
		self exercismExercise allExercises
		select: [ :ex | ex isActive ]
		thenDo: [ :ex |
			self runTestSpecificationsUpdateForExercise: ex name.
			self runDocsAndMetadataUpdateForExercise: ex name.
			self updateExampleFilesInConfigOfExercise: ex name.
			self runFormatConfigForExercise: ex name. 
		]
]

{ #category : 'configlet update commands' }
ExercismGenerator >> runDocsAndMetadataUpdateForExercise: slugName [
	| result |	
		
	result := self osSubProcess new
		command: './bin/configlet';
		workingDirectory: self basePathReference fullName;
		arguments: {'sync'. '--docs'. '--filepaths'. '--metadata'. '-uy'. '-e'. slugName.} asArray;
		redirectStdout;
		runAndWait.
	
	self printAndHandleProcessResult: result.
]

{ #category : 'configlet update commands' }
ExercismGenerator >> runFormatConfigForExercise: slugName [
	| result |

	result := self osSubProcess new
		command: './bin/configlet';
		workingDirectory: self basePathReference fullName;
		arguments: {'fmt'. '-uy'. '-e'. slugName.} asArray;
		redirectStdout;
		runAndWait.

	self printAndHandleProcessResult: result.
]

{ #category : 'configlet update commands' }
ExercismGenerator >> runTestSpecificationsUpdateForExercise: slugName [
	| result |	
		
	result := self osSubProcess new
		command: './bin/configlet';
		workingDirectory: self basePathReference fullName;
		arguments: {'sync'. '-u'. '--tests'. 'include'. '-e'. slugName.} asArray;
		redirectStdout;
		runAndWait.
	
	self printAndHandleProcessResult: result.
]

{ #category : 'initialize' }
ExercismGenerator >> setupCodeExporterFromDirReference [

	"this will set code exporter when directory for exercise export is changed"
	self codeExporter: (ExercismCodeExporter on: self exercisesDirReference)
]

{ #category : 'helper' }
ExercismGenerator >> testClassesOfPackage: packageOrTag [

	^ packageOrTag classes select: [ :cls | cls superclass = ExercismTest ]
]

{ #category : 'accessing' }
ExercismGenerator >> updateConfig [

	^ updateConfig
]

{ #category : 'accessing' }
ExercismGenerator >> updateConfig: aBool [

	updateConfig := aBool
]

{ #category : 'helper' }
ExercismGenerator >> updateExampleFilesInConfigOfExercise: slugName [

	"configlet lists only the main example file, so add the other files of the example solution after it"
	| metaDirectoryRef configFile config files mainFileName exampleFiles |
	metaDirectoryRef := (self exerciseDirReferenceFrom: slugName) / '.meta'.
	configFile := metaDirectoryRef / 'config.json'.
	configFile isFile ifFalse: [
		ExDomainError signal: ('Config file missing for exercise: {1}, not found in: {2}.' 
			format: {slugName. metaDirectoryRef pathString}
		)
	].

	config := STON fromString: configFile contents.
	files := config at: 'files'.
	mainFileName := '.meta/solution/{1}.class.st' format: {slugName kebabAsCamelCase}.
	exampleFiles := (metaDirectoryRef / 'solution') files collect: [ :file | '.meta/solution/', file basename ].
	files at: 'example' put: { mainFileName }, (exampleFiles copyWithout: mainFileName) sorted.

	configFile
		ensureDelete;
		writeStreamDo: [ :stream |
		 	stream nextPutAll: (STONJSONWriter streamContentsOf: config) ].
]

{ #category : 'helper' }
ExercismGenerator >> updateOrCreateConfigJsonFor: slugName [

	"create new config file, if config.json completely missing"
	(self basePathReference filesMatching: 'config.json') ifEmpty: [
		 ^ ExercismConfigGenerator generateTo: self basePathReference
	].

	"otherwise update configuration config.json file with exercise"
	ExercismConfigGenerator new
		updateConfigFrom: self basePathReference
		for: slugName
]
