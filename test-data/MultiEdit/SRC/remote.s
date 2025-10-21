// $Header: /MeWin32/Src/remote.s 5     2/03/98 11:31p Dan $

macro_file Remote;

#include WIN32.SH
#include MESSAGES.SH
#include METOOLS.SH
#include MEW.SH
#include MEWLIB32.SH
#include WINEXEC.SH
#include REMOTE.SH

#ifdef _Debug_
	#include MsgLog.sh
#endif

void RemReloadFile(
	str FName = Parse_Str( "/F=", MParm_Str ),
	int Line	= Parse_Int( "/L=", MParm_Str ),
	int Col		= Parse_Int( "/C=", MParm_Str ),
	int Top		= Parse_Int( "/T=", MParm_Str ),
	int Flags	= Parse_Int( "/FLAGS=", MParm_Str )
)
{
  RemReloadFileEx( Fname, "", Line, Col, Top, Flags );
}


void RemReloadFileEx(
	str FName = Parse_Str( "/F=", MParm_Str ),
  str VName = Parse_Str( "/V=", MParm_Str ),
	int Line	= Parse_Int( "/L=", MParm_Str ),
	int Col		= Parse_Int( "/C=", MParm_Str ),
	int Top		= Parse_Int( "/T=", MParm_Str ),
	int Flags	= Parse_Int( "/FLAGS=", MParm_Str )
)
/******************************************************************************
															 Multi-Edit Macro
															 28-Aug-96  12:28

  Function: Reloads a file, saving all information on cursor postion, etc.
            Used to load virtual files that appear to be other files.
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	int SavReturn_Int = Return_Int;
	int OrgWinId		 	= Window_Id;
	int SavRefresh		= Refresh;
  int do_Lock       = True;
	int NewLoad				= False;

	Refresh = False;
	g_SavReturn_Str = Return_Str;

  if ( !Svl( VName ) ) {
    VName = FName;
    do_Lock = FALSE;
  }
	if ( Svl( FName ) ) {
		if ( !Switch_File( FName ) ) {
      Return_Str = VName;
  		Rm( "LdFiles /CW=2" );
      SetFileSaveLock( do_Lock );
      File_Name = FName;
      file_changed = false;
      Make_Message("\"" + file_name + "\" loaded");
			NewLoad = true;
		}
  	else {
			if ( BriefMode ) {
				// Switch to the window acting as the Brief buffer
				RM( "BrFindBuffer /B=" + Str( Buffer_Id ) + "/ID=1" );
				Switch_Win_Id( Return_Int );
			}

    	struct WIN32_FIND_DATA New_Fd;
    	struct DOS_FIND_DATA 	 Old_Fd;

    	int FindHandle;

      FindHandle = FindFirstFile( vname, &New_Fd, &Old_Fd );
    	if ( FindHandle ) {
      	FindClose( FindHandle );

      	int Cfa = ( ( Orig_File_Attr ) & 0x27 ) | ( File_Locking != 0 );

      	if ( ( Old_Fd.Time != Cur_File_Time) || ( ( Old_Fd.Attr & 0x27 ) != Cfa ) ) {
          BufferLoadFile( VName, 0, TRUE );
          SetFileSaveLock( do_Lock );
          File_Name = FName;
          file_changed = false;
        	Redraw;
        	if ( Error_Level ) {
          	Rm( "MeError" );
        	}
      	}
    	}
  	}
	}
	if ( Flags & _rf_NoPosOnOne ) {
		if ( Line == 1 ) {
			Line = 0;
		}
	}
	if ( Line > 0 ) {
    if ( C_Line != Line ) {
    	Goto_Line( Line );
			if ( Top > 0 ) {
				if ( !( Flags & _rf_TopAsRow ) ) {
					Top = C_Line - Top + 1;
				}
      	MEW_Set_C_Row( Cur_Window, Top );
      	Redraw;
			}
		}
	}
	if ( Col > 0 ) {
		Goto_Col( Col );
	}
	if ( Svl( FName ) ) {
  	if ( !( Flags & _rf_Activate ) ) {
    	Switch_Win_Id( OrgWinId );
  	}
		else {
      if ( g_SWinMode ) {
        Rm( "Select_Window" );
      }
			else {
				Window_Attr &= 0xFFFFFFF ^ _wa_Hidden;
			}
		}
	}
	Return_Str = g_SavReturn_Str;
	Return_Int = SavReturn_Int;
	Refresh = SavRefresh;
	if ( Flags & _rf_Activate ) {
		Redraw;
	}
}  // RemReloadFile

void RemRemoveFile( str fn = parse_str("/F=", mparm_str),
                    int flags = parse_int("/FLAGS=", mparm_str)
                   )
{
  int tr = refresh;
  int tw = window_id;

  refresh = false;
  if(switch_file( fn ))
  {
    if(file_changed)
    {
      save_file;
    }
    rm("DelWin");
  }
  switch_win_id(tw);
  refresh = tr;
}



void RemGetFileInfo(
	str gn[32] = parse_str("/GN=", mparm_str),
  str fn = parse_str("/F=", mparm_str),
  int flags = parse_int("/FLAGS=", mparm_str)
)
/******************************************************************************
															 Multi-Edit Macro
															 28-Aug-96  12:29

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( tmj )***/
{
  int tr = refresh;
  int tw = cur_window;

  Refresh = false;
  if ( Switch_File( fn ) ) {
    if ( ( Flags & 1 ) && ( File_Changed ) ) {
       Save_File;
    }
		if ( BriefMode ) {
			// Switch to the window acting as the Brief buffer
			RM( "BrFindBuffer /B=" + Str( Buffer_Id ) + "/ID=1/VIS=1" );
			Switch_Win_Id( Return_Int );
		}
    Set_Global_Int( gn + "_L", c_line );
    Set_Global_Int( gn + "_T", c_line - c_row + 1 );
    Set_Global_Int( gn + "_C", c_col );
		Set_Global_Int( gn + "_F", GetFileSaveLock( ) | 0x00010000 );
    Switch_Window( tw );
  }
  else {
    set_global_int( gn + "_L", 0 );
    set_global_int( gn + "_T", 0 );
    set_global_int( gn + "_C", 0 );
		set_global_int( gn + "_F", 0 );
  }
  MEWCloseInternalBuffers();
  Refresh = tr;
}


void RemGetActiveFile(
	str Gn[ 32 ] = Parse_Str( "/GN=", Mparm_Str )
)
/******************************************************************************
															 Multi-Edit Macro
															 28-Aug-96  12:29

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( tmj )***/
{
  if(parse_int("/TE=", mparm_str))
  {
    Set_Global_Str( Gn, Truncate_Extension(File_Name) );
  }
  else
  {
    Set_Global_Str( Gn, File_Name );
  }
  MEWCloseInternalBuffers();

}  // RemGetActiveFile

void RemActivate( )
/******************************************************************************
															 Multi-Edit Macro
															 28-Aug-96  12:29

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( tmj )***/
{
  PostMessage( Frame_Handle, wm_User + 304, 0, 0 );

}  // RemActivate

void RemShowMsg( )
/******************************************************************************
															 Multi-Edit Macro
															 28-Aug-96  12:29

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	Make_Message( MParm_Str );

}  // RemShowMsg

void RemProgActivate(
	str ClassName = Parse_Str( "/C=", MParm_Str ),
	str Program 	= Parse_Str( "/P=", MParm_Str ),
	int Flags			= Parse_Int( "/FLAGS=", MParm_Str )
)
/******************************************************************************
															 Multi-Edit Macro
															 09-Oct-97  16:52

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int hIdeWin;

	str TStr;
	str Options;

	if ( Flags & _rpaf_UseIni ) {
		if ( Svl( ClassName ) ) {
			TStr 		= ClassName;
			Options = Program;
  		GetPrivateProfileString( TStr, _pfk_AppClass, '', ClassName, 40,
					_rem_IniFile );
			if ( !( Flags & _rpaf_MenuCmd ) ) {
  			GetPrivateProfileString( TStr, _pfk_Path, '', Program, 255,
						_rem_IniFile );
				if ( Svl( Program ) && Svl( Options ) ) {
					Program += ' ' + Options;
				}
			}
		}
	}
	if ( Svl( Program ) && Svl( ClassName ) ) {
		Program = TranslateCmdLine( Program, "" );
  	hIdeWin = FindWindowN( ClassName, 0 );
		if ( Flags & _rpaf_MenuCmd ) {
			if ( hIdeWin ) {
    		SetForegroundWindow( hIdeWin );
				ActivateWinMenu32( hIdeWin, Program, 3 );
			}
		}
		else {
  		if ( hIdeWin ) {
    		SetForegroundWindow( hIdeWin );
  		}
  		else {
				Program = TranslateCmdline( Program, File_Name );
    		ExecProg( Program, "", "", "", _ep_flags_DontWait );
  		}
		}
	}
}  // RemProgActivate
