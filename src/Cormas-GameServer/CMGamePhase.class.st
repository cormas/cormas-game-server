Class {
	#name : 'CMGamePhase',
	#superclass : 'Object',
	#instVars : [
		'game',
		'actions'
	],
	#category : 'Cormas-GameServer-Game',
	#package : 'Cormas-GameServer',
	#tag : 'Game'
}

{ #category : 'instance creation' }
CMGamePhase class >> of: aGame [
	^ self new setGame: aGame
]

{ #category : 'accessing' }
CMGamePhase >> accepts: aValue from: aPlayer [
	^ true
]

{ #category : 'accessing' }
CMGamePhase >> actions [
	^ actions values
]

{ #category : 'accessing' }
CMGamePhase >> actionsVisibleTo: aPlayer [
	^ self isPublic
		ifTrue: [ self actions ]
		ifFalse: [ self actions select: [ :each | each player = aPlayer name ] ]
]

{ #category : 'accessing' }
CMGamePhase >> canPlay: aPlayer [
	^ self roles includes: aPlayer role
]

{ #category : 'initialization' }
CMGamePhase >> game [
	^ game
]

{ #category : 'initialization' }
CMGamePhase >> initialize [
	super initialize.
	actions := OrderedDictionary new
]

{ #category : 'accessing' }
CMGamePhase >> isPublic [
	^ false
]

{ #category : 'accessing' }
CMGamePhase >> name [
	^ self subclassResponsibility
]

{ #category : 'navigating' }
CMGamePhase >> resolve [
	^ self
]

{ #category : 'accessing' }
CMGamePhase >> roles [
	^ #()
]

{ #category : 'initialization' }
CMGamePhase >> setGame: aGame [
	game := aGame
]

{ #category : 'accessing' }
CMGamePhase >> start [
	^ self
]

{ #category : 'accessing' }
CMGamePhase >> submit: aValue from: aPlayer [
	(self canPlay: aPlayer) ifFalse: [ ^ 'notYourPhase' ].
	(self accepts: aValue from: aPlayer) ifFalse: [ ^ 'refused' ].
	actions
		at: aPlayer name
		put: (CMGameAction player: aPlayer name role: aPlayer role value: aValue).
	^ 'ok'
]

{ #category : 'as yet unclassified' }
CMGamePhase >> valueOf: aRole ifNone: aBlock [
	^ (self actions detect: [ :each | each role = aRole ] ifNone: [ ^ aBlock value ]) value
]
