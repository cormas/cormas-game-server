Class {
	#name : 'CMRound',
	#superclass : 'Object',
	#instVars : [
		'number',
		'phases',
		'position',
		'record'
	],
	#category : 'Cormas-GameServer',
	#package : 'Cormas-GameServer'
}

{ #category : 'as yet unclassified' }
CMRound class >> number: anInteger phases: aCollection [
	^ self new setNumber: anInteger phases: aCollection
]

{ #category : 'accessing' }
CMRound >> currentPhase [
	^ phases at: position
]

{ #category : 'accessing' }
CMRound >> endPhase [
	self currentPhase resolve.
	record add: self currentPhase name -> self currentPhase actions.
	position := position + 1
]

{ #category : 'accessing' }
CMRound >> isOver [
	^ position > phases size
]

{ #category : 'accessing' }
CMRound >> number [
	^ number
]

{ #category : 'accessing' }
CMRound >> phases [
	^ phases
]

{ #category : 'accessing' }
CMRound >> record [
	^ record
]

{ #category : 'initialization' }
CMRound >> setNumber: anInteger phases: aCollection [
	number := anInteger.
	phases := aCollection asOrderedCollection.
	position := 1.
	record := OrderedCollection new
]
