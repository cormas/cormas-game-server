Class {
	#name : 'CMGameRole',
	#superclass : 'Object',
	#category : 'Cormas-GameServer-Roles',
	#package : 'Cormas-GameServer',
	#tag : 'Roles'
}

{ #category : 'testing' }
CMGameRole class >> isGameMaster [
	^ false

]

{ #category : 'testing' }
CMGameRole class >> isRole [

	^ true
]

{ #category : 'as yet unclassified' }
CMGameRole class >> roleName [
	"Override this mehod to provide a custom human-readable name for a role"
	^ self name
]
