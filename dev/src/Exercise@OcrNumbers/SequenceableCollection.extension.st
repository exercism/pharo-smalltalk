Extension { #name : 'SequenceableCollection' }

{ #category : '*Exercise@OcrNumbers' }
SequenceableCollection >> crc16 [
	"Compute a 16-bit CRC over a collection of strings or characters using CRC"

	| bytes |
	bytes := String streamContents: [ :s |
		self do: [ :each |
			each isString
				ifTrue: [ s nextPutAll: each ]
				ifFalse: [ s nextPut: each ] ] ].
	^ CRC crc16FromCollection: bytes
]
