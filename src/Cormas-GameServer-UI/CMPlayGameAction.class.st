Class {
	#name : 'CMPlayGameAction',
	#superclass : 'CMModelAction',
	#category : 'Cormas-GameServer-UI',
	#package : 'Cormas-GameServer-UI'
}

{ #category : 'accessing' }
CMPlayGameAction >> appliesTo: anEntry [
	^ anEntry isLoaded and: [
		anEntry modelClasses anySatisfy: [ :model | model gameClass ~= CMGame ] ]
]

{ #category : 'accessing' }
CMPlayGameAction >> icon [
	^ CMIcons playIcon
]

{ #category : 'accessing' }
CMPlayGameAction >> label [
	^ 'Play'
]

{ #category : 'accessing' }
CMPlayGameAction >> runOn: anEntry in: aModelList [
	CMGameApplication new
		cormasModel: (aModelList modelClassOf: anEntry) new;
		run
]
