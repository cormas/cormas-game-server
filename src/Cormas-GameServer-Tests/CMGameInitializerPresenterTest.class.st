Class {
	#name : 'CMGameInitializerPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'game',
		'presenter'
	],
	#category : 'Cormas-GameServer-Tests',
	#package : 'Cormas-GameServer-Tests'
}

{ #category : 'running' }
CMGameInitializerPresenterTest >> portShown [
	^ (presenter instVarNamed: 'portLabel') label
]

{ #category : 'running' }
CMGameInitializerPresenterTest >> setUp [
	super setUp.
	game := CMGame for: CMMockModel new.
	presenter := CMGameInitializerPresenter on: game
]

{ #category : 'running' }
CMGameInitializerPresenterTest >> tearDown [
	game server stop.
	super tearDown
]

{ #category : 'tests' }
CMGameInitializerPresenterTest >> testBeforeConnectingThePortIsNotChosen [
	self assert: self portShown equals: 'chosen when you connect'
]

{ #category : 'tests' }
CMGameInitializerPresenterTest >> testConnectShowsTheChosenPort [
	presenter startServer.
	self assert: self portShown equals: game server portNumber printString
]

{ #category : 'tests' }
CMGameInitializerPresenterTest >> testConnectStartsFromTheDefaultPort [
	presenter startServer.
	self assert: game server isRunning.
	self assert: game server portNumber >= CMGameInitializerPresenter defaultPortNumber
]

{ #category : 'tests' }
CMGameInitializerPresenterTest >> testDisconnectForgetsThePort [
	presenter startServer.
	presenter stopServer.
	self deny: game server isRunning.
	self assert: self portShown equals: 'chosen when you connect'
]
