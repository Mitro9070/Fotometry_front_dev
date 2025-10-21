macro_file Scc;
/******************************************************************************
														 Multi-Edit Macro File
															 09-Jul-97  14:41

	Function: Specific interface code for the MewScc DLL to allow using and SCC
						supported VCS package

	Author  : Dan Hughes

	$Header: /MeWin32/Src/SCC.S 19    4/02/98 4:46p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Win32.sh
#include MewLib32.sh
#include MewScc32.sh

#include Vcs.sh
#include MeTools.sh
#include DbTools.sh
#include Db.sh
#include StdDlgs.sh
#include Mew.sh
#include Dialog.sh
#include Scc.sh

#ifdef   _Debug_
	#include MsgLog.sh
#endif

#ifdef  _Beta_
  #define _scc_Ver   "8.00(0.10)á"
#else
  #define _scc_Ver   "8.00(0.10)"
#endif

#define _scc_Tmp     User_Id + "SCC.TMP"

#define hc_SccConfig  "SCC, configure"

prototype Scc {
	// Local routines
	int  _SccInit( str ServerDll );
	int  _SccGetLib( str FName );
	str  _SccGetUser( );
	int  _SccChkLock( );
	int  _SccGetCmt( int Prompt, str &Comment );
	str  _SccFindServer( int Type );
	void _SccDone( );
	int  _SccOpenProject( str ProjName, str User, str Path	);
	void _SccCloseProject( );
	int  _SccQueryInfo( str FName );
	int  _SccGetProject( str &Path, int New, int ChangePath );
}

// Control ids for SccConfigure dialog

#define id_scfg_User			1000
#define id_scfg_Valid			1001
#define id_scfg_ChgStart  1002
#define id_scfg_ChgEnd    1003

#define id_scfg_PkgLst		1100

#define id_scfg_DllText		1200

#define id_scfg_InitBtn		2100
#define id_scfg_SetupBtn	2101
#define id_scfg_ValidBtn	2102

void Scc( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 18-Oct-96  12:32

	Function: Checks that MEWSCC.DLL/MEWSCC32.DLL and the VCS server DLL is found
						and initilizes Scc support.

	Entry   : /I              - Initialize the system if checks pass.
	Exit    : Return_Int
							False         - Scc support not installed and checks failed.
							True          - Scc support installed and checks passed.

						gstr !vcsVerStr - "SCC " + macro version number.
						gstr !vcsRevStr - macro revision number.

	Globals : int !vcsNoMenu  - True disables most of the menu commands.
						int !vcsNoAct   - True disables the interactive menu command.
						int !vcsNoCUId  - True disables the change use Id menu command.
						str !vcsVerStr  - Returns the string "SCC " + macro version no.
						str !vcsRevStr  - Returns the macro revision number.

	Macros  : int VcsChkVer
						mac PathSearch

	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Rev_Id = "$Header: /MeWin32/Src/SCC.S 19    4/02/98 4:46p Dan $";
  str BDir;
	str Server;

	int Jx;
	int Scc32;

	Return_Int = true;
  BDir = Parse_Str( "/SCCV=", vcsCfg );
	if ( Jx = Svl( BDir ) ) {
		// Check for existence of specified file or directory
		if ( Copy( BDir, Jx, 1 ) == "\\" ) {
			BDir = Copy( BDir, 1, Jx - 1 );
		}
		Return_Int = File_Exists( BDir ) != 0;
	}
	if ( Return_Int ) {
		// Check for MEWSCC.DLL file
		Return_Int = File_Exists( Me_Path + "MEWSCC32.DLL" ) == 1;
	}
	if ( Return_Int ) {
		if ( VcsChkVer( _scc_Ver ) ) {
			Return_Str = "";
			vcsDoLogin = false;              // Disable change user ID menu item
			if ( Return_Int = _SccInit( Parse_Str( "/SCCD=", vcsCfg ) ) ) {
				Return_Str = g_SccServer;
			}
			else {
				Error_Level = 9012;
			}
		}
		else {
			Error_Level = 9011;               // Set version error
		}
	}
	else {
		Error_Level = 9010;                 // Set no DLL found error
	}
	vcsVerStr = "SCC " + _scc_Ver;
	vcsRevStr = Copy( Rev_Id, 10, Svl( Rev_Id ) - 11 );

}  // Scc

void SccProperty( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 18-Jul-97  15:06

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FName = Truncate_Path( vcsFName );

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(" + g_SccPkg + ") PROPERTY: Select Project for \"" + vcsFName +
								"\"";
		if ( !( vcsLibFnd = _SccGetLib( vcsFName ) ) ) {
			vcsMsg = g_SccPkg + " archive for \"" + FName + "\" not found.";
			Error_Level = 3002;
			Return_Int = false;
		}
	}
	if ( vcsLibFnd ) {
		Make_Message( "Showing properties of \"" + Truncate_Path( vcsFName ) + "\"..." );
		Error_Level = 0;
		if ( g_SccCaps & scc_cap_Properties ) {
			if ( Svl( FName ) ) {
				Return_Int = MewSccProperties( Frame_Handle, vcsFName );
			}
			if ( Return_Int == scc_Ok ) {
				vcsMsg = g_SccPkg + " PROPERTY command complete.";
			}
			else {
				vcsMsg = "Error occurred during " + g_SccPkg + " PROPERTY operation.";
			}
		}
		else {
			vcsMsg = g_SccPkg + " PROPERTY command not supported.";
		}
		Return_Int = true;
	}

}  // SccProperty

void SccView( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 24-Oct-96  16:29

	Function: The SCC specific view macro to view the changes to the current work
						file compared to the latest revision in the archive.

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
						str !SccCfg   	- The SCC specific command/setup options.
						str !vcsName    - The vcs temp file name.


	Macros  : int  SccGetLib
						mac  CDiff
						void VcsViewWinDlg

	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FName = Truncate_Path( vcsFName );
	str TFName = TempFileName( FName );

	int Frn = False;

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(" + g_SccPkg + ") VIEW: Select Project for \"" + vcsFName +
								"\"";
		if ( !vcsLibFnd = _SccGetLib( vcsFName )) {
			vcsMsg = g_SccPkg + " archive for \"" + FName + "\" not found.";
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
      Frn = 1;
    }
		if ( File_Exists( vcsFName ) ) {
			Set_File_Attr( _SCC_TMP, 0 );
			Del_File( _SCC_TMP );
			Rename_File( vcsFName, _SCC_TMP );
			Frn = 2;
		}
		Make_Message( "Viewing changes made to \"" + FName + "\"..." );

		MewSccAddFile( vcsFName );
		Return_Int = ( MewSccGet( Frame_Handle, 0, 0 ) == scc_Ok );
		MewSccClrFiles( );

		if ( Return_Int ) {
			Copy_File( vcsFName, TFName, false );
      Set_File_Attr( vcsFName, 0 );
			Del_File( vcsFName );
			if ( Frn & 2 ) {
				Rename_File( _SCC_TMP, vcsFName );
			}
      if ( Global_Int( "!UseCDiff" ) ) {
        Rm( "CDiff /F=" + TFName + "/D=" + Str( !_CDIF ) );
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
//      Del_File( TFName );
      Return_Int = True;
    }
		else if ( Frn & 2 ) {
			Rename_File( _SCC_TMP, vcsFName );
		}
		if ( Frn & 1 ) {
			Rename_File( _VCS3_TMP, TFName );
		}
	}
}  // SccView

void SccList( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Oct-96  22:17

	Function:
	Entry   :
	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error
	Globals :
	Macros  :
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FName = Truncate_Path( vcsFName );

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(" + g_SccPkg + ") LIST: Select Project for \"" + vcsFName +
								"\"";
		if ( !vcsLibFnd = _SccGetLib( vcsFName )) {
			vcsMsg = g_SccPkg + " archive for \"" + FName + "\" not found.";
			Error_Level = 3002;
			Return_Int = False;
		}
	}
	if ( vcsLibFnd ) {
		Make_Message( "Listing versions of \"" + Truncate_Path( vcsFName ) + "\"..." );
		Error_Level = 0;
		if ( g_SccCaps & scc_cap_History ) {
			MewSccAddFile( vcsFName );
			Return_Int = MewSccHistory( Frame_Handle, 0, 0 );
			MewSccClrFiles( );
			if ( Return_Int == scc_Ok ) {
				vcsMsg = g_SccPkg + " LIST command complete.";
			}
			else {
				vcsMsg = "Error occurred during " + g_SccPkg + " LIST operation.";
			}
		}
		else {
			vcsMsg = g_SccPkg + " LIST command not supported.";
		}
		Return_Int = true;
	}
}  // SccList

void SccLock( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-Oct-96  15:12

	Function:
	Entry   :
	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error

	Globals :
	Macros  :
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FName = Truncate_Path( vcsFName );

	int Frn = False;

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(" + g_SccPkg + ") LOCK: Select Project for \"" + vcsFName +
								"\"";
		if ( !vcsLibFnd = _SccGetLib( vcsFName ) ) {
			vcsMsg = g_SccPkg + " archive for \"" + FName + "\" not found.";
			Error_Level = 3002;
			Return_Int = False;
		}
	}
	if ( vcsLibFnd ) {
		if ( Return_Int = !_SccChkLock( ) ) {
			if ( File_Exists( vcsFName ) ) {
				Set_File_Attr( _VCS3_TMP, 0 );
				Del_File( _VCS3_TMP );
				Rename_File( vcsFName, _VCS3_TMP );
				Frn = True;
			}
			Make_Message( "Locking \"" + vcsFName + "\"..." );

			MewSccAddFile( vcsFName );
			Return_Int = ( MewSccCheckout( Frame_Handle, "", 0, 0 ) == scc_Ok );
			MewSccClrFiles( );

//			if ( Return_Int ) {
//				vcsDlgMsg = "\x7F" + "F=" + FName + "\x7F" + "U=" + g_SSafeUser +
//						"\x7F" + "D=" + Date + " ";
//				Return_Str = Time;
//				Return_Str = Copy( Return_Str, 1, Length( Return_Str ) - 5 ) +
//						Lower( Copy( Return_Str, Length( Return_Str ) - 1, 1 ) );
//				vcsDlgMsg += Return_Str + "\x7F" + "WD=" + Get_Path( vcsFName );
//				SSafeUpdDirFile( vcsAFile, vcsDlgMsg );
//			}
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
}  // SccLock

void SccGet( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-Oct-96  15:12

	Function:
	Entry   :
	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error
	Globals :
	Macros  :
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FName = Truncate_Path( vcsFName );
	str Cmd[ 20 ] = Parse_Str( "/C=", MParm_Str );

	int Fw = 0;
	int Frn = False;
	int Sel;

	if ( !vcsLibFnd ) {
		vcsDlgMsg = "(" + g_SccPkg + ") " + Cmd + ": Select Project for \"" +
								vcsFName + "\"";
		if ( !vcsLibFnd = _SccGetLib( vcsFName ) ) {
			vcsMsg = g_SccPkg + " archive for \"" + FName + "\" not found.";
			Error_Level = 3002;
			Return_Int = False;
		}
	}
	if ( vcsLibFnd ) {
		Return_Int = True;
		if ( Cmd == "GET" ) {
			Return_Int = !_SccChkLock( );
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
			Make_Message( "Retrieving \"" + vcsFName + "\"..." );

			MewSccAddFile( vcsFName );
			if ( Cmd == "GET" ) {
        Return_Int = ( MewSccCheckout( Frame_Handle, "", 0, 0 ) == scc_Ok );
			}
			else {
        Return_Int = ( MewSccGet( Frame_Handle, 0, 0 ) == scc_OK );
			}
			MewSccClrFiles( );

			if ( Return_Int ) {
				if ( Frn ) {
					Sel = Error_Level;
					Set_File_Attr( _VCS3_TMP, 0 );
					Del_File( _VCS3_TMP );
					Error_Level = Sel;
				}
//				if ( Cmd == "GET" ) {
//					vcsDlgMsg = "\x7F" + "F=" + FName + "\x7F" + "U=" + g_SccUser +
//							"\x7F" + "D=" + Date + " ";
//					Return_Str = Time;
//					Return_Str = Copy( Return_Str, 1, Length( Return_Str ) - 5 ) +
//							Lower( Copy( Return_Str, Length( Return_Str ) - 1, 1 ) );
//					vcsDlgMsg += Return_Str + "\x7F" + "WD=" + Get_Path( vcsFName );
//					SSafeUpdDirFile( vcsAFile, vcsDlgMsg );
//				}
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
          Return_Int = false;
				}
			}
		}
	}
}  // SccGet

void SccPut( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-Oct-96  15:47

	Function: The SCC specific CREATE/PUT/UNLOCK commands.
	Entry   :
	Exit    : Return_Int
							True          - No Error
							False         - ( Error_Level == 0 ) Cancelled
															( Error_Level != 0 ) Error
	Globals :
	Macros  :
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Cmd[ 20 ] = Parse_Str( "/C=", MParm_Str );
	str FName 		= Truncate_Path( vcsFName );
	str Comment[ max_Line_Length ];

	int Sel;
	int Fw = 0;
	int Ow = 0;
	int Get_Cmt = False;

	Return_Int = True;
	if ( vcsChkMod != "V" ) {
		Return_Int = !_SccChkLock( );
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
				vcsDlgMsg = "(" + g_SccPkg + ") " + Cmd + ": Select Project for \"" +
										vcsFName + "\"";
				vcsLibFnd = _SccGetLib( vcsFName );
				Return_Int = !Error_Level;
				Error_Level = 0;
			}
			if ( Return_Int ) {
				if ( Cmd == "PUT" ) {
					Get_Cmt = True;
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
				Return_Int = True;
				switch ( Cmd ) {
					case "CREATE":
//						SavPrj = g_SccProject;
//						Chg_Prj = True;
						Return_Int = _SccOpenProject( vcsAFile, g_SccUser,
								Get_Path( vcsFName ) ) == scc_Ok;
//						if ( vcsAFile != g_SccProject ) {
//							SavPrj = g_SccProject;
//							vcsMsg = "Changing to SSAFE project " + vcsAFile + "...";
//							if ( Return_Int = SSafeCmds( "CP", "", vcsAFile ) ) {
//								Chg_Prj = True;
//							}
//						}
						vcsMsg = "Creating archive for \"" + FName + "\" in " + vcsAFile +
									 	 "...";
						vcsDlgMsg = "(" + g_SccPkg + ") Describe \"" + FName + "\".";
						break;

					case "PUT":
						vcsMsg = "Storing \"" + FName + "\" in \"" + vcsAFile + "\"...";
						vcsDlgMsg = "(" + g_SccPkg + ") Describe changes to \"" + FName +
								"\".";
						break;

					case "UNLOCK":
						vcsMsg = "Unlocking \"" + FName + "\" in " + vcsAFile + "...";
						break;
				}
				if ( Return_Int  ) {
					if ( Get_Cmt ) {
						Return_Int = _SccGetCmt( !g_VcsMultiCmt, Comment );
					}
				}
				if ( Return_Int ) {
					if ( Fw ) {
						Erase_Window;
					}
					Make_Message( vcsMsg );
					MewSccAddFileFlags( vcsFName, 0 );
					switch ( Cmd ) {
						case "PUT" :
              Return_Int = MewSccCheckin( Frame_Handle, Comment, 0, 0 );
							break;

						case "CREATE" :
              Return_Int = MewSccAdd( Frame_Handle, Comment, 0 );
							break;

						case "UNLOCK" :
              Return_Int = MewSccUncheckout( Frame_Handle, 0, 0 );
							break;
					}
          Return_Int = ( Return_Int == scc_Ok ) || ( Return_Int = scc_i_ReloadFile );
					MewSccClrFiles( );
					if ( Return_Int ) {
						if ( File_Exists( vcsFName ) ) {
							if ( _del_Src ) {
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
//						vcsDlgMsg = "\x7F" + "F=" + FName;
//						SSafeUpdDirFile( vcsAFile, vcsDlgMsg );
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
//				if ( Chg_Prj ) {
//					Sel = Error_Level;
//					Sri = Return_Int;
//					vcsMsg = "Changing to SSAFE project " + SavPrj + "...";
//					SSafeCmds( "CP", "", SavPrj );
//					Return_Int = Sri;
//					Error_Level = Sel;
//				}
			}
		}
	}
}  // SccPut

str SccXlate(
		str CmdLine	= Return_Str,
		str FName 	= Parse_Str( "/F=", MParm_Str ),
		str Project = Parse_Str( "/P=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 12-Aug-94  23:34

	Name    : SSafeXlate

	Function: Place holder for adding code to implement any SourceSafe specific
						tranlation metacommands. Call VcsXlate to finish the translations.

	Syntax  : Path = SSafeXlate( Path, FName, Project );

	Entry   : str CmdLine         - The string to be translated.
						str FName           - The work file name.
						str Project         - The SourceSafe project.

	Exit    : str ( Return_Str )  - The expanded command line.

	Globals : none

	Macros  : str VcsXlate
	Author  : Dan Hughes

								Copyright (C) 1990-94 by Small Systems Support.
 *******************************************************************( ldh )***/
{
	if ( XPos( "<LPATH", CmdLine, 1 ) ) {

		int Jx;
		int Jy;
		int Jx2;

		str Alias;
    str TStr[ MAX_LINE_LENGTH ];

		if ( Project == "" ) {
			Project = FName;
		}
    Jx = 1;
    while ( Jx = XPos( "<", Cmdline, Jx ) ) {
      if ( ( Jy = XPos( ">", Cmdline, Jx ) ) == 0 ) {
        break;
      }
			if ( Jx2 = XPos( "<", Cmdline, Jx + 1 ) ) {
				// Check for input redirection
				if ( Jx2 < Jy ) {
					++Jx;
					continue;
				}
			}
      Jy = Jy - Jx - 1;
      Alias = Copy( CmdLine, Jx + 1, Jy );
      switch ( Caps( Alias ) ) {
				case "LPATH" :
					TStr = Get_Path( Project );
					break;

				case "LPATHX" :
					TStr = AddTrailingSlash( Get_Path( Project ) );
					break;

        default:
          Jx += Jy + 2;
          Jy = 0;
      }
      if ( Jy ) {
        Cmdline = Str_Del( Cmdline, Jx, Jy + 2 );
        if ( Svl( TStr ) ) {
          Cmdline = Str_Ins( TStr, Cmdline, Jx );
        }
      }
		}
	}
	return ( VcsXlate( CmdLine, FName, Project ) );

}  // SccXlate

int SccChkLib(
 		str Project = Parse_Str( "/P=", MParm_Str ),
		str FName 	= Parse_Str( "/F=", MParm_Str ),
		int Pm 			= Parse_Int( "/M=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Oct-96  22:17

	Function: Search "Project" for the SourceSafe archive for "FName" based upon
						"Pm".

	Entry   : gstr !vcsID   - The name of the currently selected vcs package.
						str  Project  - Contains the search path.
						str  FName    - The filename for which to find archive.
						int  Pm       - Path Mode.
							-2          - Check for and return archive file only.
							-1          - Check for and return archive file,
														iff no file return 1st lib path.
							 0          - Return full archive path.
							+#          - Return # directory from archive path.

	Exit    : int ( gint !vcsRInt )
							#                 - File was found in # path.
								gstr !vcsAFile  - The found archive filename or path.
							0                 - File NOT found.
								gstr !vcsAFile  - The archive path based upon pm.
																	( Not set if Pm == -2 ).

	Globals : str !vcsID    - The name of the currently selected vcs package.
						int !vcsRInt  - The return integer.
						str !vcsAFile - The found archive filename or path.

	Macros  : int SccXlate

	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str FPath[ 128 ] = "";
	str LPath[ 128 ];
//	str TFName = Truncate_Path( FName );

	int Jx;
	int Jy = 0;
	int Cnt = 0;
	int Status;

	vcsRInt = false;
	if ( Length( Project ) == 0 ) {
		Project = "<LOOKUP>";
	}
	if ( ( Project = SccXlate( Project, FName, "" ) ) != "" ) {
		if ( Pm ) {
			while ( True ) {
				if ( Jy > Svl( Project ) ) {
					if ( Pm != -2 ) {
						vcsAFile = LPath;
					}
					break;
				}
				Jx = XPos( ";", Project, Jy + 1 );
				if ( Jx == 0 ) {
					Jx = Svl( Project ) + 1;
				}
				FPath = Copy( Project, Jy + 1, Jx - Jy - 1 );
				FPath = RemoveTrailingSlash( FPath );
				Jy = Jx;
				if ( Pm == ++Cnt ) {
					vcsAFile = FPath;
					vcsRInt = Cnt;
					break;
				}
				if ( Pm < 0 ) {
//					vcsMsg = "Checking for \"" + TFName + "\" in \"" +
//							FPath + "\"...";
//					vcsRInt = SSafeCmds( "DIR", FName, FPath );
//					Set_File_Attr( vcsName, 0 );
//					Del_File( vcsName );
//					Error_Level = 0;
          Status = _SccOpenProject( FPath, g_SccUser, Get_Path( FName ) );
          if ( Status == scc_Ok ) {
						Status = _SccQueryInfo( FName );
						if ( Status != scc_status_Invalid ) {
							vcsRInt = Status & scc_status_Controlled;
						}
					}
					if ( vcsRInt ) {
//						vcsAFile = FPath + TFName;
						vcsAFile = FPath;
						vcsRInt = Cnt;
						break;
					}
				}
				if ( Cnt == 1 ) {
					LPath = FPath;
				}
			}
		}
		else {
			vcsAFile = Project;
		}
	}
	return ( vcsRInt );

}  // SccChkLib

macro SccDir trans2
/******************************************************************************
															 Multi-Edit Macro
															 24-Oct-96  16:08

	Function: Displays directory listing of SourseSafe project files.  Allows
						user to select a file to be retrieved for modification, viewing
						only, or listing the version history.

	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	MsgDlg( "Currently not supported.", "(" + g_SccPkg + ") Archives", "", 1 );

}  // SccDir

void SccIActive( )
/******************************************************************************
															 Multi-Edit Macro
															 18-Oct-96  14:47

	Function: Runs the "menu command line" that is contained in "!sscCfg" global
						variable.

	Entry   : none.

	Exit    : none.

	Globals : str !sccCfg - Contains the commands/setup options for Scc.

	Macros  : int WinExecAndWait

	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_SccInit ) {
		MewSccRunScc( Frame_Handle );
	}
}  // SccIActive

void SccAdminPrj( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Oct-96  21:45

	Function: Create, edit and delete entries in the user's administer project
						database for Scc Providers.

	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int ListMode = Parse_Int( "/LM=", MParm_Str );

	str Title = Parse_Str( "/T=", MParm_Str );
	str FName;
  str HdrPage;

	if ( Svl( Title ) == 0 ) {
		Title = "(" + g_SccPkg + ") Associate Directories";
	}
	if ( ListMode ) {
		FName = "/FFLD=FD/FV=" + Caps( AddTrailingSlash( Get_Path( vcsFName ) ) );
	}
	g_SccLUT = "";                         // clear global lookup variable
  if ( g_SccPkg == "SourceSafe" ) {
    HdrPage = "SCCVSSVAD";
  }
  else {
    HdrPage = "SCCVAD";
  }
  Db( _vcs_Db, g_SccPkg + ".VAD", _Headers, HdrPage + ".HDR",
      Title, Title + " Setup", "!VAD", ListMode,
      "/BMP=BT_VCS_102/NDF=1/PRE=!VAD/H=" + hc_vcs_Admin + "/MOVE=1" + FName );

}  // SccAdminPrj

str SccLookup(
		str FName  = Parse_Str( "/F=", MParm_Str ),
		str Field1 = Parse_Str( "/F1=", MParm_Str ),
		str Field2 = Parse_Str( "/F2=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Oct-96  22:04

	Function: Returns the string in "Field2" of the SCC administer project
						database when the directory of "FName" matches a string in
						"Field1".

	Entry   : str FName  - The filename to extract the directory name from.
						str Field1 - The field name of the field to match the directory to.
						str Field2 - The field name fo the field to return the string from.

	Exit    : str ( gstr !vcsRStr )
							""          - Empty string if no match or Field2 empty.
							[Field2]    - Contents of Field2 when match found.

						gstr !ssafeLUT  - Contains the found record.

	Globals : str !vcsRStr  - The return string.
						str !sccLUT   - The contents of the matched db record.

	Macros  : int DbGetRecord
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = true;

	str TStr;

	vcsRStr = "";
	if ( Field1 == "FD" ) {
		FName = Caps( Get_Path( FName ) );
	}
	if ( FName != Parse_Str( "\x7F" + Field1 + "=", g_SccLUT ) ) {

		int Cnt 			= 0;
		int OrgWin 		= Window_Id;
		int TRefresh 	= Refresh;
		int Flags 		= _dbf_NoDelWin | _dbf_NoSwitchWin;
		int Jx;

		str ADField = "\x7F" + "AD=";
		str DbName 	= _vcs_Db;
		str SFName 	= FName;

		Result 		= false;
		Refresh 	= false;
		g_SccLUT 	= "";
		while ( DbGetRecord( DbName, g_SccPkg + ".VAD", Field1, FName, Cnt, Flags,
				"" ) == _noError ) {
			// Change / to \\
			Jx = 1;
			while ( Jx = XPos( "/", FName, Jx ) ) {
				FName = Str_Ins( "\\", Str_Del( FName, Jx, 1 ), Jx );
			}
			if ( g_SccLUT != "" ) {
				TStr = Parse_Str( ADField, g_SccLUT ) + ";" + Parse_Str( ADField, FName );
				Return_Str = ADField;
				Rm( "ChngParm /G=!SccLUT/P=" + TStr );
			}
			else {
				g_SccLUT = FName;
				if ( Field1 == "AD" ) {
					Result = true;
					break;
				}
			}
			Flags 	=  _dbf_NoDelWin | _dbf_NoSwitchWin | _sf_Position;
			FName 	= SFName;
			DbName 	= "";
			Result 	= true;
		}
		Switch_Win_Id( OrgWin );
		Refresh = TRefresh;
	}
	if ( Result ) {
		vcsRStr = Parse_Str( "\x7F" + Field2 + "=", g_SccLUT );
		if ( Field1 == "AD" ) {
			g_SccAuxProjPath = Parse_Str( "\x7F" + "PD=", g_SccLUT );
			g_SccLUT = "";
		}
	}
	return ( vcsRStr );

}  // SccLookup

int _SccGetLib( str FName ) trans2
/******************************************************************************
															 Multi-Edit Macro
                               12-Mar-98  12:42

	Function: Get the archive project and filename for the file "FName".  If it
						doesn't exist in the checkout list and the "No Prompts" options is
						not enabled then a dialog prompting for archive project is given
						and then checked to see if the archive exists.

	Entry   : str   FName       - the filename to archive information for.
						gint  !vcsSNP     - global_int used to disable prompts when set.
						gstr  !vcsDlgMsg  - global_str with prompt dialog title.

	Exit    : 0 - Archive does not exists or <ESC> at dialog prompt.

								error_level = 0 except when <ESC> hit then error_level = 9000.
								gstr !vcsAFile set to selected project if prompt accepted.

						1 - Archive exists.

								error_level = 0.
								gstr !vcsChkMod set to checkout mode if found else cleared.
								gstr !vcsAFile set to archive project\filename.

						gstr !vcsDlgMsg cleared.

	Globals : gint !vcsSNP    - show No Prompts option.  True no prompt.
						gstr !vcsDlgMsg - prompt for archive path message.

						gstr vcsAFile  - the archive path and filename.
						gstr vcsChkMod - archive file checkout mode.

	Macros  : int VcsFileOut
						str SccXlate
						mac Data_In
						int _SccChkLib

	Author  : Dan Hughes

             Copyright (C) 1996-98 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = false;
	int Jx;

	str Path;

	Error_Level = 0;
	if ( !( Result = VcsFileOut( FName, 0 ) ) && !vcsSNP ) {
		Set_Global_Str( "!VAD", "" );
		Rm( "SccAdminPrj /LM=1/T=" + vcsDlgMsg );
		if ( Length( Global_Str( "!VAD" ) ) != 0 ) {
			Path = Parse_Str( "\x7F" + "AD=", Global_Str( "!VAD" ) );
      _SccCloseProject( );
			if ( Result = SccChkLib( Path, FName, -2 ) ) {
				vcsChkMod = "";
			}
			vcsAFile = g_SccProject;
			Error_Level = 0;
		}
		else {
			Error_Level = 9000;
		}
	}
	vcsDlgMsg = "";
	return ( Result );

}  // _SccGetLib

str _SccGetUser( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 24-Oct-96  21:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	return ( Parse_Str( "/SCCU=", vcsCfg ) );

}  // _SccGetUser

int _SccChkLock( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 23-Oct-96  15:16

	Function: Check to see if a SourceSafe archive file is locked.
	Entry   : gint !vcsAFile  - The project filename.

	Exit    : int
							True      - Archive file locked.
							False     - Archive file not locked.

	Globals : str !vcsAFile 		- The project name
						str !ssafeFUsr   	- The username who has the file checked out.
						str ~ssafeUser   	- The current username.

	Macros  : mac MessageBox
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *********************************************************************(ldh)***/
{
	int Result;

	if ( g_SccProject != vcsAFile ) {
		// Open project if it is not already open
		SccChkLib( vcsAFile, vcsFName, -2 );
	}
	if ( ( Result = _SccQueryInfo( vcsFName ) ) != scc_status_Invalid ) {
		Result &= scc_Status_OutOther;
		if ( Result ) {
			Rm( "MessageBox /B=1/T=" + g_SccPkg + " Error/M=" + vcsAFile +
					" is locked by another user" );
		}
	}
	else {
		Result = false;
	}
	return ( Result );

}  // _SccChkLock

int _SccGetCmt( int Prompt, str &Comment ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 24-Oct-96  13:31

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int OrgWinId 	 = Window_Id;
	int SavRefresh = Refresh;
	int Result 	 	 = VcsGetCmt( Prompt, true );

	str TStr[ max_Line_Length ];

	Refresh = false;
	if ( Switch_File( vcsCmtFile ) ) {
		Tof;
		Comment = Get_Line( );
		Down;
		while ( !At_Eof ) {
			Comment += "\n" + Get_Line( );
			Down;
		}
		Delete_Window;
		if ( Svl( Comment ) > g_SccCmtLen ) {
			Comment = Copy( Comment, 1, g_SccCmtLen );
		}
	}
	Switch_Win_Id( OrgWinId );
	Refresh = SavRefresh;
	return ( Result );

}  // _SccGetCmt

int _SccInit( str Server[ 260 ] ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 18-Oct-96  14:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str SccPkg[ scc_Name_Len ];
	str AuxPathLabel[ scc_AuxLabel_Len ];
	str TStr;

	int Result = false;
	int Vers;
	int Jx;
	int SccCaps;
	int ChkoutCmtLen;
	int CommentLen;

	if ( Svl( Server ) ) {
		if ( Server != g_SccServer ) {
			_SccDone( );
		}
		Result = MewSccLoadServer( Server );
		if ( Result ) {
			if ( !g_SccInit ) {
				Jx = MewSccInitialize( Frame_Handle, "Mew32", SccPkg, SccCaps,
								AuxPathLabel, ChkoutCmtLen, CommentLen );
				if ( Jx == scc_Ok ) {
					// Save information in globals
					g_SccServer	= Server;
					g_SccPkg 		= SccPkg;
					g_SccCaps 	= SccCaps;
					g_SccCmtLen = CommentLen;
					TStr = Global_Str( "@Me_Exit_Macro@" );
					if ( XPos( "_SccDone", TStr, 1 ) == 0 ) {
						Set_Global_Str( "@Me_Exit_Macro@", TStr + ";_SccDone" );
					}
					Return_Str = SccPkg;
				}
				else {
					Result = false;
					Return_Str = '';
				}
				g_SccLut = "";
			}
		}
	}
	g_SccInit = Result;
	return ( Result );

}  // _SccInit

void _SccDone( ) trans
/******************************************************************************
															 Multi-Edit Macro
															 18-Oct-96  14:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_SccInit ) {
		MewSccUninitialize( );
		g_SccInit = false;
		g_SccCaps = 0;
	}
	MewSccUnloadServer( );
}  // _SccDone

int _SccOpenProject(
			str ProjName = Parse_Str( "/P=", MParm_Str ),
			str User 		 = Parse_Str( "/U=", MParm_Str ),
			str Path		 = Parse_Str( "/D=", MParm_Str )
			) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Oct-96  13:05

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str TProjName[ scc_PrjPath_Len ] 		= ProjName;
	str TUser[ scc_User_Len ] 		 			= User;
	str AuxProjPath[ scc_PrjPath_Len ] 	= g_SccAuxProjPath;

	int Flags 	= scc_op_SilentOpen;
	int Result 	= scc_e_InitializeFailed;
	int Jx;

	if ( g_SccInit ) {
		if ( g_SccProject != "" ) {
			if ( g_SccProject == ProjName ) {
				return ( scc_OK );
			}
			_SccCloseProject( );
		}
		if ( Svl( Path ) == 0 ) {
			Path = FExpand( "" );
		}
		if ( XPos( Copy( Path, Svl( Path ), 1 ), "\\/", 1 ) ) {
			// Remove ending \ or /
			Path = Copy( Path, 1, Svl( Path ) - 1 );
		}
		if ( Svl( TUser ) == 0 ) {
			TUser = _SccGetUser( );
		}
		AuxProjPath = SccLookup( TProjName, "AD", "PD" );
		if ( g_SccPkg == "SourceSafe" ) {
      if ( Copy( TProjName, 1, 1 ) != "\"" ) {
				TProjName = "\"" + TProjName + "\"";
			}
		}
		Result = MewSccOpenProject( Frame_Handle, TUser, TProjName, Path,
					 	 		AuxProjPath, "", Flags );
		if ( Result == scc_Ok ) {
			if ( g_SccPkg == "SourceSafe" ) {
				Jx = XPos( ",", TProjName, 1 );
				if ( Jx ) {
					TProjName = Copy( TProjName, 1, Jx - 1 );
				}
				// Change / to \\
				Jx = 1;
				while ( Jx = XPos( "/", TProjName, Jx ) ) {
					TProjName = Str_Ins( "\\", Str_Del( TProjName, Jx, 1 ), Jx );
				}
			}
			g_SccUser 				= TUser;
			g_SccProject 			= TProjName;
			g_SccAuxProjPath	= AuxProjPath;
		}
	}
	return ( Result );

}  // _SccOpenProject

void _SccCloseProject( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Oct-96  14:11

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_SccInit ) {
		MewSccCloseProject( );
		g_SccProject 			= "";
		g_SccUser 				= "";
		g_SccAuxProjPath 	= "";
		g_SccLut 					= "";
	}
}  // _SccCloseProject

int _SccQueryInfo( str FName ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 16-Oct-96  11:54

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = scc_Status_Invalid;
	int Status = 0;

	if ( g_SccCaps & scc_cap_QueryInfo ) {
		if ( Svl( FName ) ) {
			MewSccAddFile( FName );
			Result = MewSccQueryInfo( Status, 0 );
			if ( Result == scc_Ok ) {
				Result = Status;
			}
			MewSccClrFiles( );
		}
	}
//DebugLog( 1, "Query", "Result=%d", Result );
	return ( Result );

}  // _SccQueryInfo

int _SccGetServerLst( int WinNo, str Dll[ 260 ] ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 29-Jul-97  13:30

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str ServerName;
	str ServerDll[ 260 ];

	int Index;
	int Jx;
	int MatchLine = 1;

	if ( WinNo ) {
		Index = MewSccGetServerLst( ServerName, ServerDll, 0 );
		Jx = 0;
		while ( Jx < Index ) {
			Put_Line_To_Win( "\x7F" + "S=" + ServerName + "\x7F" + "D=" + ServerDll,
					++Jx, WinNo, false );
			if ( Dll == ServerDll ) {
				MatchLine = Jx;
			}
			MewSccGetServerLst( ServerName, ServerDll, Jx );
		}
		// Free resources
		MewSccGetServerLst( ServerName, ServerDll, -1 );
	}
	return ( MatchLine );

}  // _SccGetServerLst

void _SccCfgChange(
		int Dlg 		= Parse_Int( "/DATAHANDLE=", MParm_Str ),
		int CtrlId 	= Parse_Int( "/CTRLID=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 29-Jul-97  14:03

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result;
  int Window = Parse_Int( "/DLGHANDLE=", MParm_Str );

	if ( Dlg ) {

		str TStr = Parse_Str( "\x7F" + "D=", Get_Line( ) );

		switch ( CtrlId ) {

			case id_scfg_PkgLst :
				DlgSetStr( Dlg, id_scfg_DllText, DlgFitFileName( TStr, 50	) );
				DlgUpdateCtrl( Dlg, id_scfg_DllText, 0 );
				if ( TStr != g_SccServer ) {
					DlgEnableCtrl( Dlg, id_scfg_InitBtn, true );
					DlgEnableCtrl( Dlg, id_scfg_SetupBtn, false );
          SetDefaultButton( Window , id_scfg_InitBtn );
				}
				else {
					DlgEnableCtrl( Dlg, id_scfg_InitBtn, false );
					call EnableAdvanceBtn;
				}
				break;

			case id_scfg_InitBtn :
				Result = _SccInit( TStr );
				if ( Result ) {
					DlgEnableCtrl( Dlg, id_scfg_InitBtn, false );
					call EnableAdvanceBtn;
				}
				break;

			case id_scfg_SetupBtn :
				MewSccGetCommandOptions( Frame_Handle, scc_command_Options, &Result );
				break;

			default:
				if ( g_SccInit ) {
					call EnableAdvanceBtn;
				}
		}
	}
	return ( );

// **** Internal routines ****

EnableAdvanceBtn:
  SetDefaultButton( Window , 2000 );
	Result = MewSccGetCommandOptions( Frame_Handle, scc_command_Options, 0 );
	if ( Result == scc_i_Adv_Support ) {
		DlgEnableCtrl( Dlg, id_scfg_SetupBtn, true );
	}
	ret;

}  // _SccShowDll

int SccConfigure( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 29-Jul-97  13:00

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int OrgWin			= Window_Id;
	int SavRefresh 	= Refresh;
	int CtrlId 			= 100;
	int Dlg;
	int Result;
	int LstWin;
	int X;
	int Y;

	str Title 			= "Scc Configure";
	str Pkg[ 20 ]		= Parse_Str( "/SCCP=", vcsCfg );
	str Dll[ 260 ] 	= Parse_Str( "/SCCD=", vcsCfg );
  str User        = Parse_Str( "/SCCU=", vcsCfg );
  str Validate    = Parse_Str( "/SCCV=", vcsCfg );
  str TStr        = Parse_Str( "/SCCX=", vcsCfg );
  str ChgStart    = Parse_Str( "\x7F" + "CFS=", TStr );
  str ChgEnd      = Parse_Str( "\x7F" + "CFE=", TStr );

  Refresh = false;
	Switch_Window( Window_Count );        // Create scc pkg list window
	Create_Window;
	LstWin = Window_Id;
	Screen_Num = 0;
	File_Name = "!SccLst!";
  Window_Attr = _wa_System | _wa_Hidden;

  if ( Svl( ChgStart ) == 0 ) {
    ChgStart = "$change:";
  }
  if ( Svl( ChgEnd ) == 0 ) {
    ChgEnd = "$";
  }
	Result = _SccGetServerLst( Cur_Window, Dll );

	DlgCreate( Dlg );
	DlgAddCtrl( Dlg, dlg_Static, "&User id:",
			1, 1, 0, 0,
			++CtrlId, 0, "" );
	DlgAddCtrl( Dlg, dlg_Text, User,
			dlg_PosOffset + 10, dlg_PosOffset + 0,
			20, 0,
			id_scfg_User, 0, "" );

	DlgAddCtrl( Dlg, dlg_Static, "&Validate:",
			1, dlg_PosOffset + 1, 0, 0,
			++CtrlId, 0, "" );
	DlgAddCtrl( Dlg, dlg_Text, Validate,
			dlg_PosOffset + 10, dlg_PosOffset + 0,
			45, 0,
			id_scfg_Valid, 0, "/ML=260" );
	DlgAddCtrl( Dlg, dlg_DirButton, "...",
			dlg_PosOffset + 46, dlg_PosOffset + 0,
			4, 0,
			id_scfg_ValidBtn, 0, "/SID=" + Str( id_scfg_Valid ) );

  DlgAddCtrl( Dlg, dlg_GroupBox, "Change comment",
      1, dlg_PosOffset + 1,
      31, 3,
      ++CtrlId, 0, "" );

  DlgAddCtrl( Dlg, dlg_Static, "&Start:",
      dlg_PosOffset + 1, dlg_PosOffset + 1,
      0, 0,
      ++CtrlId, 0, "" );
  DlgAddCtrl( Dlg, dlg_Text, ChgStart,
      dlg_PosOffset + 8, dlg_PosOffset + 0,
      18, 0,
      id_scfg_ChgStart, 0, "" );

  DlgAddCtrl( Dlg, dlg_Static, "&End:",
      dlg_NegOffset + 8, dlg_PosOffset + 1,
      0, 0,
      ++CtrlId, 0, "" );
  DlgAddCtrl( Dlg, dlg_Text, ChgEnd,
      dlg_PosOffset + 8, dlg_PosOffset + 0,
      18, 0,
      id_scfg_ChgEnd, 0, "" );

	Switch_Win_Id( LstWin );
	Goto_Line( Result );                  // Point to current provider
	Dll = Parse_Str( "\x7F" + "D=", Get_Line( ) );
	DlgAddCtrl( Dlg, dlg_Static, "&Providers",
      1, dlg_PosOffset | dlg_Units_5QLines,
			0, 0,
			++CtrlId, 0, "" );
	DlgAddCtrl( Dlg, dlg_ListBox, "\x7F" + "S=/T=0/W=38/IS=1",
			dlg_PosOffset + 0, dlg_PosOffset | dlg_Units_3QLines,
			40, 5,
			id_scfg_PkgLst, 0,
      "/INCO=1/WIN=" + str( Cur_Window ) + "/HSCROLL=128/CHANGEMAC=_SccCfgChange" );

	DlgAddCtrl( Dlg, dlg_Static, "DLL:",
			dlg_PosOffset + 1, dlg_PosOffset | dlg_Units | ( 11 * dlg_Units_HLine ),
			0, 0,
			++CtrlId, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static, DlgFitFileName( Dll, 50	),
			dlg_PosOffset + 6, dlg_PosOffset + 0,
			50, 1,
			id_scfg_DllText, 0, "" );

	X = 0;
	if ( g_SccInit ) {
		X = dlgf_Disable;
	}
	DlgAddCtrl( Dlg, dlg_PushButton, "&Load Server",
      43, 7,
			18, 0,
			id_scfg_InitBtn, X, "/M=_SccCfgChange" );

	DlgAddCtrl( Dlg, dlg_PushButton, "&Advanced...",
			dlg_PosOffset + 0, dlg_PosOffset | dlg_Units_5QLines,
			18, 0,
			id_scfg_SetupBtn, dlgf_Disable, "/M=_SccCfgChange" );

	DlgGetXY( Dlg, id_scfg_DllText, X, Y );
	DlgAddCtrl( Dlg, dlg_PushButton, "Close",
			1, Y | dlg_Units_3HLines,
			10, 0,
			2000, dlgf_DefButton, "/R=1" );

	DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
			dlg_PosOffset + 50, dlg_PosOffset + 0,
			10, 0,
			2002, 0, "/R=2" );

//	DlgAddCtrl( Dlg, dlg_BitmapStatic, "BT_VCS_101",
//			28, dlg_NegOffset | dlg_Units | dlg_Units_QLine, 0, 0,
//			108, 0, "" );

  if ( DlgExecute( Dlg, id_scfg_PkgLst, Title, hc_SccConfig,
      "/PRELOOPMAC=_SccCfgChange", 0 ) ) {
    User     = DlgGetStr( Dlg, id_scfg_User );
		Validate = DlgGetStr( Dlg, id_scfg_Valid );
    TStr     = "\x7F" + "CFS=" + DlgGetStr( Dlg, id_scfg_ChgStart );
    TStr    += "\x7F" + "CFE=" + DlgGetStr( Dlg, id_scfg_ChgEnd );
	}
	DlgKill( Dlg );
	if ( Switch_Win_Id( LstWin ) ) {
		Delete_Window;
	}
	Switch_Win_Id( OrgWin );
	Refresh = SavRefresh;

	if ( Length( g_SccServer ) != 0 ) {
		g_SccCfg = "/SCCP=" + g_SccPkg + "/SCCD=" + g_SccServer + "/SCCU=" + User +
               "/SCCV=" + Validate + "/SCCX=" + TStr;
		g_SccUser = "";
		Return_Str = g_SccPkg;
		Result = true;
	}
	else {
    g_SccCfg = "/SCCP=NONE" + "/SCCD=/SCCU=" + User + "/SCCV=" + Validate +
               "/SCCX=" + TStr;
		Return_Str = "NONE";
		Result = false;
	}
	return ( Result );

}  // SccConfigure

int _SccGetProject( str &Path, int New, int ChangePath )
/******************************************************************************
															 Multi-Edit Macro
															 15-Oct-96  13:05

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	str User[ scc_User_Len ];
	str ProjName;
  str AuxProjPath[ scc_PrjPath_Len ] = g_SccAuxProjPath;

	int Result 	= scc_e_InitializeFailed;
	int Jx;

	if ( g_SccInit ) {
    if ( g_SccProject != "" ) {
      _SccCloseProject( );
    }
		Result = MewSccGetProjPath( Frame_Handle, User, ProjName, Path,
						 AuxProjPath, ChangePath, New );

		if ( Result == scc_Ok ) {
			if ( g_SccPkg == "SourceSafe" ) {
				Jx = XPos( ",", ProjName, 1 );
				if ( Jx ) {
					ProjName = Copy( ProjName, 1, Jx - 1 );
				}
				// Change / to \\
				Jx = 1;
				while ( Jx = XPos( "/", ProjName, Jx ) ) {
					ProjName = Str_Ins( "\\", Str_Del( ProjName, Jx, 1 ), Jx );
				}
			}
      g_SccUser         = User;
      g_SccProject      = ProjName;
      g_SccAuxProjPath  = AuxProjPath;
		}
	}
	return ( Result );

}  // _SccGetProject

void SccProcessProjBtn( )
/******************************************************************************
															 Multi-Edit Macro
															 05-Aug-97  14:05

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Dlg 	 = Parse_Int( "/DLGHANDLE=", MParm_Str );
	int Menu 	 = Parse_Int( "/DATAHANDLE=", MParm_Str );
	int DataId = Parse_Int( "/DATAID=", MParm_Str );
	int Id1		 = Parse_Int( "/ID1=", MParm_Str );
	int Id2		 = Parse_Int( "/ID2=", MParm_Str );
	int New		 = Parse_Int( "/NEW=", MParm_Str );
	int Change = !New;
	int FieldId;
	int CtrlId;
	int Jx;

	str MStr[ 2000 ] = Menu_Item_Str( Menu, DataId, 3 );
	str TStr;

	FieldId = Parse_Int( "/SID=", MStr );			// String position # id
  if ( FieldId == 0 ) {
		FieldId = DataId - 1;
	}
  CtrlId = Menu_Item_Int( Menu, Id1, 3 );
  TStr = Menu_Item_Str( Menu, Id1, 2 );
  GetDlgItemText( Dlg, CtrlId, TStr, 254 );

  g_SccAuxProjPath = Menu_Item_Str( Menu, Id2, 2 );
	if ( _SccGetProject( TStr, New, Change ) == scc_Ok ) {
		TStr = Caps( AddTrailingSlash( TStr ) );
    SetDlgItemText( Dlg, CtrlId, TStr );
    Menu_Set_Str( Menu, Id1, 2, TStr );

		CtrlId = Menu_Item_Int( Menu, FieldId, 3 );
    SetDlgItemText( Dlg, CtrlId, g_SccProject );
    Menu_Set_Str( Menu, FieldId, 2, g_SccProject );

		CtrlId = Menu_Item_Int( Menu, Id2, 3 );
    SetDlgItemText( Dlg, CtrlId, g_SccAuxProjPath );
    Menu_Set_Str( Menu, Id2, 2, g_SccAuxProjPath );
  }
  Return_Int = false;

}  // SccProcessProjBtn

int _SccGetDbLst( int WinNo, str Path[ 260 ] ) trans2
/******************************************************************************
															 Multi-Edit Macro
                               30-Mar-98  12:07

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str DbName;
  str DbPath[ 260 ];

	int Index;
	int Jx;
	int MatchLine = 1;

	if ( WinNo ) {
    Index = MewSccGetDbLst( DbName, DbPath, 0 );
		Jx = 0;
		while ( Jx < Index ) {
      Put_Line_To_Win( "\x7F" + "D=" + DbName + "\x7F" + "P=" + DbPath,
					++Jx, WinNo, false );
      if ( Path == DbPath ) {
				MatchLine = Jx;
			}
      MewSccGetDbLst( DbName, DbPath, Jx );
		}
		// Free resources
    MewSccGetDbLst( DbName, DbPath, -1 );
	}
	return ( MatchLine );

}  // _SccGetDbLst

void SccVssDb( )
/******************************************************************************
                               Multi-Edit Macro
                               13-Mar-98  01:11

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int ODlg   = Parse_Int( "/DLGHANDLE=", MParm_Str );
	int Menu 	 = Parse_Int( "/DATAHANDLE=", MParm_Str );
	int DataId = Parse_Int( "/DATAID=", MParm_Str );
  int Id     = Parse_Int( "/ID=", MParm_Str );
	int FieldId;
	int CtrlId;

	int OrgWin			= Window_Id;
	int SavRefresh 	= Refresh;
  int Dlg;
  int Result;
	int LstWin;

	str MStr[ 2000 ] = Menu_Item_Str( Menu, DataId, 3 );
	str TStr;

	FieldId = Parse_Int( "/SID=", MStr );			// String position # id
  if ( FieldId == 0 ) {
		FieldId = DataId - 1;
	}
  CtrlId = Menu_Item_Int( Menu, Id, 3 );
  TStr = Menu_Item_Str( Menu, Id, 2 );
  GetDlgItemText( ODlg, CtrlId, TStr, 254 );

  Refresh = false;
	Switch_Window( Window_Count );        // Create scc pkg list window
	Create_Window;
  LstWin      = Window_Id;
  Screen_Num  = 0;
  File_Name   = "!VssDbLst!";
  Window_Attr = _wa_System | _wa_Hidden;

  Result = _SccGetDbLst( Cur_Window, TStr );

	DlgCreate( Dlg );

	Switch_Win_Id( LstWin );
	Goto_Line( Result );                  // Point to current provider
  DlgAddCtrl( Dlg, dlg_ListBox, "\x7F" + "D=/T=0/W=25/IS=1\x7F" + "P=/T=0/W=40",
			dlg_PosOffset + 0, dlg_PosOffset | dlg_Units_3QLines,
      60, 5,
			id_scfg_PkgLst, 0,
      "/INCO=1/WIN=" + str( Cur_Window ) + "/HSCROLL=128" );

  DlgAddCtrl( Dlg, dlg_PushButton, "&Select",
//      1, Y | dlg_Units_3HLines,
      dlg_PosOffset, dlg_PosOffset | dlg_Units | ( 11 * dlg_Units_HLine ),
			10, 0,
			2000, dlgf_DefButton, "/R=1" );

  if ( DlgExecute( Dlg, id_scfg_PkgLst, "SourceSafe Databases", hc_SccConfig,
      "", 0 ) ) {
    TStr = Parse_Str( "\x7F" + "P=", Get_Line( ) );
	}
	DlgKill( Dlg );
	if ( Switch_Win_Id( LstWin ) ) {
		Delete_Window;
	}
	Switch_Win_Id( OrgWin );
	Refresh = SavRefresh;


  CtrlId = Menu_Item_Int( Menu, Id, 3 );
  SetDlgItemText( ODlg, CtrlId, TStr );
  Menu_Set_Str( Menu, Id, 2, TStr );

  Return_Int = false;

}  // SccVssDb

int SccFileOut( str FName, str Project )
/******************************************************************************
															 Multi-Edit Macro
															 14-Aug-97  00:57

	Function: Check if FName is still checked out of Project

	Entry   : str FName     - The work file name
						str Project		- The SCC Project

	Exit    : int
							true				- File is still checked out
							false				- File is not check out

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result;

  Working;
	if ( g_SccProject != vcsAFile ) {
		// Select correct Project
		SccChkLib( Project, FName, -2 );
	}
	if ( ( Result = _SccQueryInfo( FName ) ) != scc_status_Invalid ) {
		Result &= scc_status_CheckedOut;
	}
	else {
		Result = false;
	}
	return ( Result );

}  // SccFileOut
