"
# Routes 

- url:1701/parse
- url:1701/parse/full

# Usage 

```
Server start.
```

```
curl -X POST http://localhost:1701/parse -d '{
  ""source"": ""import pandas as pd\n\ndf = pd.read_csv('data.csv')\nprint(df.head())""}' -H ""Content-Type: application/json""
```
"
Class {
	#name : 'Server',
	#superclass : 'Object',
	#instVars : [
		'dispatcher',
		'server'
	],
	#category : 'FAST-Parsing-API',
	#package : 'FAST-Parsing-API'
}

{ #category : 'accessing' }
Server class >> start [

	| serv |
	"We start by installing the TS lib dependency"
	"TSLibrariesPython new ensurePythonLibraryExists."
	
	serv := self new server: (ZnServer startDefaultOn: 1701).
	serv registerRoutes.
	serv server delegate: serv dispatcher.
	serv server
		logToTranscript;
		start.

	^ serv
]

{ #category : 'accessing' }
Server >> dispatcher [

	^ dispatcher
]

{ #category : 'accessing' }
Server >> dispatcher: anObject [

	dispatcher := anObject
]

{ #category : 'public' }
Server >> handleParseFullRequest: aRequest [

	| postData dict nbSourceCode sourceFileType |
	postData := aRequest entity contents.
	dict := (NeoJSONReader on: postData readStream) next.

	sourceFileType := dict at: 'source_type' ifAbsent: [ 'script' ].

	"Should handle ifAbsent"
	nbSourceCode := dict at: 'source' ifAbsent: [ ^ Error new signal: 'notebook source is missing in the request' ].


	^ FastParsingService parseFromSource: nbSourceCode withFileType: sourceFileType
]

{ #category : 'public' }
Server >> handleParseRequest: aRequest [
	"Handles the /parse request and returns invocations (calls and imports)"

	| postData dict nbSourceCode importsSousGraphs sourceFileType |
	postData := aRequest entity contents.
	dict := (NeoJSONReader on: postData readStream) next.

	sourceFileType := dict at: 'source_type' ifAbsent: [ 'script' ].

	"Should handle ifAbsent"
	nbSourceCode := dict at: 'source' ifAbsent: [ ^ Error new signal: 'notebook source is missing in the request' ].

	importsSousGraphs := FastParsingService parseInvocationFromSource: nbSourceCode withFileType: sourceFileType.

	^ NeoJSONWriter toString: importsSousGraphs
]

{ #category : 'initialization' }
Server >> registerRoutes [
	"Registers the API's routes"

	dispatcher := ZnDispatcherDelegate new.
	dispatcher map: '/parse' to: [ :request :response |
			| res |
			res := self handleParseRequest: request.
			response
				entity: (ZnEntity json: res);
				"This should return json sous grpahs"yourself ].
	dispatcher map: '/parse/full' to: [ :request :response |
			| res |
			res := self handleParseFullRequest: request.
			response
				entity: (ZnEntity with: res type: ZnMimeType applicationJson);
				yourself ]
]

{ #category : 'accessing' }
Server >> server [ 

	^server
]

{ #category : 'accessing' }
Server >> server: anObject [

	server := anObject
]
