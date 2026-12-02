Class {
	#name : 'CMAction',
	#superclass : 'Object',
	#instVars : [
		'player',
		'role',
		'value',
		'time'
	],
	#category : 'Cormas-GameServer',
	#package : 'Cormas-GameServer'
}

{ #category : 'as yet unclassified' }
CMAction class >> player: aPlayerName role: aRole value: aValue [
	^ self new
		setPlayer: aPlayerName
		role: aRole
		value: aValue
]

{ #category : 'initialization' }
CMAction >> player [
	^ player
]

{ #category : 'initialization' }
CMAction >> role [
	^ role
]

{ #category : 'initialization' }
CMAction >> setPlayer: aPlayerName role: aRole value: aValue [
	player := aPlayerName.
	role := aRole.
	value := aValue.
	time := DateAndTime now
]

{ #category : 'initialization' }
CMAction >> time [
	^ time
]

{ #category : 'initialization' }
CMAction >> value [
	^ value
]
