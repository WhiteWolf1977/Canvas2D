;**********************************************
;- *** C2D FILE - PATH / 17.05.2026 ***********

CompilerIf	#PB_Compiler_IsIncludeFile	=	#Null

	XIncludeFile	"C2D_Macros.pbi"
	XIncludeFile	"C2D_Enums.pbi"

	Declare	FilePath(Path$)
	Declare	FileLoad(File$, Flags=0)

	CompilerIf	#IsC2D_File	=	2
		Declare		FileSave(File$, *Memory, Length)
		Declare$	FileParent(Path$=#Null$, Dirs=1)
	CompilerEndIf

CompilerEndIf

Procedure	FilePath(Path$)
	C2D\FilePath	=	Path$
EndProcedure
Procedure	FileLoad(File$, Flags=0)

	; Return -> *Memory -> ByteSize = MemorySize(*Memory)

	; Flags = 0 -> free *Memory when next call (Ball3D, Line3D..)
	; Flags = 1 -> user free *Memory, do nothing (XUnPack, NetWork..)

	Static	*Buffer, *Memory
	Protected	ID

	If	*Memory	>	#Null	:	FreeMemory(*Memory)	:	*Memory	=	#Null	:	:	EndIf
	
	; add defaultpath to file?
	If	Len(C2D\FilePath) And FindString(File$, ":")=0	And	FindString(File$, ".\")=0
		File$	=	C2D\FilePath	+	File$
	EndIf

	CompilerIf	#IsC2D_NetWork
		*Memory	=	NetWorkLoad(File$)
	CompilerEndIf

	If	*Memory	<=	#Null
		ID	=	ReadFile(#PB_Any, File$)
		If	ID
			*Memory	=	AllocateMemory(Lof(ID))
			ReadData(ID, *Memory, MemorySize(*Memory))
			CloseFile(ID)
		EndIf
	EndIf

	CompilerIf	#PB_Compiler_Debugger
		If	Len(File$)	And	*Memory	<=	0
			Debug	"i_C2D_File.pbi - FILE-ERROR: " + File$
			Free()
			End
		EndIf
	CompilerEndIf

	*Buffer	=	*Memory	:	If	Flags	:	*Memory	=	#Null	:	EndIf

	ProcedureReturn	*Buffer

EndProcedure

CompilerIf	#IsC2D_File	=	2
	Procedure$	FileParent(Path$=#Null$, Dirs=1)

		Protected	Count

		If	Len(Path$)	<	1
			Path$	=	GetCurrentDirectory()
		EndIf

		Path$	=	GetPathPart(Path$)

		While	Dirs	>	0

			Count	=	CountString(Path$, "\")

			If	Count	>	1
				Path$	=	Left(Path$, Len(Path$) - Len(StringField(Path$, Count, "\")) - 1)
			Else
				Break
			EndIf

			Dirs	-	1

		Wend

		ProcedureReturn	Path$

	EndProcedure
	Procedure	FileSave(File$, *Memory, Length.q)

		; Return = numbytes written or #NULL = Error

		Protected	ID

		If	Len(File$)	And	*Memory	And	Length

			If	Length	>	*Memory	:	Length	-	*Memory	:	EndIf

			; add defaultpath to file?
			If	Len(C2D\FilePath) And FindString(File$, ":")=0	And	FindString(File$, ".\")=0	;StrStrI_(File$, ":")=#Null And StrStrI_(File$, ".\")=#Null
				File$	=	C2D\FilePath	+	File$
			EndIf

			ID	=	CreateFile(#PB_Any, File$)
			If	ID
				Length	=	WriteData(ID, *Memory, Length)
				CloseFile(ID)
				ProcedureReturn	Length
			EndIf

		EndIf

	EndProcedure
CompilerEndIf
; IDE Options = PureBasic 6.30 (Windows - x86)
; CursorPosition = 46
; Folding = K5
; CompileSourceDirectory