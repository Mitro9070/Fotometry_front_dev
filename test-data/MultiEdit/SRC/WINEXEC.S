macro_file WinExec;
/******************************************************************************
														 Multi-Edit Macro File
															 15-Jul-97  16:06

	Function: Macros to allow executing external programs
	Author  : Dan Hughes

	$Header: /MeWin32/Src/WINEXEC.S 18    3/13/98 11:18a Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

// Mew32 only

#include Win32.sh
#include Messages.sh
#include MewLib32.sh

//#include ShellApi.sh
#include Mew_Dlgs.sh
#include MeTools.sh
#include WinExec.sh
#include IdExe.sh
#include Dialog.sh
#include StdDlgs.sh
#include Mew.sh
#include ResWin.sh
#include MewList2.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif

#define exec_Use_Semiphore 1

#define _dosExecFile		"DOSEXEC"
#define _w32ExecFile		"W32EXEC"

#define _exeExt					".EXE"
#define _iniExt					".INI"
#define _outExt					".OUT"
#define _semExt					".SEM"
#define _runExt					".RUN"
#define _startExt				".GO"

#define id_tsk_TaskLst	1000
#define id_tsk_Process	2001

#define _execTask 			"ExecTask_"

global {
	str g_ExecTasks				"ExecTasks";
	str g_TaskOutFile			"!TaskOutFile";

	int g_ExecTaskCnt			"ExecTaskCnt";

	// Results Window ExecTask globals
	int g_TaskWin					"~TaskWin";
	int g_TaskTab					"~TaskTab";
	int g_TaskDlg					"~TaskDlg";
}

prototype WinExec {
	int  _ExecProcessRC( int ExeType, str OutFile );
	void _ExecTimerEvent( );
	int  _ExecTaskNo( int TaskNo );
	int  _ExecSetTask( int TaskNo, int EventHan, str ExecBkgTaskMac, str Task,
					int Flags );
	int  _TaskUpdateLst( );
}

int WinExecAndWait(
    str Path[ 1024 ],
    str Working_Dir[ 260 ],
		int Flags,
		str Title,
    str Semiphore_File[ 260 ]
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 12-Jun-97  12:58

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Line_Height = 0,
      Font_Height = 0,
      Font_Width  = 0,
      DFont       = 0;
  int Main_Dlg    = 0,
      Visibility  = sw_ShowNormal,
      Loop_Res    = 0;

	int InstanceID;
  int Result = _exec_Success;

	int Using_Semiphore = ( Svl( Semiphore_File ) != 0 );

  int Frame_Is_Enabled;
  int Tr = Refresh;

  int NoExec           = ( Flags & _ep_flags_NoExec );
  int NoWait           = ( Flags & ( _ep_flags_DontWait | _ep_flags_RunBkg ) );
  int ShowBypassDlg    = !( Flags & ( _ep_flags_NoBypass | _ep_flags_DontWait ) );
  int RunBkg           = ( Flags & _ep_flags_RunBkg );
  int NoSavFile        = Flags & _ep_flags_NoSavFile;
	int SavActivateFlags = ActivateFlags;
	int Null = 0;

	struct TMsg Msg;

	struct TStartupInfo Si;
	struct TProcessInfo Pi;

  Refresh = false;
	Working;

	ExecErrorCode = 0;

	if ( RunBkg ) {
    ShowBypassDlg = false;
	}
	if ( NoSavFile ) {
    ActivateFlags &= 0xFFFFFFFF ^ _saveOnDeactivate;
	}
	switch ( Flags & 0x000F0000 ) {
		case _ep_flags_Hide :
			Visibility = sw_Hide;
			break;

    case _ep_flags_Minimized :
			Visibility = sw_ShowMinimized;
			break;

    case _ep_flags_Maximized :
			Visibility = sw_ShowMaximized;
			break;
	}

	call Build_Exec_Box;

	if ( Using_Semiphore ) {
    Set_File_Attr( Semiphore_File, 0 );
    Error_Level = 0;
    Del_File( Semiphore_File );
    Error_Level = 0;
	}

	if ( NoExec ) {

		int Han;

		if ( S_Create_File( Path, Han ) == 0 ) {  // Create start file
			S_Close_File( Han );
		}
	}
	else {

    int Param_Index = XPos( " ", Path, 1 );

		if ( !Param_Index ) {
      Param_Index = Svl( Path ) + 1;
		}
    if ( Svl( Working_Dir ) != 0 ) {
//      Working_Dir = GetShortName( Working_Dir );
      if ( Svl( Working_Dir ) > 3 ) {
        Working_Dir = RemoveTrailingSlash( Working_Dir );
			}
		}
		else {
			Working_Dir = FExpand( "" );
		}
		call Set_Startup_Info;
  	Result = CreateProcess(
						 		0,                      // filename
      					Path,		                // full command line for child
      					Null, 									// process security descriptor
      					Null, 									// thread security descriptor
      					false, 									// inherit handles?
      					0,  										// creation flags
      					Null, 									// inherited environment address
      					Working_Dir,						// startup dir; NULL = start in current
      					&SI,  									// pointer to startup info (input)
      					&PI                     // pointer to process info (output)
								);
		if ( Result ) {
  		CloseHandle( PI.HThread );
			InstanceId = PI.HProcess;
			Result = _exec_Success;
		}
		else {
			Result = _exec_Error;
			call Kill_Exec_Box;
			Refresh = TR;
			return ( Result );
		}
	}
	Working;
	if ( Result == _exec_Success ) {
		do {
      while ( PeekMessage( &Msg, 0, 0, 0, pm_Remove ) ) {
        if( Msg.Message == wm_Quit ) {
          PostMessage( Msg.HWnd, Msg.Message, Msg.WParam, Msg.LParam );
          Result = _exec_Abort;
					break;
				}
				if ( ShowBypassDlg ) {
					if ( Msg.Message == wm_Mew_DlgReturn ) {
						if ( ( Msg.WParam == 2 ) || ( Msg.WParam == 999 ) ) {
              Result = _exec_Abort;
							break;
						}
					}
				}
				TranslateMessage( &Msg );
				DispatchMessage( &Msg );
				Working;
			}
			if ( NoWait ) {
				if ( RunBkg ) {
					if ( Length( BkgTaskMac ) != 0 ) {

						int TaskNo = _ExecTaskNo( 0 );
						int EventHan = Set_Timer_Event( "_ExecTimerEvent /#=" +
								Str( TaskNo ) + "/I=" + Str( InstanceId ) +
								"/S=" + Semiphore_File, 18, 0 );

						_ExecSetTask( TaskNo, EventHan, BkgTaskMac, Title, Flags );
						BkgTaskMac = "";
						ExecErrorCode = TaskNo;
					}
//					if ( ( NoWait & _ep_flags_DontWait ) != 0 ) {
						WaitForSingleObject( InstanceId, 100 );
  					SetForegroundWindow( Window_Handle );
//						SetFocus( Window_Handle );
//					}
				}
				Result = _exec_Abort;
			}
			else if ( Using_Semiphore ) {
				Loop_Res = File_Exists( Semiphore_File ) == 1;
				if ( Loop_Res ) {
          if ( ( NoExec == false ) && ( ExecKeep == 0 ) ) {
            Loop_Res = false;
            Using_Semiphore = false;
					}
				}
        WaitForSingleObject( InstanceId, 100 );
			}
			else {
//        Loop_Res = WaitForSingleObject( InstanceId, 1 ) == wait_Object_0;
        Loop_Res = WaitForSingleObject( InstanceId, 100 ) == wait_Object_0;
		  }
		} while ( !Result && !Loop_Res );
	}
	if ( !( NoWait && RunBkg ) ) {
		CloseHandle( InstanceId );
	}
	call Kill_Exec_Box;
  Refresh = Tr;
//	if ( ( ExecKeep > 0 ) && Svl( Semiphore_File ) ||
//			( RunBkg && ( NoWait != _ep_flags_RunBkg ) ) ) {
//		if ( ( ExecId == _exe_id_Dos ) || ( ExecId == _exe_id_Os2 ) ||
//				( ExecId == _exe_id_Nt ) ) {
//			SetFocus( Window_Handle );
//		}
//	}
  ProcessMsgQueue( 10 );
  SetForegroundWindow( Frame_Handle );
	ActivateFlags = SavActivateFlags;
	return ( Result );


// **** Internal routines ****

Build_Exec_Box:
	if ( Svl( Title ) == 0 ) {
		Title = Path;
	}
	if ( ShowBypassDlg ) {
		Main_Dlg = Create_MEW_Dlg( "Executing...", "", Frame_Handle, 0 );

		Get_MEW_Dlg_Metrics( Main_Dlg, Line_Height, Font_Height, Font_Width, DFont );

		int DC = GetDc( Main_Dlg );

		SelectObject( DC, DFont );

		int L = GetTextExtent( DC, Title, Svl( Title ) + 1 ) & 0xFFFF;

		if ( L > 500 ) {
			L = 500;
		}
		if ( L < 100 ) {
			L = 100;
		}
		ReleaseDC( Main_Dlg, DC );

		Create_MEW_Ctrl( "STATIC", "", ss_BlackFrame,
				1, 7,
				L + 8 , Line_Height * 3 + 6,
				Main_Dlg, 1004, App_Handle, 0 );

		Create_MEW_Ctrl( "STATIC", Title, ss_Center,
				Font_Width, 10,
				L, Line_Height * 3,
				Main_Dlg, 1004, App_Handle, 0 );

		Create_MEW_Ctrl( "BUTTON", "Bypass", bs_DefPushbutton,
				( L / 2 ) - ( Font_Width * 7 ), 5 * Line_Height,
				Font_Width * 14, Line_Height + ( Font_Height / 2 ),
				Main_Dlg, 2, App_Handle, 0 );

		EnableWindow( main_dlg, TRUE );
		BringWindowToTop( main_dlg );
		ShowWindow( main_dlg, TRUE );
	}
	/* else
	{
		frame_is_enabled = IsWindowEnabled(frame_handle);
		if(frame_is_enabled)
			EnableWindow( frame_handle, false );
	} */
	ret;

Kill_Exec_Box:
	if ( Main_Dlg != 0 ) {
		Destroy_Mew_Dlg( Main_Dlg );
	}
	/* else
	{
		if(frame_is_enabled)
			EnableWindow(frame_handle, true );
	} */
	ret;

Set_Startup_Info:
	si.cb 						 = 17 * 4;
  si.lpReserved 		 = 0;
  si.lpDesktop 			 = 0;
  si.lpTitle 				 = 0;
  si.dwX 						 = 0;
  si.dwY 						 = 0;
  si.dwXSize 				 = 0;
  si.dwYSize 				 = 0;
  si.dwXCountChars 	 = 0;
  si.dwYCountChars 	 = 0;
  si.dwFillAttribute = 0;
//  si.dwFlags 				 = startf_UseStdHandles | startf_UseShowWindow;
  si.dwFlags 				 = startf_UseShowWindow;
  si.wShowWindow 		 = Visibility;
  si.cbReserved2 		 = 0;
  si.lpReserved2 		 = 0;
  si.hStdInput 			 = 0;
  si.hStdOutput 		 = 0;
  si.hStdError 			 = 0;
	ret;

}  // WinExecAndWait

int DosExec(
    str Path[ 1024 ],
    str Working_Dir[ 260 ],
		int Visibility,
    str Stdio_File[ 260 ],
    str StdErr_File[ 260 ],
		int Flags
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Jul-97  14:08

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Flags & _ep_flags_SkipExec ) {
		if ( Flags & _ep_flags_RunBkg ) {
			Flags |= _ep_flags_DontWait;
		}
		return ( WinExecAndWait( Path, Working_Dir, Flags, "", "" ) );
	}

	int Tr = Refresh;
	int Tw = Window_Id;
	int Result;
	int OHandle;
	int NoWait = ( Flags & ( _ep_flags_DontWait | _ep_flags_RunBkg ) );
	int ExecRunning;
	int Win32 = false;

  str ExeName[ 260 ] = _dosExecFile;

	if ( ( g_UseW32Exec && ( BaseOs == _baseOs_Nt ) ) || ( ExecId & _exe_Id_Nt ) ) {
		if ( ( BaseOs == _baseOs_Windows ) || ( BaseOs == _baseOs_Nt ) ) {
      Win32 = true;
			ExeName = _W32ExecFile;
		}
	}

  str Out_File[ 260 ]       = TempFileName( ExeName + _outExt );
  str Ini_File[ 260 ]       = TempFileName( ExeName + _iniExt );
  str Semiphore_File[ 260 ] = TempFileName( ExeName + _semExt );
  str StartFile[ 260 ]      = TempFileName( ExeName + _startExt );

	if ( Win32 ) {
		ExecId = _exe_id_Nt;
    ExecRunning = QueryExec( false, _qExecW32 );
		if ( g_W32ExecInUse ) {
			ExecErrorCode = _execEC_ExecInUse;
      return ( _exec_Error );
		}
		g_W32ExecInUse = true;
	}
	else {
		ExecId = _exe_id_Dos;
    if ( Length( Path ) > 255 ) {
      ExecErrorCode = _execEC_CmdTooLong;
      return ( _exec_Error );
    }
		ExecRunning = QueryExec( False, _qExecDos );
		if ( g_DosExecInUse ) {
			ExecErrorCode = _execEC_ExecInUse;
			return ( _exec_Error );
		}
		g_DosExecInUse = true;
	}
	g_TaskOutFile = Out_File;

	Refresh = False;
	Create_Window;
	File_Name = Ini_File;

	Put_Line( "/O=" + Stdio_File );
	Down;
	Put_Line( "/E=" + Stderr_File );
	Down;
	Put_Line( "/C=" + Path );
	Down;
	if ( Exec_Use_Semiphore ) {
		Del_File( Semiphore_File );
		Put_Line( "/S=" + Semiphore_File );
	}
	Down;
	Put_Line( "/R=" + Str( ( ExecNoDisplay == 0 ) * 2 ) );
	if ( Svl( Working_Dir ) == 0 ) {
		Working_Dir = GetShortName(Get_Path( FExpand( "" ) ));
	}
	if ( svl( working_dir ) > 3 ) {
		working_dir = RemoveTrailingSlash( working_dir );
	}
	Down;
	Put_Line( "/W=" + Working_Dir );
	Down;
	Put_Line( "/K=" + Str( ExecKeep != 0 ) );

	Save_File;

	Delete_Window;
	Switch_Win_Id( Tw );

  if ( ExecRunning == true ) {       // DOSEXEC already running
    Flags |= _ep_flags_NoExec;
		Result = WinExecAndWait( StartFile, Working_Dir, Flags, Path,
				Semiphore_File );
	}
	else {
//    if ( ExecKeep > 0 ) {
			if ( S_Create_File( StartFile, OHandle ) == 0 ) {  // Create start file
				S_Close_File( OHandle );
			}
			StartFile = " " + StartFile;
//    }
//    else {
//      StartFile = "";
//    }
		if ( Win32 || ( DosExecMethod == _DosExec_Direct ) ) {
			Result = WinExecAndWait( _UtilsDir + ExeName + ".EXE " + Ini_File + " " +
					Out_File + StartFile, Working_Dir, Flags, Path, Semiphore_File );
		}
		else {
			int fh;
			str PifN[ 128 ];

			PifN = CreateUserPath( ExeName  + "X.PIF", False );

			int pifn_exists = (file_exists( pifn ) == 1);

			if ( pifn_exists ) {
				int lfn = GetFileTime( pifn );
				if ( lfn < GetFileTime(_UtilsDir + ExeName + ".PIF"))
				{
					PifN_Exists = False;
				}
			}

			if ( !pifn_exists ) {
				if ( Copy_File( _UtilsDir + ExeName + ".PIF", pifn, false ) != 0) {
					PifN = _UtilsDir + ExeName + ".PIF";
				}
			}

			if( s_open_file( pifn, 2, fh ) == 0)
			{
				if( s_move_file_ptr( fh, 0, 0x24 ) == 0)
				{
					int count;
					str tstr[80];
					s_read_bytes( tstr, fh, 63 );

					tstr = caps(shorten_str(tstr));
					if ( Get_Path( TStr ) != _UtilsDir ) {
						if ( s_move_file_ptr( fh, 0, 0x24 ) == 0) {
							TStr = _UtilsDir + Truncate_Path( TStr ) + Char( 0 );
							Pad_Str( TStr, 63, " " );
							TStr = Copy( TStr, 1, 63 );
							Count = 63;
							S_Write_Bytes( TStr, Fh, Count );
						}
					}
				}
				s_close_file(fh);
			}
			result = WinExecAndWait( pifn + ' ' + ini_file + ' ' + out_file + StartFile,
					working_dir, flags, path, semiphore_file);
		}
	}
	if ( NoWait != _EP_Flags_RunBkg  ) {
		ExecReturnCode = _ExecProcessRC( ExecId, Out_File );
	}
	g_TaskOutFile = "";
	Refresh = tr;
	return ( Result );

}  // DosExec

int QueryExec(
		int Exit 		 = Parse_Int( "/EXIT=", MParm_Str ),
		int ExecType = Parse_Int( "/T=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Jul-95  14:07

	Function: Check for currently running EXEC program and shut it down when Exit
						is True.

							 Copyright (C) 1995 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	str RunFile;

	int Result;

	switch ( ExecType ) {

    case _qExecW32 :
			RunFile = _w32ExecFile;
			break;

    case _qExecDos :
			RunFile = _dosExecFile;
			break;
	}
	RunFile = TempFileName( RunFile + _runExt );
	Result = ( File_Exists( RunFile ) == 1 );
	if ( Result == true ) {
		Del_File( RunFile );
		Error_Level = 0;
		Result = ( File_Exists( RunFile ) == 1 );
		if ( Result == false ) {
			switch ( ExecType ) {

        case _qExecW32 :
					g_W32ExecInUse = false;
					break;

        case _qExecDos :
					g_DosExecInUse = false;
					break;
			}
		}
	}
	if ( Result && Exit ) {
		ExecId = _exe_id_Dos;
		switch ( ExecType ) {
      case _qExecW32 :
				ExecId = _exe_id_Nt;

      case _qExecDos :
				DosExec( "EXIT", "", sw_ShowNormal, RunFile, RunFile,
						_ep_flags_NoExec | _ep_flags_DontWait );
				break;
		}
	}
	return ( Result );

}  // QueryExec

void ExecShutdown( )
/******************************************************************************
															 Multi-Edit Macro
															 03-Jul-95  15:55

  Function: Prompt for and shutdown the running DosExec and W32Exec
 						programs.

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	str ExeNameStr = "DOSW32";
	str	ExeName;

	int Jx;

	for ( Jx = _QExecDos; Jx <= _QExecW32; ++Jx ) {
		ExeName = Copy( ExeNameStr, ( Jx * 3 ) + 1, 3 ) + "EXEC";
		if ( QueryExec( False, Jx ) ) {
			if ( ExecShutdown == _ExecExit_Prompt ) {
				Return_Int = ( VerifyDlg( "Do you wish to shut it down?",
						ExeName + " Running", "", id_Std_Yes, 0 ) == id_Std_Yes );
			}
			else {
				Return_Int = ( ExecShutdown != _ExecExit_Keep );
			}
			if ( Return_Int ) {
				QueryExec( True, Jx );
			}
		}
	}
}  // ExecShutdown

int ExecTranslate( str &CmdLine )
/******************************************************************************
															 Multi-Edit Macro
															 24-Oct-95  10:11

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	int Result = _EXE_ID_Unknown;
	int Jx;
	int Jy;

	str TStr;

	if ( Jx = XPos( "<X", CmdLine,1 ) ) {
		CmdLine = Str_Del( CmdLine, Jx, 2 );
		Jy = XPos( ">", CmdLine, Jx );
		if ( Jy > 0 ) {
			Jy -= Jx;
			TStr = Copy( CmdLine, Jx, Jy );
			switch ( TStr ) {
				case "DOS" :
					Result = _exe_id_Dos;
					break;

				case "OS2" :
					// Tread OS/2 files as NT files
					Result = _exe_id_Nt;
					break;

				case "W16" :
				case "W32" :
					Result = _exe_id_Windows;
					break;

				case "W32C" :
					Result = _exe_id_Nt;
					break;

				case "MAC" :
					Result = _exe_id_OsMask;
					break;
			}
			CmdLine = Str_Del( CmdLine, Jx, Jy + 1 );
		}
	}
	return ( Result );

}  // ExecTranslate

int ExecProg(
    str Prog[ 1024 ]       = Parse_Str( "/PROG=", MParm_Str ),
    str Working_Dir[ 260 ] = Parse_Str( "/WD=", MParm_Str ),
    str Stdout_File[ 260 ] = Parse_Str( "/RED=", MParm_Str ),
    str Stderr_File[ 260 ] = Parse_Str( "/REDERR=", MParm_Str ),
    int Flags              = Parse_Int( "/FLAGS=", MParm_Str )
    ) trans2
/******************************************************************************
                               Multi-Edit Macro
                               27-Jun-97  15:03

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str Cmd_Line[ max_Line_Length ];
  str TStr[ 1024 ];
  str TDir[ 1024 ] = GetShortName( FExpand( "" ) );
	str Ext[ 3 ];

	int Cmd 			 = ( ( Flags & _ep_flags_Comspec ) != 0 );
	int BoundAsDos = ( ( Flags & _ep_flags_BndAsDos ) != 0 );
  int Result     = _exec_Error;
	int Jx;

	ExecReturnCode = 0;
  ExecErrorCode = 2;

  Working_Dir = FExpand( Working_Dir );

	Set_Global_Int( "Menu_Level", Global_Int( "Menu_Level" ) + 1 ); //prevents autosave

	if ( BaseOs == _baseOs_Unknown ) {    // Set BaseOs global if not set
		BaseOs = IdBaseOs( );
	}
	ExecId = ExecTranslate( Prog );
	if ( ExecId == _exe_id_Unknown ) {
		switch ( Flags & _ep_flags_ExeMask ) {  // Check for exe type override
			case _ep_flags_ExeDos :
				ExecId = _exe_id_Dos;
				break;

			case _ep_flags_ExeWin :
				ExecId = _exe_id_Windows;
				break;

			case _ep_flags_ExeOs2 :
				ExecId = _exe_id_Nt;
				break;

			case _ep_flags_ExeW32C :
				ExecId = _exe_id_Nt;
				break;

			case _ep_flags_ExeMac :
				ExecId = _exe_id_OsMask;
				break;

			default:
				ExecId = _exe_id_Unknown;
		}
	}
	ExeType = ExecId;
	Prog = Remove_Space( TranslateCmdLine( Prog, GetShortName( File_Name ) ) );
	if ( ExeType == _exe_id_OsMask ) {    // Run Prog as macro
		Rm( Prog );
		Result = _exec_Success;
		ExecReturnCode = Return_Int;
	}
	else {
		Jx = 1;
		if ( XPos( "\"", Prog, 1 ) == 1 ) {
			Jx = XPos( "\"", Prog, Jx + 1 );
		}
		Jx = XPos( " ", Prog, Jx );
		if ( Jx > 0 ) {
      Cmd_Line = Copy( Prog, Jx, max_Line_Length );
			Prog = Copy( Prog, 1, Jx - 1 );
		}
		if ( Flags & _ep_flags_WdProg ) {
			Working_Dir = Get_Path( Prog );
			if ( Copy( Working_Dir, 1, 1 ) == "\"" ) {
				Working_Dir = Copy( Working_Dir, 2, Svl( Working_Dir ) - 2 );
			}
		}
	//	if ( Working_Dir != '' ) {
	//		if ( Svl( Working_Dir ) > 3 ) {
	//			if ( Copy( Working_Dir, Svl( Working_Dir ), 1) == '\' ) {
	//				Working_Dir = Copy( Working_Dir, 1, Svl( Working_Dir ) - 1 );
	//			}
	//		}
	//	}
		TStr = Caps( Get_Path( Prog ) );
  	if ( Svl( TStr ) == 0 ) {

      str WinDir[ 260 ];

      GetWindowsDirectory( WinDir, 260 );

			if ( Svl( Working_Dir ) != 0 ) {
				TStr = Working_Dir + ";";
			}
      TStr += "<%PATH>;" + WinDir;
		}
		TStr = ExecSearchPath( Prog, TStr );
		if ( Svl( TStr ) != 0 ) {
			Prog = TStr;
			Ext = Caps( Get_Extension( TStr ) );
			if ( ( Ext == "BAT" ) || ( Ext == "CMD" ) ) {
				Cmd = 1;
			}
		}
  	if ( Cmd || ( Svl( TStr ) != 0 ) ) {
    	if ( StdOut_File ==  "" ) {
      	StdOut_File = "NUL";
    	}
    	if ( StdErr_File ==  "" ) {
      	StdErr_File = "NUL";
    	}
    	if ( ExecId == _exe_id_UnKnown ) {
      	IdExe( Prog );
      	if ( ExeType & _exe_id_Gui ) {
        	ExecId = _exe_id_Windows;
      	}
      	else {
        	ExecId = ExeType & _exe_id_OsMask;
      	}
      	if ( ( BaseOs == _baseOs_Windows ) && ( ExeType & _exe_id_Bound ) &&
          	( ExecId & _exe_id_Nt ) ) {
        	BoundAsDos = True;
      	}
    	}
    	if ( BoundAsDos ) {
      	if ( ( ExeType & _exe_id_Bound ) != 0 ) {
        	ExecId = _exe_id_Dos;
      	}
    	}
    	if ( Cmd ) {
        Result = DosExec( Comspec + " /C " + Prog + Cmd_Line, Working_Dir,
										sw_ShowNormal, Stdout_File, Stderr_File, Flags );
    	}
    	else {
      	if ( ( ExecId == _exe_id_Dos ) || ( ExecId == _exe_id_Nt ) ) {
        	Result = DosExec( Prog + Cmd_Line, Working_Dir, sw_ShowNormal,
									 		Stdout_File, Stderr_File, Flags );
      	}
      	else {
        	Result = WinExecAndWait( Prog + Cmd_Line, Working_Dir, Flags, "" , "" );
      	}
    	}
    	if ( Svl( Working_Dir ) != 0 ) {
      	if ( Svl( TDir ) > 3 ) {
					TDir = RemoveTrailingSlash( TDir );
      	}
      	Change_Dir( TDir );
    	}
		}
		else {
    	MsgDlg( "Program \"" + Prog + "\" could not be found!", "Exec Error", "", 1 );
		}
	}
	Set_Global_Int( "Menu_Level", Global_Int( "Menu_Level"  ) - 1 ); //prevents autosave
	return ( Result );

}  // ExecProg

macro Exec trans2
/*******************************************************************************
																MULTI-EDIT MACRO

	Description:  Executes a DOS command or program

	Parameters:
								Return_Str = the command line
								/CMD=1		Use COMMAND.COM (or COMSPEC equivalent).
												/WAIT=1   Wait for a key
												/CMDLN=1  Write the command line in the window.
								/RED=str  Redirect stdout to file str
								/REDERR=str Redirect stderr to file str.

										NOTE:  To redirect STDERR to the same file as STDOUT, simply specify
												 	/REDERR=STDOUT

								/APPEND=1 Append redirect file instead of overwrite.

	Returns:			The exit code of the DOS command or program will be in the
								integer EXIT_CODE.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	int flags = 0;

	if ( parse_int("/CMD=", mparm_str) == 1 )
	{
		flags |= _EP_FLAGS_COMSPEC;
	}
	if( parse_int("/APPEND=", mparm_str) == 1)
	{
		flags |= _EP_FLAGS_APPEND;
	}


	return_int = ExecProg( return_str, "",parse_str("/RED=", mparm_str),
												 parse_str("/REDERR=", mparm_str),
												 flags );
}  // EXEC

str ExecSearchPath( str Program[ 1024 ], str FPath[ 1024 ] ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 03-Jul-95  15:58

  Function: Searches for a filename in a given path TranslateCmdLine is called
						to parse out any metacommands BEFORE the search takes place.  When
						extension is blank will try to find an executable file .COM .EXE
						.BAT .CMD

  Entry   : str Program	- The executable file name to search for
						str FPath		- The path to search

  Exit    : str					-	Complete path and filename, or a NUL string if the
													search was not successful.

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
  str TPath[ 1024 ];
	str Ext = "COMEXEBATCMD";
	str TProg;

	int Jx;
	int Jy = 0;
	int NoExt;
	int ExtLen = Svl( Ext );

	Program = TranslateCmdLine( Remove_Space( Program ), "" );
	if ( Copy( Program, 1, 1 ) == "\"" ) {
		Program = Copy( Program, 2, Svl( Program ) - 2 );
	}
	TPath = TranslateCmdLine( FPath, "" );
	FPath = "";
	NoExt = Get_Extension( Program ) == "";
	while ( True ) {
		if ( NoExt ) {
			for ( Jx = 1; Jx < ExtLen; Jx = Jx + 3 ) {
				TProg = Program + "." + Copy( Ext, Jx, 3 );
				if ( File_Exists( FPath + TProg ) ) {
					return ( GetShortName( FExpand( FPath + TProg ) ) );
				}
			}
		}
		else {
			if ( File_Exists( FPath + Program ) ) {
				return ( GetShortName( FExpand( FPath + Program ) ) );
			}
		}
		if ( Jy > Svl( TPath ) ) {
			return ( "" );
		}
		Jx = XPos( ";", TPath, Jy + 1 );
		if ( Jx == 0 ) {
			Jx = Svl( TPath ) + 1;
		}
		FPath = Remove_Space( Copy( TPath, Jy + 1, Jx - Jy - 1 ) );
		if ( Copy( FPath, 1, 1 ) == "\"" ) {
			FPath = Copy( FPath, 2, Svl( FPath ) - 2 );
		}
		FPath = AddTrailingSlash( FPath );
		Jy = Jx;
	}
}  // ExecSearchPath

macro ProgSetupDlg trans2
/*******************************************************************************
  ProgSetupDlg - 4/25/95 5:28PM

  by Todd Johnson, copyright 1995 by American Cybernetics, Inc.

*******************************************************************************/
{
  int dlg;
  str gs = global_str(parse_str("/GSTR=", mparm_str));

  str working_dir = parse_str("/WD=", gs);


  int flags = parse_int("/F=", gs );

  int dirmode = parse_int("/DM=", gs );
  int ExeType = 1;
  int ShowMode = 0;

	switch ( Flags & _ep_flags_ExeMask ) {
		case _ep_flags_ExeDos :
			ExeType = 2;
			break;

		case _ep_flags_ExeWin :
			ExeType = 3;
			break;

		case _ep_flags_ExeOs2 :
			// Treat as NT file

		case _ep_flags_ExeW32C :
			ExeType = 5;
			break;
	}
  DlgCreate(dlg);

  DlgAddCtrl( dlg, Dlg_GroupBox, "Working directory", 1,1,56, 3,2000, 0,"" );
  DlgAddCtrl( dlg, DLG_RadioButton, "C&urrent", 2, DLG_PosOffset + 1, 0, 0, 2101, 0, "");
  DlgSetInt( dlg, 2101, dirmode == 0 );
  DlgAddCtrl( dlg, DLG_RadioButton, "&Source file", DLG_PosOffset + 12, DLG_PosOffset, 0, 0, 2102, 0, "");
  DlgSetInt( dlg, 2102, dirmode == 1 );
  DlgAddCtrl( dlg, DLG_RadioButton, "Pro&gram", DLG_PosOffset + 16, DLG_PosOffset, 0, 0, 2103, 0, "");
  DlgSetInt( dlg, 2103, dirmode == 2 );
  DlgAddCtrl( dlg, DLG_RadioButton, "Speci&fied", DLG_PosOffset + 12, DLG_PosOffset, 0, 0, 2104, 0, "");
  DlgSetInt( dlg, 2104, dirmode == 3 );
  DlgAddCtrl( dlg, DLG_Text, working_dir, 2, DLG_PosOffset + 1, 53, 0, 2105, 0, "" );

  DlgAddCtrl( dlg, Dlg_static, "E&xecutable Type:", 1,DLG_PosOffset + 2,0, 0,-1, 0,"" );
  DlgAddCtrl( dlg, Dlg_Choice,"Auto detect()Dos()Windows()Os/2()Win32 console()",
			DLG_PosOffset + 18, DLG_PosOffset,
			18, 0,
			2106, 0, "" );
  DlgSetInt( dlg, 2106, exetype );

  DlgAddCtrl( dlg, Dlg_GroupBox, "Show", 1,DLG_PosOffset + 2,20, 4,-1, 0,"" );
  DlgAddCtrl( dlg, DLG_RadioButton, "N&ormal", 2, DLG_PosOffset + 1, 0, 0, 2201, 0, "");
  DlgSetInt( dlg, 2201, (flags & _EP_FLAGS_SHOWMASK) == _EP_FLAGS_NORMAL );
  DlgAddCtrl( dlg, DLG_RadioButton, "M&inimized", 2, DLG_PosOffset + 1, 0, 0, 2202, 0, "");
  DlgSetInt( dlg, 2202, (flags & _EP_FLAGS_SHOWMASK) == _EP_FLAGS_MINIMIZED );
  DlgAddCtrl( dlg, DLG_RadioButton, "M&aximized", 2, DLG_PosOffset + 1, 0, 0, 2203, 0, "");
  DlgSetInt( dlg, 2203, (flags & _EP_FLAGS_SHOWMASK) == _EP_FLAGS_MAXIMIZED );

  DlgAddCtrl( dlg, Dlg_GroupBox, "Options", 23,7,34, 4,-1, 0,"" );
  DlgAddCtrl( dlg, DLG_CheckBox, "&Wait for program to finish", DLG_PosOffset + 1, DLG_PosOffset + 1, 0, 0, 2301, 0, "");
  DlgSetInt( dlg, 2301, (flags & _EP_FLAGS_DONTWAIT) != _EP_FLAGS_DONTWAIT  );

  DlgAddCtrl( Dlg, DLG_CheckBox, "&Run in background",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			2302, 0, "" );
  DlgSetInt( Dlg, 2302, ( Flags & _EP_Flags_RunBkg ) != 0 );

  DlgAddCtrl( Dlg, DLG_CheckBox, "&No auto file save when run",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			2303, 0, "" );
  DlgSetInt( Dlg, 2303, ( Flags & _EP_Flags_NoSavFile ) != 0 );

  DlgAddCtrl( dlg, DLG_PushButton, "OK", 1, 12, DLG_StanBtnWidth, 0, 100, 0, "/R=1");
  DlgAddCtrl( dlg, DLG_PushButton, "Cancel", DLG_PosOffset | (Dlg_StanBtnWidth + 2), DLG_PosOffset, DLG_StanBtnWidth, 0, 101, 0, "/R=0");
  DlgAddCtrl( dlg, DLG_PushButton, "&Help", 46, DLG_PosOffset, DLG_StanBtnWidth, 0, 102, 0, "/R=2");


  if(DlgExecute( dlg, 100, "Program Setup", "", "", 0 ))
  {
      flags = 0;
      working_dir = DlgGetStr(dlg, 2105 );
      dirmode = 0;

      if(DlgGetInt( dlg, 2102 ) )
      {
        dirmode = 1;
      }
      else
      if(DlgGetInt( dlg, 2103 ) )
      {
        dirmode = 2;
      }
      else
      if(DlgGetInt( dlg, 2104 ) )
      {
        dirmode = 3;
      }


      if(DlgGetInt( dlg, 2202 ) )
      {
        flags |= _EP_FLAGS_MINIMIZED;
      }
      else
      if(DlgGetInt( dlg, 2203 ) )
      {
        flags |= _EP_FLAGS_MAXIMIZED;
      }

      ExeType = DlgGetInt( Dlg, 2106 );
      if ( ExeType == 2 ) {
        Flags |= _EP_Flags_ExeDos;
			}
      else if ( ExeType == 3 ) {
        Flags |= _EP_Flags_ExeWin;
			}
      else if ( ExeType == 4 ) {
				// Treat as NT file
        Flags |= _ep_flags_ExeW32C;
			}
			else if ( ExeType == 5 ) {
				Flags |= _EP_Flags_ExeW32C;
			}
      if ( !DlgGetInt( Dlg, 2301 ) ) {
        Flags |= _EP_Flags_DontWait | _EP_Flags_SkipExec;
			}
			if ( DlgGetInt( Dlg, 2302 ) ) {
				Flags |= _EP_Flags_RunBkg | _EP_Flags_DontWait | _EP_Flags_SkipExec;
			}
			if ( DlgGetInt( Dlg, 2303 ) ) {
				Flags |= _EP_Flags_NoSavFile;
			}
      set_global_str(parse_str("/GSTR=", mparm_str),
                    "/WD=" + double_slashes( working_dir ) +
                    "/F=" +  str(flags) + "/DM=" + str(dirmode)
                    );
  }
  DlgKill(dlg);

} // ProgSetupDlg

void CmdExec(
		str prog = parse_str("/P=", mparm_str),
    str working_dir = parse_str("/WD=", mparm_str ),
    int flags = parse_int("/F=", mparm_str),
    int work_loc = parse_int("/DM=", mparm_str )
		) trans2
/*******************************************************************************
  CmdExec - 4/26/95 10:18AM

  by Todd Johnson, copyright 1995 by American Cybernetics, Inc.

 This macro handles execution of a program as a command.  This is used by
 the key-command mapping when a program is assigned to a command.

*******************************************************************************/
{
  switch ( work_loc )
  {
    case 0 :
        working_dir = "";
        break;

    case 1 :
        working_dir = get_path( file_name );
        break;

    case 2 :
        working_dir = "";
        flags |= _EP_FLAGS_WDPROG;
        break;

    case 3 :
        working_dir = TranslateCmdLine( working_dir, GetShortName(file_name) );
  }
  ExecProg( prog, working_dir, "", "", Flags );

} // CmdExec

int _ExecProcessRC( int ExeType, str OutFile ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 24-May-95  11:48

  Function: Return the return code from the captured OutFile

  Entry   : int ExeType		- The type of executable run
						str OutFile		- The filename of the captured output

  Exit    : int 		- The return code parsed from OutFile

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int OHandle;
	int ReturnCode = 0;

	str TStr;

	switch ( ExeType ) {
		case _Exe_Id_Dos :
			g_DosExecInUse = False;
			break;

		case _Exe_Id_Nt :
			g_W32ExecInUse = False;
			break;

		default:
			return ( ReturnCode );
	}
	if ( S_Open_File( OutFile, 0, OHandle ) == 0 ) {
		if ( S_Read_Bytes( TStr, OHandle, 127 ) == 0 ) {
			ReturnCode = Parse_Int( "/RETURN_CODE=", TStr );
		}
		S_Close_File( OHandle );
	}
	return ( ReturnCode );

}  // _ExecProcessRC

int _ExecTaskNo( int TaskNo ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-May-95  12:43

  Function: Get and add a new task number to the task list (TaskNo == 0) or
						Remove TaskNo from the task list and delete its globals.

  Entry   : int TaskNo
							0				- Return a new task number.
							#				- Remove # task from the list.

  Exit    : int
							0			- No task removed
							#			- New or removed task number

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	str TStr;
	str GStr = g_ExecTasks;

	if ( TaskNo == 0 ) {									// Add new TaskNo
		do {
			TStr = "/" + Str( ++TaskNo ) + "=";
		} while ( XPos( TStr, GStr, 1 ) );
		g_ExecTasks = GStr + TStr;
		++g_ExecTaskCnt;
	}
	else {																// Delete TaskNo from list
		TStr = "/" + Str( TaskNo ) + "=";
		if ( XPos( TStr, GStr, 1 ) ) {
			Var_Remove_Str( TStr, GStr );
			g_ExecTasks = GStr;
			Set_Global_Str( _ExecTask + Str( TaskNo ), "" );
			--g_ExecTaskCnt;
		}
		else {
			TaskNo = 0;
		}
	}
	return ( TaskNo );

}  // _ExecTaskNo

int _ExecSetTask(
		int TaskNo,
		int EventHan,
		str ExecBkgTaskMac,
		str Task,
		int Flags
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 18-May-95  12:28

  Function:

  Entry   :

  Exit    :

  Globals :

  Macros  :

							Copyright (C) 1995-96 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int ExeType;

	str GStr = _ExecTask + Str( TaskNo );
	str HStr = "\x7F" + "H=";
	str XStr;
	str TStr;

	if ( EventHan == 0 ) {
		TStr = Global_Str( GStr );
		EventHan = Parse_Int( HStr, TStr );
		Var_Remove_Str( HStr, TStr );
		ExeType = Parse_Int( "\x7F" + "ID=", TStr );
		XStr = Parse_Str( "\x7F" + "OF=", TStr );
		Flags = Parse_Int( "\x7F" + "FL=", TStr );
		ExeType = _ExecProcessRC( ExeType, XStr );
		TStr += "\x7F" + "RC=" + Str( ExeType );
		Set_Global_Str( GStr, TStr );
		_TaskUpdateLst( );
		// Beep on task done when global is set True
		if ( g_BeepTaskDone ) {
			Beep;
		}
		if ( Flags & _EP_FLAGS_AutoRun ) {
			// Auto run the task macro
			ExecProcessTask( TaskNo, TStr, False );
		}
	}
	else {

		int Jx = XPos( " ", Task, 1 );

		if ( Jx == 0 ) {
			Jx = Svl( Task );
		}
		else {
			TStr = Copy( Task, Jx, Svl( Task ) - Jx + 1 );
		}
		TStr = HStr + Str( EventHan ) + "\x7F" + "M=" + ExecBkgTaskMac +
				"\x7F" + "C=" + Truncate_Path( Copy( Task, 1, Jx ) ) + TStr +
				"\x7F" + "ID=" + Str( ExecId ) + "\x7F" + "OF=" + g_TaskOutFile +
				"\x7F" + "FL=" + Str( Flags );
		Set_Global_Str( GStr, TStr );
		if ( Flags & _EP_FLAGS_AutoRun ) {
			// Only updates task list if shown
			_TaskUpdateLst( );
		}
		else {
			ExecTaskDlg( False );
		}
	}
	return ( EventHan );

}  // _ExecSetTask

void _ExecTimerEvent( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-May-95  12:45

  Function: Background task timer event macro.

  Entry   :

  Exit    :

  Globals :

  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int Result;
	int InstanceId = Parse_Int( "/I=", MParm_Str );

	str Semiphore = Parse_Str( "/S=", MParm_Str );

	if ( Svl( Semiphore ) != 0 ) {
		Result = File_Exists( Semiphore ) == 1;
	}
	else {
		Result = WaitForSingleObject( InstanceId, 1 ) == wait_Object_0;
	}
	if ( Result ) {

		int TaskNo = Parse_Int( "/#=", MParm_Str );

		Result = _ExecSetTask( TaskNo, 0, "", "", 0 );
		Kill_Timer_Event( Result );
	}
}  // _ExecTimerEvent

int _TaskUpdateLst( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-May-95  18:37

  Function: Update the task list list box from the defined globals

  Entry   :

  Exit    :

  Globals :

  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	if ( g_TaskDlg == 0 ) {							// Return when task list not shown
		return ( False );
	}

	int OrgWin 		= Window_Id;
	int TRefresh 	= Refresh;
	int hLstWin 	= GetDlgItem( g_TaskDlg, id_Tsk_TaskLst );
	int Keep 			= true;
	int Cnt;
	int Jx;
	int Jy;
	int TaskNo;
  int Lock;

	int MaxLen = 0;
	int Lh 		 = 0;
	int	Fh 		 = 0;
	int	Fw 		 = 0;
	int	Df 		 = 0;

	str EvCntStr;
	str Line;
	str EventStr;

	Cnt = ExecChkTask( 0 );
	if ( Cnt == 0 ) {
		SendMessage( hLstWin, lb_ResetContent, 0, 0 );
		return ( False );
	}
	EvCntStr = g_ExecTasks;
	Refresh = False;
	if ( Switch_Win_Id( g_TaskWin ) ) {
		Erase_Window;
		File_Name = "TASKLST.TMP";
		Jy = 2;
		Get_Mew_Dlg_Metrics( GetParent( hLstWin ), Lh, Fh, Fw, Df );
//    SendMessage( hLstWin, wm_SetRedraw, 0, 0 );
    Lock = LockWindowUpdate( GetParent( hLstWin ) );
    SendMessage( hLstWin, lb_ResetContent, 0, 0 );
		while ( Cnt-- > 0 ) {
			Jx = XPos( "=", EvCntStr, Jy );
			if ( Jx ) {
				EventStr = Copy( EvCntStr, Jy, Jx - Jy );
				Jy = Jx + 2;
				Val( TaskNo, EventStr );
				Line = Global_Str( _ExecTask + Str( TaskNo ) );
				if ( Parse_Int( "\x7F" + "H=", Line ) == 0 ) {
					Line += "\x7F" + "CM=1";
				}
				Put_Line( "\x7F" + "#=" + Str( TaskNo ) + Line );
    		SendMessage( hLstWin, lb_AddString, 0, 0 );
				Down;
				// Set maximum length of string for scrollbar
				Jx = Length( Parse_Str( "\x7F" + "M=", Line ) );
				if ( Jx > MaxLen ) {
					MaxLen = Jx;
				}
			}
		}
		MaxLen += 20;
		LbSetHScroll( hLstWin, MaxLen * Fw );
		File_Changed = false;
//    SendMessage( hLstWin, lb_AddString, 0, 0 );
//    SendMessage( hLstWin, wm_SetRedraw, 1, 0 );
//    SendMessage( hLstWin, lb_DeleteString, 0, 0 );
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
		Tof;
    SendMessage( hLstWin, lb_SetCurSel, C_Line - 1, 0 );
		Switch_Win_Id( OrgWin );
	}
	Refresh = TRefresh;
	return ( Keep );

}  // _TaskUpdateLst

int _TaskMsgProc(
    int &RetVal,
    int Window,
    int Message,
    int WParam,
    int LParam,
    str Parms
    ) no_break trans2
/******************************************************************************
                               Multi-Edit Macro
                               27-Jun-97  14:39

  Function: The task list dialog message proc macro.
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int OrgWin 		= Window_Id;
	int TRefresh 	= Refresh;
	int TaskNo;
	int Done;

	str TaskStr;

	switch ( Message ) {

		case wm_Destroy :
			Refresh = false;
			if ( Switch_Win_Id( g_TaskWin ) ) {
				Delete_Window;
				Switch_Win_Id( OrgWin );
			}
			g_TaskWin = 0;
			g_TaskDlg = 0;
			break;

		case wm_Command :
      switch ( WParam & 0xFFFF ) {

				case dlg_WCmd_Init :
					g_TaskDlg = Window;
					_TaskUpdateLst( );
					ShowWindow( GetDlgItem( Window, id_Tsk_Process ), sw_Hide );
					return ( true );

				case 998 :
					WParam = GetDefaultButton( Window );
					if ( WParam ) {
						PostMessage( Window, wm_Command, WParam, LParam );
					}
					return( true );

				case id_Tsk_Process :
					Refresh = false;
					if ( Switch_Win_Id( g_TaskWin ) ) {
						TaskStr = Get_Line( );
						TaskNo = Parse_Int( "\x7F" + "#=", TaskStr );
						Switch_Win_id( OrgWin );
						Done = ExecProcessTask( TaskNo, TaskStr, True );
						SetActiveWindow( Frame_Handle );
						if ( Done && ( g_ExecTaskCnt == 0 ) ) {
							RwRemoveDlg( g_TaskTab );
						}
						Refresh = TRefresh;
						return ( true );
					}
					break;
			}
			break;

    case wm_Size :

      int W = ( LParam & 0xffff );
      int H = ( LParam >> 16 );

      SetWindowPos( GetDlgItem( Window, id_tsk_TaskLst ), 0, 1, 1, W, H,
					swp_NoActivate | swp_NoZOrder );

      break;
	}
	Refresh = TRefresh;
  return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

}  // _TaskMsgProc

void ExecTaskDlg( int SwitchFocus = Parse_Int( "/S=", MParm_Str ) ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-May-95  12:45

  Function: Show and update the running tasks list modeless dialog.

  Entry   : int SwitchFocus	- When True will cause the focus to be changed
															to the task list dialog. ( "/S=1" )

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
  int M 	= Parse_Int( "/M=", MParm_Str );
  int Dlg = Parse_Int( "/DLG=", MParm_Str );
	int Action;

  switch ( M ) {

		case 0 :
			if ( ExecQueryNoTasks( ) ) {
				// Do not show dialog if no tasks were defined
				Make_Message( "No tasks defined." );
				break;
			}
  		if ( !g_TaskTab ) {
    		g_TaskTab = RwAddDlg( "Background tasks", 0,
										"/CM=1/RESTR=ExecTaskDlg //NS=1/IM=/BM=ExecTaskDlg" );
			}
			if ( SwitchFocus ) {
				Action = _rws_Activate;
			}
			else {
				Action = _rws_Show;
			}
  		if ( !Parse_Int( "/NS=", MParm_Str ) ) {
    		RwShow( Action, g_TaskTab );
			}
			_TaskUpdateLst( );
			if ( !SwitchFocus ) {
				SetActiveWindow( Frame_Handle );
			}
			break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;

    case 3 :
      g_TaskTab = 0;
      break;
  }
  return ( );


// **** Internal Routines ****

_BuildCtrls:

	int OrgWin = Window_Id;
	int TRefresh = Refresh;
	int X;
	int Y;

	str Title = "Background Tasks";

	Refresh = false;
	Switch_Window( Window_Count );
	Create_Window;
	File_Name = "TASKLST.TMP";
	g_TaskWin = Window_Id;
	Window_Attr = 0x80;

  DlgAddCtrl( Dlg, dlg_ListBox, "\x7F" + "CM=/T=4/W=15/H=15" +
					"\x7F" + "#=/W=2/IS=1" + "\x7F" + "C=/W=80",
      1, 1,
      25, 3,
      id_tsk_TaskLst, dlgf_lb_HScroll, "/INCO=1/WIN=" + Str( Cur_Window ) );

  DlgAddCtrl( Dlg, dlg_PushButton, "OK",
      1, 1,
      10, 0,
      id_tsk_Process, dlgf_DefButton, "" );

	Return_Str = "/HOOK=_TaskMsgProc //TC=" + Parse_Str( "/TC=", MParm_Str );

	if ( !SwitchFocus ) {
		SetActiveWindow( Frame_Handle );
	}
	Switch_Win_Id( OrgWin );
	Refresh = TRefresh;
	ret;


_EndDlg:
	ret;

}  // ExecTaskDlg

int ExecChkTask( int TaskNo ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-May-95  12:43

	Function: Return the number of background task running ( TaskNo == 0 ) or
 						the handle number of the running task TaskNo.

							 Copyright (C) 1995 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	int Result;

	if ( TaskNo == 0 ) {
		Result = g_ExecTaskCnt;
	}
	else {
	 	Result = Parse_Int( "\x7F" + "H=", Global_Str( _ExecTask + Str( TaskNo ) ) );
	}
	return ( Result );

}  // ExecChkTask

int ExecProcessTask( int TaskNo, str TaskStr, int Prompt ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-May-95  15:09

  Function: Run the process macro for TaskNo and remove the task from the
						running task list.

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int Result = True;
	int ExeType;
	int hTaskEvent;

	str TStr;

	if ( Svl( TaskStr ) == 0 ) {
		TaskStr = Global_Str( _ExecTask + Str( TaskNo ) );
	}
	ExeType = Parse_Int( "\x7F" + "ID=", TaskStr );
	hTaskEvent = Parse_Int( "\x7F" + "H=", TaskStr );
	if ( hTaskEvent != 0 ) {
		// Check if EXE is still running
		switch ( ExeType ) {
      case _exe_id_Dos :
        Result = QueryExec( false, _qExecDos );
				break;

      case _exe_id_Nt :
        Result = QueryExec( false, _qExecW32 );
				break;
		}
		if ( Result == True ) {
			if ( Prompt ) {
				TStr = "Task #" + Str( TaskNo ) + " is still running." +
						"\\nDo you want to remove it from the task list?";
				Result = ( VerifyDlg( TStr, "Task Process", "", id_std_No, 0 ) ==
						id_Std_Yes );
			}
			if ( Result ) {
				switch ( ExeType ) {
					case _Exe_Id_Dos :
						g_DosExecInUse = False;
						break;

					case _Exe_Id_Nt :
						g_W32ExecInUse = False;
						break;
				}
				Kill_Timer_Event( hTaskEvent );
				Make_Message( "Task #" + Str( TaskNo ) + " removed from task list" );
			}
		}
		else {
			Beep;
			Kill_Timer_Event( hTaskEvent );
			Make_Message( "Task was stopped, removed from task list" );
			Result = True;
		}
	}
	else {
		ExecId = ExeType;
		TStr = Parse_Str( "\x7F" + "F=", TaskStr );
		ExecReturnCode = Parse_Int( "\x7F" + "RC=", TaskStr );
		TStr = Parse_Str( "\x7F" + "M=", TaskStr );
		if ( Svl( TStr ) != 0 ) {
			Rm( TStr );
		}
	}
	if ( Result == True ) {
		_ExecTaskNo( TaskNo );						// Remove TaskNo from the task list
		_TaskUpdateLst( );								// Update task list dialog
	}
	return ( Result );

}  // ExecProcessTask

int ExecQueryNoTasks( )
/******************************************************************************
															 Multi-Edit Macro
															 06-Jul-95  12:40

  Function: Check to see if there are no tasks defined.

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	return ( g_ExecTaskCnt == 0 );

}  // ExecQueryNoTasks

int QueryRunTasks( int Prompt = Parse_Int( "/P=", MParm_Str ) )
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-95  10:21

  Function: Checks to see if any background tasks are running. A remove task
						prompt is shown when Prompt is True

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int OrgWin = Window_Id;
	int TRefresh = Refresh;
	int Result = False;
	int Cnt = g_ExecTaskCnt;
	int Jx;
	int Jy;
	int TaskNo;
	int ShowTasks = False;
	int Dlg;
	int CtrlId = 100;
	int MsgX = 9;

	str EvCntStr;
	str EventStr;
	str TStr;
	str Line[ Max_Line_Length ];

	if ( Cnt != 0 ) {
		if ( Prompt ) {
			Refresh = False;
			Switch_Window( Window_Count );
			Create_Window;
			File_Name = "EXITTASK.TMP";
			Window_Attr = 0x80;
		}
		EvCntStr = g_ExecTasks;
		Jy = 2;
		while ( Cnt-- > 0 ) {
			Jx = XPos( "=", EvCntStr, Jy );
			if ( Jx ) {
				EventStr = Copy( EvCntStr, Jy, Jx - Jy );
				Jy = Jx + 2;
				Val( TaskNo, EventStr );
				Line = Global_Str( _ExecTask + Str( TaskNo ) );
				Result = Parse_Int( "\x7F" + "H=", Line );
				if ( Result ) {
					if ( Prompt ) {
						Put_Line( "\x7F" + "#=" + Str( TaskNo ) + Line );
						Down;
						ShowTasks = True;
					}
					else {
						break;
					}
				}
			}
		}
		if ( Prompt ) {
			if ( ShowTasks ) {
				DlgCreate( Dlg );
        DlgAddCtrl( Dlg, dlg_Icon, str(IDI_QUESTION),
      			1, dlg_Units | dlg_Units_HLine,
						0, 0,
      			CtrlId, 0, "" );

				DlgAddCtrl( Dlg, dlg_BlackFrame, "",
						MsgX - 1, dlg_Units | dlg_Units_HLine,
						35, 1,
						++CtrlId, 0, "" );

				DlgAddCtrl( Dlg, dlg_Static, "Remove all running task?",
						MsgX, dlg_PosOffset + 0,
						0, 0,
						++CtrlId, 0, "" );

  			DlgAddCtrl( Dlg, dlg_PushButton, "&Yes",
      			MsgX, dlg_PosOffset | dlg_Units_3HLines,
      			dlg_StanBtnWidth, 0,
      			id_Std_Yes, dlgf_DefButton, "" );

  			DlgAddCtrl( Dlg, dlg_PushButton, "&No",
      			dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
      			dlg_StanBtnWidth, 0,
      			id_Std_No, 0, "" );

  			DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
      			dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
      			dlg_StanBtnWidth, 0,
      			id_Std_Help, 0, "/R=2" );

				DlgAddCtrl( Dlg, dlg_Static, "Running Tasks:",
						MsgX, dlg_PosOffset | dlg_Units_3HLines,
						0, 0,
						++CtrlId, 0, "" );
  			DlgAddCtrl( Dlg, dlg_ListBox, "\x7F" + "CM=/T=4/W=15/H=15" +
								"\x7F" + "#=/W=2/IS=1" + "\x7F" + "C=/W=80",
      			dlg_NegOffset + 1, dlg_PosOffset + 1,
      			35, 3,
      			id_Tsk_TaskLst, 0, "/WIN=" + Str( Cur_Window ) + "/HSCROLL=192" );

  			Jx = DlgExecute( Dlg, id_Tsk_TaskLst, "Running Tasks", "", "", 0 );
				DlgKill( Dlg );
				if ( Jx == id_Std_Yes ) {
					Tof;
					while ( !At_Eof ) {
						Line = Get_Line( );
						Down;
						TaskNo = Parse_Int( "\x7F" + "#=", Line );
						ExecProcessTask( TaskNo, Line, False );
					}
					Result = False;
				}
				else {
					Result = True;
				}
			}
			if ( Result == False ) {
				// Remove task list dialog
				RwRemoveDlg( g_TaskTab );
			}
			Delete_Window;
			Switch_Win_Id( OrgWin );
			Refresh = TRefresh;
		}
	}
	Return_Int = Result;
	return ( Result );

}  // QueryRunTasks
