// $Header: /MeWin32/Src/mewhelp.s 8     3/13/98 9:56a Dan $

macro_file MewHelp;

#include Win32.sh
#include Messages.sh
#include MewLib32.sh

#include MewHelp.sh
#include MeTools.sh
#include Dialog.sh
#include Mew.sh
#include WinExec.sh
#include DbTools.sh
#include Db.sh

#include DdeMew.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif

#define mewMain_Help        "MEW32.HLP"
#define contents_HelpLink   ""

#define _hlpFilesPg					"HLPFILES"
#define _hlpSelectFile			"@HlpSelectFile"

#define _hlp_Desc    				"DS"
#define _hlp_FilePath				"HFP"
#define _hlp_GlobalStr			"GS"

#define hc_HelpManager			"Help Manager"

#define _hlpViewersPg				"HLPVIEWERS"
#define _hlpSelectViewer		"@HlpSelectViewer"

#define _hlp_ViewerExt					"E"
#define _hlp_ViewerCmd					"C"
#define _hlp_ViewerUseDde   		"U"
#define _hlp_ViewerDdeService		"S"
#define _hlp_ViewerDdeTopic 		"T"
#define _hlp_ViewerDdeCmd   		"DC"

#define _hlp_ViewerGlob			"!HV"


void Mew_Main_Help( )
/******************************************************************************
															 Multi-Edit Macro
															 13-Aug-97  17:12

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	MewHelp( "" );

}  // Mew_Main_Help

str Locate_Help_Main( )
/******************************************************************************
															 Multi-Edit Macro
															 24-Jan-96  00:07

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  str HelpFile[ 1024 ] = SearchPath( mewMain_Help, "<ME_PATH>HELP;<ME_PATH>" );

  if ( Svl( HelpFile )  == 0 ) {
		HelpFile = g_HelpPath;
		if ( Svl( HelpFile ) != 0 ) {
    	HelpFile = SearchPath( mewMain_Help, HelpFile );
		}
    if ( Svl( HelpFile ) == 0 ) {
      HelpFile = SearchPath( mewMain_Help, "<%PATH>" );
    }
  }
  return ( HelpFile );

}  // Locate_Help_Main

str Locate_Help_File( str FName )
/******************************************************************************
															 Multi-Edit Macro
															 24-Jan-96  00:06

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  if ( Get_Path( FName ) != "" ) {
    return ( FName );
	}

  str HelpFile[ 1024 ] = Parse_Str( "\x7F" + _hlp_FilePath + "=", g_HelpPath );
	str TStr[ 1024 ];

	int Jx;
	int Jy;

  if ( Get_Extension( FName ) == "" ) {
    FName += ".HLP";
	}
	if ( Svl( HelpFile ) != 0 ) {
		TStr = TranslateCmdLine( HelpFile, "" );
		HelpFile = '';
		Jx = 1;
		while ( Jx = XPos( '=', TStr, Jx ) ) {
			Jy = XPos( ';', TStr, Jx );
			if ( Jy == 0 ) {
				Jy = Svl( TStr );
			}
			HelpFile += Copy( TStr, Jx + 1, Jy - Jx - 1 ) + ';';
			Jx = Jy + 1;
		}
    HelpFile = SearchPath( FName, HelpFile );
	}
  if ( Svl( HelpFile ) == 0 ) {
    HelpFile = SearchPath( FName, "<%PATH>" );
    if ( Svl( HelpFile ) == 0 ) {
      HelpFile = SearchPath( FName, "<ME_PATH>HELP;<ME_PATH>" );
    }
  }
  if ( Svl( HelpFile ) == 0 ) {
    HelpFile = FName;
	}
  return ( HelpFile );

}  // Locate_Help_File

int MewHelpDdeExec( str Viewer, str HelpFile, str HelpParam )
/******************************************************************************
                               Multi-Edit Macro
                               13-Aug-97  12:20

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Result = _exec_Error;
  int Conv;
  int Started;

  str CmdLine = Parse_Str( "\x7F" + _hlp_ViewerCmd + "=", Viewer );
  str App     = Parse_Str( "\x7F" + _hlp_ViewerDdeService + "=", Viewer );
  str Topic   = Parse_Str( "\x7F" + _hlp_ViewerDdeTopic + "=", Viewer );
  str DdeCmd  = Parse_Str( "\x7F" + _hlp_ViewerDdeCmd + "=", Viewer );

  CmdLine = HlpTranslate( CmdLine, HelpFile, HelpParam );
  Topic   = HlpTranslate( Topic, HelpFile, HelpParam );
  DdeCmd  = HlpTranslate( DdeCmd, HelpFile, HelpParam );
  Conv = DdeMewConnect( App, Topic, CmdLine, _ep_Flags_DontWait, Started );
  if ( Conv ) {
    DdeMewExecute( Conv, DdeCmd );
    DdeMewDisconnect( Conv );
    Result = _exec_Success;
  }
  return ( Result );

}  // MewHelpDdeExec

void MewHelp( str help_Str = Parse_Str ('/H=', mparm_str)) trans2
/*

	The main help macro for Multi-Edit for Windows
		Parameters:
			help_str		should be in the format "file^param"
									File can be any Windows help file.  It may or may
									not contain a path.  If a path is not provided,
									the path or paths contained in the global string
									"!HELP_PATH!" will be searched.  File also
 									assumes an extension of .HLP if one is not
 									specified.
									Param can be a character string corresponding to
									a keyword search string contained in the help
 									file, or it is expected to be a numeric value
 									corresponding to a context string contained in
 									the help file.
*/
{
  int T_Int,
      Context_Int = 0,
      Do_Search = Parse_Int( "/SEARCH=", MParm_Str );
  int UseDde;

  str Help_File = Help_Str,
      Help_Param = "",
      Help_Path = "",
      TStr;
	str Viewer = Global_Str( _hlp_ViewerGlob );
  str CmdLine;

	if (help_file == "") {
    help_file = Locate_Help_Main();
		help_param = CONTENTS_HELPLINK; // default to main help screen
	} else if (t_int = xpos("^",help_file,1)) {
    help_file = caps(copy(help_file,1,t_int - 1));
    if ((help_file == "") || (help_file == mewmain_help)) {
      help_file = Locate_Help_Main();
		}
		help_param = copy(help_str,t_int + 1,255);
	} else {
		help_param = help_file;
    help_file = Locate_Help_Main();
	}

	if (!Xpos(".", help_file,1)) {
		help_file = help_file + ".HLP";
	}

  if ( Get_Path( Help_File ) == "" ) {
    help_file = Locate_Help_File( help_file );
  }
	// Set help extension globals
	if ( Svl( Viewer ) == 0 ) {
		HlpSetViewers( );
		Viewer = Global_Str( _hlp_ViewerGlob );
	}
	// Check for a matching help extension
	if ( XPos( "\x7F" + Caps( Get_Extension( Help_File ) ) + "\x7F", Viewer, 1 ) ) {
		TStr = Global_Str( _hlp_ViewerGlob + "." + Get_Extension( Help_File ) );
    UseDde = Parse_Int( "\x7F" + _hlp_ViewerUseDde + "=", TStr );
    if ( UseDde ) {
      T_Int = MewHelpDdeExec( TStr, Help_File, Help_Param );
    }
    else {
      CmdLine = Parse_Str( "\x7F" + _hlp_ViewerCmd + "=", TStr );
      TStr = HlpTranslate( CmdLine, Help_File, Help_Param );
      T_Int = WinExecAndWait( TStr, "", _EP_Flags_DontWait, "", "" );
    }
	}
	else if ( Do_Search ) {
    T_Int = WinHelpStr( Frame_Handle, Help_File, help_PartialKey, "" );
	}
	else if ( !Val( Context_Int, Help_Param ) ) {
    T_Int = WinHelp( Frame_Handle, Help_File, help_Context, Context_Int );
	}
	else {

    int HK = help_Partialkey;

    if ( Help_Param == "" ) {

      HK = help_finder;
      T_Int = WinHelp( Frame_Handle, Help_File, HK, 0);
    }
    else {
      T_Int = WinHelpStr( Frame_Handle, Help_File, HK, Help_Param );
    }
	}
  return ( );

}  // MewHelp

void MEWHELP_CONTEXT ()
{
  MewHelp (Global_str ('!MEWHELP_CONTEXT'));
}
void MEWHELP_SEARCH() {
	RM("mewhelp /SEARCH=1");
}

void Ext_Help( ) trans2
/*
 Invokes extension specific help.  Gets the word at the cursor or
 the text in the currently marked block (if the cursor is in the
 block) and searches in the help file configured under extension
 setup.
*/
{
  str Help_Str[ max_Line_Length ];
	str	Help_File;
  str Help_Search_Str;
  str ext = Get_Extension( File_Name );
	str MacName;

	int Ext_Str_Pos;
	int Jx;

  Rm( "Find_Ext /EXT=." + ext );
  Help_Str = Parse_Str( "\x7F" + "HLP=", Global_Str( Return_Str ) );

	Return_Int = False;
	Help_Str = TranslateCmdline( Help_Str, File_Name );
	if ( Copy( Help_Str, 1, 2 ) == "@>" ) {
		if ( !( Jx = XPos( ";", Help_Str, 1 ) ) ) {
			Jx = Svl( Help_Str ) + 1;
		}
		MacName = Copy( Help_Str, 3, Jx - 3 );
		Help_Str = Copy( Help_Str, Jx + 1, Svl( Help_Str ) - Jx );
		Return_Int = False;
		if ( Svl( MacName ) ) {
			Rm( MacName );
		}
	}
	if ( !return_int ) {
  	help_search_str = get_context( "" );
  	if ( xpos( ";", help_str, 1 ) ) {

    	int TWid 					= Window_Id;
    	int SavRefresh 		= Refresh;
    	int SavInsertMode = Insert_Mode;

    	Refresh = FALSE;
    	Insert_Mode = TRUE;

    	Create_Window;
    	Put_Line( "\x7F" + "T=" + Help_Str );
    	while ( Find_Text( ";", 0, 0 ) ) {
      	Del_Char;
      	Cr;
				if ( !At_Eof ) {
					Text( "\x7F" + "T=" );
				}
    	}
    	Tof;

      if ( global_str( "EH." + ext ) != "" ) {
				find_text( "^| " + make_literal_x( global_str( "EH." + ext ) ) + " |$", 0, _REGEXP );
			}

    	int Dlg;

    	DlgCreate( Dlg );

    	DlgAddCtrl( Dlg, DLG_BitmapStatic, "BT_HL_101",
					3, 2,
					0, 0,
					2010, 0, "" );
    	DlgAddCtrl( Dlg, Dlg_ListBox, "\x7F" + "T=/W=20/IS=1",
					Dlg_PosOffset + Dlg_StanBtnWidth, 1,
					30, 5,
					2100, DLGF_LBIncsearch, "/INCO=2/WIN=" + Str( Cur_Window ) );
    	DlgAddCtrl( Dlg, DLG_PushButton, "OK",
					1, 7,
					Dlg_StanBtnWidth, 0,
          101, DLGF_Defbutton, "/R=1" );
      DlgAddCtrl( Dlg, DLG_PushButton, "&Cancel",
					Dlg_PosOffset + Dlg_StanBtnWidth + 2,
					DLG_PosOffset, Dlg_StanBtnWidth, 0,
					102, 0, "/R=0" );
    	DlgAddCtrl( Dlg, DLG_PushButton, "&Help",
					Dlg_Posoffset + Dlg_StanBtnWidth + 10,
					DLG_PosOffset, Dlg_StanBtnWidth, 0,
					103, 0, "/R=2" );

    	Return_Int = DlgExecute( Dlg, 2100, "Select Help File", "", "" ,0 );
    	DlgKill( Dlg );

    	Help_Str = Get_Line( );

    	Delete_Window;
    	Switch_Win_Id( TWid );
    	Refresh = SavRefresh;
    	Insert_Mode = SavInsertMode;

    	if ( !return_int ) {
      	return ( );
    	}
      set_global_str( "EH." + ext, help_str);
  	}
    MacName = HlpGetFileName( Help_Str );
    if ( Svl( MacName ) ) {
      Help_Str = MacName;
		}
		else if ( xpos( "\x7F" + "T=", help_str, 1 ) ) {
			help_str = parse_str( "\x7F" + "T=", help_str );
		}
  	if ( jx = xpos( "^", help_str, 1 ) ) {
    	help_file = Copy( help_str, 1, jx - 1 );
    	help_search_str = copy( help_str, jx, 255 );
  	}
		else {
    	help_file = help_str;
    	//help_search_str = "";
  	}
		MewHelp( help_file + "^" + help_search_str );
	}
  return ( );

}  // Ext_Help

str Get_Context(str tstr[100]) trans2 {
/*******************************************************************************
															 MULTI-EDIT MACRO

	Macro   : Get_Context
	Function: Return the word under the cursor defined by the passed Regular
						Expresson or the word marked by a column or stream block.  The
						marked word will only be used if the cursor is on the same line
						as the marked word.

							 (C) Copyright 1994 by American Cybernetics, Inc.
***********************************************************************(ldh)***/

	str tstr2[100];
  int org_refresh, org_reg, col, tc;
	int tpb = persistent_blocks;
	persistent_blocks = TRUE;

	/* Set up our context */
	org_refresh = REFRESH;
	REFRESH = FALSE;                       /* No flashing of windows */
	org_reg = Reg_Exp_Stat;
	Reg_Exp_Stat = TRUE;                   /* Regular expression search */

	Mark_Pos;                               /* Save current column position */

//	tstr = Return_Str;                     /* Get Word Definition */
	if(  tstr == ''  ) {
		tstr = '[A-Za-z0-9._]';
	}
	tstr2 = Str_Ins('~', tstr, 2);

	if(  Marking  ) {
		Block_End;
	}
	if(  (Block_Stat > 1) & (Block_Line1 == C_Line) & (Block_Line2 == C_Line)  ) {
		Goto_Col(Block_Col1);
		col = Block_Col2 + 1;
	} else {
		Search_Bwd(tstr, 1);
		if(  Search_Bwd(tstr2, 1) == 0  ) {
			Goto_Col(1);
		}
		Search_Fwd(tstr, 1);
		Mark_Pos;
		if(  Search_Fwd(tstr2, 1) == 0  ) {
			EOL;
		}
		col = C_Col;
		Goto_Mark;
	}

  tc = c_col;

	/* Grab the characters that make up this word */
	Return_Str = '';
	while(  (C_Col < col)  ) {
		Return_Str = Return_Str + Cur_Char;
		right;
	}

	/* Restore original cursor position */
	Goto_Mark;

	REFRESH = org_refresh;
	Reg_Exp_Stat = org_reg;
	persistent_blocks = tpb;
  Set_Highlight(c_line,tc,c_line, col );
	return ( Return_Str );

}  // Get_Context

macro RegExpHelp
{
  if ( Global_Int( "Reg_Exp_Style" ) ) {
    Rm( "MewHelp /H=Regular Expressions, Unix style" );
  }
  else {
    Rm( "MewHelp /H=Regular Expressions, classic style" );
  }
  Return_Int = 0;

}  // RegExpHelp

str HlpGetFileName( str HelpGlobRec )
/******************************************************************************
                               Multi-Edit Macro
                               08-Jan-98  13:49

  Function: Return the help filename contained in a help file global if found

  Entry   : str HelpGlobRec   - The contents of a help file global variable

  Exit    : str               - Help filename

  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( XPos( "\x7F", HelpGlobRec, 1 ) ) {
    HelpGlobRec = Parse_Str( "\x7F" + _hlp_FilePath + "=", HelpGlobRec );
  }
  return ( HelpGlobRec );

}  // HlpGetFileName

void HlpSetGlobals( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 24-Jan-96  00:58

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	int ActiveWin	 = Window_Id;
	int SavRefresh = Refresh;
	int FirstRec 	 = 0;
	int NumRec;
	int CfgWin;

	str Line;
	str GStr;
	str HFile;

	Refresh = False;
  DbGetPage( _ConfigFile, _hlpFilesPg + ".DB", FirstRec, NumRec );
	if ( NumRec ) {
		CfgWin = Cur_Window;
		while ( NumRec-- ) {
			Line = Get_Line_From_Win( FirstRec++, CfgWin );
			GStr = Parse_Str( "\x7F" + _hlp_GlobalStr + "=", Line );
			if ( Svl( GStr ) != 0 ) {
				HFile = Parse_Str( "\x7F" + _hlp_Desc + "=", Line );
				HFile += "\x7F" + _hlp_FilePath + "=" +
						Parse_Str( "\x7F" + _hlp_FilePath + "=", Line );
				Set_Global_Str( GStr, HFile );
			}
		}
	}
	Switch_Win_Id( ActiveWin );
	Refresh = SavRefresh;

}  // HlpSetGlobals

void HlpManageFiles( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 24-Jan-96  00:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  Db( _ConfigFile, _hlpFilesPg + ".DB", _Headers, _hlpFilesPg + ".HDR",
			"Manage Help Files",
			"",
			_hlpSelectFile,
			Parse_Int( "/LO=", MParm_Str ),
			Mparm_Str + "/H=" + hc_HelpManager + "/BMP=/NDF=1/NDH=1/MOVE=1/NOALPHA=1" );

	if ( Global_Int( "@DB_FILE_CHANGED" ) ) {
		HlpSetGlobals( );
	}
}  // HlpManageFiles

void HlpSetViewers( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 06-Nov-96  15:42

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	int ActiveWin	 = Window_Id;
	int SavRefresh = Refresh;
	int FirstRec 	 = 0;
	int NumRec;
	int CfgWin;
	int Jx;

	str Line;
	str ExtStr;
	str Ext;
	str GStr;

	Refresh = false;
  DbGetPage( _configFile, _hlpViewersPg + ".DB", FirstRec, NumRec );
	if ( NumRec ) {
		CfgWin = Cur_Window;
		while ( NumRec-- ) {
			Line = Get_Line_From_Win( FirstRec++, CfgWin );
			ExtStr = Caps( Parse_Str( "\x7F" + _hlp_ViewerExt + "=", Line ) );
			while ( Svl( ExtStr ) != 0 ) {
				Jx = XPos( " ", ExtStr, 1 );
				if ( Jx == 0 ) {
					Jx = Svl( ExtStr ) + 1;
				}
				if ( Jx > 1 ) {
					Ext = Copy( ExtStr, 1, Jx - 1 );
					GStr += "\x7F" + Ext;
          Set_Global_Str( _hlp_ViewerGlob + "." + Ext, Line );
				}
				ExtStr = Str_Del( ExtStr, 1, Jx );
			}
		}
		Set_Global_Str( _hlp_ViewerGlob, GStr + "\x7F" );
	}
	Switch_Win_Id( ActiveWin );
	Refresh = SavRefresh;

}  // HlpSetViewers

void HlpViewerSetup( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 06-Nov-96  15:42

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  Db( _ConfigFile, _hlpViewersPg + ".DB", _Headers, _hlpViewersPg + ".HDR",
			"Help Viewers Setup",
			"",
			_hlpSelectViewer,
			Parse_Int( "/LO=", MParm_Str ),
			MParm_Str + "/H=" + hc_HelpManager + "/BMP=/NDF=1/NDH=1/MOVE=1/NOALPHA=1" );

	if ( Global_Int( "@DB_FILE_CHANGED" ) ) {
		HlpSetViewers( );
	}
}  // HlpViewerSetup

str HlpTranslate( str CmdLine, str HlpFile, str HlpOpts ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 06-Nov-96  15:42

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	if ( XPos( "<", CmdLine, 1 ) ) {

		int Jx;
		int Jy;
		int Jx2;

		str Alias;
    str TStr[ MAX_LINE_LENGTH ];

	#ifdef _Debug_
		DebugLog( 1, "HlpTranslate-Before", "F=%s O=%s| %s", HlpFile, HlpOpts, CmdLine );
	#endif
    Jx = 1;
    while ( Jx = XPos( "<", CmdLine, Jx ) ) {
      if ( ( Jy = XPos( ">", CmdLine, Jx ) ) == 0 ) {
        break;
      }
			if ( Jx2 = XPos( "<", CmdLine, Jx + 1 ) ) {
				// Check for input redirection
				if ( Jx2 < Jy ) {
					++Jx;
					continue;
				}
			}
      Jy = Jy - Jx - 1;
			Alias = Copy( CmdLine, Jx + 1, Jy );
      switch ( Caps( Alias ) ) {
        case "HFILE" :
          TStr = Truncate_Extension( HlpFile );
          break;

        case "HEXT" :
          TStr = Get_Extension( HlpFile );
          break;

				case "HNAME" :
					TStr = Truncate_Path( Truncate_Extension( HlpFile ) );
					break;

				case "HPATH" :
					TStr = Get_Path( HlpFile );
					break;

				case "HOPTS" :
					TStr = HlpOpts;
					break;

        default:
          Jx += Jy + 2;
          Jy = 0;
      }
      if ( Jy ) {
        Cmdline = Str_Del( CmdLine, Jx, Jy + 2 );
        if ( Svl( TStr ) ) {
          CmdLine = Str_Ins( TStr, CmdLine, Jx );
        }
      }
    }
	#ifdef _Debug_
		DebugLog( 1, "HlpTranslate-After ", "F=%s O=%s| %s", HlpFile, HlpOpts, CmdLine );
	#endif
	}
  return ( Cmdline );

}  // HlpTranslate
