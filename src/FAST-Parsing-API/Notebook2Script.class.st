"
I convert Jupiter Notebook files (`.ipynb` extension) into python file (`.py` extension).  
"
Class {
	#name : 'Notebook2Script',
	#superclass : 'Object',
	#instVars : [
		'source',
		'tempFilePath'
	],
	#category : 'FAST-Parsing-API',
	#package : 'FAST-Parsing-API'
}

{ #category : 'api' }
Notebook2Script class >> convertSource: aSource [
	"Convert the given notebook source code into a python script source code"

	^ self new
		  source: aSource;
		  writeFile;
		  convert;
		  yourself
]

{ #category : 'writing' }
Notebook2Script >> convert [
	"This method use OSSubprocess to convert the notebook to python script. 
	To use it while developing, change command path to a local venv with jupytext installed"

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
					ifTrue: [ source := outString ]
					ifFalse: [ self error: errString ] ].
	self deleteFile
]

{ #category : 'writing' }
Notebook2Script >> deleteFile [
	"Deletes the temporary file"

	tempFilePath ensureDelete
]

{ #category : 'accessing' }
Notebook2Script >> source [

	^source 
]

{ #category : 'accessing' }
Notebook2Script >> source: aSource [

	source := aSource 
]

{ #category : 'writing' }
Notebook2Script >> writeFile [
	"Writes source code in a temporary file"

	tempFilePath := FileLocator temp / (UUID new asString , '.ipynb').

	tempFilePath writeStreamDo: [ :stream | stream nextPutAll: source ]
]
