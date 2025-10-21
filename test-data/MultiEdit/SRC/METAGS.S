macro_file MeTags;
/******************************************************************************
														 Multi-Edit Macro File
															 16-Sep-97  23:24

	Function: `description`
	Author  :

	$Header: /MeWin32/Src/METAGS.S 23    3/27/98 5:31p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#ifdef _Mew32_
  #include Win32.sh
  #include Messages.sh
  #include MewLib32.sh
#else
  #include Windows.sh
  #include MewLib.sh
  #include Mew_Btn.sh
#endif

#include MeTags.sh
#include Mew.sh
#include MewList2.sh
#include Mew_Dlgs.sh
#include Dialog.sh
#include MewHelp.sh
#include MeTools.sh
#include StdDlgs.sh
#include Language.sh
#include DbTools.sh
#include Window.sh

#include FPrompt.sh
#include Exit.sh


#ifdef _Debug_
  #include MsgLog.sh
#endif

#define VIEW_WIN_CTRL 		1003
#define FILE_LIST_CTRL 		1001
#define TAG_LIST_CTRL 		1002
#define ABORT_CTRL 				1005
#define	LOAD_CTRL 				101
#define	GO_CTRL 					101
#define DONE_CTRL 				102
#define HELP_CTRL 				103
#define TAG_CTRL 					104
#define DELETE_CTRL 			105
#define VIEW_CTRL 				106
#define UPDATE_CTRL 			107
#define TAG_LIST_WIDTH 		62
#define VIEW_BORDER_CTRL 	1103
#define ID_TAGPATH				1104

#define TAGBROWSE_HELPLINK "BROWSE CURRENT FILE"
#define TAGPROMPT_HELPLINK "PROMPT FOR TAG"
#define METAGS_HELPLINK 	 "MULTI-TAGS"
#define TAGLIST_HELPLINK 	 "LIST TAGS"
#define TAGWILD_HELPLINK 	 "WILDCARD TAG SCAN"
#define TAGCONFIG_HELPLINK "TAGS, CONFIGURE"
#define TAGFIND_HELPLINK 	 "FIND TAG UNDER CURSOR"

/*-----------------09-18-91 03:28pm-----------------
 MULTI-TAGS
 Multiple language tagging.

 01-12-94 01:52pm [scm]
			Fixed wild-card tag scanning problem with navigating file/dir boxes
			and processing the correct files from the mask.  It should be noted
			that the DATA_IN type 20 field requires the /SDD and /MSK args to point
			to the correct fields, if used. They werent in this case.

 05-27-93 11:24am
			Fixed some addition C parsing problems.

 04-13-93 02:45am
			Revamped the C/C++ parsing.
			Added int,str,real,void function types to CMAC.
			Fixed bug with Next Tag.

 12-14-92 02:18pm DKF
			Added 'EVOLVE' as an XBASE type for Multi-Edit 6.xx specific Evolve

 12-01-92 10:22am TMJ
			Fixed several bugs.  Added tag prompt.

 08-31-92 10:45am DPC
			Separated structure type and name tags. Fixed bug in match routine
			that skipped the first character after a closing comment. Fixed a
			bug with subdirectory searches created in previous fix.  Fixed problems
			with '\' line continuation character used within a comment.

 07-17-92 08:42am DPC
			Made possible to parse multiple definitions using ',' separator and
			to parse int declarations using only 'signed' or 'unsigned'.  Fixed
			various little bugs.  Modified #define to accomodate \ line terminator.
			Modified to capture arrays of structures and typeless structures.

 07-15-92 08:11am DPC
			Fixed bug in db, dw and dd that was introduced by yesterdays fixes.

 07-14-92 02:47pm DPC
			Fixed problems created when transferring code from old version without
			checking what changed were made in new version.  Fixed problem with
			re-scanning of files in subdirectories.  Fixed problem with match_else
			routine with regard to #if defined() types.  Fixed problem with Borland
				extrn "C" {
			causing the borland windows.h file not to be scanned.

			All lines added or modified by BPC have //DPC comments.  Not all
			deleted lines are indicated.

 07-14-92 09:42am DPC
			Modified to handle equ, db, dw, dd for assembly code.  Also modified
			assembly to include tag type and have tags in same fields as C code.
			Modified to handle global variables, procedures returning procedure
			pointers, and typedefs of arrays, and procedures in C code.

 02-28-92 06:57pm
			Fixed 2 small bugs with Browse.

 11-03-91 04:21pm
			Added "BROWSE" box feature to "Find tag" and "Tag List".

 10-15-91 11:38am
			Modifed XBASE support to handle PROC and FUNC abbreviations
			Added Cross-Directoried tagging.

 09-23-91 04:40pm
			Added XBASE, PAL and ASM.

 09-20-91 03:31pm
			Added configuration dialog box.


 09-20-91 11:14am
			Added ability to define different tag files
			depending on the language being used.

 09-19-91 12:32pm
			Added ability to Delete single tags, or whole
			files from the tag database via the List
			dialog box.


 GLOBAL VARS:

global_str('TAG_F_' + language )
	This lets you assign tag files based on the
	language you are using.
	For example: set_global_str('TAG_F_C', 'C.TAG' );

		global_str('METAGS_FILE_NAME')
				This lets you change the default tag file name
				(METAGS.TAG).
 --------------------------------------------------*/


#define tg_Start_File 	"ÄÄ´ "
#define tg_End_File 		" Ã"
#define metags_Version 	"1.1a"

#define tag_Delimits word_delimits + "³´µ¶·¸¹º»¼½¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖ×ØÙÚÛÜÝÞß.->="
//#define tag_language caps( parse_str( '|127LS=', global_str( '.' + get_extension(file_name))))
#define tag_Format_Line "                                                         "


void Tag_Save_TagFiles( )
/******************************************************************************
															 Multi-Edit Macro
															 19-Feb-97  14:46

	Function: Save all changed system file so that tag files are saved.
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int TWindow_Id = Window_Id;
	int TRefresh	 = Refresh;

	Refresh = false;
	do {
		if ( Window_Attr & _wa_System ) {
			if ( File_Changed && ( Caps( File_Name ) != "?NO-FILE?" ) ) {
				RM( "MeUtil1^SaveFile /NP=1/NM=1/NCO=1" );
			}
		}
		Switch_Window( Cur_Window + 1 );
	} while ( Window_Id != TWindow_Id );
	Refresh = TRefresh;

}  // Tag_Save_Tagfiles

str Tag_Get_Language( str FName )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:08

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Language;
	str LangRec[ max_Line_Length ] = FName;

	LangGetRecord( Language, LangRec );
	return ( Language );

}  // Tag_Get_Language

int Tag_File_Locked( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:08

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Ret_Val = 0;
	int Dlg;

	DlgCreate( Dlg );
  DlgAddCtrl( Dlg, dlg_Icon,str(IDI_HAND), 1,1, 0,0, 1100, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static,"The tag file " + truncate_path(file_name) + " is locked.", 8,2, 0,0, 1000, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static,"You cannot add/update tags in",
											8,DLG_PosOffset + 2, 0,0, 1001, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static,"this file unless you unlock it.",
											DLG_PosOffset,DLG_PosOffset + 1, 0,0, 1002, 0, "" );

  DlgAddCtrl( Dlg, dlg_Icon,str(IDI_QUESTION), 1,DLG_POSOFFSET + 2, 0,0, 1101, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static,"Do you want to unlock this tag file?",
											8,DLG_PosOffset + 1, 0,0, 1003, 0, "" );
	DlgAddCtrl( Dlg, dlg_Pushbutton,"&Yes", 1,DLG_POSOFFSET + 2, 8,0, 100, DLGF_DefButton, "/R=1" );
	DlgAddCtrl( Dlg, dlg_Pushbutton,"&Ignore", DLG_PosOffset + 10,DLG_POSOFFSET, 8,0, 101, 0, "/R=3" );
	DlgAddCtrl( Dlg, dlg_PushButton,"Cancel", DLG_PosOffset + 10,DLG_POSOFFSET, 8,0, 102, 0, "/R=0" );
	DlgAddCtrl( Dlg, dlg_PushButton,"&Help", DLG_PosOffset + 13,DLG_POSOFFSET, 8,0, 103, 0, "/R=2" );

	Ret_Val = DlgExecute( Dlg, 100, "Warning!", "", "", DLG_ScreenCenter );

	DlgKill( Dlg );
	if ( Ret_Val == 1 ) {
		Cur_File_Attr &= 0xFE;
		Read_Only = false;
	}
	return ( Ret_Val );

}  // Tag_File_Locked

macro Tag_Find_File trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:26

	Function: Locates and/or load the correct tag file for the current file

	Entry   : /C=1			-	Create new tag file and file specifier if old one not
 												found.
  					/F=1			- Move cursor to file specifier for current file
            /TF=str		- Overide the tag filename to use
            /FN=str 	- Overide the current window filename to use
            /DT=int 	- Date/time to use.

	Exit    : return_int
							1					- Successful
							0					- Failed

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str	Tag_File_Name[ 128 ] = Parse_Str( "/TF=", mparm_str );
	str Fn[ 128 ] 		 		 	 = Parse_Str( "/FN=", mparm_str );
	str	Fp[ 80 ];
	str	LS[ 80 ];
	str LangRec[ max_Line_Length ];
	str	STime[ 2 ];

	int F = Parse_Int( "/F=", MParm_Str );
	int C = Parse_Int( "/C=", MParm_Str );
	int Lft, J1, J2, J3, Jx;

	Rm( "Tag_Init" );

	if ( Svl( Fn ) == 0 ) {
		Fn = File_Name;
	}
	LangRec = Fn;
	LangGetRecord( LS, LangRec );
	if ( ( Tag_File_Name == "" ) && ( Caps( truncate_path( file_name ) ) == "OBJTREE.TMP" ) ) {
		Tag_File_Name = Parse_Str( "/TF=", Global_Str( "@OBJ_TREE_PARMS@" ) );
	}
	if ( Svl( Tag_File_Name ) == 0 ) {
		// Check global for file name
	 	Tag_File_Name = Global_Str( _tag_FName_Glob + Ls );
		if ( Svl( Tag_File_Name ) == 0 ) {
			// Get file name out of language record
			Tag_File_Name = Parse_Str( "\x7F" + _db_lang_TagFile + "=", LangRec );
      Tag_File_Name = TranslateCmdLine( Tag_File_Name, Fn );
			Set_Global_Str( _tag_FName_Glob + Ls, Tag_File_Name );
			if ( Svl( Tag_File_Name ) == 0 ) {
				// Use default file name
				Tag_File_Name = g_Tag_Tagfile;
				if ( Svl( Tag_File_Name ) == 0 ) {
					Tag_File_Name = "METAGS.TAG";
				}
			}
		}
	}
	Return_Int = true;
//	Tag_File_Name = FExpand( Tag_File_Name );
  Tag_File_Name = FExpand( TranslateCmdLine( Tag_File_Name, Fn ) );
	if ( !switch_file( tag_file_name ) ) {
		set_global_int( "~OBJ_TREE_BUILD", 1 );
		switch_window( window_count );
		create_window;
		Window_Attr = _wa_System | _wa_Hidden;
		load_file( tag_file_name );
		if ( error_level != 0 ) {
			file_name = tag_file_name;
		}
		error_level = 0;
		return_int = TRUE;
	}

	if ( read_only ) {
		if ( Tag_File_Locked( ) == 0 ) {
			return_int = 0;
			goto exit;
		}
		return_int = 1;
	}

	format_line = tag_format_line;
	return_str = truncate_path( Fn );
	fp = fexpand( get_path( fn ) );

	if ( f || c ) {
		tof;
		while ( TRUE ) {
			if ( find_text( "^" + TG_START_FILE + return_str + " ", 0, _REGEXP ) ) {
				ls = parse_str( "\xFE" + "PATH=", get_line( ) );
				if ( svl( ls ) && ( caps( ls ) != caps( fp ) ) ) {
					eol;
					continue;
				}
				if ( c ) {
					block_begin;
					down;
					if ( find_text( "^" + TG_START_FILE, 0, _REGEXP ) ) {
						up;
					}
					else {
						eof;
					}
					block_end;
					delete_block;
				}
				return_int = TRUE;
			}
			else {
				return_int = FALSE;
			}
			break;
		}
	}
	if ( c ) {
		eof;
		if ( c_col > 1 ) {
			goto_col( 1 );
			forward_till_not( " " );
			if ( cur_char != "\xFE" ) {
				down;
				goto_col( 1 );
			}
		}
		if ( c_line > 1 ) {
			put_line("                                                            \xFE");
			down;
		}
		lft = parse_int( "/DT=", mparm_str );
		if ( lft == 0 ) {
			lft = GetFileTime( fn );
		}
		fn = return_str;
		if ( lft != 0 ) {
			jx = lft & 0xFFFF;
			j1 = jx >> 11;
			j2 = ( Jx >> 5 ) & 0x3F;
			return_str = make_time_str( j1, j2, 0 );
			j3 = 6;
			// this code supports all Windows time formats
			GetProfileString( "intl", "sTime", ":", stime, 2 );
			if ( xpos( stime, return_str, 1 ) == 2 ) {
				j3 = 5;
			}
			return_str = str_del( return_str, j3, 3 );

			jx = lft >> 16;
			j1 = ( jx >> 9 ) + 1980;
			j2 = ( jx >> 5 ) & 0x0F;
			j3 = ( jx & 31 );
			return_str = make_date_str( j1, j2, j3 ) + " " + return_str;
		}
		else {
			return_str = str_del( time, 6, 3 );
			GetProfileString( "intl", "sTime", ":", stime, 2 );
			if ( xpos( stime, return_str, 1 ) == 2 ) {
				return_str = str_del( time, 5, 3 );
			}
			return_str = date + " " + return_str;
		}
		pad_str( fn, 13, " " );

		if ( parse_int( "/SP=", g_tag_config )  ) {
			tag_file_name = "\xFE" + "PATH=" + fp;
		}
		else {
			tag_file_name = "";
		}
		put_line( TG_START_FILE + fn + TG_END_FILE + "ÄÄÄÄ" + TG_START_FILE +
				return_str + TG_END_FILE + "ÄÄÄÄÄÄÄ\xFE" + "DT=" + str( lft ) +
				tag_file_name );
		down;
		return_int = TRUE;
	}
	window_attr = 0x81;

exit:

}  // Tag_Find_File

int Tag_Browse_Init( int Src_Win, int Work_Win ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:02

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	Working;
	Switch_Win_Id( Src_Win );
	Rm( "Tag_Find_File /F=1" );
	Working;
	if ( !Return_Int ) {
		Switch_Win_Id( Src_Win );
		RM( "Tag_Update" );
		Working;
		RM( "Tag_Find_File /F=1" );
		if ( !Return_Int ) {
			RM( "MessageBox /B=2/T=ERROR/M=Unable to find or build tag table." );
			return ( 0 );
		}
	}
	Block_Begin;
	Eol;
	if ( !Find_Text( "^" + tg_Start_File, 0, _regExp ) ) {
		Eof;
	}
	else {
		Up;
	}
	Block_End;

	int Tag_Win = Cur_Window;

	Switch_Win_Id( Work_Win );
	Window_Copy( Tag_Win );
	Block_Off;
	Down;
	return ( Tag_Win );

}  // Tag_Browse_Init

void Tag_Push_Backtrk( str Tag_Language, str Backtrack_Data )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:07

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  Return_Str = Backtrack_Data;
  RM( "History_List /NOCHECK=1/M=1/HISTORY=!MT_" + Tag_Language );

}  // Tag_Push_Backtrk

void Tag_Store_Find( str Tag_Language, str Tag_Str, str Backtrack_Data )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:07

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  Set_Global_Str( "Last_Tag_Find", Tag_Str );
  Tag_Push_Backtrk( Tag_Language, Backtrack_Data );

}  // tag_store_find

str Tag_Init_Backtrk( )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:01

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int T_Line, T_Col, T_Row, T_Offset,
      X_Line, X_Col, X_Row, X_Offset;

	// "borrow" a random access mark
  Get_Mark_Record( 1, 2, T_Line, T_Col, T_Row, T_Offset );
  Set_Mark( 1 );
  Get_Mark_Record( 1, 2, X_Line, X_Col, X_Row, X_Offset );
  Set_Mark_Record( 1, 2, T_Line, T_Col, T_Row, T_Offset );

  return ( "\x7F" + "FN=" + File_Name +
			"\x7F" + "LINE=" + Str( X_Line ) +
      "\x7F" + "COL=" + Str( X_Col ) +
      "\x7F" + "ROW=" + Str( X_Row ) +
      "\x7F" + "OFFSET=" + Str( X_Offset ) );

}  // Tag_Init_Backtrk

void Tag_Backtrack( )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:08

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str Tag_Language = Tag_Get_Language( File_Name );
	str FName;

  int Index = Parse_Int( "/#=", Global_Str( "!MT_" + Tag_Language ) );
  int T_Line, T_Col, T_Row, T_Offset;
	int trefresh = Refresh;

  str Backtrack_Data = Global_Str( "!MT_" + Tag_Language + str( Index ) );

//  make_message("[" + backtrack_data + "]");
  if ( ( index > 0 ) && svl( backtrack_data ) ) {
		refresh = FALSE;
		// remove previous tag from history list
    rm( "History_List /M=2/HISTORY=!MT_" + tag_language );

    fname = return_str = parse_str( "\x7F" + "FN=", backtrack_data );
    if ( Switch_File( Return_Str ) ) {
      Rm( "Select_Window" );
		}
		else {
      Rm( "LdFiles /NC=1/CW=1" );
    }
    if ( caps( file_name ) != caps( fname ) ) {
      rm( "MessageBox /B=1/T=Tag Backtrack/M=Can't find the file " + fname );
    }
		else {
			// "borrow" a random access mark move to
    	get_mark_record( 1, 2, t_line, t_col, t_row, t_offset );
    	set_mark_record( 1, 2,
      		parse_int( "\x7F" + "LINE=", backtrack_data ),
      		parse_int( "\x7F" + "COL=", backtrack_data ),
      		parse_int( "\x7F" + "ROW=", backtrack_data ),
      		parse_int( "\x7F" + "OFFSET=", backtrack_data ) );
    	get_mark( 1 );
    	set_mark_record( 1, 2, t_line, t_col, t_row, t_offset );
    	redraw;
		}
		refresh = trefresh;
  }
	else if ( svl( tag_language ) ) {
    rm( "MessageBox /B=1/T=Tag Backtrack/M=No previous tag found for the " +
				tag_language + " language." );
  }
	else {
    rm( "MessageBox /B=1/T=Tag Backtrack/M=No previous tag found for this file." );
  }
}  // tag_backtrack

macro Tag_Browse_File trans2
/******************************************************************************
															 Multi-Edit Macro
															 09-Jan-97  20:36

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	int	Src_Win = Window_Id;
	int Tag_Win;
	int Work_Win = 0;
	int SavRefresh = Refresh;

  str Fn[ 80 ] = File_Name;
  str Backtrack_Data = Tag_Init_Backtrk( );
  str Tag_Language = Tag_Get_Language( File_Name );

  g_Was_Maximized = IsZoomed( Window_Handle );

	Refresh = false;

	Switch_Window( Window_Count );
	Create_Window;
	Format_Line = Tag_Format_Line;
	Work_Win = Window_Id;

	if ( Tag_Win = Tag_Browse_Init( Src_Win, Work_Win ) ) {

		int Dlg;
		int Scan_Ctrl = 110;

		DlgCreate( Dlg );

		DlgAddCtrl( Dlg, dlg_BitmapStatic, "BT_TAGS_100",
				5, dlg_Units + 4 ,
				0, 0,
				1100, 0, "" );

		DlgAddCtrl( Dlg, dlg_ListBox, "\x7F" + "NAME=/W=40" + "\x7F" + "TAG=/W=30",
				17, 1,
				tag_List_Width, 11,
				tag_List_Ctrl, 0, "/INCO=1/WIN=" + Str( Cur_Window ) + "/HSCROLL=255" );

		DlgAddCtrl( Dlg, dlg_PushButton, "Re-&scan file",
				1, 3,
				14, 0,
				scan_Ctrl, 0,
				"/M=Tag_Brws_Rescan /DLG=" + Str( Dlg ) + "/SWID=" + Str( Src_Win ) );

		DlgAddCtrl( Dlg, dlg_PushButton, "&Go",
				1, dlg_Units + 140,
				14, 0,
				go_ctrl, dlgf_DefButton, "/R=1" );

		DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
				dlg_PosOffset + 17, dlg_PosOffset,
				14, 0,
				done_ctrl, 0, "/R=0" );

		DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
				dLg_PosOffset + 46, dlg_PosOffset,
				14, 0,
				help_ctrl, 0, "/R=2" );

		if ( DlgExecute( Dlg, tag_List_Ctrl, "Browsing: " + Truncate_Path( Fn ),
				tagBrowse_HelpLink, "/HOOK=Tag_Brws_Proc", 0 ) ) {

			Switch_Win_Id( Work_Win );
      Tag_Push_Backtrk( Tag_Language, Backtrack_Data );
      Rm( "Tag_Goto /SAVEZOOM=1/EB=0/OW=" + Str( Src_Win ) );
      RedrawWindow( Frame_Handle, 0, 0, rdw_Invalidate | rdw_AllChildren );
			Switch_Win_Id( Work_Win );
		}
		DlgKill( Dlg );
	}
	Switch_Window( Tag_Win );
	Block_Off;


Exit:
	if ( Switch_Win_Id( Work_Win ) ) {
		Delete_Window;
	}
	Switch_Win_Id( Src_Win );
  Rm( "Select_Window" );
	Refresh = SavRefresh;

}  // Tag_Browse_File

int Tag_Brws_Proc(
		int &RetVal,
		int Window,
		int	Message,
		int	WParam,
		int	LParam,
		str Parms
		)
/******************************************************************************
															 Multi-Edit Macro
															 09-Jan-97  20:44

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	switch ( Message ) {

		case wm_Command :
      switch ( WParam & 0xffff ) {

				case dlg_WCmd_Init :
					// this message is similar to WM_INITDIALOG

					str MStr[ 16 ] = "TAG_LIST_XLATE";

					SendDlgItemMessageStr( Window, tag_List_Ctrl, wm_ML2_SetMacroProc, 0,
							MStr );
					break;
			}
			break;
	}
	return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

}  // Tag_Brws_Proc

void Tag_Brws_Rescan( )
/******************************************************************************
															 Multi-Edit Macro
															 09-Jan-97  20:38

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	int	Active_Window = Window_Id;
	int Main_Dlg 			= Parse_Int( "/DLG=", MParm_Str );
	int	Src_Win 	 		= Parse_Int( "/SWID=", MParm_Str );
	int H_Main_Dlg;
	int	H_Tag_List;
	int	Tag_List_Win;
	int Tag_List_Win_Id;

	struct DlgCtrl Ctrl;

	str LS[ max_Line_Length ] = Menu_Item_Str( Main_Dlg, 1, 3 );

	Switch_Win_Id( Src_Win );

	RM( "Tag_Update /R=1" );

	Str_To_Struct( Ctrl, LS );
	H_Main_Dlg 	 = Ctrl.WHandle;
	H_Tag_List 	 = GetDlgItem( H_Main_Dlg, Tag_List_Ctrl );
	Tag_List_Win = SendDlgItemMessage( H_Main_Dlg, Tag_List_Ctrl,
							 	 		wm_ML2_GetListBuf, 0 ,0 );
	Switch_Window( Tag_List_Win );
	Tag_List_Win_Id = Window_Id;
	Erase_Window;

	if ( Tag_Browse_Init( Src_Win, Window_Id ) ) {
		// reset the display of the tag list
		Switch_Win_Id( Tag_List_Win_Id );
		Eof;
		if ( C_Col == 1 ) {
			Up;
		}
		SendDlgItemMessage( H_Main_Dlg, Tag_List_Ctrl, wm_ML2_SetListBuf,
				Cur_Window, 0 );
		ListSetCount( H_Tag_List, C_Line );
		RedrawWindow( H_Tag_List, 0, 0, rdw_Invalidate );
		Goto_Line( 2 );
		Goto_Col( 1 );
		SendMessage( H_Tag_List, lb_SetCursel, 1, 0 );
		SetFocus( GetDlgItem( H_Main_Dlg, go_Ctrl ) );
		SetFocus( H_Tag_List );
	}
	Switch_Win_Id( Active_Window );
	Return_Int = 0;

}  // Tag_Brws_Rescan

macro Tag_Locate
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:28

	Function: Grabs the word under the cursor and attempts to locate it in the
						tag file.

	Entry   : /MAN=1   			-	Prompt for tag text
  					/NEXT=1  			- Do not go to the top of the tag file, instead find
													  the next occurence of the last tag locate.
            /FO=1					- Just locate the spot in the tag file, do NOT
 														locate source
            /TF=filename	- The tag filename to use (do not auto determine)
						/PASS=str			- Use str as the tag to find instead of using word
 														under the cursor

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str       tag_id = parse_str("/TAGID=",mparm_str),
            tag_language = tag_get_language( file_name ),
            backtrack_data;

	int				src_win = window_id,
						tag_win,
            force_tag_id = (tag_id != ""),
						next_tag = parse_int("/NEXT=", mparm_str);
	int SavRefresh = Refresh;

  g_was_maximized = IsZoomed(window_Handle);

  backtrack_data = tag_init_backtrk();

Again:
	Refresh = false;
		// If we are doing a NEXT tag then do not start from the top,
		// and use the last tag instead of the current word
  if ( !Next_Tag && !Force_Tag_Id ) {
		if ( Parse_Int( "/MAN=", MParm_Str ) ) {
			Return_Str = "";
			Rm( "UserIn^QueryBox /P=Enter Tag:/W=32/ML=80/T=Multi-Tags/H=" +
					tagPrompt_HelpLink );
			if ( Return_Int <= 0 ) {
				goto Exit;
			}
		}
		else {
   		Return_Str = Parse_Str( "/PASS=", MParm_Str );
   		if ( Return_Str == "" ) {
				Rm( "Tag_Parse_Text" );
			}
		}
		Tag_Id = Return_Str;
		if ( tag_id == "" ) {
			Make_Message( "No valid tag." );
			Switch_Win_Id( Src_Win );
			goto Exit;
		}
	}

	Rm( "Tag_Find_File /TF=" + Parse_Str( "/TF=", MParm_Str ) );
	if ( !Return_Int ) {
			Make_Message( "No tag file found." );
			Switch_Win_Id( Src_Win );
			goto Exit;
	}

  if (!next_tag) {
		tof;
	}
	else {
		tag_id = global_str( "LAST_TAG_FIND" );
		eol;
	}
	ignore_case = TRUE;
	reg_exp_stat = TRUE;
	if ( Find_Text( "^" + Tag_Id + "[ \t]", 0, _RegExp ) ) {
    if ( !Next_Tag ) {
      mark_pos;
			// check for multiple occurances of the same tag
      eol;
      if ( Find_Text( "^" + Tag_Id + "[ \t]", 0, _RegExp ) ) {
				// There are multiple tags, begin creating a list dialog box
        goto_mark;
        str tag_data;
        int t_tag_window = window_id,
            tag_count = 0;
        switch_window(window_count);
        create_window;
        int list_window = cur_window,
            accept_flag = 1,
            t_line;
        window_attr = 0x81;
        switch_win_id(t_tag_window);
        while ( Find_Text( "^" + Tag_Id + "[ \t]", 0, _RegExp ) ) {
          mark_pos;
          t_line = c_line;
          if ( search_bwd( '%' + tg_Start_File, 0 ) ) {
            Forward_Till_Not( tg_Start_File );
            Put_Line_To_Win( "FILE=" + Parse_Str( "þPATH=", Get_Line ) +
								Shorten_Str( Get_Word( 'Ã' ) ) + "LINE=" + Str( T_Line ),
								++Tag_Count, List_Window, 0 );
            goto_mark;
          } else {
            goto_mark;
          }
          eol;
        }
        switch_window(list_window);
        tof;
        if (!at_eof) {
					// OK, we now have a list of tags
          int dlg;
          DlgCreate(dlg);
          DlgAddCtrl(dlg,Dlg_ListBox,"FILE=/W=100", 1, 1, 80, 11,
                     tag_list_ctrl,0,'/WIN='+str(cur_window));
          DlgAddCtrl( dlg, DLG_PushButton, "&Go", 1, dlg_units + 140, 14, 0, go_ctrl, Dlgf_DefButton, "/R=1");
          DlgAddCtrl( dlg, DLG_PushButton, "Cancel", DLG_PosOffset + 17, DLG_PosOffset, 14, 0, done_ctrl, 0, "/R=0");
          DlgAddCtrl( dlg, DLG_PushButton, "&Help", Dlg_PosOffset + 46, DLG_PosOffset, 14, 0, help_ctrl, 0, "/R=2");


          if (DlgExecute( dlg, tag_list_ctrl, "Select Desired Instance of: " + tag_id, "", "", 0)) {
            accept_flag = true;
            int t_line = parse_int("LINE=",get_line);
            switch_win_id(t_tag_window);
            goto_line(t_line);
            switch_window(list_window);
          } else {
            accept_flag = 0;
          }
        }
        delete_window;
        switch_win_id(t_tag_window);
        if (!accept_flag) {
          switch_win_id(src_win);
          goto EXIT;
        }
      } else {
        goto_mark;
      }

    }

    Tag_Store_Find( Tag_Language, Tag_Id, Backtrack_Data );

		Return_Int = 1;
		if ( !parse_int("/FO=", mparm_str )) {
/*
make_message("tag_locate " + str(g_was_maximized) + " " + file_name);
read_key;
*/
      Rm( "Tag_Goto /SAVEZOOM=1/OW=" + Str( Src_Win ) );
      if ( Return_Int == 2  ) {
        Next_Tag = true;
        goto Again;
			}
      Rm( "Select_Window" );
      RedrawWindow( Frame_Handle, 0, 0, rdw_Invalidate | rdw_AllChildren );
		}
  }
  else {
    Make_Message( "No tag found." );
    Switch_Win_Id( Src_Win );
    Return_Int = 0;
	}

Exit:
	Refresh = SavRefresh;

}  // Tag_Locate

macro Tag_Parse_Text
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Ls[ 40 ] = Tag_Get_Language( File_Name );

	Mark_Pos;
	while ( true ) {
		Return_Str = "";
		Right;
		while ( ( C_Col > 1 ) && XPos( Cur_Char, tag_Delimits, 1 ) ) {
			Left;
		}
		while ( ( C_Col > 1 ) && !XPos( Cur_Char, tag_Delimits, 1 ) ) {
			Left;
		}
		/*
		if(( ls == "C") || (ls == "C++") ) {
			if( cur_char == "." ) {
				left;
				while( (c_col > 1) && !xpos(cur_char, tag_delimits,1) )
					left;
				if( xpos(cur_char, tag_delimits,1 ))
					right;
				return_str = shorten_str(get_word( tag_delimits )) + ".";
			}
		}
		*/
		if ( XPos( Cur_Char, tag_Delimits, 1 ) ) {
			Right;
		}
		Return_Str += Shorten_Str( Get_Word( tag_Delimits ) );
		if ( Return_Str == "" ) {
			Word_Right;
			if ( !At_Eol ) {
				Return_Str = Shorten_Str( Get_Word( tag_Delimits ) );
			}
		}
		if ( ( Ls == "C" ) || ( Ls == "C++" ) ) {
			if ( XPos( " " + Return_Str + " ",
					" class struct union int void typedef ", 1 ) ) {
				Word_Right;
				while ( At_Eol && !At_Eof ) {
					Word_Right;
				}
				continue;
			}
		}
		break;
	}
	Goto_Mark;

}  // Tag_Parse_Text

macro Tag_Goto
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Eb             = Parse_Int( "/EB=", g_Tag_Config );
	int Vw 						 = Parse_Int( "/VW=", MParm_Str );
	int Create_Overide = Parse_Int( "/CR=", MParm_Str );
  int NoSWin         = Parse_Int( "/NSW=", MParm_Str );
	int TWin 					 = Parse_Int( "/OW=", MParm_Str );
	int NoWinSort			 = Parse_Int( "/NWS=", MParm_Str );
	int Jx;
	int SavRefresh = Refresh;

  int Old_Win = 0,
      Result = 0,
      T_Win_Id = window_id,
      Use_Path = false,
      Create_Flag = 0,
      Save_Zoom_State = Parse_Int( "/SAVEZOOM=", MParm_Str ) &&
                        Global_Int( "@Maximize_Windows" );
	str Ls[ 80 ];
	str Fn[ 80 ];
	str Tag_Id[ 80 ];
	str	Tag_Str;
	str	TStr;
	str	SStr;

	Working;
	Mark_Pos;
	if ( XPos( "/EB=", MParm_Str, 1 ) ) {
		Eb = Parse_Int( "/EB=", MParm_Str );
	}
  if ( Find_Text( "^" + tg_Start_File, 0, _regExp | _backward ) ) {
    Forward_Till_Not( tg_Start_File );
    Fn = Shorten_Str( Get_Word( 'Ã' ) );
    Fn = Parse_Str( "\xFE" + "PATH=", Get_Line( ) ) + Fn;
		if ( Get_Path( Fn ) != "" ) {
      Use_Path = true;
		}
	}
	Goto_Mark;
	First_Word;
  Tag_Id = Get_Word( " \t\xFF" );

  Goto_Col( 42 );
  Forward_Till( " \t\xFF" );
  Forward_Till_Not( " \t\xFF" );
  if ( Cur_Char == "\x7F" ) {
    Right;
    Forward_Till( "\x7F" );
    Right;
    Forward_Till_Not( " \t\xFF" );
	}
  Mark_Pos;
  Tag_Str = Shorten_Str( Get_Word( '' ) );    // Get the literal string

  Goto_Mark;
  SStr = '';                                // Now parse the search string
  while( !At_Eol ) {
		SStr = SStr + Make_Literal( Get_Word( " \t\xFF" ) );
    if ( !At_Eol ) {
      if ( Cur_Char == ' ' ) {
        Right;
        if ( !XPos( Cur_Char, " \t\xFF", 1 ) ) {
          SStr = SStr + ' ';
					continue;
				}
			}
      Forward_Till_Not( " \t\xFF" );
			if ( !At_Eol ) {
        SStr  = SStr + "[ \t\xFF]+";
			}
		}
	}
  Goto_Col( 1 );
  Jx = 1;
  Crunch_Tabs( Tag_Str, Jx );
  Tabs_To_Spaces( Tag_Str );
  Tag_Str = Remove_Space( Tag_Str );

  Switch_Win_Id( TWin );
  if ( Caps( Truncate_Path( File_Name ) ) == Caps( Truncate_Path( Fn ) ) ) {
    if ( !Use_Path || ( Caps( Get_Path( File_Name ) ) == Caps( Get_Path( Fn ) ) ) ) {
			Old_Win = Cur_Window;
			goto Skip_Win_Search;
		}
	}
  for ( Jx = 1; Jx <= Window_Count; Jx++ ) {
    Switch_Window( Jx );
    if ( !( Window_Attr & _wa_System ) ) {
			if ( Caps( Truncate_Path( File_Name ) ) == Caps( Truncate_Path( Fn ) ) ) {
				if ( !Use_Path ||
						( Caps( Get_Path( File_Name ) ) == Caps( Get_Path( Fn ) ) ) ) {
					Old_Win = Cur_Window;
					break;
				}
			}
		}
	}

Skip_Win_Search:
  if ( !Vw || Create_Overide ) {
  	Create_Flag = 1;
    Rm( "CreateWindow /NV=1" );
  }
	else {
		Switch_Window( Vw );
	}
	if ( Old_Win != 0 ) {
		if ( Cur_Window != Old_Win ) {
			Link_Window( Old_Win );
		}
		Tof;
	}
	else {
		Make_Message( Str( Use_Path ) );
		Return_Str = Fn;
    Rm( "LdFiles /NSW=1/NR=1/NWS=" + Str( NoWinSort ) );
	}
  Reg_Exp_Stat = false;

	Result = 1;
	call Do_Search;
	if ( Eb ) {

    int Dlg,
        Active_Window  = Window_Id,
        Active_Win_Num = Cur_Window,
        List_Win_Num,
        List_Win_Id;

    str T_File_Name = File_Name;

    Switch_Window( Window_Count );
    Create_Window;
    List_Win_Num = Cur_Window;
    Link_Window( Active_Win_Num );

    DlgCreate( Dlg );

    DlgAddCtrl( Dlg, dlg_BitmapStatic, "BT_TAGS_100",
				4, 2,
				0, 0,
				1100, 0, "" );

    DlgAddCtrl( Dlg, dlg_ViewTextBox, "",
        dlg_StanBtnWidth + 3, 1,
				90, 15,
        view_Win_Ctrl, 0,
        "/WIN=" + Str( list_Win_Num ) );

    DlgAddCtrl( Dlg, dlg_PushButton, "N&ext",
				1, 4,
        dlg_StanBtnWidth, 0,
				101, 0,
				"/R=10" );

    DlgAddCtrl( Dlg, dlg_PushButton, "&Load",
				1, 6,
        dlg_StanBtnWidth, 0,
				105, 0,
				"/R=1" );

    DlgAddCtrl( Dlg, dlg_PushButton, "Close",
        dlg_StanBtnWidth + 3, 17,
        dlg_StanBtnWidth, 0,
        102, dlgf_DefButton,
				"/R=0" );

    DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
        dlg_PosOffset + 70, dlg_PosOffset,
        dlg_StanBtnWidth, 0,
				103, 0,
				"/R=2");

    Return_Int = DlgExecute( Dlg, view_Win_Ctrl, "Browsing: " + T_File_Name,
        tagfind_HelpLink, "", 0 );

		DlgKill( Dlg );

    Delete_Window;
    Switch_Win_Id( Active_Window );
		Result = Return_Int;
    Refresh = false;
		Result = 1;
		if ( Return_Int == 1 ) {
			if ( Old_Win ) {
				Mark_Pos;
				Delete_Window;
				Switch_Window( Old_Win );
				Goto_Mark;
			}
			else {
				Rm( "ExtSetup" );
			}
		}
		else {
			if ( Return_Int == 10 ) {
				Result = 2;
			}
			Delete_Window;
			Switch_Win_Id( TWin );
      if ( Save_Zoom_State ) {
        if ( !g_Was_Maximized ) {
          SendMessage( Client_Handle, wm_MDIRestore, Window_Handle, 0 );
				}
      }
		}
	}
	else {
		if ( Old_Win && ( !Vw || Create_Overide ) ) {
			Mark_Pos;
      Delete_Window;
			Switch_Window( Old_Win );
			Goto_Mark;
		}
	}
  Return_Int   = Result;
  Reg_Exp_Stat = true;
	Refresh = SavRefresh;
  return ( );

// **** Internal routines ****


Do_Search:
    Reg_Exp_Stat = true;

    Ls = Caps( Parse_Str( "\x7F" + "LS=", Global_Str( '.' + Get_Extension( Fn ) ) ) );

			// Special processing for Turbo-Pascal files
    if ( ( Ls == "PASCAL" ) || ( Ls == "DELPHI" ) ) {
      Ignore_Case = true;
      if ( Parse_Int( "/PI=", g_Tag_Config ) ) {
        if ( ( Caps( Copy( SStr, 1, 8 ) ) == "FUNCTION" ) ||
            ( Caps( Copy( SStr, 1, 9 ) ) == "PROCEDURE" ) ) {
					if ( Find_Text( "IMPLEMENTATION", 0, 0 ) ) {

            int Jy;

            Tabs_To_Spaces( SStr );
            SStr = Remove_Space( SStr );
            Jx = XPos( " ", SStr, 1 );
            do {
              ++Jx;
              if ( ( Jy = XPos( Str_Char( SStr, Jx ), " ;(", 1 ) ) ) {
                SStr = Copy( SStr, 1, Jx );
							}
            } while ( ( Jy == 0 ) && ( Jx < Svl( SStr ) ) );
            if ( Search_Fwd( SStr, 0 ) ) {
              Make_Message( "Tag found" );
							ret;
						}
            goto Second_Shot;
					}
				}
			}
		}
    while( Search_Fwd( SStr, 0 ) ) {
      Jx = C_Col;
      First_Word;
      if ( Jx != C_Col ) {
        Eol;
				continue;
			}

      if ( Length( Tag_Str ) >= 128 ) {
        Make_Message( "Tag found" );
				ret;
			}
      Mark_Pos;
      TStr = Get_Word( '' );
      Goto_Mark;
      Crunch_Tabs( TStr, Jx );
      Tabs_To_Spaces( TStr );
      if ( Length( Remove_Space( TStr ) ) == Length( Tag_Str ) ) {
        Make_Message( "Tag found" );
				ret;
			}
      Eol;
		}

Second_Shot:
    Tof;
    while ( Search_Fwd( Tag_Id, 0 ) ) {
      if ( C_Col > 1 ) {
        Left;
        if ( !XPos( Cur_Char, '|9|255 ~!@#$%^&*()_+||-=\{}[]:;''",.<>/?', 1 ) ) {
          Right;
          Right;
					continue;
				}
        Right;
			}
      Mark_Pos;
      Goto_Col( C_Col + Length( Tag_Id ) );
      if ( !At_Eol ) {
        if ( !XPos( Cur_Char, '|9|255 ~!@#$%^&*()_+||-=\{}[]:;''",.<>/?', 1 ) ) {
          Goto_Mark;
          Right;
					continue;
				}
			}
      Goto_Mark;
      Make_Message( "Tag string not found, found Tag ID instead." );
			ret;
		}
	ret;

}  // Tag_Goto

macro Tag_Update trans2
/******************************************************************************
															 Multi-Edit Macro
															 09-Jan-97  20:42

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	if ( File_Changed ) {
		Save_File;
		if ( Error_Level ) {
			Rm( "MeError" );
		}
	}

	int SavRefresh	= Refresh;
	int ActiveWin 	= Cur_Window;
	int Rescan			= Parse_Int( "/R=", MParm_Str );
	int FileTime 		= GetFileTime( File_Name );
	int TagTime;

	Refresh = false;
	Rm( "Tag_Find_File /F=1" );
	if ( Return_Int && !Rescan ) {
		TagTime = Parse_Int( "\xFE" + "DT=", Get_Line( ) );
		if ( FileTime > TagTime ) {
			Switch_Window( ActiveWin );
			Rm( "Tag_Build" );
			Tag_Save_TagFiles( );
			Make_Message( "Tags updated." );
		}
		else {
			Make_Message( "File does not require updating." );
		}
	}
	else {
		Switch_Window( ActiveWin );
		Rm( "Tag_Build" );
		Tag_Save_TagFiles( );
	}
	Switch_Window( ActiveWin );
	Refresh = SavRefresh;

}  // Tag_Update

void Tag_Build_FList( int File_List_Num )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int F_Count;
	int Jx;

  str P;

  Mark_Pos;
  Tof;
  F_Count = 0;
  while ( Find_Text( "^" + tg_Start_File, 0, _regExp ) ) {
    ++F_Count;
//		line_changed = FALSE;
//		line_attr = cb_s_color;
    Return_Str = Get_Line( );
    P = Parse_Str( "\xFE" + "PATH=", Return_Str );
		Jx = XPos( " ", Return_Str, 5 );
    Return_Str = Shorten_Str( Copy( Return_Str, 5, Jx - 5 ) );
    Put_Line_To_Win( Return_Str +
				"                                      \x7FL=" +
        Str( C_Line ) + "\x7FP=" + P, F_Count, File_List_Num, false );
    Down;
    Goto_Col( 1 );
	}
  Goto_Mark;

}  // Tag_Build_FList

macro Tag_List trans2 //  no_break
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:31

	Function: Bring up a list box of the current tag file

	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int active_window = Window_Id,
      T_Undo_Stat   = Undo_Stat,
      T_Refresh     = refresh,
			file_List_win = 0,
			tag_list_win 	= 0,
			view_win 			= 0,
			file_List_num,
			tag_list_num,
			view_num,
			f_count,
			dlg,
			jx,
			tl;
	int WinSort = _ws_Off;

  str Fn = File_Name;
  str P;
  str BackTrack_Data;

  Refresh        = false;
  g_Tag_Language = Tag_Get_Language( Fn );
  BackTrack_Data = Tag_Init_BackTrk( );

  Rm( "Tag_Find_File" );
	if ( Return_Int ) {
    SetMdiResizeMessages( false );
    Tag_List_Win = Window_Id;
    Tag_List_Num = Cur_Window;

    Switch_Window( Window_Count );
    Create_Window;
    Window_Attr   = _wa_System;
    File_List_Win = window_id;
    File_List_Num = cur_window;

    Create_Window;
		Window_Attr = _wa_System;
    View_Win    = Window_Id;
    View_Num    = Cur_Window;
    Switch_Win_Id( Tag_List_Win );
		Tag_Build_FList( File_List_Num );
/*
		mark_pos;
		tof;
		reg_exp_stat = true;
		ignore_case = FALSE;
		f_count = 0;
		while( search_fwd( "%" + TG_Start_File , 0 ) ) {
			++f_count;
			line_changed = FALSE;
			line_attr = cb_s_color;
			return_str = get_line;
			p = parse_str('|254PATH=', return_str);
			return_str = shorten_str( copy( return_str, 5, 12 ) );
			put_line_to_win( return_str + '                                      |127L=' + str(c_line) + '|127P=' + p, f_count, file_list_num, false );
			down;
			goto_col( 1 );
		}
		eof;
		jx = c_line;
		tof;
		goto_mark;
*/

    Ignore_Case = true;
    Switch_Window( File_List_Num );
    Tof;
    Find_Text( "^" + Truncate_Path( Fn ) + " ", 0, _regExp );
    Switch_Window( Tag_List_Num );
    Goto_Col( 1 );

    DlgCreate( Dlg );
    Switch_Win_Id( Tag_List_Win );

    DlgAddCtrl( Dlg, dlg_BitmapStatic, "BT_TAGS_100",
				6, 3,
				0, 0,
				1100, 0, "" );

		DlgAddCtrl( dlg, DLG_Static, "&Files:",
				19, 1,
				0, 0,
				1101, 0, "" );
		DlgAddCtrl( dlg,Dlg_ListBox,"",
				DLG_NEGOFFSET + 2, DLG_POSOFFSET | DLG_UNITS + 9,
				23, 6,
				FILE_LIST_CTRL, 0,
				"/INCO=1/WIN=" + str( file_list_num ) );

		DlgAddCtrl( dlg, DLG_Static, "&Tags:",
				44, 1,
				0, 0,
				1102, 0, "" );
		DlgAddCtrl( dlg, DLG_LISTBOX, "\x7F" + "NAME=/W=40" + "\x7F" + "TAG=/W=30",
				DLG_NEGOFFSET + 2, DLG_POSOFFSET + DLG_UNITS + 9,
				tag_list_width, 6,
				TAG_LIST_CTRL, 0,
				"/INCO=1/WIN=" + str( tag_list_num ) + "/HSCROLL=255" );

		DlgAddCtrl( dlg, DLG_STATIC, "V&iew:",
				18, DLG_UNITS + 88,
				0, 0,
				VIEW_BORDER_CTRL, 0, "" );
		DlgAddCtrl( dlg, DLG_VIEWTEXTBOX, "",
				DLG_NEGOFFSET + 1, DLG_POSOFFSET | DLG_UNITS + 9,
				87, 8,
				VIEW_WIN_CTRL, 0,
				"/WIN=" + str( view_num ) );

		DlgAddCtrl( Dlg, DLG_STATIC, "Path:",
				43, DLG_NEGOFFSET | DLG_UNITS + 10,
				0, 0,
				200, 0, "" );
		DlgAddCtrl( Dlg, DLG_STATIC, "",
				DLG_POSOFFSET + 6, DLG_POSOFFSET,
				tag_list_width - 6, 0,
				ID_TAGPATH, 0, "" );

    DlgAddCtrl( Dlg, dlg_PushButton, "&Load",
				1, 9,
				14, 0,
        load_Ctrl, 0, "/R=1" );

		DlgAddCtrl( dlg, DLG_PUSHBUTTON, "Ta&g File",
				DLG_POSOFFSET, DLG_POSOFFSET | DLG_UNITS + 20,
				14, 0,
				TAG_CTRL, 0,
				"/R=/M=tag_list_tf /DLG=" + str(dlg));

		DlgAddCtrl( dlg, DLG_PUSHBUTTON, "&Delete",
				Dlg_PosOffset, DLG_PosOffset | DLG_UNITS + 20,
				14, 0,
				DELETE_CTRL, 0,
				"/R=/M=tag_list_display /XM=1/DLG=" + str( dlg ) );

		DlgAddCtrl( dlg, DLG_PUSHBUTTON, "&Update tags",
				DLG_POSOFFSET, DLG_POSOFFSET | DLG_UNITS + 20,
				14, 0,
				UPDATE_CTRL, 0,
				"/R=/M=tag_list_ut /DLG=" + str(dlg));

    DlgAddCtrl( Dlg, dlg_PushButton, "&View",
        1, dlg_Units + 198,
				14, 0,
        view_Ctrl, dlgf_DefButton,
        "/R=/M=Tag_List_Display /XM=2/VMN=3/VW=" + Str( View_Num ) +
        "/TW=" + Str( Tag_List_Num ) + "/FW=" + Str( File_List_Num ) +
        "/DLG=" + Str( Dlg ) );

		DlgAddCtrl( dlg, DLG_PUSHBUTTON, "Close",
				DLG_POSOFFSET + 17, DLG_POSOFFSET,
				14, 0,
				done_ctrl, 0, "/R=0" );

		DlgAddCtrl( dlg, DLG_PUSHBUTTON, "&Help",
				DLG_POSOFFSET + 71, DLG_POSOFFSET,
				14, 0,
				HELP_CTRL, 0, "/R=2" );

		if ( DlgExecute( Dlg, file_List_Ctrl, "Tags: " + File_Name,
				tagList_HelpLink, "/HOOK=Tag_MessageProc", 0 ) ) {

      Tag_Push_Backtrk( g_tag_Language, BackTrack_Data );
			// need to know what dialog had focus right before load was selected
      if ( ( g_h_Cur_Focus == g_h_Tag_List ) || ( g_h_Cur_Focus == g_h_File_List ) ) {
        Rm( "Tag_List_Display /XM=2/VMN=3/VW=" + Str( View_Num ) +
            "/TW=" + Str( Tag_List_Num ) );
        Switch_Window( View_Num );
        Return_Str = Global_Str( "~TAG_VIEW_RO" );
        if ( Parse_Int( "/BID=", Return_Str ) == Buffer_Id ) {
          Read_Only = Parse_Int( "/RO=", Return_Str );
				}
				WinSort = g_WinSort;
			}
      Switch_Window( View_Num );
      Mark_Pos;
			if ( Link_Stat ) {
        Jx = 0;
        Tl = Buffer_Id;
        while ( Jx++ < Window_Count) {
          Switch_Window( Jx );
          if ( ( Jx != View_Num ) && ( Buffer_Id == Tl ) ) {
						break;
					}
				}
//        Make_Window_Visible(1);
//        Window_Attr &= 0xFFFE;
			}
			else {
        Rm( "CreateWindow" );
        Link_Window( View_Num );
        Rm( "ExtSetup" );
			}
/*
			jx = window_id;
			call cleanup;
			switch_win_id(jx);
*/
      Goto_Mark;
      Active_Window = Window_Id;
      Rm( "SetWindowNames" );
		}
		DlgKill( Dlg );
    if ( Switch_Win_Id( File_List_Win ) ) {
      Delete_Window;
    }
    if ( Switch_Win_Id( View_Win ) ) {
      Delete_Window;
    }
    if ( Switch_Win_Id( Tag_List_Win ) ) {
      Window_Attr = _wa_System | _wa_Hidden;
//      Delete_Window;
    }
    Undo_Stat = T_Undo_Stat;
    // Save all changed tag files
    Tag_Save_TagFiles( );
    Switch_Win_Id( Active_Window );
    if ( WinSort ) {
      SortWindows( WinSort );
    }
    Rm( "Select_Window" );

    g_h_tag_list  = 0;
    g_h_file_list = 0;
    g_h_view_win  = 0;
    g_h_cur_focus = 0;
    SetMdiResizeMessages( true );
	}
	Refresh = T_Refresh;

}  // Tag_List

str Tag_List_Xlate( str Disp_Str )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int t_pos = xpos("\xFE",disp_str,1);

	str t_str;

//	messagebeep(-1);

	if (t_pos) {
		if (t_pos == svl(disp_str)) {
//			disp_str = "\x7F@\xFE=THIS LINE INTENTIONALLY LEFT BLANK";
			disp_str = "\x7F@\xFE=~";
		} else {
			if (t_pos = xpos(" ",disp_str,1)) {
				t_str = remove_space(copy(disp_str, ++t_pos, 12));
				if (t_pos = xpos("\xB4 ",disp_str,t_pos)) {
					disp_str = copy(disp_str, t_pos + 2, 255);
					if (t_pos = xpos(" \xC3",disp_str,1)) {
						disp_str = "\x7F@\xFE=" + t_str + "     " + copy(disp_str,1,t_pos - 1);
					}
				}
			}
		}
	} else if (t_pos = xpos("\t",disp_str,1)) {

/*
		int dc, cur_mname_width;
		str t_str = copy(disp_str,1, t_pos - 1);

		dc = GetDc( g_h_main_dlg );
		Selectobject( dc, g_dlgfont );
		cur_mname_width = 0xFFFF & GetTextExtent(dc, t_str, svl(t_str));
		ReleaseDC( g_h_main_dlg, dc );

int xx = (tag_mname_width - cur_mname_width) / tag_space_width;
		disp_str =
				str(tag_mname_width - cur_mname_width) + " " +
				str(xx * tag_space_width) + " " +
				t_str +
			copy("                                                ", 1,
				(tag_mname_width - cur_mname_width) / tag_space_width)
			+ copy(disp_str, t_pos + 2, 255);
*/
		int t_pos2;
		t_str = copy(disp_str,1, t_pos - 1);
		if (t_pos2 = xpos("\t",disp_str,t_pos + 1)) {
			disp_str = "NAME=" + t_str +
								"TAG=" + copy(disp_str, t_pos + 1, t_pos2 - t_pos - 1);
		}
	}
	return(disp_str);
}

int Tag_MessageProc(
		int &RetVal,
		int Window,
		int	Message,
		int	WParam,
		int LParam,
		str Parms
		)
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{

	int T_Focus 	 = GetFocus( );
	int SavRefresh = Refresh;

  struct WM_Command_Struct WMS;

	if ( ( t_focus == g_h_tag_list ) || ( t_focus == g_h_file_list) ||
			( t_focus == g_h_view_win ) ) {
		// this keeps track of which of the list/view windows was last looked at
		g_h_cur_focus = t_focus;
	}

	switch ( Message ) {

		case wm_Command :
			Refresh = false;
//      switch ( WParam & 0xffff ) {
      ParseWmCommand( &WMS, WParam, LParam );
			switch ( WMS.CtrlId ) {

				case dlg_WCmd_Init :
					// this message is similar to wm_InitDialog
/*
// determine optimum width for macro name
		int dc,lh,fh,fw,dlgfont;

		Get_MEW_Dlg_Metrics (0, lh, fh,fw,dlgfont);
		g_dlgfont = dlgfont;
		dc = GetDc( window );
		Selectobject( dc, dlgfont );
		tag_mname_width = 0xFFFF & GetTextExtent(dc, "WWWWWWWWWWWWWWWW", 16);
		tag_space_width = 0xFFFF & GetTextExtent(dc, " ", 1);
		ReleaseDC( window, dc );
*/
/*
beep;
make_message(str(tag_mname_width) +
		" "  + str(tag_space_width) + " " + str(tag_mname_width / tag_space_width));
*/
					// set up global variables
					g_H_Main_Dlg = Window;
					g_h_Tag_List = GetDlgItem( Window, tag_List_Ctrl );
//				Subclass_With_Macro( g_h_tag_list, "Tag_Ctrl_Proc", "/ID=" + str(tag_list_ctrl));
					// set up special display macro for the tag list

        	str T_Str[ 50 ] = "Tag_List_Xlate";

        	SendMessageStr( g_H_Tag_List, wm_ML2_SetMacroProc, 0, T_Str );

					SetFocus( g_H_Tag_List );
					// this gets around the problem of the list box "phantom" control
					g_H_Tag_List = GetFocus( );

					g_h_file_list = GetDlgItem( Window, file_List_Ctrl);
//				Subclass_With_Macro( g_h_file_list, "Tag_Ctrl_Proc", "/ID=" + str(file_list_ctrl));
					SetFocus( g_H_File_List );
					g_H_File_List = GetFocus( );

					g_H_View_Win = GetDlgItem( Window, view_Win_Ctrl );
//				Subclass_With_Macro( g_h_view_win, "Tag_Ctrl_Proc", "/ID=" + str(view_win_ctrl));
					g_H_Cur_Focus = g_H_File_List;

					// this gets the 2 windows in synch
					RM( "Tag_List_Display /XM=0" + Parms );
/*
make_message("hcf=" + str(g_h_cur_focus) +
		" htl=" + str(g_h_tag_list) +
		" hfl=" + str(g_h_file_list) +
		" hvw=" + str(g_h_view_win));
*/
					SetFocus( T_Focus );
					break;

				case tag_List_Ctrl :
//				g_cur_ctrl = tag_list_ctrl;
//					switch ( lparam >> 16 ) {
					switch ( WMS.NotifyCode ) {

						case lbn_SelChange :
							Switch_Window( SendDlgItemMessage( Window, tag_List_Ctrl,
									wm_ML2_GetListBuf, 0, 0 ) );
              Rm( "Tag_List_Display /XM=4" + Parms );
							break;
					}
					break;

				case file_List_Ctrl :
//				g_cur_ctrl = file_list_ctrl;
//					switch ( lparam >> 16 ) {
					switch ( WMS.NotifyCode ) {

						case lbn_SelChange :
							Switch_Window( SendDlgItemMessage( Window, file_List_Ctrl,
									wm_ML2_GetListBuf, 0, 0 ) );
              Rm( "Tag_List_Display /XM=0" + Parms );
							break;
					}
					break;

				case view_Win_Ctrl :
					Switch_Window( SendDlgItemMessage( Window, view_Win_Ctrl,
							wm_ML2_GetListBuf, 0, 0 ) );
//				g_cur_ctrl = view_win_ctrl;
					break;
			}
			break;
	}
	Refresh = SavRefresh;
	return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

}

macro Tag_List_Display trans2 //  no_break
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  00:34

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Dlg   = Parse_Int( "/DLG=", MParm_Str );
  int Tw    = Parse_Int( "/TW=", MParm_Str );
  int Fw    = Parse_Int( "/FW=", MParm_Str );
  int Vw    = Parse_Int( "/VW=", MParm_Str );
  int M     = Parse_Int( "/XM=", MParm_Str );
  int Cw    = Cur_Window;
  int HDlg  = 0;
  int Tr    = Refresh;
  int TUndo = Undo_Stat;
  int Tw_Id,
			tx1,
			ty1,
			ee,
			jx,
			file_list_h,
			tag_list_h
			;

  str TStr[ max_Line_Length];
  str Ps[ 60 ];
  str Fp[ 80 ];

  if ( Dlg ) { // dlg will be 0 if we call this macro after we destroy the dialog box

    struct DlgCtrl Ctrl;

    TStr = Menu_Item_Str( Dlg, 1, 3 );
    Str_To_Struct( Ctrl, TStr );
    HDlg = Ctrl.WHandle;
    Tag_List_H = GetDlgItem( HDlg, Tag_List_Ctrl );
    Tw = SendMessage( Tag_List_H, wm_ml2_GetListBuf, 0, 0 );
    File_List_H = GetDlgItem(hdlg, file_list_ctrl);
    Fw = SendMessage( File_List_H, wm_ml2_GetListBuf, 0, 0 );

    // we have to do this because g_h_cur_focus is the "phantom" window handle
//		jx = GetDlgCtrlId(g_h_cur_focus);
//		cw = SendMessage(GetDlgItem(hdlg, g_cur_ctrl), WM_ML2_GETLISTBUF, 0 ,0);

	}
  Refresh = false;
  Jx = Window_Id;
  Switch_Window( Tw );
  Tw_Id = Window_Id;
  Switch_Win_Id( Jx );

  Undo_Stat = false;

  switch( M ) {

		case 0 :
      Switch_Window( Fw );
      Mark_Pos;
      Goto_Col( 1 );
      TStr = Get_Word( " \t\xFF" );
      Jx = Parse_Int( "\x7F" + "L=", Get_Line );
      Fp = Parse_Str( "\x7F" + "P=", Get_Line );

			SetDlgItemText( hDlg ,id_TagPath, Fp );
      Forward_Till_Not( " \t\xFF" );
      Goto_Mark;

      if ( Jx == 0 ) {
        Eof;
      }
			RedrawWindow(file_list_h, 0, 0, RDW_INVALIDATE);
			sendmessage(file_list_h, LB_SETCURSEL, c_line - 1, 0);
      Switch_Win_Id( Tw_Id );

			goto_line( jx );
			eol;

    SLoop:
			if (search_bwd( '%' + TG_Start_File + tstr + ' ', 0 )) {
				Ps = Parse_Str( "\xFE" + "PATH=", Get_Line( ) );
				if ( ( Caps( Ps ) != Caps( Fp ) ) && ( C_Line > 1 ) ) {
          Up;
          Eol;
          goto SLoop;
				}
			}
      Down;

      int Xx = C_Line - 1;
//		  sendmessage(tag_list_h, LB_SETCURSEL, 0, 0);
      SendMessage( Tag_List_H, lb_SetTopIndex, Xx - 1, 0 );
      RedrawWindow( Tag_List_H, 0, 0, rdw_Invalidate );
//make_message(str(xx - 1));
      SendMessage( Tag_List_H, lb_SetCurSel, Xx, 0 );
/*
			refresh = true;
			redraw;
			write( '', wherex - 1, wherey, 0, l_color );
			pad_str( ps, 46, " " );
			make_message(ps);
*/
			break;

		case 4 :
      if ( Cw == Tw ) {
        call Set_File;
			}
			break;

		case 1 :                            // Delete
      if ( Cw == Tw ) {
        SendMessage( Tag_List_H, lb_DeleteString, C_Line - 1, 0 );
//DebugLog( 1, "tl_disp", "Before[%s]", get_line( ) );
        Del_Line;
//DebugLog( 1, "tl_disp", "After[%s]", get_line( ) );
        SendMessage( Tag_List_H, lb_SetCurSel, C_Line - 1, 0 );
			}
      else if ( Cw == Fw ) {
				goto_col( 1 );
				tstr = get_word( " \t\xFF" );
				forward_till_not( " \t\xFF" );
				ee = val( jx, get_word( " \t\xFF" ) );
				del_line;
				SendMessage( file_list_h, LB_DELETESTRING, c_line - 1, 0 );
				goto_col( 1 );
				SendMessage( file_list_h, LB_SETCURSEL, c_line - 1, 0 );
//        switch_window( tw );
				switch_win_id(tw_id);
				goto_line( jx );
				if ( ee != 0 ) {
					eof;
				}
				eol;
				if ( search_bwd( "%" + TG_START_FILE + tstr + " ", 0 ) ) {
					block_begin;
					eol;
					if ( !find_text( "^" + TG_START_FILE, 0, _REGEXP ) ) {
						eof;
					}
					else {
						up;
					}
					block_end;
					delete_block;
					down;
					mark_pos;
					SendMessage( tag_list_h, WM_ML2_SETLISTBUF, cur_window, 0 );
					eof;
					if ( c_col == 1 ) {
						up;
					}
					ListSetCount( tag_list_h, c_line );
					RedrawWindow( tag_list_h, 0, 0, RDW_INVALIDATE );
					goto_mark;
					SendMessage( tag_list_h, LB_SETCURSEL, c_line - 1, 0 );
				}
				goto_col( 1 );
			}
			break;

		case 2 :
      call View_Tag;
			break;
/*
		case 3 :
			{
				switch_window( tw );
				Set_Global_Int("~OBJ_TREE_MODE", (menu_item_int( menu, 12, 2 ) != 0) +
										((menu_item_int( menu, 13, 2) != 0) * 2));
				rm("objtree^tag_object_tree /BOX=1");
				if( return_int == 10 ) {
					switch_window( tw );
					mark_pos;
					tof;
					if( search_fwd("%" + make_literal(return_str) + "[ \t]",0 ) ) {
						pop_mark;
						call set_file;
						call view_tag;
					}
					else
						goto_mark;
				}
			}
			break;
*/
	}
  Switch_Window( Cw );

Exit:
  Refresh    = Tr;
  Undo_Stat  = TUndo;
  Return_Int = 0;
	return ( );

// **** Internal routines ****


View_Tag:
  Switch_Window( Vw );
  Fp = Global_Str( "~TAG_VIEW_RO" );
  if ( Parse_Int( "/BID=", Fp ) == Buffer_Id ) {
    Read_Only = Parse_Int( "/RO=", Fp );
  }
  Switch_Win_Id( Tw_Id );
  Goto_Col( 1 );

//    Tag_Store_Find( g_tag_Language, Get_Word( " \t\xFF" ), Backtrack_Data );
  Set_Global_Str( "LAST_TAG_FIND", Get_Word( " \t\xFF" ) );

  Rm( "Tag_Goto /VW=" + Str( Vw ) + "/OW=" + Str( Cw ) + "/EB=0/NSW=1/NWS=1" );
  if ( Error_Level != 0 ) {
    Rm( "MeError" );
    Error_Level = 0;
  }
  Switch_Window( Vw );
  Set_Global_Str( "~TAG_VIEW_RO", "/BID=" + Str( Buffer_Id ) +
      "/RO=" + Str( Read_Only ) );

  if ( HDlg ) {
    RedrawWindow( GetDlgItem( HDlg, view_Win_Ctrl ), 0, 0, rdw_Invalidate );
    SetDlgItemText( HDlg, view_Border_Ctrl, "V&iew: " + File_Name );
  }
  ret;


Set_File:
	{
//RM("MEERROR^MESSAGEBOX /B=2/T=TAG_LIST_DISPLAY/M=SET_FILE is not implemented yet.");

		reg_exp_stat = TRUE;
//    switch_window(tw);
		switch_win_id(tw_id);
		mark_pos;
//		tx1 = wherex;
//		ty1 = wherey;
		if (search_bwd( '%' + TG_Start_File, 0 )) {
			forward_till(" " );
			forward_till_not(" ");
			tstr = get_word(" ");
			Ps = Parse_Str( "\xFE" + "PATH=", Get_Line( ) );
			switch_window( fw );
			goto_col(1);
//			refresh = true;
//			display_line;
//			refresh = false;
			if ( !( ( TStr == Get_Word( " " ) ) &&
					( Caps( Parse_Str( "\x7F" + "P=", Get_Line( ) ) ) == Caps( Ps ) ) ) ) {
//				write( '³', wherex - 1, wherey, 0, b_color );
				mark_pos;
				tof;
				while ( Find_Text( "^" + Make_Literal_X( TStr ) + " ", 0, _RegExp ) ) {
					if ( Caps( Parse_Str( "\x7F" + "P=", Get_Line( ) ) ) == Caps( Ps ) ) {
						break;
					}
					eol;
				}
//				jx = c_line;
//				goto_mark;
//        while(( jx < c_line))
//					up;
//        while( (jx > c_line))
//					down;
//				refresh = true;
				goto_col(1);
				sendmessage(file_list_h, LB_SETCURSEL, c_line - 1, 0);
//				redraw;
//				write( '', wherex - 1, wherey, 0, l_color );
//				refresh = false;
				SetDlgItemText( hDlg ,id_TagPath, Ps );
			}
//      switch_window( tw );
			switch_Win_id(tw_id);
		}
		goto_mark;
//		gotoxy( tx1,ty1 );
		ret;

	}
}  // tag_list_display

void Tag_List_Ut( )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	// proc for the update tags button
	int txw,
			txw_id = 0,
			tn,
			main_dlg = parse_int('/DLG=', mparm_str ),
			fw,
			h_list,
			h_dlg,
			h_abort,
			button_height,
			font_height,
			line_height,
			font_width,
			dfont,
			h,
//			abort_ctrl = 1001,
			list_win_id = 0,
			t_win_id,
			t_int,
			dlg_unit_y,
			uo = parse_int("/WU=", g_tag_config ),
			h_main_dlg,
			tag_list_h,
			file_list_h,
			tag_list_win,
			active_window = window_id,
			do_break;
  int hFindFile = 0;
	int fileTime;
	int trefresh = refresh;
	int fScan;
  int Lock;

	str ls[max_line_length],p;

	struct DlgCtrl 				 Ctrl;
	struct tmsg 					 Msg;

	refresh = FALSE;
	rm( "AutoSave" );
	ls = menu_item_str( main_dlg, 1, 3 );
	str_to_struct( ctrl, ls );
	h_Main_dlg = ctrl.whandle;
	tag_list_h = GetDlgItem(h_main_dlg, tag_list_ctrl);
	file_list_h = GetDlgItem(h_main_dlg, tag_list_ctrl);
	fw = SendDlgItemMessage(h_main_dlg, file_list_ctrl, WM_ML2_GETLISTBUF, 0 ,0);
	tag_list_win = SendDlgItemMessage(h_main_dlg, tag_list_ctrl, WM_ML2_GETLISTBUF, 0 ,0);
	switch_window( window_count );
	create_window;
	txw = cur_window;
	txw_id = window_id;
	create_window;
	list_win_id = window_id;

	h_dlg = Create_Mew_Dlg ('Scanning', "", frame_handle, 0);
	Get_MEW_Dlg_Metrics( h_dlg, line_height, font_height, font_width, dfont );
	button_height = ((DLG_DefBtnHeight * font_height) /8) + 1;
	h  = font_height + 4;
	t_int = GetDialogBaseUnits( );
//	dlg_unit_X = (t_int & 0xffff) / 4;
	dlg_unit_y = (t_int >> 16) / 8;

	h_list =
		ListBoxCreate( cur_window,          // The edit buffer/window number
									 1,                    // The starting line in the buffer
									 0,          // The number of lines
									 1,
									 dlg_unit_y * 4,
									 45 * font_width,
									 h * 15,
									 1000,                   // Ctrl id
									 0,    // Flag bits. See _LB_FLAG_xxxx
									 0,                     // Field number to use for  inc search
									 h_dlg,              // Parent window
									 ""// display string
									 );

	h_abort = Create_MEW_Ctrl( "BUTTON", "&Abort",
									BS_PUSHBUTTON | BS_DEFPUSHBUTTON | WS_TABSTOP,
									Font_width * 17, h * 16, 10 * font_width, button_height,
									h_dlg, abort_ctrl, app_handle, 0);
	SetFocus (h_abort);
	EnableWindow      ( h_dlg, TRUE );
	BringWindowToTop  ( h_dlg );
	ShowWindow        ( h_dlg, TRUE );


	switch_window( fw );
	tof;
	while ( !at_eof ) {
		call check_abort;
		if ( do_break ) {
			if ( VerifyDlg( "Abort tag scanning?", "", "", 0, True ) == id_std_Yes ) {
				break;
			}
		}
		goto_col( 1 );
		return_str = get_word( " " );
		t_win_id = window_id;
		switch_win_id(list_win_id);
		eof;
		if ( c_col > 1 ) {
			down;
		}
		put_line( return_str );
//    SendMessage( h_List, WM_SETREDRAW, 0, 0);
    Lock = LockWindowUpdate( H_List );
		SendMessage( h_list, LB_ADDSTRING, 0, 0 );
		SendMessage( h_list, LB_SETCURSEL, c_line - 1, 0 );
//    SendMessage( h_list, WM_SETREDRAW, 1, 0 );
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
		SendMessage( h_list, WM_ML2_REDRAW, 0, 0 );
  	ProcessMsgQueue( 10 );
		switch_win_id( t_win_id );
		P = Parse_Str( "\x7F" + "P=", Get_Line( ) ) + Return_Str;
		Return_Str = P;
		Rm( "SetFileName" );
		P = Return_Str;
		FileTime = GetFileTime( P );
		if ( FileTime ) {
			fScan = true;
			if ( Uo ) {                       // Update changed files only
				Rm( "Tag_Find_File /F=1/FN=" + P );
				if ( Return_Int ) {
					Tn = Parse_Int( "\xFE" + "DT=", Get_Line( ) );
					if ( FileTime <= Tn ) {
						T_Win_Id = Window_Id;
						Switch_Win_Id( List_Win_Id );
						Put_Line( Get_Line( ) + "  ...file not changed" );
						SendMessage( h_List, wm_ML2_Redraw, 0, 0 );
						Switch_Win_Id( T_Win_Id );
						fScan = false;
					}
				}
			}
			if ( fScan ) {
				Switch_Window( TxW );
				Return_Str = P;
				if ( Switch_File( Return_Str ) ) {
					T_Win_Id = Cur_Window;
					Switch_Win_Id( TxW );
					Link_Window( T_Win_Id );
					Error_Level = 0;
				}
				else {
          Rm( "LdFiles /NWS=1/NBF=1/NR=1/NSW=1/NHA=1/NC=1" );
				}
				if ( Error_Level == 0 ) {
					Rm( "Tag_Build /WW=1" );
				}
			}
		}
		Error_Level = 0;
		T_Win_Id = Window_Id;
		Switch_Win_Id( List_Win_Id );
		Put_Line( Get_Line( ) + "." );
		SendMessage( h_List, wm_ML2_Redraw, 0, 0 );
		Switch_Win_Id( T_Win_Id );
		Switch_Window( Fw );
		Down;
	}

	// reset the display of the tag list
	switch_window(tag_list_win);
	eof;
	if (c_col == 1) {
		up;
	}
	SendDlgItemMessage(h_main_dlg, tag_list_ctrl, WM_ML2_SETLISTBUF, cur_window ,0);
	ListSetCount (tag_list_h, c_line);
	RedrawWindow(tag_list_h, 0, 0, RDW_INVALIDATE);
	tof;
	sendmessage(tag_list_h, LB_SETCURSEL, 0, 0);

	sendmessage(file_list_h, LB_SETCURSEL, 0, 0);
	Destroy_Mew_Dlg (h_dlg);

	if (switch_win_id(list_win_id)) {
		delete_window;
	}
	if (switch_win_id(txw_id)) {
		delete_window;
	}

	switch_win_id(active_window);
	refresh = trefresh;
	return_int = 0;
	return ( );

// **** internal routines ****

check_abort:
	do_break = 0;
	while ( PeekMessage( &msg, 0, 0, 0, PM_REMOVE ) ) {
		if ( msg.message == WM_KEYDOWN ) {
			if ( msg.wparam == VK_ESCAPE ) {
				do_break = 1;
				break;
			}
		}
		if ( msg.message == WM_MEW_DLGRETURN ) {
			if ( msg.hwnd == GetWindow( h_dlg, GW_OWNER ) ) {
				if ( msg.wparam == abort_ctrl ) {
					do_break = 1;
					break;
				}
			}
		}
		if ( !IsDialogMessage( h_dlg, &msg ) ) {
			Translatemessage( &msg );
			Dispatchmessage ( &msg );
		}
	}
	ret;

}  // tag_list_ut

void Tag_List_Tf( )
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	// proc for the tag file button
	int dlg,
			main_dlg = parse_int('/DLG=', mparm_str ),
			active_window = window_id,
			tag_win_num,
			file_win_num,
			h_main_dlg,
			tag_list_h,
			file_list_h;
	int jx;
	int len;

	str ls[ MAX_LINE_LENGTH ];
	str tstr;

	struct DlgCtrl ctrl;

	working;
	ls = menu_item_str( main_dlg, 1, 3 );
	str_to_struct( ctrl, ls );
	h_Main_dlg = ctrl.whandle;
	tag_list_h = GetDlgItem(h_main_dlg, tag_list_ctrl);
	tag_win_num = SendDlgItemMessage(h_main_dlg, tag_list_ctrl, WM_ML2_GETLISTBUF, 0 ,0);
	file_list_h = GetDlgItem(h_main_dlg, file_list_ctrl);
	file_win_num = SendDlgItemMessage(h_main_dlg, file_list_ctrl, WM_ML2_GETLISTBUF, 0 ,0);

/*
beep;
make_message("tag_win_num=" + str(tag_win_num) + " file_win_num=" + str(file_win_num));
read_key;
*/
	switch_window( window_count );
	create_window;

	ls = "DEFAULT";
	return_str = g_tag_tagfile;
	call put_file_in_list;

	tstr = first_global( jx );
	len = length( _TAG_FNAME_GLOB );
	while ( svl( tstr ) ) {
		if ( !jx ) {
			if ( xpos( _TAG_FNAME_GLOB, tstr, 1 ) ) {
				ls = copy( tstr, len + 1, 255 );
				return_str = global_str( tstr );
				call put_file_in_list;
			}
		}
		tstr = next_global( jx );
	}
	qsort_lines( 1, c_line - 1, TRUE, 0, 0, TRUE );
	tof;

	DlgCreate(dlg);
	DlgAddCtrl( dlg, DLG_LISTBOX, "LANG=/W=20FILE=/W=30",
			1, 1,
			65, 8,
			1000, 0, "/INCO=1/WIN=" + str( cur_window ) );

	DlgAddCtrl( dlg, DLG_PushButton, "OK",
			1, 6,
			DLG_STANBTNWIDTH, 0,
			1100, DLGF_DEFBUTTON, "/R=1" );

	DlgAddCtrl( dlg, DLG_PushButton, "Cancel",
			DLG_PosOffset + DLG_StanBtnWidth + 2, DLG_PosOffset,
			DLG_StanBtnWidth, 0,
			1101, 0, "/R=0" );

	DlgAddCtrl( dlg, DLG_PushButton, "&Help",
			30, DLG_PosOffset,
			DLG_StanBtnWidth, 0,
			1102, 0, "/R=2" );

	return_int = DlgExecute( dlg, 1000, "Select Tag File", TAGPROMPT_HELPLINK,
			"", 0);
	working;
	DlgKill(dlg);

	return_str = parse_str( "\x7F" + "FILE=", get_line );

  g_tag_language = parse_str( "\x7F" + "LANG=", get_line );

	delete_window;

	if ( return_int ) {
		switch_window( tag_win_num );
		rm( "tag_find_file /TF=" + return_str );
		if ( return_int ) {
			eof;
			if (c_col == 1) {
				up;
			}
			SendDlgItemMessage(h_main_dlg, tag_list_ctrl, WM_ML2_SETLISTBUF, cur_window ,0);
			ListSetCount (tag_list_h, c_line);
			RedrawWindow(tag_list_h, 0, 0, RDW_INVALIDATE);
			tof;
			sendmessage(tag_list_h, LB_SETCURSEL, 0, 0);
			tag_win_num = cur_window;

			switch_window(file_win_num);
			tof;
// RM("MEERROR^MESSAGEBOX /T=TAG_LIST_TF/M=1665 File=[" + file_name +
// 		"] line=[" + get_line + "]");
			erase_window;
// RM("MEERROR^MESSAGEBOX /T=TAG_LIST_TF/M=1668File=[" + file_name +
// 		"] line=[" + get_line + "]");
			switch_window(tag_win_num);
			TAG_BUILD_FLIST(file_win_num);
			switch_window(file_win_num);
/*
beep;
make_message("cur_window=" + str(cur_window) + " tag_win_num=" + str(tag_win_num) + " file_win_num=" + str(file_win_num));
read_key;
*/
// RM("MEERROR^MESSAGEBOX /T=TAG_LIST_TF/M=1673 File=[" + file_name +
// 		"] line=[" + get_line + "]");
			eof;
			if (c_col == 1) {
				up;
			}
			SendMessage(file_list_h, WM_ML2_SETLISTBUF, cur_window,0);

			ListSetCount (file_list_h, c_line);
			RedrawWindow(file_list_h, 0, 0, RDW_INVALIDATE);

			tof;
			sendmessage(file_list_h, LB_SETCURSEL, 0, 0);
			RM("TAG_LIST_DISPLAY /XM=0/DLG=" + str(main_dlg));

			switch_window(tag_win_num);
			SetWindowText(h_main_dlg, "Tags: " + file_name);

		}
	}
	switch_win_id( active_window );
	return ( );

// **** internal routines ****

put_file_in_list:
	{
		if ( return_str != "" ) {
//			pad_str( ls, 20, " " );
			put_line( "\x7F" + "LANG=" +  ls + "\x7F" + "FILE=" + return_str );
			down;
		}
	}
	ret;

}


void Tag_Scan_Dlg(
		str Title_Str[ 80 ],
		int Make_List //MUST be either 0 or 1
		)
/******************************************************************************
															 Multi-Edit Macro
															 19-Feb-97  23:22

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int List_Count = 0,
//			list_win_id,
//      list_win_num,
			Active_Win_Id = Window_Id,
//			h_dlg,
//			h_path,
//			h_line,
//			h_file,
			Line_Height,
			Font_Height,
			Font_Width,
			DFont,
			Button_Height,
			H,
			Y,
			HTemp,
			Dlg_Unit_X,
			Dlg_Unit_Y,
//			h_list,
			H_Abort,
			File_Ctrl = 1001,
			Path_Ctrl = 1002,
			Line_Ctrl = 1003,
			List_Ctrl = 1004;
//			abort_ctrl = 1005;
			G_H_Path = 0;
			G_H_Line = 0;
			G_H_File = 0;
			G_H_List = 0;

	if ( Make_List ) {
		Switch_Window( Window_Count );
		Create_Window;

//    list_win_num = cur_window;
		g_List_Win_Id = Window_Id;
	}
	g_H_Main_Dlg = Create_Mew_Dlg( Title_Str, "", Frame_Handle, 0 );
	Get_MEW_Dlg_Metrics( g_H_Main_Dlg, Line_Height, Font_Height, Font_Width,
			DFont );

	// This is the formula used in DIALOG.S for default button height
	Button_Height = ( ( dlg_DefBtnHeight * Font_Height ) /8) + 1;
	H = Font_Height + 4;

	HTemp = GetDialogBaseUnits( );
	Dlg_Unit_X = ( HTemp & 0xffff ) / 4;
	Dlg_Unit_Y = ( HTemp >> 16 ) / 8;
	Y  = Dlg_Unit_Y * 4;
/*
	hTemp = BuildMEWButton(g_h_main_dlg, 0, "BT_TAGS_100", 0,
						MBCS_TRANSPARENT | MEWBTN_STATICBUTTON | MEWBTN_SIZETOBITMAP,
						0, font_width, line_height + (dlg_unit_y * 4), 0, 0);

	hTemp = Create_MEW_Ctrl( "STATIC", "Scanning:", 0,
									(font_width * 7), y, 25 * font_width, h,
									g_h_main_dlg, 0, app_handle, 0);
	hTemp = Create_MEW_Ctrl( "STATIC", "", ss_blackframe,
									(18 * font_width), y - 1, 34 * font_width + 2, h + 2,
									g_h_main_dlg, 0, app_handle, 0);
	g_h_path = Create_MEW_Ctrl( "STATIC", "", 0,
									(19 * font_width), y + dlg_unit_y, 32 * font_width, font_height,
									g_h_main_dlg, path_ctrl, app_handle, 0);
	y = y + line_height + (dlg_unit_y * 2);

	hTemp = Create_MEW_Ctrl( "STATIC", "File:", 0,
									(font_width * 7), y, 25 * font_width, h,
									g_h_main_dlg, 0, app_handle, 0);
	hTemp = Create_MEW_Ctrl( "STATIC", "", ss_blackframe,
									(18 * font_width), y - 1, 34 * font_width + 2, h + 2,
									g_h_main_dlg, 0, app_handle, 0);
	g_h_file = Create_MEW_Ctrl( "STATIC", "", 0,
									(19 * font_width), y + dlg_unit_y, 32 * font_width, font_height,
									g_h_main_dlg, file_ctrl, app_handle, 0);
	y = y + line_height + (dlg_unit_y * 2);

	hTemp = Create_MEW_Ctrl( "STATIC", "At line:", 0,
									(font_width * 7), y, 25 * font_width, h,
									g_h_main_dlg, 0, app_handle, 0);
	hTemp = Create_MEW_Ctrl( "STATIC", "", ss_blackframe,
									(18 * font_width), y - 1, 34 * font_width + 2, h + 2,
									g_h_main_dlg, 0, app_handle, 0);
	g_h_line = Create_MEW_Ctrl( "STATIC", "", 0,
									(19 * font_width), y + dlg_unit_y, 32 * font_width, font_height,
									g_h_main_dlg, line_ctrl, app_handle, 0);
*/

	Create_MEW_Ctrl( "STATIC", "Scanning:", 0,
			( Dlg_Unit_X * 4 ), Y,
			25 * Font_Width, H,
			g_H_Main_Dlg, 0, App_Handle, 0 );

	Create_MEW_Ctrl( "STATIC", "", ss_BlackFrame,
			( 11 * Font_Width ), Y - 1,
			34 * Font_Width + 2, H + 2,
			g_H_Main_Dlg, 0, App_Handle, 0 );

	g_H_Path = Create_MEW_Ctrl( "STATIC", "", 0,
								( 12 * Font_Width ), Y + Dlg_Unit_Y,
								32 * Font_Width, Font_Height,
								g_H_Main_Dlg, path_Ctrl, App_Handle, 0 );

	if ( Make_List ) {
		Y = Y + Line_Height + ( Dlg_Unit_Y * 2 );
		Create_MEW_Ctrl( "STATIC", "File:", 0,
										(dlg_unit_x * 4), y, 25 * font_width, h,
										g_h_main_dlg, 0, app_handle, 0);
		Create_MEW_Ctrl( "STATIC", "", ss_blackframe,
										(11 * font_width), y - 1, 34 * font_width + 2, h + 2,
										g_h_main_dlg, 0, app_handle, 0);
		g_h_file = Create_MEW_Ctrl( "STATIC", "", 0,
										(12 * font_width), y + dlg_unit_y, 32 * font_width, font_height,
										g_h_main_dlg, file_ctrl, app_handle, 0);
	}
#ifdef _Mew32_
	DlgCreateBitmapStatic( g_h_main_dlg, "BT_TAGS_100", Font_Width * 47,
			Y + ( !Make_List * ( Dlg_Unit_Y * 2 ) ), 0 );
#else
	BuildMEWButton(g_h_main_dlg, 0, "BT_TAGS_100", 0,
			MBCS_TRANSPARENT | MEWBTN_STATICBUTTON | MEWBTN_SIZETOBITMAP,
			0, Font_Width * 47, Y + ( !Make_List * ( Dlg_Unit_Y * 2 ) ), 0, 0 );
#endif

	Y = Y + Line_Height + ( Dlg_Unit_Y * 2 );
	Create_MEW_Ctrl( "STATIC", "At line:", 0,
			( dlg_Unit_x * 4 ), Y,
			25 * Font_Width, H,
			g_h_main_dlg, 0, app_handle, 0 );

	Create_MEW_Ctrl( "STATIC", "", ss_BlackFrame,
			( 11 * Font_Width ), Y - 1,
			34 * Font_Width + 2, H + 2,
			g_H_Main_Dlg, 0, App_Handle, 0 );

	g_H_Line = Create_MEW_Ctrl( "STATIC", "", 0,
								( 12 * Font_Width), Y + Dlg_Unit_Y,
								32 * Font_Width, Font_Height,
								g_H_Main_Dlg, Line_Ctrl, App_Handle, 0 );

	if ( Make_List ) {
		Y = Y + Line_Height + ( Dlg_Unit_Y * 4 );
		Switch_Win_Id( g_List_Win_Id );
		g_H_List = ListBoxCreate(
						 	 		Cur_Window,          	// The edit buffer/window number
									1,                   	// The starting line in the buffer
									List_Count,          	// The number of lines
									Dlg_Unit_X ,
									Y,
									52 * Font_Width,
									H * 15,
									List_Ctrl,           	// Ctrl id
									0,									 	// Flag bits. See _LB_FLAG_xxxx
									0,                    // Field number to use for  inc search
									g_H_Main_Dlg,         // Parent window
									""										// display string
									);

		Y = Y + ( Line_Height * 14 );

		H_Abort = Create_MEW_Ctrl( "BUTTON", "&Abort",
									bs_Pushbutton | bs_DefPushbutton | ws_TabStop,
									Font_width * 17, y,
									10 * Font_Width, Button_Height,
									g_H_Main_Dlg, abort_Ctrl, App_Handle, 0 );

		SetFocus( H_Abort );
	}
	else {
		SetFocus( g_H_Line );
	}

	EnableWindow( g_H_Main_Dlg, true );
	BringWindowToTop( g_H_Main_Dlg );
	ShowWindow( g_H_Main_Dlg, true );

	Switch_Win_Id( Active_Win_Id );

}  // Tag_Scan_Dlg

int Tag_Scan_Chk_Msg( )
/******************************************************************************
															 Multi-Edit Macro
															 19-Feb-97  23:22

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Ret_Value = 0;

	struct TMsg Msg;

	while ( PeekMessage( &Msg, 0, 0, 0, pm_Remove ) ) {
		if ( Msg.Message == wm_Keydown ) {
			if ( Msg.WParam == vk_Escape ) {
				Ret_Value = 1;
				break;
			}
		}
		if ( Msg.HWnd == GetWindow( g_H_Main_Dlg, gw_Owner ) ) {
			if ( Msg.Message == wm_MEW_DlgReturn ) {
				if ( Msg.WParam == abort_Ctrl ) {
//					beep;
					Ret_Value = 1;
					break;
				}
			}
		}

		if ( !IsDialogMessage( g_H_Main_Dlg, &Msg ) ) {
			Translatemessage( &Msg );
			Dispatchmessage ( &Msg );
		}
	}
	return ( Ret_Value );

}  // Tag_Scan_Chk_Msg

macro Tag_Build trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:24

	Function: Determines the correct macro to run (to build tags) for the given
						file based on the language type setup from its extension.

	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str MStr = MParm_Str;
	str TStr;
	str Language;
	str LanguageRec[ max_Line_Length ];

 	int SavUndo 		 = Undo_Stat;
	int TRefresh 	 	 = Refresh;
	int	SavTabExpand = Tab_Expand;
	int Tm 					 = System_Timer;
	int Ww 					 = Parse_Int( "/WW=", MParm_Str );
	int	Src_Win 		 = Window_Id;
	int	Work_Win;
	int	Sl;

	Tab_Expand = true;

	if ( !Ww ) {
		Tag_Scan_Dlg( "Scan Tags For Current File", false );
		Tag_Scan_Chk_Msg( );
	}

	MStr = "/HLINE=" + Str( g_H_Line ) + MStr;

	int H_File = g_H_File;

	Refresh = false;
//	keyword_highlighting = FALSE;
	Undo_Stat = false;
	Set_Global_Int( "~obj_tree_build", 1 );

	Mark_Pos;
	Tof;
	Working;
	if ( Ww ) {
//		if ( H_File ) {
//			SetWindowText( h_file, truncate_path( file_name ) );
//		}
	}
	else {
		if ( g_h_path ) {
			SetWindowText( g_h_path, Truncate_Path( File_Name ) );
		}
	}
	Rm( "Tag_Find_File /C=1" + MStr );
//DebugLog( 1, "Tag_Build", "%d ["%s]", window_id. get_line );
	Work_Win = Cur_Window;

	g_TagWin = Window_Id;
	g_TagAdded = false;
	Switch_Win_Id( Src_Win );

	if ( LangGetRecord( Language, LanguageRec ) == _noError ) {
		TStr = Parse_Str( "\x7F" + _db_lang_FindTagMac + "=", LanguageRec );
	}
	if ( Svl( TStr ) == 0 ) {
		if ( Svl( Language ) != 0 ) {
			TStr = Copy( Language, 1, 8 ) + "^" + Copy( Language, 1, 3 ) + "FindTag";
		}
	}
	if ( Svl( TStr ) != 0 ) {
		Error_Level = 0;
    Rm( TStr + " /TAG=1" );
	}
	if ( Error_Level ) {
		if ( XPos( " " + Caps( Language ) + " ", xbase_Langs, 1 ) ||
				XPos( "." + Caps( Copy( Language, 1, 4 ) ), ev_Dialects, 1 ) ) {
			Rm( "Tag_B_XBase /TAG=1" );
  	}
		else if ( Language == "ASM" ) {
	 		Rm( "Tag_B_Asm /TW=" + Str( Work_Win ) + MStr );
		}
		else if ( ( Language == "PARADOX" ) || ( Language == "PAL" ) ) {
	 		Rm( "Tag_B_Pal /TW=" + Str( Work_Win ) + MStr );
		}
  	else if ( ( Language == "DFWIN" ) || ( Language == "DATAFLEX" ) ) {
    	Rm( "Tag_B_DfWin /TAG=1" );
		}
	}
	Error_Level = 0;
	Rm( "Tag_B_Explicit" );

	Switch_Window( Work_Win );
	if ( g_TagAdded ) {
		if ( Parse_Int( "/SORT=", g_Tag_Config ) ) {
			Eof;
			sl = c_line;
			Find_Text( "^" + tg_Start_File, 0, _regExp | _backward );
			QSort_Lines( C_Line + 1, Sl, 1, 1, max_Line_Length, 0 );
		}
	}
	else {
		Up;
		Del_Line;
	}
	Switch_Win_Id( Src_Win );
	Goto_Mark;

	if ( ww ) {
		if ( H_File ) {
			SetWindowText( H_File, "" );
		}
	}
	else {
		Make_Message( "Tag scanning took " +
				Str( ( ( System_Timer - Tm ) * 10 ) / 182 ) + " seconds." );
		Destroy_Mew_Dlg( g_h_main_dlg );
	}
	g_TagWin = 0;
	g_TagAdded = false;
	Undo_Stat = SavUndo;
	Tab_Expand = SavTabExpand;
	Refresh = TRefresh;

}  // Tag_Build

void TagAddTag(
		str TagId,
		str TagObject,
		str TagStr
		)
/******************************************************************************
															 Multi-Edit Macro
															 09-Jan-97  15:06

	Function: Add the passed tag information to the current tag file.
	Entry   : `entry`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	int SavWinId = Cur_Window;

	if ( Switch_Win_Id( g_TagWin ) ) {
		Goto_Col( 1 );
		Put_Line( TagId + "\t" + TagObject + "\t" + TagStr );
		Down;
		Switch_Window( SavWinId );
		g_TagAdded = true;
	}
}  // TagAddTag

void TagShowProgress( int LineNo )
/******************************************************************************
															 Multi-Edit Macro
														 01-10-1997--01  00:32

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	if ( g_H_line ) {
		SetWindowText( g_H_Line, str( LineNo ) );
  	ProcessMsgQueue( 10 );
	}
}  // TagShowProgress

void Tag_B_Explicit( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Jan-97  14:43

	Function: Scans for explicit tags (@METAGS tag_id).  Called by Tag_Build.
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	str TagId[ 100 ];
	str TStr;

	Tof;
	while ( Find_Text( "\x40" + "METAGS", 0, 0 ) ) {
		Forward_Till( " \t\xFF" );
		Forward_Till_Not( " \t\xFF" );
		TagId = Get_Word( " \t\xFF" );
		First_Word;
		TStr = Get_Word( "" );
		TagAddTag( TagId, "expicit_tag", TStr );
		Eol;
	}
}  // Tag_B_Explicit

str Tag_B_XBase(
		int Tag			= Parse_Int( "/TAG=", MParm_Str ),
		int SrchFwd	= Parse_Int( "/F=", MParm_Str ),
		str ParmStr	= MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Jan-97  12:53

	Function: Builds tags for xBase files. (Needed for Evolve support).
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	int savRefresh = refresh;
	int srchDir 	 = _BACKWARD;
	int found;
	int jx;

	str	tstr;
	str object[ 40 ];
	str	tagId[ 100 ];
	str findStr;
	str types;
	str endClass;

	refresh = FALSE;
	if ( tag ) {
		// Do tag scan
		findStr = "(proc)|(func)|(method)|(class)|(access)|(assign)";
		types = " static init exit ";
		endClass = "(endclass)|(end class)";
		tof;
		srchDir = 0;
  	// mod to create a tag from the .prg file name
  	TagAddTag( Truncate_Path( Truncate_Extension( file_name ) ), "FILE", File_Name );
		TagShowProgress( c_line );
		while ( TRUE ) {
			call do_search;
			if ( found ) {
				TagAddTag( tagId, object, tstr );
			}
			else {
				break;
			}
		}
	}
	else {
		// Do function find
		findStr = "(proc)|(func)|(method)";
		if ( srchFwd ) {
			srchDir = 0;
		}
		call do_search;
	}
	refresh = savRefresh;
	return ( return_str = tagId );


	// **** Internal routines ****


do_search:
	while ( found = find_text( findStr, 0, srchDir | _REGEXP ) ) {
		tagId = "";
		if ( tag ) {
			TagShowProgress( c_line );
		}
		if ( ( GetStatusAtCursor( ) & ( _GSAC_Comments | _GSAC_String ) ) == 0 ) {
			// Not in a comment or quote
			jx = c_col;
			first_word;
			object = lower( get_word( " \t\xFF{" ) );
			if ( xpos( " " + object + " ", types, 1 ) ) {
				object += "_";
				word_right;
			}
			else if ( object == "create" ) {
				object = "";
				word_right;
			}
			else {
				object = "";
				first_word;
			}
			if ( jx == c_col ) {
				object += lower( get_word( " \t\xFF{" ) );
				word_right;
				tagId = get_word( " \t\xFF(" );
				mark_pos;
				first_word;
				tstr = get_word( "" );
				goto_mark;
				if ( !srchDir ) {
					if ( object == "class" ) {
						// Skip to end of class definition
						find_text( endClass, 0, _REGEXP );
					}
				}
				break;
			}
			goto_col( jx );
		}
		if ( srchDir ) {
			left;
		}
		else {
			right;
		}
	}
	ret;

}  // tag_b_xbase

macro Tag_B_DfWin trans2
/****************************Multi-Edit Macro********************************

 NAME:         tag_b_dfwin

 DESCRIPTION:  Builds tags for DFWIN.     Must be called by TAG_BUILD.
               DataFlex 3.0x for Windows
 PARAMETERS:

 RETURNS:

*****************************09-23-91 03:28pm*******************************/
{

	int	jx;

	str	tstr,
      object_str[40],     // added to hold object string
			fn[128] = truncate_path( file_name ),
			tag_id[100];

	refresh = FALSE;

  reg_exp_stat = TRUE;
	ignore_case = TRUE;

	tof;

  while( search_fwd( "{PROCEDURE}|{FUNCTION}|{OBJECT}|{CLASS}|{PROPERTY}|{#REPLACE}|{#COMMAND}[ \t;]|$", 0 ) ) {
		if( c_col != 1 ) {
			left;
      if(!xpos(cur_char,' #|9|255',1) ) {
				right;
				right;
				continue;
			}
			right;
		}
		jx = c_col;
    if (search_bwd('//', 1)) {
			eol;
			continue;
		}
		goto_col(c_col);
		TagShowProgress( c_line );
    object_str = caps(get_word(' |9|255;'));
		first_word;
    if ( jx != c_col ) {             //if object_str and first word are not the same
      tag_id = get_word(' |9|255'); //then first word is tag_id
		}
		else {
      if ( object_str == "PROPERTY" ) { // If PROPERTY, skip the type to get name.
        word_right;
      }
      if ( object_str == "PROCEDURE" ) { // If PROCEDURE, check to see if it's a PROCEDURE SET and compensate.
        word_right;
        tag_id = caps(get_word(' |9|255;'));
        if ( tag_id == "SET" ) {
          word_right;
          tag_id = caps(get_word(' |9|255;'));
        }
      }
      else {
        word_right;
        tag_id = caps(get_word(' |9|255;'));
      }
      if ( object_str == "#REPLACE" ) {
          word_right;
          tag_id = caps(get_word(' |9|255;'));
      }
      if ( object_str == "#COMMAND" ) {
          word_right;
          tag_id = caps(get_word(' |9|255;'));
      }
    }
		first_word;
		tstr = get_word('');
		eol;
    if ( tag_id != '' ) {                // process only valid tag id's
      call process_tag;
    }
	}
	return ( );

	// **** Internal routines ****

process_tag:
	TagAddTag( tag_id, object_str, tstr );
	ret;

}  // tag_b_dfwin

macro Tag_B_Pal trans2
/****************************Multi-Edit Macro********************************

 NAME:         tag_b_pal

 DESCRIPTION:  Builds tags for Paradox.     Must be called by TAG_BUILD.

 PARAMETERS:

 RETURNS:

*****************************09-23-91 03:28pm*******************************/
{

	int	jx;

	str	tstr,
			fn[128] = truncate_path( file_name ),
			tag_id[100];

	refresh = FALSE;

	reg_exp_stat = TRUE;
	ignore_case = TRUE;

	tof;
	while ( search_fwd( 'proc[ |9]', 0 ) ) {
		TagShowProgress( c_line );
		jx = c_col;
		first_word;
		if( jx == c_col ) {
			forward_till( ' |9|255' );
			forward_till_not( ' |9|255' );
			tag_id = get_word( ' |9|255(' );
			if( caps(tag_id) == 'CLOSED' ) {
				word_right;
				tag_id = get_word( ' |9|255(' );
			}
			first_word;
			tstr = get_word('');
			call process_tag;
		}
		else
			eol;
	}
	return ( );

	// **** Internal routines ****

process_tag:
	TagAddTag( tag_id, '', tstr );
	ret;

}  // tag_b_pal

macro Tag_B_Asm trans2
/****************************Multi-Edit Macro********************************

 NAME:         tag_b_asm

 DESCRIPTION:  Builds tags for ASM.     Must be called by TAG_BUILD.

 PARAMETERS:

 RETURNS:

*****************************09-23-91 03:28pm*******************************/
{

	int	tag_labels = parse_int( "/AL=", g_tag_config ),
			jx;

	str	tstr,
			object_str[40],     // added to hold object string
			fn[128] = truncate_path( file_name ),
			tag_id[100];

	refresh = FALSE;

	reg_exp_stat = TRUE;
	ignore_case = TRUE;

  if ( tag_labels ) {
    tof;
    while (search_fwd("%[~ \t]?*:[ \t;]|$", 0)) {
//      eol;
/*
make_message("found [" + get_line + "]");
read_key;
*/
      goto_col( length( found_str ) );
			TagShowProgress( c_line );
      if ( xpos( ";", get_line, 1 ) ) {
        if ( xpos( ";", get_line, 1 ) < c_col ) {
          continue;
        }
      }
/*
make_message("saving [" + get_line + "]");
read_key;
*/
      object_str = "LABEL";
      tstr = get_line;
      goto_col( 1 );
      tag_id = get_word( ": \t" );
      word_right;
      if ( xpos( "" + get_word(" \t") + "",
					"DBDWDDEQUPROCSTRUCRECORDUNIONLABELMACRO", 1 ) ) {
        eol;
        continue;
      }
      eol;
			TagAddTag( tag_id, object_str, tstr );
    }
  }
	tof;
	while ( search_fwd( "{PROC}|{STRUC}|{RECORD}|{UNION}|{LABEL}|{MACRO}|{EQU}|{DB}|{DW}|{DD}[ \t;]|$", 0 ) ) { // added equ, db, dw, dd
		if ( c_col != 1 ) {
			left;
			if ( !xpos( cur_char, " \t\xFF", 1 ) ) {
				right;
				right;
				continue;
			}
			right;
		}
		jx = c_col;
		if ( search_bwd( ";", 1 ) ) {
			eol;
			continue;
		}
		goto_col( c_col );
		TagShowProgress( c_line );
		object_str = caps( get_word( " \t\xFF;" ) ); // changed tag_id to object_str
		first_word;
		if ( jx != c_col ) {   //if object_str and first word are not the same
			tag_id = get_word( " \t\xFF" );  //then first word is tag_id
		}
		else {
			if ( ( object_str == 'DB' ) ||       // ignore blank tag id's if
					 ( object_str == 'DW' ) ||       // tag type is db, dw or dd
					 ( object_str == 'DD' ) ) {      //
				tag_id = "";                     //
			}
			else {                           // otherwise tag_id is next word
				word_right;
				tag_id = get_word( " \t\xFF;" );
			}                                  //
		}
		first_word;
		tstr = get_word('');
		eol;
		if ( tag_id != '' ) {                // process only valid tag id's
      if ( tag_labels ) {
        if ( object_str == "LABEL" ) {
          object_str += " directive";
        }
      }
			TagAddTag( tag_id, object_str, tstr );
		}
	}
}  // tag_b_asm

macro TagFilePrompt
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:11

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str tstr[max_line_length];
	int dlg = parse_int("/DLGHANDLE=", mparm_str);
	int tid = window_id;
	int tr = refresh;
	int textid = parse_int("/FIELD=", mparm_str);
	int result;
	int flags = _FP_FLAG_TAG_FILES | _FP_FLAG_FTO;

	refresh = false;
	GetDlgItemText(dlg, textid, tstr, max_line_length );
	result = FileNamePrompt( tstr,"Select Files To Scan", "FILE_HISTORY", TAGWILD_HELPLINK, flags );
	if ( Result ) {
		if ( Flags & _FP_FLAG_TAGS ) {
			Switch_Win_Id( Result );
			tof;
      tstr = Get_Line;
      if(xpos(" ", tstr, 1))
      {
        tstr = '"' + tstr + '"';
      }
			down;

			while(!at_eof)
			{
        if(xpos(" ",truncate_path(get_line),1))
        {
          tstr += ";\"" + Truncate_Path(Get_Line) + '"';
        }
        else
        {
          tstr += ";" + Truncate_Path(Get_Line);
        }
				down;
			}
      delete_window;
//     window_attr=0;
//     make_window_visible(1);
		}
		SetDlgItemText(dlg, textid, tstr );
	}

	switch_win_id( tid );
	refresh = tr;
	return_int = 0;
}

macro Tag_Scan_Files trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 19-Feb-97  13:39

	Function: Tag scan multiple files via Dos wildcard

	Entry   : /F=str	- Wildcard file spec.  If /F= not passed, the user is
											prompted for the wildcard spec.

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int trefresh = refresh;
	int t_search_attr = file_search_attr;
	int jx,
			first_find,
			ow = window_id,
			tw_id = window_id,
			scan_level = 0,
			do_break = 0,
			x = 5, y = 4, w = 65, l = 14,
			big_str_pos,
			uo = parse_int( "/WU=", g_tag_config ),
			sd = global_int( "TAG_SCAN_DIRS" );
	int fScan;
  int Lock;

	str fstr[ 260 ] = "",
			big_str[ MAX_LINE_LENGTH ],
			path_str,
			tstr,
			search_path[260];            // solve subdirectory problems


	refresh = FALSE;

	set_global_int( "MENU_LEVEL", global_int( "MENU_LEVEL" ) + 1 );
	// Create temporary window for loaded files to scan
	switch_window( window_count );
	create_window;
	tw_id = window_id;
	return_str = parse_str( "/F=", mparm_str );
	if ( return_str == "" ) {
		jx = parse_int( "/#=", global_str( "TagHistory" ) );
		return_str = global_str( "TagHistory" + str( jx ) );
		call prompt;
		if ( !return_int ) {
			goto exit;
		}
	}

  struct WIN32_FIND_DATA NewFd;
  struct DOS_FIND_DATA 	 OldFd;

  int hFindFile = 0;
	int t_win_id 	= 0;

	// Create scan dialog
	tag_scan_dlg( "Wild Card Tag Scan", TRUE );

	// this stuff handles multiple filespecs separated by spaces
	big_str = return_str;

	path_str = "";

  FixFileList( big_str, 1 );

	// take care of multiple file specs separated by semicolons
//  while ( big_str_pos = xpos( " ", big_str, 1 ) ) {
//    big_str = copy( big_str, 1, big_str_pos - 1 ) + ";" +
//              copy( big_str, big_str_pos + 1, MAX_LINE_LENGTH );
//  }
	while ( big_str_pos = xpos( ";" , big_str, 1 ) ) {
		return_str = copy( big_str, 1, big_str_pos - 1 );
		if ( get_path( return_str ) != "" ) {
			path_str = get_path( return_str );
		}
		else {
			return_str = path_str + return_str;
		}
		big_str = copy( big_str, big_str_pos + 1, MAX_LINE_LENGTH );
		call do_scan;
	}
	return_str = big_str;
	if ( get_path( return_str ) == "" ) {
		return_str = path_str + return_str;
	}
	call do_scan;

	Destroy_Mew_Dlg( g_h_main_dlg );

	if ( switch_win_id( g_list_win_id ) ) {
		delete_window;
		g_list_win_id = 0;
	}

exit:
	set_global_int("MENU_LEVEL", global_int("MENU_LEVEL") - 1 );
	if ( switch_win_id( tw_id ) ) {
		delete_window;
	}
	switch_win_id( ow );
	refresh = trefresh;
	Tag_Save_TagFiles( );
	return ( );

// **** Internal routines ****

do_scan:
	{
		first_find = TRUE;
		++scan_level;
		fstr = fexpand( return_str );

		SetWindowText( g_h_path, fstr );
		working;
		// Scan subdirectories
		if ( sd ) {
			hFindFile = FindFirstFile( get_path( fstr ) + "*.*", &newFd, &oldFd );
			if ( hFindFile ) {
				do {
					call check_abort;
					if ( do_break ) {
						break;
					}
					if ( newFd.dwFileAttributes & 0x10 ) {
						if ( ( newFd.cFileName != "." ) && ( newFd.cFileName != ".." ) ) {
							set_global_int( "SCAN_REC_" + str( scan_level ), hFindFile );
							set_global_str( "SCAN_NAME_" + str( scan_level ), fstr );
							struct_to_str( tstr, oldFd );
							set_global_str( "SCAN_OLDR_" + str( scan_level ), tstr );

							return_str = get_path( fstr ) + newFd.cFileName + "\\" +
									truncate_path( fstr );
							call do_scan;
							hFindFile = global_int( "SCAN_REC_" + str( scan_level ) );
							fstr = global_str( "SCAN_NAME_" + str( scan_level ) );
							tstr = global_str( "SCAN_OLDR_" + str( scan_level ));
							str_to_struct( oldFd, tstr );
							first_find = 1;
						}
					}
				} while ( FindNextFile( hFindFile, &newFd, &oldFd ) );
				FindClose( hFindFile );
			}
		}
		SetWindowText( g_h_path, fstr );

		search_path = get_path( fstr );     // solve subdirectory problems

		hFindFile = FindFirstFile( fstr, &newFd, &oldFd );
		if ( hFindFile ) {
			do {
				call check_abort;
				if ( do_break ) {
			 		break;
				}
				if ( newFd.dwFileAttributes & 0x10 ) {  // Directory?
					continue;
				}
				t_win_id = window_id;
				switch_win_id( g_list_win_id );
				eof;
				if ( c_col > 1 ) {
					down;
				}
//        SendMessage( g_h_list, WM_SETREDRAW, 0, 0);
        Lock = LockWindowUpdate( g_h_List );
				if ( first_find ) {
					put_line( fstr );
					SendMessage( g_h_list, LB_ADDSTRING, 0, 0 );
					first_find = FALSE;
					down;
				}
				put_line( "  " + newFd.cFileName );
				SendMessage( g_h_list, LB_ADDSTRING, 0, 0 );
				SendMessage( g_h_list, LB_SETCURSEL, c_line - 1, 0);
//        SendMessage( g_h_list, WM_SETREDRAW, 1, 0);
        if ( Lock ) {
          LockWindowUpdate( 0 );
        }
        SendMessage( g_h_list, WM_ML2_REDRAW,0,0 );
				switch_win_id( t_win_id );
				SetWindowText( g_h_file, newFd.cFileName );
				fScan = TRUE;
				if ( uo ) {                     // Update changed files only

					int tt = oldFd.time;
					int tn;

					rm( "Tag_Find_File /F=1/FN=" + search_path + newFd.cFileName );
					if ( return_int ) {
						tn = parse_int( "\xFE" + "DT=", get_line( ) );
						if ( tt == tn ) {           // because user might have backed
							switch_win_id( g_list_win_id );
							put_line( get_line + "  ...file not changed" );
							SendMessage( g_h_list, WM_ML2_REDRAW, 0, 0 );
							switch_win_id( tw_id );
							fScan = FALSE;
						}
					}
				}
				if ( fScan ) {
					return_str = search_path + newFd.cFileName;
      		switch_win_id( tw_id );
					if ( switch_file( return_str ) ) {
						t_win_id = cur_window;
      			switch_win_id( tw_id );
						link_window( t_win_id );
					}
					else {
            rm( "LdFiles /NWS=1/NBF=1/NR=1/NSW=1/NHA=1/NC=1" );
					}
					switch_win_id( g_list_win_id );
					put_line( get_line + "." );
					SendMessage( g_h_list, WM_ML2_REDRAW, 0, 0 );
					switch_win_id( tw_id );

					if ( error_level == 0 ) {
						rm( "Tag_Build /WW=1/DT=" + str( oldFd.time ) +
								"/HDLG=" + str( g_h_main_dlg ) + "/HLINE=" + str( g_h_line ) +
								"/HFILE=" + str( g_h_file ) );
					}
				}
				error_level = 0;
			} while ( FindNextFile( hFindFile, &newFd, &oldFd ) );
			FindClose( hFindFile );
		}
		set_global_str( "SCAN_REC_" + str( scan_level ), "" );
		set_global_str( "SCAN_NAME_" + str( scan_level ), "" );
		--scan_level;
	}
	ret;


prompt:
	{
		str f[ MAX_LINE_LENGTH ] = return_str;
		int active_window = window_id;

		int dlg, result;

		DlgCreate(dlg);

		DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_TAGS_104", 1, 1, 0,0,-1,0, "" );
		DlgAddCtrl( dlg, DLG_Static, "&File(s):", 8, 2, 0, 2,-1,0, "" );
		DlgAddCtrl( dlg, DLG_Text, return_str, DLG_PosOffset + 10, DLG_PosOffset, 50, 0, 1000, 0, "/ML=" + str(max_line_length) + "/HISTORY=TAGHISTORY" );
		DlgAddCtrl( dlg, DLG_PushButton, "...", 69, DLG_PosOffset, 0, 0, 120, 0, "/R=120/M=TagFilePrompt /FIELD=1000" );
		DlgAddCtrl( dlg, DLG_CheckBox, "&Scan subdirectories", 10, DLG_PosOffset + 2, 0, 0,2000,0, "" );
		DlgSetInt(dlg, 2000, sd );
		DlgAddCtrl( dlg, DLG_CheckBox, "&Changed files only", DLG_PosOffset, DLG_PosOffset + 1, 0, 0,2001,0, "" );
		DlgSetInt(dlg, 2001, uo );
		DlgAddCtrl( dlg, DLG_PushButton, "OK", 8, DLG_PosOffset + 2, DLG_StanBtnWidth,0,110,0, "/R=1" );
		DlgAddCtrl( dlg, DLG_PushButton, "Cancel", 20, DLG_PosOffset, DLG_StanBtnWidth,0,111,0, "/R=0" );
		DlgAddCtrl( dlg, DLG_PushButton, "&Help", 62, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=2" );

		result = DlgExecute( dlg, 1000,"Wildcard Tag Scan", TAGWILD_HELPLINK,"", 0 );
		return_int = result;
		switch_win_id( active_window );

		return_str = f;
		if ( return_int ) {
			return_str = DlgGetStr( dlg, 1000 );
			sd = DlgGetInt( dlg, 2000 );
			uo = DlgGetInt( dlg, 2001 );
			set_global_int( "TAG_SCAN_DIRS", sd );
		}
		DlgKill(dlg);
	}
	ret;


Check_Abort:
	if ( Tag_Scan_Chk_Msg( ) ) {
		if ( VerifyDlg( "Abort tag scanning?", "", "", 0, True ) == id_std_Yes ) {
			Make_Message( "Scan aborted." );
			Do_Break = True;
		}
	}
	ret;

}  // tag_scan_files

void Tag_Init_TagFiles( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 19-Feb-97  22:27

	Function: Setup tagfile globals for every language
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int OrgWin 	 = Window_Id;
	int TRefresh = Refresh;
	int FirstRec = 0;
	int NumRec;
	int CfgWin;

	str Record[ max_Line_Length ];
	str Language;
	str FName;

	Refresh = false;
  DbGetPage( _configFile, _db_lang_Page, FirstRec, NumRec );
	if ( NumRec ) {
		CfgWin = Cur_Window;
		while ( NumRec-- ) {
			Record = Get_Line_From_Win( FirstRec++, CfgWin );
			// Update language global
			Language = Parse_Str( "\x7F" + _db_lang_Type + "=", Record );
			Set_Global_Str( _langRecGlob + Language, Record );
			// Update tag filename global
			FName = Parse_Str( "\x7F" + _db_lang_Tagfile + "=", Record );
//			FName = TranslateCmdLine( FName, "" );
			Set_Global_Str( _tag_FName_Glob + Language, FName );
		}
	}
	Switch_Win_Id( OrgWin );
	Refresh = TRefresh;

}  // Tag_Init_Tagfiles

macro Tag_Init trans2
/******************************************************************************
															 Multi-Edit Macro
															 19-Feb-97  23:02

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( !Length( g_Tag_Config ) || Parse_Int( "/REINIT=", MParm_Str ) ) {

		int Ow 				= Window_Id;
		int TRefresh 	= Refresh;

		Refresh = false;
		// Init tagfile globals if needed
		if ( !Length( g_Tag_Config ) ) {
			Tag_Init_Tagfiles( );
		}
		Return_Int = LocateDbPage( _configFile, _db_metags_Page, 1 );
		g_Tag_Config = Get_Line( );
		Return_Str = Parse_Str( "/DF=", g_Tag_Config );
		g_Tag_Tagfile = TranslateCmdLine( Return_Str, "" );
		// Save config file if changed
		if ( File_Changed ) {
			Save_File;
		}
		Switch_Win_Id( Ow );
		Refresh = TRefresh;
	}
}  // Tag_Init

macro Tag_Configure no_break
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:26

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int ow = window_id;
	int SavRefresh = Refresh;
	Refresh = False;

	str TStr = g_tag_config;

  int dlg = parse_int("/DLG=", mparm_str);
  int m = parse_int("/M=", mparm_str);
  int res = parse_int("/RES=", mparm_str);
  int offs=0;

  switch ( m ) {
    case 0 :
      call _buildCtrls;
      call _EndDlg;
      DlgKill( dlg );
      return_int = 0;
      break;

    case 1 :
      offs=1;
      call _BuildCtrls;
      return_str = "/H=" + tagConfig_HelpLink;
      break;

    case 2 :
      call _EndDlg;
      break;
  }

	switch_win_id( ow );
	Refresh = SavRefresh;
  return();



_BuildCtrls:
  if(!dlg)
    DlgCreate(dlg);
	return_str = parse_str( "/DF=", tstr );
	if ( return_str == "" ) {
		return_str = "METAGS.TAG";
	}
	DlgAddCtrl( dlg, DLG_BITMAPSTATIC, "BT_TAGS_100",
      1, 1+offs,
			0, 0,
			1100, 0, "" );

	DlgAddCtrl( dlg, DLG_STATIC, "&Default tag file:",
      8, 1+offs,
			0, 0,
			1101, 0, "" );
	DlgAddCtrl( dlg, DLG_TEXT, return_str,
      DLG_POSOFFSET + 16, DLG_PosOffset,
      35, 0,
      1102, 0, "/ML=260" );

  DlgAddCtrl( dlg, DLG_BLACKRECT, "",
      1, 3+offs,
			61, 5,
			1200, 0, "");

  DlgAddCtrl( dlg, DLG_CheckBox, "&Wild-card scan updates only changed files",
			DLG_POSOFFSET, DLG_POSOFFSET,
			0, 0,
			1106, 0, "" );
  DlgSetInt( dlg, 1106, parse_int( "/WU=", tstr ) );

  DlgAddCtrl( dlg, DLG_CheckBox, "&Browse files first", DLG_PosOffset, DLG_PosOffset + 1,0,0,1107,0,"");
  DlgSetInt( dlg, 1107,parse_int("/EB=", tstr));

  DlgAddCtrl( dlg, DLG_CheckBox, "&Store scanned file paths in tag file", DLG_PosOffset, DLG_PosOffset + 1,0,0,1108,0,"");
  DlgSetInt( dlg, 1108,parse_int("/SP=", tstr));

  DlgAddCtrl( dlg, DLG_CheckBox, "S&ort tags", DLG_PosOffset, DLG_PosOffset + 1,0,0,1109,0,"");
  DlgSetInt( dlg, 1109,parse_int("/SORT=", tstr));

  DlgAddCtrl( dlg, DLG_CHECKBOX, "Tag all labels in &ASM files",
			DLG_POSOFFSET, DLG_POSOFFSET + 1,
			59, 0,
			1105, 0, "" );
  DlgSetInt( dlg, 1105, parse_int( "/AL=", tstr ) );

  if(m==0)
  {
    DlgAddCtrl( Dlg, dlg_PushButton, "OK",
        1, dlg_PosOffset + dlg_Units + 24,
        dlg_StanBtnWidth, 0,
        go_Ctrl, dlgf_DefButton, "/R=1" );

    DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
        dlg_PosOffset + 13, dlg_PosOffset,
        dlg_StanBtnWidth, 0,
        done_Ctrl, 0, "/R=0" );

    DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
        dlg_PosOffset + 35, dlg_PosOffset,
        dlg_StanBtnWidth, 0,
        help_Ctrl, 0, "/R=2" );

    res= DlgExecute( Dlg, 1102, "Multi-Tags Configuration", tagConfig_HelpLink, "", 0 );
  }
  ret;

_EndDlg:
  if(res)
  {

    Return_Int = LocateDbPage( _configFile, _db_metags_Page, 1 );

    if ( Return_Int ) {
      Put_Line( "\f" + _DB_METAGS_PAGE + " /DF=" + DlgGetStr( dlg, 1102 ) +
          "/AL=" + str( DlgGetInt( dlg, 1105 ) ) +
          "/WU=" + str( DlgGetInt( dlg, 1106 ) ) +
          "/EB=" + str( DlgGetInt( dlg, 1107 ) ) +
          "/SP=" + str( DlgGetInt( dlg, 1108 ) ) +
          "/SORT=" + str( DlgGetInt( dlg, 1109 ) )
					);
		}
		rm( "Tag_Init /REINIT=1" );
	}
  ret;

}  // Tag_Configure

macro Tag_Install
/******************************************************************************
															 Multi-Edit Macro
															 20-Feb-97  01:26

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	rm("MEERROR^MessageBox /M=To complete the installation of Multi-Tags, we suggest that you select the buttons to automatically create User menu and keymap entries.  Hit <F1> from the configure dialog for detailed info.");
	rm("tag_configure");
}
