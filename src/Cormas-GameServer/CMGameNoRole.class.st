Class {
	#name : 'CMGameNoRole',
	#superclass : 'CMGameRole',
	#category : 'Cormas-GameServer-Roles',
	#package : 'Cormas-GameServer',
	#tag : 'Roles'
}

{ #category : 'testing' }
CMGameNoRole class >> isRole [

	^ false
]

{ #category : 'as yet unclassified' }
CMGameNoRole class >> roleName [

	^ '(no role)'
]
