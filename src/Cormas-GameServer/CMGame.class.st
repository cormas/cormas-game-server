Class {
	#name : 'CMGame',
	#superclass : 'CMSimulation',
	#instVars : [
		'server',
		'portNumber',
		'rounds'
	],
	#category : 'Cormas-GameServer-Game',
	#package : 'Cormas-GameServer',
	#tag : 'Game'
}

{ #category : 'as yet unclassified' }
CMGame >> availableRoles [
	^ (self class package definedClasses select: [ :each | each inheritsFrom: CMGameRole ]) asArray
		sort: [ :a :b | a name <= b name ]
]

{ #category : 'as yet unclassified' }
CMGame >> beginRound: aRound [
	^ self
]

{ #category : 'testing' }
CMGame >> canStart [
	^ server clients notEmpty and: [ server clients allSatisfy: #hasRole ]
]

{ #category : 'as yet unclassified' }
CMGame >> catchUp: aClient [
	^ self

]

{ #category : 'as yet unclassified' }
CMGame >> currentRound [
	^ rounds last
]

{ #category : 'as yet unclassified' }
CMGame >> history [
	^ rounds copy
]

{ #category : 'initialization' }
CMGame >> initialize [
	super initialize.
	server := CMGameServer new.
	rounds := OrderedCollection new
]

{ #category : 'as yet unclassified' }
CMGame >> isInLobby [
	^ rounds isEmpty
]

{ #category : 'as yet unclassified' }
CMGame >> isOver [
	^ rounds size = self numberOfRounds and: [ self currentRound isOver ]
]

{ #category : 'testing' }
CMGame >> isPlaying [
	^ self isInLobby not and: [ self isOver not ]
]

{ #category : 'as yet unclassified' }
CMGame >> newRound [
	| round |
	round := CMGameRound number: rounds size + 1 phases: (self phasesForRound: rounds size + 1).
	rounds add: round.
	self beginRound: round.
	round currentPhase start
]

{ #category : 'as yet unclassified' }
CMGame >> numberOfRounds [
	^ self subclassResponsibility
]

{ #category : 'as yet unclassified' }
CMGame >> phaseName [
	self isInLobby ifTrue: [ ^ 'lobby' ].
	self isOver ifTrue: [ ^ 'ended' ].
	^ self currentRound currentPhase name
]

{ #category : 'as yet unclassified' }
CMGame >> phasesForRound: aNumber [
	^ self subclassResponsibility
]

{ #category : 'as yet unclassified' }
CMGame >> proceed [
	self isPlaying ifFalse: [ ^ self ].
	self currentRound endPhase.
	self currentRound isOver ifFalse: [ ^ self currentRound currentPhase start ].
	rounds size < self numberOfRounds ifTrue: [ self newRound ]
]

{ #category : 'as yet unclassified' }
CMGame >> resultsOf: aKey [
	^ self currentRound resultsOf: aKey
]

{ #category : 'accessing' }
CMGame >> server [
	^ server
]

{ #category : 'initialization' }
CMGame >> startGame [

	self initializeSimulation.
	server broadcastStartGame
]

{ #category : 'as yet unclassified' }
CMGame >> startRounds [
	self isInLobby ifFalse: [ ^ self ].
	self newRound
]

{ #category : 'as yet unclassified' }
CMGame >> submit: aValue from: aPlayer [
	self isPlaying ifFalse: [ ^ 'notPlaying' ].
	^ self currentRound currentPhase submit: aValue from: aPlayer
]
