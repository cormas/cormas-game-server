Class {
	#name : 'CMGameRound',
	#superclass : 'Object',
	#instVars : [
		'number',
		'phases',
		'position',
		'record',
		'results'
	],
	#category : 'Cormas-GameServer-Game',
	#package : 'Cormas-GameServer',
	#tag : 'Game'
}

{ #category : 'as yet unclassified' }
CMGameRound class >> number: anInteger phases: aCollection [
	^ self new setNumber: anInteger phases: aCollection
]

{ #category : 'accessing' }
CMGameRound >> currentPhase [
	^ phases at: position
]

{ #category : 'accessing' }
CMGameRound >> endPhase [
	self currentPhase resolve.
	record add: self currentPhase name -> self currentPhase actions.
	position := position + 1
]

{ #category : 'accessing' }
CMGameRound >> isOver [
	^ position > phases size
]

{ #category : 'accessing' }
CMGameRound >> number [
	^ number
]

{ #category : 'accessing' }
CMGameRound >> phases [
	^ phases
]

{ #category : 'accessing' }
CMGameRound >> record [
	^ record
]

{ #category : 'initialization' }
CMGameRound >> results [
	^ results
]

{ #category : 'initialization' }
CMGameRound >> resultsOf: aKey [
	^ results at: aKey ifAbsentPut: [ Dictionary new ]
]

{ #category : 'initialization' }
CMGameRound >> setNumber: anInteger phases: aCollection [
	number := anInteger.
	phases := aCollection asOrderedCollection.
	position := 1.
	record := OrderedCollection new.
	results := Dictionary new
]
