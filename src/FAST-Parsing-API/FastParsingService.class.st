"
Parse python source code (from script or notebook) and return its FAST model.
"
Class {
	#name : 'FastParsingService',
	#superclass : 'Object',
	#instVars : [
		'source',
		'model',
		'importsSousGraphs',
		'jsonModel',
		'sourceFileType'
	],
	#category : 'FAST-Parsing-API',
	#package : 'FAST-Parsing-API'
}

{ #category : 'parsing' }
FastParsingService class >> parseFromSource: nbSourceCode fileType: aSourceFileType [

^ self new
		  source: nbSourceCode;
		  sourceFileType: aSourceFileType; 
		  convertNotebook2Script;
		  parse;
		  yourself
]

{ #category : 'parsing' }
FastParsingService class >> parseInvocationFromSource: nbSourceCode fileType: sourceFileType [

^ self new
		  source: nbSourceCode;
		  sourceFileType: sourceFileType; 
		  convertNotebook2Script;	
		  parseInvocation;
		  yourself
]

{ #category : 'private utils' }
FastParsingService >> convertNotebook2Script [

	sourceFileType = 'notebook' ifTrue: [ source := (Notebook2Script convertSource: source) source. ].
]

{ #category : 'private utils' }
FastParsingService >> endLineNumber: aFastEntity [ 

	^ aFastEntity sourceText lineNumberCorrespondingToIndex: (aFastEntity endPos)
]

{ #category : 'accessing' }
FastParsingService >> importsSousGraphs [

	^ importsSousGraphs
]

{ #category : 'accessing' }
FastParsingService >> importsSousGraphs: anObject [

	importsSousGraphs := anObject
]

{ #category : 'accessing' }
FastParsingService >> jsonModel [

	^jsonModel
]

{ #category : 'accessing' }
FastParsingService >> jsonModel: anObject [

	jsonModel := anObject
]

{ #category : 'parsing' }
FastParsingService >> parse [
	"Parses the source code and export the parsed model as JSON"

	model := FASTPythonImporter parse: source.
	jsonModel := model exportAsJSONWithDerived
]

{ #category : 'parsing' }
FastParsingService >> parseInvocation [
	"Parses the source code and extracts imports and calls from the parsed model"

	| imports calls |
	model := FASTPythonImporter parse: source.
	"Methond should not be named parse invocation since we will also return import statments"

	imports := (FQTypeQuery types: { FASTPyImportStatement }) executeOn: model.
	calls := (FQTypeQuery types: { FASTPyCall }) executeOn: model.

	self sousGraphsFromimports: imports AndInvocation: calls
]

{ #category : 'accessing' }
FastParsingService >> source [

	^ source
]

{ #category : 'accessing' }
FastParsingService >> source: aSourceCode [

	source := aSourceCode
]

{ #category : 'accessing' }
FastParsingService >> sourceFileType [

	^ sourceFileType
]

{ #category : 'accessing' }
FastParsingService >> sourceFileType: aSourceFileType [

	sourceFileType := aSourceFileType
]

{ #category : 'private utils' }
FastParsingService >> sousGraphsFromimports: imports AndInvocation: calls [

	| jsonImport jsonCalls |
	jsonImport := imports asCollection collect: [ :import |
			              Dictionary new
				              at: 'id' put: UUID new asString;
				              at: 'library' put: '';
				              at: 'function' put: '';
				              at: 'line' put: (Dictionary new
						               at: 'start' put: (self startLineNumber: import);
						               at: 'end' put: (self endLineNumber: import);
						               yourself);
				              at: 'cursor' put: (Dictionary new
					               at: 'start' put: import startPos;
					               at: 'end' put: import endPos;
					               yourself);
				              at: 'source' put: import sourceCode;
				              at: 'step_name' put: 'Library Loading';
				              yourself ].

	jsonCalls := calls asCollection collect: [ :call |
			             Dictionary new
				             at: 'id' put: UUID new asString;
				             at: 'library' put: '';
				             at: 'function' put: call callee name;
				             at: 'line' put: (Dictionary new
						              at: 'start' put: (self startLineNumber: call);
						              at: 'end' put: (self endLineNumber: call);
						              yourself);
				             at: 'cursor' put: (Dictionary new
					              at: 'start' put: call startPos;
					              at: 'end' put: call endPos;
					              yourself);
				             at: 'source' put: call sourceCode;
				             at: 'step_name' put: '';
				             yourself ].

	jsonImport addAll: jsonCalls.
	jsonImport sort: [ :first :second | (first at: 'cursor' at: 'start') < (second at: 'cursor' at: 'start') ].
	importsSousGraphs := NeoJSONWriter toString: jsonImport "Bouger ça dans la classe serveur"
]

{ #category : 'private utils' }
FastParsingService >> startLineNumber: aFastEntity [ 

	^ aFastEntity sourceText lineNumberCorrespondingToIndex: (aFastEntity startPos)
]
