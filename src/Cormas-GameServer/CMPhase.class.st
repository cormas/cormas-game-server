Class {
	#name : 'CMPhase',
	#superclass : 'Object',
	#instVars : [
		'actions'
	],
	#category : 'Cormas-GameServer',
	#package : 'Cormas-GameServer'
}

{ #category : 'accessing' }
CMPhase >> accepts: aValue from: aPlayer [
	^ true
]

{ #category : 'accessing' }
CMPhase >> actions [
	^ actions values
]

{ #category : 'accessing' }
CMPhase >> actionsVisibleTo: aPlayer [
	^ self isPublic
		ifTrue: [ self actions ]
		ifFalse: [ self actions select: [ :each | each player = aPlayer name ] ]
]

{ #category : 'accessing' }
CMPhase >> canPlay: aPlayer [
	^ self roles includes: aPlayer role
]

{ #category : 'initialization' }
CMPhase >> initialize [
	super initialize.
	actions := OrderedDictionary new
]

{ #category : 'accessing' }
CMPhase >> isPublic [
	^ false
]

{ #category : 'accessing' }
CMPhase >> name [
	^ self subclassResponsibility
]

{ #category : 'navigating' }
CMPhase >> resolve [
	^ self
]

{ #category : 'accessing' }
CMPhase >> roles [
	^ #()
]

{ #category : 'accessing' }
CMPhase >> start [
	^ self
]

{ #category : 'accessing' }
CMPhase >> submit: aValue from: aPlayer [
	(self canPlay: aPlayer) ifFalse: [ ^ 'notYourPhase' ].
	(self accepts: aValue from: aPlayer) ifFalse: [ ^ 'refused' ].
	actions
		at: aPlayer name
		put: (CMAction player: aPlayer name role: aPlayer role value: aValue).
	^ 'ok'
]
