"
CMGameAction is the root of all actions for a specific game.
Concrete actions should be subclasses of a game-specific root, for example:
CMFisheryAction << #CMHarvestAction ...
"
Class {
	#name : 'CMGameAction',
	#superclass : 'Object',
	#instVars : [
		'player',
		'role',
		'value',
		'time'
	],
	#category : 'Cormas-GameServer-Game',
	#package : 'Cormas-GameServer',
	#tag : 'Game'
}

{ #category : 'accessing' }
CMGameAction class >> fromDictionary: aDictionary [
	"Build and return an instance from a decoded JSON dictionary.
This method should validate required keys and signal an error if missing/invalid."
	self subclassResponsibility
]

{ #category : 'as yet unclassified' }
CMGameAction class >> player: aPlayerName role: aRole value: aValue [
	^ self new
		setPlayer: aPlayerName
		role: aRole
		value: aValue
]

{ #category : 'accessing' }
CMGameAction class >> type [
	"Return the message type string used on the wire, for example 'bonjour' or 'harvest'."
	self subclassResponsibility
]

{ #category : 'initialization' }
CMGameAction >> player [
	^ player
]

{ #category : 'initialization' }
CMGameAction >> role [
	^ role
]

{ #category : 'initialization' }
CMGameAction >> setPlayer: aPlayerName role: aRole value: aValue [
	player := aPlayerName.
	role := aRole.
	value := aValue.
	time := DateAndTime now
]

{ #category : 'initialization' }
CMGameAction >> time [
	^ time
]

{ #category : 'initialization' }
CMGameAction >> value [
	^ value
]
