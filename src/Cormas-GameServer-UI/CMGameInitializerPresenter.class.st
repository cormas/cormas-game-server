Class {
	#name : 'CMGameInitializerPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'game',
		'addressLabel',
		'copyButton',
		'statusLabel',
		'connectButton',
		'inspectServerButton',
		'connectedClientsTable',
		'startGameButton',
		'stopAllButton'
	],
	#category : 'Cormas-GameServer-UI',
	#package : 'Cormas-GameServer-UI'
}

{ #category : 'accessing' }
CMGameInitializerPresenter class >> defaultPortNumber [
	^ 8079 + 20 atRandom
]

{ #category : 'examples' }
CMGameInitializerPresenter class >> example [
	<example>
	| game |
	
	game := (CMGame for: CMMockModel new)
		activeInitSelector: #initFixed;
		startGame.
		
	(self on: game) open
]

{ #category : 'as yet unclassified' }
CMGameInitializerPresenter >> beInConnectedMode [
	addressLabel label: 'http://localhost:' , game server portNumber printString , '/gm'.
	addressLabel show.
	statusLabel
		displayColor: [ Color green ];
		label: 'Connected'.
	connectButton
		icon: (self iconNamed: #cancel);
		label: 'Disconnect';
		action: [ self stopAllServers ]
]

{ #category : 'as yet unclassified' }
CMGameInitializerPresenter >> beInDisconnectedMode [
	addressLabel label: ''.
	addressLabel hide.
	statusLabel
		displayColor: [ Color red ];
		label: 'Disconnected'.
		connectButton
		icon: CMIcons runIcon;
		label: 'Connect';
		action: [
			self startServer.
			WebBrowser openOn: 'http://localhost:' , game server portNumber printString , '/projection'.
			WebBrowser openOn: addressLabel label ]
]

{ #category : 'initialization' }
CMGameInitializerPresenter >> buildRolesMenu [

	| rolesMenu |
	
	rolesMenu := SpMenuPresenter new.
	
	game availableRoles do: [ :role |
		rolesMenu addItem: [ :item | item
			name: role roleName;
			action: [
				connectedClientsTable selectedItem role: role.
				self showConnectedClients ] ] ].

	^ rolesMenu
]

{ #category : 'initialization' }
CMGameInitializerPresenter >> buildTableMenu [

	connectedClientsTable contextMenu: (SpMenuPresenter new 
		addItem: [ :item | item 
			name: 'Role'; 
			subMenu: self buildRolesMenu ];
		addItem: [ :item | item
			name: 'Disconnect';
			action: [ connectedClientsTable selectedItem disconnect ] ]
		yourself).
]

{ #category : 'initialization' }
CMGameInitializerPresenter >> connectPresenters [

	game server whenClientConnectedDo: [ :client | self showConnectedClients ].
	game server whenClientDisconnectedDo: [ :client | self showConnectedClients ].

	inspectServerButton action: [ game server inspect ].
	startGameButton action: [ game startGame ]
]

{ #category : 'layout' }
CMGameInitializerPresenter >> defaultLayout [
	^ SpBoxLayout newTopToBottom
		borderWidth: 5;
		spacing: 10;
		add: (SpGridLayout new
			borderWidth: 0;
			beColumnNotHomogeneous;
			column: 2 expand: true;
				build: [ :builder | builder
				add: 'Status:';
				add: statusLabel;
				nextRow;
				add: '';
				add: addressLabel;
				nextRow ]) height: 70;
		add: (SpBoxLayout newLeftToRight
			spacing: 2;
			add: connectButton;
			add: inspectServerButton width: 40;
			yourself) expand: false;
		add: (SpBoxLayout newLeftToRight
			spacing: 2;
			add: stopAllButton;
			yourself) expand: false;
		add: (SpBoxLayout newTopToBottom
			add: 'Connected clients' expand: false;
			add: connectedClientsTable;
			yourself);
		add: startGameButton expand: false;
		yourself
]

{ #category : 'examples' }
CMGameInitializerPresenter >> example [
	<script: 'self example'>
]

{ #category : 'initialization' }
CMGameInitializerPresenter >> initializeFromExistingServer [
	game server isRunning
		ifTrue: [
			self beInConnectedMode.
			self showConnectedClients ]
		ifFalse: [ self beInDisconnectedMode ]
]

{ #category : 'initialization' }
CMGameInitializerPresenter >> initializePresenters [
			addressLabel := self newLink
		action: [
			Clipboard clipboardText: addressLabel label.
			self inform: 'Copied' ];
		yourself.
	connectedClientsTable := self newTable
		hideColumnHeaders;
		addColumn: (SpImageTableColumn new
			width: 20;
			evaluated: [ :client | self iconNamed: (client isConnected
				ifTrue: [ #testGreen ]
				ifFalse: [ #testRed ]) ];
			beNotExpandable;
			yourself);
		addColumn: (SpStringTableColumn
			title: 'Name'
			evaluated: [ :client | client name ]);
		addColumn: (SpStringTableColumn
			title: 'Role'
			evaluated: [ :client | client role roleName ]);
		yourself.
	self buildTableMenu.
	statusLabel := self newLabel.
	connectButton := self newButton.
	inspectServerButton := self newButton
		help: 'Inspect server';
		icon: (self iconNamed: #smallInspectIt);
		yourself.
	startGameButton := self newButton
		label: 'Start Game';
		icon: CMIcons playIcon;
		yourself.
	stopAllButton := self newButton
		label: 'Stop all running servers';
		icon: CMIcons stopIcon;
		action: [ self stopAllServers ];
		yourself.
	self initializeFromExistingServer
]

{ #category : 'initialization' }
CMGameInitializerPresenter >> initializeWindow: aWindowPresenter [
	super initializeWindow: aWindowPresenter.
	aWindowPresenter whenClosedDo: [
		[ game server stop ] onErrorDo: [ :e | game server log: e ] ]
]

{ #category : 'accessing - model' }
CMGameInitializerPresenter >> setModelBeforeInitialization: aGame [

	game := aGame
]

{ #category : 'as yet unclassified' }
CMGameInitializerPresenter >> showConnectedClients [
	connectedClientsTable items: game server clients.
	game canStart
		ifTrue: [ startGameButton enable ]
		ifFalse: [ startGameButton disable ]
]

{ #category : 'as yet unclassified' }
CMGameInitializerPresenter >> startServer [
	self startServerOn: self class defaultPortNumber
]

{ #category : 'as yet unclassified' }
CMGameInitializerPresenter >> startServerOn: aPortNumber [
	self stopAllServers.
	game server startOn: aPortNumber.
	self beInConnectedMode
]

{ #category : 'as yet unclassified' }
CMGameInitializerPresenter >> stopAllServers [
	(CMGameServer allSubInstances , CMGameServer allInstances) asSet do: [ :s |
		[ s stop ] onErrorDo: [ :e | s log: e ] ].
	 [ self stopServer ] onErrorDo: [ :e | game server log: e ].
	self showConnectedClients
]

{ #category : 'as yet unclassified' }
CMGameInitializerPresenter >> stopServer [

	game server stop.
	self beInDisconnectedMode
]
