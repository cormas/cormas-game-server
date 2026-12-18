Class {
	#name : 'CMGameServerTest',
	#superclass : 'TestCase',
	#instVars : [
		'server'
	],
	#category : 'Cormas-GameServer-Tests',
	#package : 'Cormas-GameServer-Tests'
}

{ #category : 'as yet unclassified' }
CMGameServerTest >> clientNamed: aName [
	^ server clients detect: [ :each | each name = aName ]
]

{ #category : 'running' }
CMGameServerTest >> connect: aFakeWebSocket [
	server handleWebSocket: aFakeWebSocket.
	^ aFakeWebSocket
]

{ #category : 'running' }
CMGameServerTest >> register: aName on: aFakeWebSocket [
	(server instVarNamed: 'clients')
		at: aName
		put: ((CMGameClient fromWebSocket: aFakeWebSocket) name: aName; yourself)
]

{ #category : 'running' }
CMGameServerTest >> setUp [
	super setUp.
	server := CMGameServer new
]

{ #category : 'tests' }
CMGameServerTest >> testBonjourWithoutNameIsNotRegistered [
	| ws |
	ws := CMFakeWebSocket new.
	ws receive: (Dictionary new at: 'type' put: 'bonjour'; yourself).
	self connect: ws.
	self assert: server clients isEmpty
]

{ #category : 'tests' }
CMGameServerTest >> testBroadcastReachesOnlyConnectedPlayers [
	"A player whose phone left, or who has no connection yet, gets the state when they reconnect"

	| alice bob |
	alice := CMFakeWebSocket new.
	bob := CMFakeWebSocket new.
	self register: 'alice' on: alice.
	self register: 'bob' on: bob.
	bob close.
	server broadcast: { ('type' -> 'news') } asDictionary.
	server broadcastStartGame.
	self assert: (alice types includesAll: #( 'news' 'gameStarted' )).
	self assert: bob types isEmpty
]

{ #category : 'tests' }
CMGameServerTest >> testBusyPortMovesToTheNextFreePort [
	| otherProgram busyPort |
	otherProgram := ZnNetworkingUtils serverSocketOn: 0.
	busyPort := otherProgram port.
	[ server startOn: busyPort.
	self assert: server portNumber > busyPort ]
		ensure: [
			server stop.
			otherProgram destroy ]
]

{ #category : 'tests' }
CMGameServerTest >> testDisconnectedPlayerStaysOffline [
	self connect: (CMFakeWebSocket sayingBonjour: 'alice').
	self assert: server clients size equals: 1.
	self deny: (self clientNamed: 'alice') isConnected
]

{ #category : 'tests' }
CMGameServerTest >> testEmptyNameIsNotRegistered [
	self connect: (CMFakeWebSocket sayingBonjour: '').
	self assert: server clients isEmpty
]

{ #category : 'tests' }
CMGameServerTest >> testFreePortIsUsed [
	| socket freePort |
	socket := ZnNetworkingUtils serverSocketOn: 0.
	freePort := socket port.
	socket destroy.
	server startOn: freePort.
	[ self assert: server portNumber equals: freePort ]
		ensure: [ server stop ]
]

{ #category : 'tests' }
CMGameServerTest >> testNoFreePortRaisesAnError [
	| otherPrograms |
	otherPrograms := (18100 to: 18120) collect: [ :port | ZnNetworkingUtils serverSocketOn: port ].
	[ self should: [ server startOn: 18100 ] raise: Error.
	self deny: server isRunning ]
		ensure: [ otherPrograms do: [ :each | each destroy ] ]
]

{ #category : 'tests' }
CMGameServerTest >> testPhoneClosingItsConnectionEndsItsReadLoop [
	| phone |
	phone := (CMFakeWebSocket sayingBonjour: 'alice') beClosedByThePhone; yourself.
	self shouldnt: [ server handleWebSocket: phone ] raise: ConnectionClosed
]

{ #category : 'tests' }
CMGameServerTest >> testReconnectClosesOldConnection [
	| old |
	old := CMFakeWebSocket new.
	self register: 'alice' on: old.
	self connect: (CMFakeWebSocket sayingBonjour: 'alice').
	(Delay forMilliseconds: 100) wait.
	self deny: old isConnected
]

{ #category : 'tests' }
CMGameServerTest >> testReconnectDoesNotTouchOtherPlayers [
	self connect: (CMFakeWebSocket sayingBonjour: 'alice').
	self connect: (CMFakeWebSocket sayingBonjour: 'bob').
	(self clientNamed: 'bob') role: CMGameRole.
	self connect: (CMFakeWebSocket sayingBonjour: 'alice').
	self assert: server clients size equals: 2.
	self assert: (self clientNamed: 'bob') role equals: CMGameRole.
	self deny: (self clientNamed: 'alice') hasRole
]

{ #category : 'tests' }
CMGameServerTest >> testReconnectKeepsRole [
	self connect: (CMFakeWebSocket sayingBonjour: 'alice').
	(self clientNamed: 'alice') role: CMGameRole.
	self connect: (CMFakeWebSocket sayingBonjour: 'alice').
	self assert: server clients size equals: 1.
	self assert: (self clientNamed: 'alice') role equals: CMGameRole
]

{ #category : 'tests' }
CMGameServerTest >> testSilentPhoneIsNotRegistered [
	self connect: CMFakeWebSocket new.
	self assert: server clients isEmpty
]

{ #category : 'tests' }
CMGameServerTest >> testWrongFirstMessageIsNotRegistered [
	| ws |
	ws := CMFakeWebSocket new.
	ws receive: (Dictionary new at: 'type' put: 'hello'; yourself).
	self connect: ws.
	self assert: server clients isEmpty
]
