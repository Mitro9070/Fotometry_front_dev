macro_file Rcs;
/******************************************************************************
														 Multi-Edit Macro File
															 07-Jul-97  17:15

	Function: This macro is the specific interface code for the VCS pakcage RCS
						by Mortice Kern Systems or GNU.

	Author  : Dan Hughes

	$Header: /MeWin32/Src/RCS.S 6     10/17/97 11:16a Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include DIALOG.SH
#include WINEXEC.SH
#include IDEXE.SH
#include METOOLS.SH
#include DBTOOLS.SH
#include DB.SH
#include VCS.SH
#include MEW.SH

#ifdef   _DEBUG_
	#include MSGLOG.SH
#endif

#ifdef  _BETA_
  #define _RCS_VER    "8.00(0.10)á"
#else
  #define _RCS_VER    "8.00(0.10)"
#endif

prototype Rcs {
	int  RcsExec( str CmdLine, int Show_Win, int Chg_Dir, int Use_Cmd );
	str  RcsXlate( str Path, str Fname, str Lfile );
	str  RcsExt( str FName );
	int  RcsChkLib( str Path, str FName, int Pm );
	str  RcsGetFName( str LibFile );
	int  RcsChkLock( );
	str  RcsLookup( str FName, str Field1, str Field2 );
	str  RcsCfgFile( str FName, str Param );
	void RcsParseErr( );
	str  RcsGetUser( );
}

global {
	str g_RcsCfg				"!RcsCfg";				// Contains the command/setup options
	str g_RcsLUT				"!RcsLUT";				// Contains the LOOKUP data record
}

macro Rcs trans
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Checks that the GET executable is found and initilizes RCS
						support.

	Entry   : /I              - Initialize the system if checks pass.

	Exit    : Return_Int
							False         - RCS support not installed and checks failed.
							True          - RCS support installed and checks passed.

						gstr !vcsVerStr   - "RCS " + macro version number.
						gstr !vcsRevStr   - macro revision number.
						gstr !vcsDoLogin  - False.

	Globals : str !vcsVerStr  - Returns the string "RCS " + macro version no.
						str !vcsRevStr  - Returns the macro revision number.
						str !vcsDoLogin - Set True to enable changing username and passwd.

	Macros  : int VcsChkVer
						mac PathSearch

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Rev_Id = "$Header: /MeWin32/Src/RCS.S 6     10/17/97 11:16a Dan $";
	str Cmd = Copy( _GET_CMDL, 1, XPos( " ", _GET_CMDL, 1 ) - 1 );
  str BDir;

	int Jx;

	Return_Int = TRUE;
	BDir = _ICHK_CMDL;
	if ( Jx = Svl( BDir ) ) {
		// Check for existence of specified file or directory
		if ( Copy( BDir, Jx, 1 ) == "\\" ) {
			BDir = Copy( BDir, 1, Jx - 1 );
		}
		Return_Int = File_Exists( BDir ) != 0;
	}
	if ( Return_Int ) {
		// Check for get command EXE file
		BDir = _BDIR_CMDL;
  	if ( Svl( BDir ) ) {
    	BDir += ";";
  	}
  	Return_Str = ExecSearchPath( Cmd, BDir + "<%PATH>" );
		Return_Int = ( Return_Str != "" );
	}
	if ( Return_Int ) {
		if ( VcsChkVer( _RCS_VER ) ) {
			if ( XPos( "/I", MParm_Str, 1 ) ) {  // Initialize?
				vcsDoLogin = False;             // Disable change user ID menu item
			}
		}
		else {
			Error_Level = 9011;               // Set version error
		}
	}
	else {
		Error_Level = 9010;                 // Set no EXE found error
	}
	vcsVerStr = "RCS " + _RCS_VER;
	vcsRevStr = Copy( Rev_Id, 10, Svl( Rev_Id ) - 11 );

}  // Rcs

macro RcsView trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: The RCS specific view macro to view the changes to the current
						work file compared to the latest revision in the archive.

	Entry   : gstr !vcsFName  - Filename of file to compare
						gint !vcsLibFnd - Set True if archive found.

	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error

	Globals : str !vcsFName   - The work file name.
						int !vcsLibFnd  - The archive found status (True = found).
						str !vcsDlgMsg  - The dialog message when calling VcsGetLib.
						str !vcsMsg     - The status line message when exec is run.
						str !rcsCfg     - The RCS specific command/setup options.
						str !vcsName    - The vcs temp file name.


	Macros  : int  VcsGetLib
						int  RcsExec
						mac  CDiff
						void VcsViewWinDlg

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FName = Truncate_Path( vcsFName );
	str TFName = TempFileName( FName );

	int Frn = False;

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(RCS) VIEW Archive File Path.";
		if ( !vcsLibFnd = VcsGetLib( vcsFName ) ) {
			vcsMsg = "RCS archive file for \"" + FName + "\" not found.";
			Error_Level = 3002;
			Return_Int = False;
		}
	}
	if ( vcsLibFnd ) {
		Working;
		if ( Switch_File( vcsFName ) ) {
			if ( File_Changed ) {
				Rm( "SaveFile /NP=1" );
			}
		}
    if ( File_Exists( TFName ) ) {
      Set_File_Attr( _VCS3_TMP, 0 );
      Del_File( _VCS3_TMP );
      Rename_File( TFName, _VCS3_TMP );
      Frn = True;
    }
		vcsMsg = "Viewing changes made to \"" + FName + "\"...";
		vcsDlgMsg = "(RCS) VIEW Command Line.";
		if ( Return_Int = RcsExec( _VIEW_CMDL, _DISP_WIN, _DO_CD, True ) ) {
      if ( Global_Int( "!UseCDiff" ) ) {
        Rm( "CDiff /F=" + TFName + "/D=" + str( !_CDIF ) );
      }
      else {
        Rm( "Fc /F=" + TFName + "/S=" + Str( _CDIF * 6 ) );
      }
      if ( Return_Int == 1 ) {
        vcsMsg = "Files the same.";
      }
      else {
        vcsMsg = "CDIFF complete.";
      }
      Set_File_Attr( TFName, 0 );
      Del_File( TFName );
      Return_Int = True;
		}
		if ( Frn ) {
			Rename_File( _VCS3_TMP, TFName );
		}
	}
}  // RcsView

macro RcsList trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function:

	Entry   :

	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error

	Globals :

	Macros  :

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FName = Truncate_Path( vcsFName );

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(RCS) LIST Archive File Path.";
		if ( !vcsLibFnd = VcsGetLib( vcsFName ) ) {
			vcsMsg = "RCS archive file for \"" + FName + "\" not found.";
			Error_Level = 3002;
			Return_Int = False;
		}
	}
	if ( vcsLibFnd ) {
		vcsMsg = "Listing versions of \"" + Truncate_Path( vcsFName ) + "\"...";
		vcsDlgMsg = "(RCS) LIST Command Line.";
		if ( Return_Int = RcsExec( _LIST_CMDL, _DISP_WIN, False, True ) ) {  // No vcs errors
			if ( Switch_File( vcsName ) ) {
				Return_Int = False;
				Error_Level = 0;
				Load_File( vcsName );
				if ( !Error_Level ) {
					VcsViewWinDlg( "(RCS) Versions of " + Truncate_Path( vcsFName ),
							100, 18, "BT_VCS_109", hc_vcs_List );
					vcsMsg = "RCS LIST command complete.";
					Return_Int = True;
				}
			}
		}
	}
}  // RcsList

macro RcsLock trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function:

	Entry   :

	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error

	Globals :

	Macros  :

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FName = Truncate_Path( vcsFName );

	int Frn = False;

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(RCS) LOCK Archive File Path.";
		if ( !vcsLibFnd = VcsGetLib( vcsFName ) ) {
			vcsMsg = "RCS archive file for \"" + FName + "\" not found.";
			Error_Level = 3002;
			Return_Int = False;
		}
	}
	if ( vcsLibFnd ) {
		if ( Return_Int = !RcsChkLock( ) ) {
			if ( File_Exists( vcsFName ) ) {
				Set_File_Attr( _VCS3_TMP, 0 );
				Del_File( _VCS3_TMP );
				Rename_File( vcsFName, _VCS3_TMP );
				Frn = True;
			}
			vcsMsg = "Locking \"" + vcsFName + "\"...";
			vcsDlgMsg = "(RCS) LOCK Command Line.";
			Return_Int = RcsExec( _LOCK_CMDL, _DISP_WIN, _DO_CD, True );
			if ( Frn ) {
				if ( Return_Int ) {
					Rename_File( _VCS3_TMP, vcsFName );
				}
				else {
					int Sel = Error_Level;

					Set_File_Attr( _VCS3_TMP, 0 );
					Del_File( _VCS3_TMP );
					Error_Level = Sel;
				}
			}
		}
	}
}  // RcsLock

macro RcsGet trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function:

	Entry   :

	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error

	Globals :

	Macros  :

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Vcs_Cmd[ 128 ];
	str FName = Truncate_Path( vcsFName );
	str Cmd[ 20 ] = Parse_Str( "/C=", MParm_Str );

	int Fw = 0;
	int Frn = False;
	int Sel;

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(RCS) " + Cmd + " Archive File Path.";
		if ( !vcsLibFnd = VcsGetLib( vcsFName ) ) {
			vcsMsg = "RCS archive file for \"" + FName + "\" not found.";
			Error_Level = 3002;
			Return_Int = False;
		}
	}
	if ( vcsLibFnd ) {
		Return_Int = True;
		if ( Cmd == "GET" ) {
			Return_Int = !RcsChkLock( );
			Vcs_Cmd = _GET_CMDL;
		}
		else {
			Vcs_Cmd = _BROWSE_CMDL;
		}
		if ( Return_Int ) {
			if ( Caps( File_Name ) == Caps( vcsFName ) ) {
				Frn = True;
			}
			else if ( Switch_File( vcsFName ) ) {
				Frn = True;
			}
			if ( Frn ) {
				if ( !Read_Only || vcsDF || ( Truncate_Path( File_Name ) != FName ) ) {
					Rm( "Verify /H=" + hc_vcs_Verify + "/T=" + vcsFName +
							" Already loaded, OVERWRITE? /BL= ARE YOU SURE? " );
				}
				if ( Return_Int ) {
					Fw = Window_Id;
					PushWinPos( );
					Erase_Window;
				}
			}
			else if ( File_Exists( vcsFName ) ) {
				Rm( "Verify /H=" + hc_vcs_Verify + "/T=" + vcsFName +
						" Already exists, OVERWRITE? /BL= ARE YOU SURE? " );
			}
		}
		if ( Return_Int ) {
			Frn = False;
			if ( File_Exists( vcsFName ) ) {
				Set_File_Attr( _VCS3_TMP, 0 );
				Del_File( _VCS3_TMP );
				Rename_File( vcsFName, _VCS3_TMP );
				Frn = True;
			}
			vcsMsg = "Retrieving \"" + vcsFName + "\"...";
			vcsDlgMsg = "(RCS) " + Cmd + " Command Line.";
			if ( Return_Int = RcsExec( Vcs_Cmd, _DISP_WIN, _DO_CD, True ) ) {
				if ( Frn ) {
					Sel = Error_Level;
					Set_File_Attr( _VCS3_TMP, 0 );
					Del_File( _VCS3_TMP );
					Error_Level = Sel;
				}
			}
			else {                            // error, restore file
				if ( Frn ) {
					Rename_File( _VCS3_TMP, vcsFName );
				}
				if ( Switch_Win_Id( Fw ) ) {
					Sel = Error_Level;
					Error_Level = 0;
					Load_File( vcsFName );
					if ( !Error_Level ) {
						Rm( "ExtSetup" );
					}
					PopWinPos( True );
					Error_Level = Sel;
					Return_Int = False;
				}
			}
		}
	}
}  // RcsGet

macro RcsPut trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: The RCS specific CREATE/PUT/UNLOCK commands.

	Entry   :

	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error
	Globals :

	Macros  :

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Vcs_Cmd[ 128 ];
	str Cmd[ 20 ] = Parse_Str( "/C=", MParm_Str );
	str FName = Truncate_Path( vcsFName );

	int Sel;
	int Fw = 0;
	int Ow = 0;
	int Get_Cmt = False;
	int Use_Cmd = False;

	Return_Int = True;
	if ( vcsChkMod != "V" ) {
		Return_Int = !RcsChkLock( );
	}
	if ( Return_Int ) {
		if ( Caps( File_Name ) == Caps( vcsFName ) ) {
			Fw = Window_Id;
		}
		else if ( Switch_File( vcsFName ) ) {
			Fw = Window_Id;
		}
		if ( Fw ) {
			PushWinPos( );
		}
		if ( vcsChkMod == "V" ) {
			if ( Window_Id == Fw ) {
				Erase_Window;
			}
			if ( File_Exists( vcsFName ) ) {
				Set_File_Attr( vcsFName, 0 );
				Del_File( vcsFName );
			}
		}
		else {
			if ( !vcsLibFnd ) {
				vcsDlgMsg = "(RCS) " + Cmd + " Archive File Path.";
				vcsLibFnd = VcsGetLib( vcsFName );
				Return_Int = !Error_Level;
				Error_Level = 0;
			}
			if ( Return_Int ) {
				if ( Cmd == "PUT" ) {
					Get_Cmt = True;
					Use_Cmd = True;
					if ( !vcsLibFnd ) {
						Cmd = "CREATE";
					}
					if ( !Fw ) {
						Ow = Window_Id;
						Switch_Window( Window_Count );
						Create_Window;
						Load_File( vcsFName );
						Fw = Window_Id;
					}
				}
				switch ( Cmd ) {
					case "CREATE":
						Vcs_Cmd = _CREATE_CMDL;
						vcsMsg = "Creating \"" + Get_Path( vcsAFile ) + FName + "\" ...";
						vcsDlgMsg = "(RCS) Describe \"" + FName + "\".";
						break;

					case "PUT":
						Vcs_Cmd = _PUT_CMDL;
						vcsMsg = "Storing \"" + FName + "\" in \"" + Get_Path( vcsAFile ) +
								FName + "\"...";
						vcsDlgMsg = "(RCS) Describe changes to \"" + FName + "\".";
						break;

					case "UNLOCK":
						Vcs_Cmd = _UNLOCK_CMDL;
						vcsMsg = "Unlocking \"" + Get_Path( vcsAFile ) + FName + "\"...";
						break;
				}
				Return_Int = True;
				if ( Get_Cmt ) {
					Return_Int = VcsGetCmt( !g_VcsMultiCmt, false );
				}
				if ( Return_Int ) {
					if ( Fw ) {
						Erase_Window;
					}
					vcsDlgMsg = "(RCS) " + Cmd + " Command Line.";
					if ( Return_Int = RcsExec( Vcs_Cmd, _DISP_WIN, _DO_CD, Use_Cmd ) ) {
						if ( File_Exists( vcsFName ) ) {
							if ( _DEL_SRC ) {
								Sel = Error_Level;
								Set_File_Attr( vcsFName, 0 );
								Del_File( vcsFName );
								Error_Level = Sel;
							}
							else if ( Cmd == "UNLOCK" ) {
								Set_File_Attr( vcsFName, 0x01 );  // force file readonly
							}
						}
						if ( Ow ) {
							Delete_Window;
							Switch_Win_Id( Ow );
						}
					}
					else {                        // error, reload file
						if ( Switch_Win_Id( Fw ) ) {
							Sel = Error_Level;
							Error_Level = 0;
							Load_File( vcsFName );
							if ( Error_Level == 0 ) {
								if ( Get_Cmt && vcsChgFlg ) {
									VcsPutCmt( False );
								}
								Rm( "ExtSetup" );
							}
							Get_Cmt = True;
							if ( Ow ) {
								Delete_Window;
								Switch_Win_Id( Ow );
								Get_Cmt = False;
							}
							PopWinPos( Get_Cmt );
							Error_Level = Sel;
							Return_Int = False;
						}
					}
				}
			}
		}
	}
}  // RcsPut

int RcsExec( str CmdLine, int Show_Win, int Chg_Dir, int Use_Cmd ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Execute the RCS command in cmdline.

	Entry   : str CmdLine
						int Show_Win
						int Chg_Dir
						int Use_Cmd
						gstr !vcsFName
						gstr !vcsAFile
						gint !vcsSNCL

	Exit    : int
							True            - No Error.
							False           - ( Error_Level == 0 ) Cancelled
																( Error_Level = Error number ) Error
								gstr !vcsMsg  - Error message  ( Only when Error_Level != 0 )

						gstr !vcsDlgMsg   - Cleared.

	Globals : str !vcsFName   - Contains the work file name.
						str !vcsAFile   - Contains the archive file name.
						int !vcsSNCL    - Flag to not show cmdline dialog ( True ).
						str !vcsCfg     - Contains the main vcs config options.
						str !vcsMsg     - Contains the status line message.
						str !vcsName    - Contains the vcs temp file name.
						str !vcsDlgMsg  - Contains the show cmdline dialog message.

	Macros  : str RcsXlate
						int VcsEditStrDlg
						int ExecProg

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = True;
  int Flags = _ep_flags_NoBypass | _ep_flags_NoSavFile | _ep_flags_Minimized;

  str Cmd = Get_Path( Copy( CmdLine, 1, XPos( " ", CmdLine, 1 ) - 1 ) );
  str BDir = _BDIR_CMDL;

  if ( Svl( Cmd ) == 0 ) {
    if ( Svl( BDir ) ) {
      if ( Copy( BDir, Svl( BDir ), 1 ) != "\\" ) {
        BDir += "\\";
      }
      CmdLine = BDir + CmdLine;
    }
  }
	CmdLine = RcsXlate( CmdLine, vcsFName, vcsAFile );
	Error_Level = 0;
	if ( vcsSNCL ) {
		if ( Check_Key && ( ( Key1 == 27 ) && ( Key2 == 1 ) ) ) {
			Result = False;
		}
	}
	else if ( _SHOW_CMD ) {
		Result = VcsEditStrDlg( vcsDlgMsg, CmdLine, False );
	}
	if ( Result ) {
		Set_File_Attr( vcsName, 0 );
		Del_File( vcsName );                // Erase tmp capture file
		Result = False;
		Working;
		Make_Message( vcsMsg );
		if ( Use_Cmd ) {
			Flags |= _ep_flags_Comspec;
		}
		Error_Level = ExecProg( CmdLine, vcsPrjDir, vcsName, vcsName, Flags );
		switch ( Error_Level ) {

			case _Exec_Abort :
				Error_Level = 0;
				break;

			case _Exec_Error :
				Error_Level = ExecErrorCode;
				break;

			case _Exec_Success :
				Error_Level = 0;
				switch ( ExecId ) {

					case _Exe_Id_Windows :
						RcsParseErr( );

					case _Exe_Id_Dos :
					case _Exe_Id_Os2 :
					case _Exe_Id_Nt :
						Error_Level = ExecReturnCode;
						if ( Error_Level == 0 ) {
							Result = True;
							break;
						}

					default :
						Error_Level += 9000;
				}
		}
	}
	vcsDlgMsg = "";
	return ( Result );

}  // RcsExec

str RcsXlate(
		str Path  = Return_Str,
		str FName = Parse_Str( "/F=", MParm_Str ),
		str LPath = Parse_Str( "/P=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Place holder for adding code to implement any RCS specific
						tranlation metacommands. Calls VcsXlate to finish the translations.

	Entry   : str Path            - The string to be translated.
						str FName           - The work file name.
						str LPath           - The RCS archive path.

	Exit    : str ( Return_Str )  - The expanded command line.

	Globals : none

	Macros  : str VcsXlate

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Jx;

	while ( Jx = XPos( "<RCSDIR>", Caps( Path ), 1 ) ) {
		Path = Str_Del( Path, Jx, 8 );
		Path = Str_Ins( Get_Environment( "RCSDIR" ), Path, Jx );
	}
	return ( VcsXlate( Path, FName, LPath ) );

}  // RcsXlate

str RcsExt( str FName = Parse_Str( "/F=", MParm_Str ) ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Takes a filename extension and converts it to the equivalent RCS
						extension.

	Entry   : str FName     - Filename for which the extension is translated.

	Exit    : str           - The vcs file extension based upon LIBEXT.

	Globals : none.

	Macros  : none.

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	return ( Get_Extension( FName ) );

}  // RcsExt

int RcsChkLib(
		str Path  = Parse_Str( "/P=", MParm_Str ),
		str FName = Parse_Str( "/F=", MParm_Str ),
		int Pm 		= Parse_Int( "/M=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Search "Path" for the RCS archive for "FName" based upon "Pm".

	Entry   : gstr !vcsID - The name of the currently selected vcs package.
						str  Path   - Contains the search path.
						str  FName  - The filename for which to find archive.
						int  Pm     - Path Mode.
							-2        - Check for and return archive file only.
							-1        - Check for and return archive file,
													iff no file return 1st lib path.
							 0        - Return full archive path.
							+#        - Return # directory from archive path.

	Exit    : int ( gint !vcsRInt )
							#                 - File was found in # path.
								gstr !vcsAFile  - The found archive filename or path.
							0                 - File NOT found.
								gstr !vcsAFile  - The archive path based upon pm.
																	( Not set if Pm == -2 ).

	Globals : str !vcsID    - The name of the currently selected vcs package.
						int !vcsRInt  - The return integer.
						str !vcsAFile - The found archive filename or path.

	Macros  : int VcsGetPath

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	vcsRInt = False;
	if ( ( Path == _LIB_PATH ) && ( _DO_CD == 2 ) ) {
		Path = "<LOOKUP>";
	}
	return ( vcsRInt = VcsGetPath( Path, FName, RcsExt( FName ), Pm ) );

}  // RcsChkLib

str RcsGetFName( str LibFile = Parse_Str( "/P=", MParm_Str ) ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Returns the work file name extracted from the archive "LibFile" or
						"" when archive doesn't exist.

	Entry   : str LibFile           - archive file name

	Exit    : str ( gstr !vcsRStr ) - The workfile_name or "".

	Globals : str !vcsRStr          - The return string.

	Macros  : none

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	vcsRStr = LibFile;
	return ( vcsRStr );

}  // RcsGetFName

int RcsChkLock( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Check to see if a archive file is locked.

						Note: The RCS support doesn't support this at this time, thus it
									always returns False (not locked).

	Entry   : none.

	Exit    : int
							True      - Archive file locked.
							False     - Archive file not locked.

	Globals : none.

	Macros  : none.

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	return ( False );

}  // RcsChkLock

macro RcsDir trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Displays directory listing of RCS archive files.  Allows user to
						select a file to be retrieved for modification, viewing only, or
						listing the version history.

	Entry   : /C=str        - Command to execute ( ie GET, BROWSE or LIST ).
						/RC           - Repeat command until <ESC>.

	Exit    : none.

	Globals : none.

	Macros  : mac VcsFile

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str User = RcsGetUser( );

	VcsGetPath( _LIB_PATH, FExpand( "*.*" ), "", 1 );
	VcsFileDlg( "(RCS) Archive Files", vcsAFile + "*.*", User );

}  // RcsDir

macro RcsIActive trans
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Runs the "menu command line" that is contained in "!rcsCfg" global
						variable.

	Entry   : none.

	Exit    : none.

	Globals : str !rcsCfg - Contains the commands/setup options for RCS.

	Macros  : int WinExecAndWait

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str CmdLine = _menu_CmdL;
  str Cmd = Get_Path( Copy( CmdLine, 1, XPos( " ", CmdLine, 1 ) - 1 ) );
  str BDir = _bdir_CmdL;

  if ( Svl( Cmd ) == 0 ) {
    if ( Svl( BDir ) ) {
      if ( Copy( BDir, Svl( BDir ), 1 ) != "\\" ) {
        BDir += "\\";
      }
      CmdLine = BDir + CmdLine;
    }
  }
	Return_Int = true;
	if ( _show_Cmd ) {
		vcsDlgMsg = "(RCS) Run Interactive Command Line";
		Return_Int = VcsEditStrDlg( vcsDlgMsg, CmdLine, False );
	}
	if ( Return_Int ) {
//		WinExecAndWait( CmdLine, "", _EP_Flags_DontWait, "", "" );
		ExecProg( CmdLine, "", "", "", _EP_Flags_DontWait | _EP_Flags_SkipExec );
	}
}  // RcsIActive

macro RcsLogin trans
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Check if a user is logged in ( Not supported in RCS ).

	Entry   : none.

	Exit    : none.

	Globals : none.

	Macros  : none.

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{

}  // RcsLogin

macro RcsAdminPrj trans
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Create, edit and delete entries in the user's administer project
						database for RCS.

	Entry   : none.

	Exit    : none.

	Globals : str !rcsLUT - The contents of the current db record.

	Macros  : mac RcsChkAdmin

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	g_RcsLUT = "";                          // clear global lookup variable
  DB( _VCS_DB, "RCS.VAD", _Headers, "VCSVAD.HDR",
			"(RCS) Associate Directories",
			"(RCS) Associate Directories Setup",
			"!VAD", 0,
			"/BMP=BT_VCS_102/NDF=1/PRE=!VAD/H=" + hc_vcs_Admin +
					"/DIRB=1/CP=New File Directory:/MOVE=1/MACRO=RcsChkAdmin" );

}  // RcsAdminPrj

str RcsLookup(
		str FName  = Parse_str( "/F=", MParm_Str ),
		str Field1 = Parse_Str( "/F1=", MParm_Str ),
		str Field2 = Parse_Str( "/F2=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Returns the string in "Field2" of the RCS administer project
						database when the directory of "FName" matches a string in
						"Field1".

	Entry   : str FName  - The filename to extract the directory name from.
						str Field1 - The field name of the field to match the directory to.
						str Field2 - The field name fo the field to return the string from.

	Exit    : str ( gstr !vcsRStr )
							""          - Empty string if no match or Field2 empty.
							[Field2]    - Contents of Field2 when match found.

						gstr !rcsLUT  - Contains the found record.

	Globals : str !vcsRStr  - The return string.
						str !rcsLUT   - The contents of the matched db record.

	Macros  : int DbGetRecord

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = True;

	vcsRStr = "";
	FName = Caps( Get_Path( FName ) );
	if ( FName != Parse_Str( "\x7F" + Field1 + "=", g_RcsLUT ) ) {

		int Cnt = 0;
		int OrgWin = Window_Id;
		int TRefresh = Refresh;
		int Flags = _dbf_NoDelWin | _dbf_NoSwitchWin;

		str ADField = "\x7F" + "AD=";
		str DbName = _VCS_DB;
		str TStr;
		str SFName = FName;

		Result = False;
		Refresh = False;
		g_RcsLUT = "";
		while ( DbGetRecord( DbName, "RCS.VAD", Field1, FName, Cnt, Flags, "" ) ==
				_NoError ) {
			if ( g_RcsLUT != "" ) {
				TStr =  Parse_Str( ADField, g_RcsLUT ) + ";" +
						Parse_Str( ADField, FName );
				Return_Str = ADField;
				Rm( "ChngParm /G=!RcsLUT/P=" + TStr );
			}
			else {
				g_RcsLUT = FName;
				if ( Field1 == "AD" ) {
					break;
				}
			}
			Flags =  _dbf_NoDelWin | _dbf_NoSwitchWin | _sf_Position;
			FName = SFName;
			DbName = "";
			Result = True;
		}
		Switch_Win_Id( OrgWin );
		Refresh = TRefresh;
	}
	if ( Result ) {
		vcsRStr = Parse_Str( "\x7F" + Field2 + "=", g_RcsLUT );
		if ( Field1 == "AD" ) {
			g_RcsLUT = "";
		}
	}
	return ( vcsRStr );

}  // RcsLookup

str RcsCfgFile(
		str FName = Parse_Str( "/F=", MParm_Str ),
		str Param = Parse_Str( "/P=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Parse and return the value for Param from the RCS.RC file.
						(Note: this function currently uses the <LOOKUP> function until the
						code is actually written and tested to parse the RCS.RC file)

	Entry   : str FName   - The filename to extract the directory name from
						str Param   - The parameter to parse for the return string

	Exit    : str ( gstr !vcsRStr )
							""          - Empty string if no match
							[Param]     - Contents of Param from config file when match found

	Globals : str !vcsRStr  - The return string
						str !rcsCfg

	Macros  : str RcsLookUp
						str RcsGetUser

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	vcsRStr = "";
	switch ( Param ) {
		case "ARCDIR" :
			vcsRStr = RcsLookup( FName, "FD", "AD" );
			break;

		case "ARCEXT" :
			vcsRStr = _LIB_EXT;
			break;

		case "USER" :
			vcsRStr = RcsGetUser( );
			break;

		case "WORKDIR" :
			vcsRStr = RcsLookup( FName, "FD", "WD" );
			break;
	}
	return ( vcsRStr );

}  // RcsCfgFile

macro RcsChkAdmin trans
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Called by the AdminPrj dialog to capitialize, check and update all
						directories to end with a \ when saving the data in the dialog.

	Entry   : Values passed by the DB macro.

	Exit    : updated data.

	Globals : none.

	Macros  : none.

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Parse_Int( "/P=", MParm_Str ) != 0 ) {

		str GStr = Parse_Str( "/GLO=", MParm_Str );
		str TStr = Caps( Global_Str( GStr ) );

		int Len = Svl( TStr );
		int Jx = 1;

		while ( Jx < Len ) {
			if ( ( Jx = XPos( "\x7F", TStr, ++Jx ) ) == 0 ) {
				Jx = Len + 1;
			}
			if ( Pos( Copy( TStr, Jx - 2, 1 ), "=" ) == 0 ) {
				if ( Pos( Copy( TStr, Jx - 1, 1 ), ";>\\" ) == 0 ) {
					TStr = Str_Ins( "\\", TStr, Jx );
					Len = Svl( TStr );
				}
			}
		}
		Jx = 1;
		while ( Jx = XPos( ";", TStr, Jx ) ) {
			if ( Copy( TStr, Jx - 1, 1 ) != "\\" ) {
				TStr = Str_Ins( "\\", TStr, Jx );
			}
			++Jx;
		}
		Set_Global_Str( GStr, TStr );
	}
}  // RcsChkAdmin

void RcsParseErr( ) trans
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function: Used to parse the captured file from a Windows executable.
						Note: Currently no Windows programs for RCS to support.

	Entry   : None.

	Exit    : gint ExecReturnCode - The error code for the executed windows program

	Globals : int ExecReturnCode

	Macros  : None.

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	ExecReturnCode = 100;                 // Return error not supported yet

}  // RcsParseErr

str RcsGetUser( )
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  01:17

	Function:
	Entry   :
	Exit    :
	Globals :
	Macros  :

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Result = Get_Environment( "LOGNAME" );

	if ( Result == "" ) {
		Result = _VCS_USERID;
	}
	return ( Result );

}  // RcsGetUser
