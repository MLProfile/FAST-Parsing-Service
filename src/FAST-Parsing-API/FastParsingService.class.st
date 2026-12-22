"
Parse python source code (from script or notebook) and return its FAST model.
"
Class {
	#name : 'FastParsingService',
	#superclass : 'Object',
	#category : 'FAST-Parsing-API',
	#package : 'FAST-Parsing-API'
}

{ #category : 'private utils' }
FastParsingService class >> convertNotebook2ScriptFromSourceCode: aSourceCode withFileType: aFileType [
	"Converts a notebook source code into a script one (except if it is already a script source code)"

	aFileType = 'notebook'
		ifTrue: [ ^ Notebook2Script convertSource: aSourceCode ]
		ifFalse: [ ^ aSourceCode ]
]

{ #category : 'private utils' }
FastParsingService class >> endLineNumber: aFastEntity [ 

	^ aFastEntity sourceText lineNumberCorrespondingToIndex: (aFastEntity endPos)
]

{ #category : 'parsing' }
FastParsingService class >> parseFromSource: aSourceCode withFileType: aFileType [
	"Parses the source code and export the parsed model as JSON"

	| model |
	model := FASTPythonImporter parse: (self convertNotebook2ScriptFromSourceCode: aSourceCode withFileType: aFileType).
	^ model exportAsJSONWithDerived
]

{ #category : 'parsing' }
FastParsingService class >> parseInvocationFromSource: aSourceCode withFileType: aFileType [
	"Parses the source code and extracts imports and calls from the parsed model"

	| imports calls model |
	model := FASTPythonImporter parse: (self convertNotebook2ScriptFromSourceCode: aSourceCode withFileType: aFileType).
	"Methond should not be named parse invocation since we will also return import statments"

	imports := (FQTypeQuery types: { FASTPyImportStatement }) executeOn: model.
	calls := (FQTypeQuery types: { FASTPyCall }) executeOn: model.

	^ self sousGraphsFromimports: imports andInvocation: calls
]

{ #category : 'private utils' }
FastParsingService class >> sousGraphsFromimports: imports andInvocation: calls [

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
	^ jsonImport sort: [ :first :second | (first at: 'cursor' at: 'start') < (second at: 'cursor' at: 'start') ]
]

{ #category : 'private utils' }
FastParsingService class >> startLineNumber: aFastEntity [

	^ aFastEntity sourceText lineNumberCorrespondingToIndex: aFastEntity startPos
]
