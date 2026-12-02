Class {
	#name : 'CMGameProjection',
	#superclass : 'Object',
	#category : 'Cormas-GameServer-Projection',
	#package : 'Cormas-GameServer',
	#tag : 'Projection'
}

{ #category : 'testing' }
CMGameProjection >> accepts: aDictionary from: aClient [
	^ (self isProjection: aClient) not
		or: [ self requests includes: (aDictionary at: 'type' ifAbsent: [ '' ]) ]
]

{ #category : 'as yet unclassified' }
CMGameProjection >> clientName [
	^ '[Projection]'
]

{ #category : 'as yet unclassified' }
CMGameProjection >> isProjection: aClient [
	^ aClient name = self clientName
]

{ #category : 'as yet unclassified' }
CMGameProjection >> pageFrom: aGameMasterPage [
	^ aGameMasterPage
		copyReplaceAll: '</head>'
		with: '<link rel="stylesheet" href="/cormas/projection.css"><script src="/cormas/projection.js"></script></head>'
]

{ #category : 'as yet unclassified' }
CMGameProjection >> requests [
	^ #( 'ping' 'gmLogin' 'lobby' 'gmPlayers' 'gmGrid' )
]

{ #category : 'as yet unclassified' }
CMGameProjection >> requestsaccepts: aDictionary from: aClient [
	^ (self isProjection: aClient) not
		or: [ self requests includes: (aDictionary at: 'type' ifAbsent: [ '' ]) ]
]
