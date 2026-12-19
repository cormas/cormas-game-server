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
CMGameInitializerPresenterTest >> addressShown [
	^ (presenter instVarNamed: 'addressLabel') label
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
CMGameInitializerPresenterTest >> testBeforeConnectingNoAddressIsShown [

	self assertEmpty: self addressShown
]

{ #category : 'tests' }
CMGameInitializerPresenterTest >> testConnectShowsTheGameMasterAddress [
	presenter startServerOn: 8080.
	self assert: game server isRunning.
	self
		assert: self addressShown
		equals: 'http://localhost:' , game server portNumber printString , '/gm'
]

{ #category : 'tests' }
CMGameInitializerPresenterTest >> testCopyPutsTheAddressInTheClipboard [

	Clipboard clipboardText: ''.
	presenter startServerOn: 8080.
	(presenter instVarNamed: 'addressLabel') action value.
	self
		assert: Clipboard clipboardText asString
		equals: self addressShown
]

{ #category : 'tests' }
CMGameInitializerPresenterTest >> testDisconnectForgetsThePort [

	presenter startServerOn: 8080.
	presenter stopServer.
	self deny: game server isRunning.
	self assertEmpty: self addressShown
]
