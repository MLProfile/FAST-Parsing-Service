"
I convert Jupiter Notebook files (`.ipynb` extension) into python file (`.py` extension).  
"
Class {
	#name : 'Notebook2Script',
	#superclass : 'Object',
	#classInstVars : [
		'tempFilePath'
	],
	#category : 'FAST-Parsing-API',
	#package : 'FAST-Parsing-API'
}

{ #category : 'writing' }
Notebook2Script class >> convert [
	"This method use OSSubprocess to convert the notebook to python script. 
	To use it while developing, change command path to a local venv with jupytext installed"

	| newSourceCode |
	OSSUnixSubprocess new
		command: '/usr/local/bin/jupytext';
		arguments: {
				'--to'.
				'py'.
				'--output'.
				'-'.
				tempFilePath pathString };
		redirectStdout;
		redirectStderr;
		runAndWaitOnExitDo: [ :process :outString :errString |
				process isSuccess
					ifTrue: [ newSourceCode := outString ]
					ifFalse: [ self error: errString ] ].
	self deleteTemporaryFile.

	^ newSourceCode
]

{ #category : 'api' }
Notebook2Script class >> convertSource: aSourceCode [
	"Convert the given notebook source code into a python script source code"

	^ self new
		  createTemporaryFileWith: aSourceCode;
		  convert
]

{ #category : 'writing' }
Notebook2Script class >> createTemporaryFileWith: aSourceCode [
	"Creates a temporary file and put the given source code into it"

	tempFilePath := FileLocator temp / (UUID new asString , '.ipynb').
	tempFilePath writeStreamDo: [ :stream | stream nextPutAll: aSourceCode ]
]

{ #category : 'writing' }
Notebook2Script class >> deleteTemporaryFile [
	"Deletes the temporary file"

	tempFilePath ensureDelete
]
