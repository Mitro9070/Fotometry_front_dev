
#define   error_Success 					0
#define   error_BadDB 						1
#define   error_BadKey 						2
#define   error_CantOpen 					3
#define   error_CantRead 					4
#define   error_CantWrite 				5
#define   error_OutOfMemory 			6
#define		error_Invalid_Parameter	7
#define   error_Access_Denied 		8

#define   reg_Sz 1                        // string type

#define   hKey_Classes_Root 1

// necessary types.  Everything in this API is 32-bit.

#define HKey    Longint
#define PHKey   *HKey

// API exports from the library
/*
import Longint RegOpenKey( HKey Key, *asciiz SubKey, *HKey Result )
		SHELL 1;

import Longint RegCreateKey(HKey Key, *asciiz SubKey,*HKey Result)  SHELL 2;
import Longint RegCloseKey(HKey Key)  SHELL 3;
import Longint RegDeleteKey(HKey Key, *asciiz SubKey)  SHELL 4;
import Longint RegSetValue(HKey Key, *asciiz SubKey, Longint ValType,
	*asciiz Value, Longint cb)  SHELL 5;
import Longint RegQueryValue(HKey Key, *asciiz SubKey, *asciiz Value,
	*Longint cb)  SHELL 6;
import Longint RegEnumKey(HKey Key, Longint index, *asciiz Buffer,
	Longint cb)  SHELL 7;
*/

import int	DragQueryFile(
		THandle Drop,
		int 		FileIndex,
		*asciiz FileName,
		int			cb
		)  shell32 'DragQueryFileA';

import int	DragQueryFileInt(
		THandle Drop,
		int			FileIndex,
		int 		FileName,
		int			cb
		)  shell32 'DragQueryFileA';

import Bool DragQueryPoint( THandle Drop, PPoint Pt )
		shell32 'DragQueryPoint';

import void DragFinish( THandle Drop )
		shell32 'DragFinish';

import void DragAcceptFiles( HWnd Wnd, Bool Accept )
		shell32 'DragAcceptFiles';

import HIcon ExtractIcon(
		THandle Inst,
		*asciiz ExeFileName,
		int			IconIndex
		)  shell32 'ExtractIconA';

// error values for ShellExecute( ) beyond the regular WinExec( ) codes

#define   se_err_Share 						26
#define   se_err_AssocIncomplete	27
#define   se_err_DDETimeout				28
#define   se_err_DDEFail 					29
#define   se_err_DDEBusy 					30
#define   se_err_NoAssoc 					31

import THandle ShellExecute(
		HWnd 		HWnd,
		asciiz 	Operation,
		asciiz 	FileName,
		asciiz 	Parameters,
		asciiz 	Directory,
		int			ShowCmd
		)  shell32 'ShellExecuteA';

import THandle FindExecutable(
		*asciiz FileName,
		*asciiz Directory,
		*asciiz Result
		)  shell32 'FindExecutableA';
