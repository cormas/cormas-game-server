Class {
	#name : 'CMGameServer',
	#superclass : 'Object',
	#instVars : [
		'server',
		'clients',
		'mutex',
		'htmlDirectory',
		'whenDataReceivedBlock',
		'whenClientConnectedBlock',
		'whenClientDisconnectedBlock'
	],
	#category : 'Cormas-GameServer-Server',
	#package : 'Cormas-GameServer',
	#tag : 'Server'
}

{ #category : 'as yet unclassified' }
CMGameServer class >> loginPageHtml [

	^ '<!doctype html>
<html lang="en">
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<title>Game Login</title>
<style>
  body { font-family: system-ui, sans-serif; max-width: 560px; margin: 6rem auto; padding: 0 1rem }
  form { display: flex; gap: .5rem }
  input[type=text]{ flex:1; padding:.6rem .8rem; font-size:1rem }
  button{ padding:.6rem 1rem; font-size:1rem; cursor:pointer }
  .error{ color:#b00020; margin-top:.75rem }
  .ok{ color:#006400; margin-top:.75rem }
  pre{ background:#f6f6f6; padding:.75rem; overflow:auto }
</style>
<h1>Choose your name to join</h1>

<form id="login">
  <input id="name" type="text" placeholder="e.g. alice" required minlength="2" maxlength="24" />
  <button type="submit">Join</button>
</form>

<div id="msg"></div>
<pre id="log" hidden></pre>

<script>
const byId = id => document.getElementById(id);
const nameInput = byId(''name'');
const msg = byId(''msg'');
const log = byId(''log'');

nameInput.value = localStorage.getItem(''cm.name'') || '''';

function show(kind, text){
  msg.className = kind;
  msg.textContent = text;
}

function addLog(x){
  log.hidden = false;
  log.textContent += x + "\n";
}

let ws = null;

let token = localStorage.getItem(''cm.token'') || '''';
if(!token){
  token = Array.from(crypto.getRandomValues(new Uint32Array(4)), n => n.toString(16)).join('''');
  localStorage.setItem(''cm.token'', token);
}

byId(''login'').addEventListener(''submit'', (e) => {
  e.preventDefault();
  const name = nameInput.value.trim();
  if(!name){ show(''error'', ''Please enter a name''); return; }

  const proto = location.protocol === ''https:'' ? ''wss'' : ''ws'';
  const url = `${proto}://${location.host}/ws`;
  ws = new WebSocket(url);

  ws.addEventListener(''open'', () => {
    ws.send(JSON.stringify({ type: ''bonjour'', name: name, token: token }));
  });

  ws.addEventListener(''message'', (ev) => {
    try {
      const msgObj = JSON.parse(ev.data);
      if(msgObj.type === ''welcome''){
        localStorage.setItem(''cm.name'', msgObj.id);
        show(''ok'', `Welcome, ${msgObj.id}! Connected.`);
        addLog(''CONNECTED as '' + msgObj.id);
      } else if(msgObj.type === ''rejected'' && msgObj.reason === ''name-taken''){
        show(''error'', ''This name is already used by a connected player. Choose another.'');
        ws.close();
      } else if(msgObj.type === ''replaced''){
        show(''error'', ''This name was opened in another tab or window.'');
        ws.close();
      } else if(msgObj.type === ''error''){
        show(''error'', ''Error: '' + (msgObj.reason || ''unknown''));
      } else {
        addLog(''<< '' + ev.data);
      }
    } catch(err) {
      addLog(''<< '' + ev.data);
    }
  });

  ws.addEventListener(''close'', () => {
    addLog(''DISCONNECTED'');
  });

  ws.addEventListener(''error'', () => {
    show(''error'', ''Connection error'');
  });
});
</script>
</html>'
]

{ #category : 'as yet unclassified' }
CMGameServer >> broadcast: aDictionaryOrString [
	"Send to every connected client. The others get the state when they reconnect"

	mutex critical: [
			self connectedClients do: [ :client |
				client sendMessage: aDictionaryOrString ] ]
]

{ #category : 'as yet unclassified' }
CMGameServer >> broadcastStartGame [

	mutex critical: [ self connectedClients do: #sendGameStartedMessage ]
]

{ #category : 'testing' }
CMGameServer >> client: newClient canReplace: oldClient [
	"Whether newClient can take the place of a connected client with the same name. By default, only from the same browser."

	^ (oldClient handshake at: 'token' ifAbsent: [ '' ])
		= (newClient handshake at: 'token' ifAbsent: [ '' ])
]

{ #category : 'as yet unclassified' }
CMGameServer >> clientRegistered: aClient [
	self game catchUp: aClient

]

{ #category : 'accessing' }
CMGameServer >> clients [

	^ clients values
]

{ #category : 'as yet unclassified' }
CMGameServer >> closeAllClients [
	mutex critical: [
		self clients do: [ :client |
			[ client sendMessage: (Dictionary new at: 'type' put: 'closed'; yourself).
			client disconnect ] onErrorDo: [ :e | self log: e ] ].
		clients removeAll ]
]

{ #category : 'accessing' }
CMGameServer >> connectedClients [

	^ self clients select: [ :each | each isConnected ]
]

{ #category : 'accessing' }
CMGameServer >> game [
	^ self subclassResponsibility

]

{ #category : 'as yet unclassified' }
CMGameServer >> gameMasterPage [
	^ self subclassResponsibility
]

{ #category : 'as yet unclassified' }
CMGameServer >> handleData: aDictionary forClient: aClient [
	
	| type |
	
	type := aDictionary at: 'type' ifAbsent: [ 
		self flag: 'TODO'. "send error message to client becuase type is not optional"
		^ self ].
	
	type = 'ping' ifTrue: [ 
		aClient sendPongMessage.
		"^ self" ].

	"other message types here"
	whenDataReceivedBlock value: aDictionary value: aClient
]

{ #category : 'as yet unclassified' }
CMGameServer >> handleWebSocket: ws [
	| client accepted |
	client := CMGameClient fromWebSocket: ws.
	client readNameFromHandshake.

	"Failed handshake: no phantom player"
	client name isEmpty ifTrue: [ ^ self ].

	accepted := mutex critical: [
		| previous previousConnected |
		previous := clients at: client name ifAbsent: [ client ].
		previousConnected := previous ~~ client and: [ previous isConnected ].
		((self refuses: client) or: [ previousConnected and: [ (self client: client canReplace: previous) not ] ])
			ifTrue: [ false ]
			ifFalse: [
				"Same name: the player is coming back, keep the role"
				client role: previous role.
				previousConnected ifTrue: [
					previous sendMessage: (Dictionary new at: 'type' put: 'replaced'; yourself).
					[ previous disconnect ] onErrorDo: [ :e | self log: e ] ].
				clients at: client name put: client.
				true ] ].

	accepted ifFalse: [
		client sendMessage: (Dictionary new at: 'type' put: 'rejected'; at: 'reason' put: 'name-taken'; yourself).
		[ client disconnect ] onErrorDo: [ :e | self log: e ].
		^ self ].

	[ whenClientConnectedBlock value: client ] onErrorDo: [ :e | self log: e ].
	client sendRegisteredMessage.
	[ self clientRegistered: client ] onErrorDo: [ :e | self log: e ].
	self readLoopForClient: client
]

{ #category : 'accessing' }
CMGameServer >> htmlDirectory: aString [

	htmlDirectory := aString
]

{ #category : 'as yet unclassified' }
CMGameServer >> htmlFrom: aFileName [

	^ (htmlDirectory asFileReference / aFileName) contents
]

{ #category : 'initialization' }
CMGameServer >> initialize [

	super initialize.
	mutex := Mutex new.
	clients := Dictionary new.
	htmlDirectory := 'html/'.
	
	"Use setter method to replace this block with a custom callback to process the game input"
	whenDataReceivedBlock := [ :data :client | self log: ('[',  client name, ' @ ', Time now asString, '] :', data asString) ].
	whenClientConnectedBlock := [ :client | self log: ('Client connected: ', client name) ].
	whenClientDisconnectedBlock := [ :client | self log: ('Client disconnected: ', client name) ].
]

{ #category : 'testing' }
CMGameServer >> isRunning [

	^ server isNotNil
]

{ #category : 'as yet unclassified' }
CMGameServer >> localNetworkAddresses [
	| file command output addresses rank |
	file := FileLocator temp / 'cormas-ipconfig.txt'.
	command := OSPlatform current isWindows
		ifTrue: [ 'ipconfig > "' , file fullName , '"' ]
		ifFalse: [ '(ip -4 -o addr || /sbin/ifconfig) > "' , file fullName , '" 2>/dev/null' ].
	output := [
		LibC runCommand: command.
		file exists
			ifTrue: [ file binaryReadStreamDo: [ :stream | stream upToEnd asString ] ]
			ifFalse: [ '' ] ]
		on: Error
		do: [ :e |
			self log: 'Could not read the network configuration: ' , e printString.
			'' ].
	file ensureDelete.
	addresses := OrderedCollection new.
	output lines do: [ :line |
		#( 'IPv4' 'inet ' )
			detect: [ :marker | line includesSubstring: marker ]
			ifFound: [ :marker |
				| found |
				found := (line copyFrom: (line findString: marker) + marker size to: line size)
					allRegexMatches: '\d+\.\d+\.\d+\.\d+'.
				found ifNotEmpty: [ addresses addIfNotPresent: found first ] ] ].
	addresses := addresses reject: [ :each | (each beginsWith: '127.') or: [ each beginsWith: '169.254.' ] ].
	rank := [ :ip |
		(ip beginsWith: '192.168.')
			ifTrue: [ 1 ]
			ifFalse: [
				(ip beginsWith: '10.')
					ifTrue: [ 2 ]
					ifFalse: [ (ip beginsWith: '172.') ifTrue: [ 3 ] ifFalse: [ 4 ] ] ] ].
	^ (addresses asSortedCollection: [ :a :b | (rank value: a) <= (rank value: b) ]) asArray

]

{ #category : 'logging' }
CMGameServer >> log: anObject [

	anObject asString traceCr
]

{ #category : 'as yet unclassified' }
CMGameServer >> mapSharedFilesOn: aDispatcher [
	(self sharedWebFolder exists
		ifTrue: [ self sharedWebFolder files ]
		ifFalse: [ #() ]) do: [ :file |
			aDispatcher map: '/cormas/' , file basename to: [ :request :response |
				response entity: (ZnEntity
					with: (file binaryReadStreamDo: [ :stream | stream upToEnd ])
					type: (ZnMimeType forFilenameExtension: file extension)).
				response ] ].
	aDispatcher map: '/projection' to: [ :request :response |
		response entity: (ZnEntity html: (self projection pageFrom: self gameMasterPage)).
		response ]
]

{ #category : 'accessing' }
CMGameServer >> players [
	^ self clients reject: [ :client |
		client role isGameMaster or: [ self projection isProjection: client ] ]

]

{ #category : 'accessing' }
CMGameServer >> portNumber [

	^ server port
]

{ #category : 'as yet unclassified' }
CMGameServer >> projection [
	^ CMGameProjection new
]

{ #category : 'as yet unclassified' }
CMGameServer >> publishState [
	(mutex critical: [ self clients copy ]) do: [ :client | self game catchUp: client ]

]

{ #category : 'as yet unclassified' }
CMGameServer >> readLoopForClient: aClient [

	| data |

	"Main read loop for this connection"
	[ 
		[ [ aClient isConnected ] whileTrue: [
			[
				data :=aClient readMessage. "blocks until a frame arrives or socket closes"
				data ifNotNil: [ self receive: data from: aClient ]
			] on: ConnectionTimedOut do: [
				"This happens when client is inactive for a long time. In this case, we disconnect the client
				and exit the loop"
				aClient disconnect ] ] ]
			on: ConnectionClosed
			do: [ :e | "The phone closed the connection" ]
	] ensure: [ 
		"Unregister only if this ws is still the current one for clientId (avoid racing with a fast reconnection)"
		mutex critical: [ 
			clients at: aClient name ifPresent: [ :c |
				"clients removeKey: c name."
				[ whenClientDisconnectedBlock value: c ] onErrorDo: [ :e | self log: e ] ] ] ]
]

{ #category : 'as yet unclassified' }
CMGameServer >> receive: aDictionary from: aClient [
	self handleData: aDictionary forClient: aClient
]

{ #category : 'as yet unclassified' }
CMGameServer >> refuses: aClient [
	^ false
]

{ #category : 'as yet unclassified' }
CMGameServer >> sharedWebFolder [
	^ (IceRepository registry
		detect: [ :repository | repository includesPackageNamed: 'Cormas-GameServer' ]
		ifNone: [ ^ FileSystem memory root ]) location / 'web'
]

{ #category : 'accessing' }
CMGameServer >> startOn: aPortNumber [
	"Start HTTP server with a WebSocket endpoint at /ws."
	| wsDelegate dispatcher |
	server ifNotNil: [ self error: 'Already running!' ].

	dispatcher := ZnDispatcherDelegate new.
	wsDelegate := ZnWebSocketDelegate map: '/' to: [ :ws | self handleWebSocket: ws ].
	dispatcher map: '/ws' to: [ :request :response |
		wsDelegate handleRequest: request ].
	dispatcher map: '/' to: [ :request :response |
		response entity: (ZnEntity html: self class loginPageHtml) ].

	server := self startZincFrom: aPortNumber.
	self log: 'Started a server at localhost:' , server port printString.
	server delegate: dispatcher
]

{ #category : 'as yet unclassified' }
CMGameServer >> startZincFrom: aPortNumber [
	aPortNumber to: aPortNumber + 20 do: [ :port |
		([ (ZnNetworkingUtils serverSocketOn: port) destroy. true ] on: Error do: [ :e | false ])
			ifTrue: [ ^ ZnServer startOn: port ]
			ifFalse: [ self log: 'Port ' , port printString , ' is busy, trying the next one' ] ].
	self error: 'No free port between ' , aPortNumber printString , ' and ' , (aPortNumber + 20) printString
]

{ #category : 'accessing' }
CMGameServer >> stop [
	server ifNil: [ ^ self ].
	[ self closeAllClients ] onErrorDo: [ :e | self log: e ].
	server stop.
	server := nil.
]

{ #category : 'as yet unclassified' }
CMGameServer >> stopOtherServersOn: aPortNumber [
	CMGameServer allSubInstances do: [ :each |
		(each ~~ self and: [ each isRunning and: [ each portNumber = aPortNumber ] ])
			ifTrue: [ [ each stop ] onErrorDo: [ :e | self log: e ] ] ]
]

{ #category : 'enumerating' }
CMGameServer >> whenClientConnectedDo: aBlock [
	"aBlock: [ :client | ... ]"
	whenClientConnectedBlock := aBlock
]

{ #category : 'enumerating' }
CMGameServer >> whenClientDisconnectedDo: aBlock [
	"aBlock: [ :client | ... ]"
	whenClientDisconnectedBlock := aBlock
]

{ #category : 'enumerating' }
CMGameServer >> whenDataReceivedDo: aBlock [
	"aBlock: [ :data :client | ... ]"
	whenDataReceivedBlock := aBlock
]
