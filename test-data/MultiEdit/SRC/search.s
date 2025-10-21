macro_file Search;
/******************************************************************************
														 Multi-Edit Macro File
															 27-Aug-97  12:57

	Function: Search related macros.
	Author  : Dan Hughes

 	$Header: /MeWin32/Src/search.s 49    3/31/98 11:34p Dan $

	S_And_R						- The general purpose search and search/replace macro.
	Search_List 			- Brings up the list of occurrences created by search.
	Srch_Across_Line	- Performs Word/Phrase search
	Parse_Phrase      - Used by SRCH_ACROSS_LINE to ...
	Repl_Across_Line	- Performs Word/Phrase replace
	Search						- This is the user interface for a SEARCH.
	S_Repl						- This is the user interface for a SEARCH AND REPLACE.
	RepSrch						- This repeats the last search or search/replace.
	Fs								- The interface to multi-file search
	FileSearch				- Performs the actual multi-file search

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Win32.sh
#include Messages.sh
#include MewLib32.sh

#include Search.sh
#include MeTools.sh
#include Mew_Dlgs.sh
#include MewList2.sh
#include Dialog.sh
#include MewHelp.sh
#include Mew.sh
#include RegExp.sh
#include StdDlgs.sh
#include ComCtlx.sh
#include ResWin.sh
#include project.sh
#include Window.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

#define hc_SrPromptDlg			""
#define hc_SearchDlg        "Search, text"
#define hc_Find             "Search, text"
#define hc_Replace          "Replace, text"
#define hc_FileFind         "File, search"
#define hc_FileReplace			"File, replace"
#define hc_GEHighlight			"Hilite, search"
#define hc_SearchOptions    "Search, options, customize"

#define hc_FoundList        "Search, list occurrences"
#define hc_FileList         "Search, found list"

#define hc_FindDef          "Search, defaults"
#define hc_ReplaceDef       "Replace, defaults"
#define hc_FileFindDef      "Search, file, defaults"
#define hc_FileReplaceDef   "Customize, multi-file replace, defaults"

// Export list constants
#define _slFileName  		"SRLST.TMP"     // Search list filename
#define _fsFileName  		"MEFIND.TMP"    // File search list filename
#define _xlFileName			"XLIST.TMP"     // Default export list filename

#define _sl_Hdr  				"\x7F@\xFE="    // Search list header string
#define _sl_Path    		"\x7F" + "FP="  // File search path parse string
#define _sl_File    		"\x7F" + "FN="  // File search name parse string
#define _sl_LineNo			"\x7F" + "LN="
#define _sl_Data				"\x7F" + "T="
#define _sl_SearchStr		"\x7F" + "SS="
#define _sl_Flags				"\x7F" + "SF="
#define _sl_NumFiles		"\x7F" + "#F="
#define _sl_NumFound		"\x7F" + "#S="  // Found count
#define _sl_CheckMark		"\x7F" + "CM="

// Search Tabbed dialog control constants
#define id_st_TabBar				88

// Search Option dialog control constants
#define id_sopt_AllBtnCB 		501
#define id_sopt_FsLstHideCB 502
#define id_sopt_SLstHideCB	503

// Search dialog controls constants
#define Repl_Ctrl           1001
#define Skip_Ctrl           1003
#define Cancel_Ctrl         1002
#define NonStop_Ctrl        1004
#define SkipFile_Ctrl       1006
#define AllFiles_Ctrl       1005
#define SearchAgain_Ctrl    1001
#define SkipWindow_Ctrl     1007

#define id_sr_SearchStr			201
#define id_sr_ReplaceStr		202
#define id_sr_FilespecStr		203
#define id_sr_PathStr				204

#define id_sr_TypeGrp				301
#define id_sr_OptionGrp			302
#define id_sr_ModeGrp				303
#define id_sr_ColGrp				304

#define id_sr_LiteralRB			401
#define id_sr_RegExpRB			402
#define id_sr_WordSrchRB		403

#define id_sr_CaseCB				501
#define id_sr_GlobalSrchCB	502
#define id_sr_BlockSrchCB		503
#define id_sr_AllWindowsCB	504
#define id_sr_ProjectSrchCB	505
#define id_sr_ReplaceOneCB	506
#define id_sr_PromptSrchCB	507
#define id_sr_BackwardCB		509
#define id_sr_PosBegStrCB		510
#define id_sr_ExitNoFindCB  511
#define id_sr_MarkFndTxtCB	522
#define id_sr_RegExpCB			523
#define id_sr_SearchDirCB		524
#define id_sr_LeaveOpenCB   525
#define id_sr_ShowAllCB			526
#define id_sr_ColumnsCB			527

#define id_sl_FTypeCL				601

#define id_sr_BegCol				701
#define id_sr_EndCol        702

#define id_sr_BegColLbl			901
#define id_sr_EndColLbl			902

#define id_sr_SearchBtn			1101
#define id_sr_CancelBtn			1102
#define id_sr_RegExpHlpBtn	1103
#define id_sr_HelpBtn				1104
#define id_sr_ListPrevBtn		1105
#define id_sr_AllBtn				1106
#define id_sr_ReplaceBtn		1107
#define id_sr_AliasBtn			1108
#define id_sr_DirBtn				1109
#define id_sr_DefaultsBtn		1110

#define id_sr_ShrinkBtn			1200
#define id_sr_DirSwitchBtn	1201


// Search list dialog
#define id_sl_MessageStr		201

#define id_sl_MessageFrm		301

#define id_sl_Listbox				1000

#define id_sl_SelectBtn			1101
#define id_sl_ExportBtn			1102
#define id_sl_ViewBtn				1103


// Dialog position save global names
#define _g_SRDlgPos					"SRDlgPos"
#define _g_CSRDlgPos				"CSRDlgPos"
#define _g_SearchTabDlgPos	"SearchTabDlgPos"


int ListAllAvailable( )
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  00:00

	Function: Function to tell if List all is available
	Exit    : int 				- true  no list available
 													false list available
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
//	return ( Global_Str( "!SR_LST_WN" ) == "" );
	return ( false );

}  // ListAllAvailable

str SetSearchHistory(
	str SearchStr,
	int SetGlobals,
	int Window,
	int CtrlId
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 09-Sep-97  16:37

	Function: Called by search dialogs to set the first search history item to
						the word or block under the cursor

  Entry   : `entry`
  Exit    : `exit`

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
 {
	if ( SearchStr == "" ) {

  	int SavRefresh	= Refresh;
		int SavPBlocks	= Persistent_Blocks;

  	Refresh 					= false;
		Persistent_Blocks = true;
  	Mark_Pos;
  	if ( ( C_Line == Block_Line1 ) && ( Block_Stat > 0 ) &&
      	( Block_Line1 == Block_Line2 ) ) {
    	if ( Block_Stat == _LinBlock ) {
      	First_Word;
				SearchStr = Get_Word( "" );
    	}
    	else {
				SearchStr = Copy( Get_Line( ), Block_Col1,
										( Block_Col2 - Block_Col1 ) + 1 );
    	}
  	}
  	else {
    	Right;
    	Word_Left;
			SearchStr = Get_Word( Word_Delimits );
  	}
  	Goto_Mark;
		Persistent_Blocks = SavPBlocks;
  	Refresh 					= SavRefresh;
	}
	if ( SetGlobals ) {
  	Set_Global_Str( "Search_History0", SearchStr );
  	Set_Global_Str( "Replace_History0", SearchStr );
	}
	if ( Window && CtrlId ) {

		int Jx;

		str TStr;

		CtrlId 	= GetDlgItem( Window, CtrlId );
		// Add current word to the top of the search history list
		SendMessageStr( CtrlId, cb_GetLbText, 0, TStr );
		if ( TStr != SearchStr ) {
			Jx = SendMessage( CtrlId, cb_GetCurSel, 0, 0 );
			SendMessageStr( CtrlId, cb_InsertString, 0, SearchStr );
			if ( Jx ) {
				SendMessage( CtrlId, cb_DeleteString, 1, 0 );
				if ( Jx != cb_Err ) {
					SendMessage( CtrlId, cb_SetCurSel, Jx, 0 );
				}
			}
			else {
				SendMessage( CtrlId, cb_SetCurSel, 1, 0 );
			}
		}
	}
	return ( SearchStr );

}  // SetSearchHistory

void SearchGetAlias(
	int Dlg   = Parse_Int( "/DLGHANDLE=", MParm_Str ),
  int Id    = Parse_Int( "/ID=", MParm_Str ),
  int Flags = Parse_Int( "/FLAGS=", MParm_Str )
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Dec-96  19:18

	Function: Called by search dialogs to get aliases
	Entry   : int Dlg   - The window handle of the dialog box 		( /DLGHANDLE= )
      			int Id    - The control id of the text control      ( /ID= )
      			int Flags	- Flags					 						 							( /FLAGS= )
 							0x01  			If set, then set the search type radio buttons.
							 						Only used by the normal search dialog.

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
  str WText;
	str TStr;

  int CtrlId 			= GetDlgItem( Dlg, Id );
  int xSCaretPos	= SCaretPos;

  GetWindowText( CtrlId, WText, 254);
  TStr = ReSelectAlias( );
  if ( Return_Int ) {
    if ( Flags & 1 ) {
      SendDlgItemMessage( Dlg, id_sr_LiteralRB, BM_SetCheck, false, 0 );
      SendDlgItemMessage( Dlg, id_sr_WordSrchRB, BM_SetCheck, false, 0 );
      SendDlgItemMessage( Dlg, id_sr_RegExpRB, BM_SetCheck, true, 0 );
    }

    int CpLo = ( xSCaretPos & 0xFFFF );
    int CpHi = ( xSCaretPos >> 16 );

    if ( CpLo != CpHi ) {
      WText = Str_Del( WText, CpLo + 1, CpHi - CpLo );
    }

    WText = Str_Ins( TStr, WText, CpLo + 1 );
    SendMessageStr( CtrlId, wm_SetText, 0, WText );
    SetFocus( CtrlId );
    CpLo += Svl( TStr );
    SendMessage( CtrlId, cb_SetEditSel, 0, ( CpLo << 16 ) | ( CpLo & 0xFFFF ) );
  }
}  // SearchGetAlias

void _SrchInit(
  int Dlg = Parse_Int( "/DLGHANDLE=", MParm_Str ),
  int Id  = Parse_Int( "/ID=", MParm_Str )
	) trans2
/******************************************************************************
                               Multi-Edit Macro
                               24-Feb-96  14:49

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

               Copyright (C) 1996 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  if ( Dlg ) {

		int CtrlId = GetDlgItem( Dlg, Id );

    Subclass_With_Macro( GetWindow( CtrlId, gw_Child ), "SrchStringProc", "" );
  }
}  // _SrchInit

void GlobalExpHighlight(
	str SearchStr = Parse_Str( "/S=", MParm_str),
  int ExpOn     = Parse_Int( "/E=", MParm_Str),
  int CaseSen   = Parse_Int( "/C=", MParm_Str),
  int Reset     = Parse_Int( "/R=", MParm_Str)
	) trans2
/********************************************************************
                               Multi-Edit Macro
                                2/22/96 10:16AM

  Function:   This macro creates processes the Global Expression Highlight
              feature.

  Entry   :   If no search string is passed on the commandline, and /R=1 is not
              passed, then a dialog is brought up.  If a search string is
              passed, then ExpOn=1 turns on Unix expressions, ExpOn=2 turns on
              Classic expressions, CaseSen=1 turns on Case Sensitivity and
              Reset=1 causes the reset of the commandline to be ignored and the
              highlighting to be turned off.

  Exit    :   Does not return a result.

  By      :   Todd Johnson

              Copyright 1996 by American Cybernetics, Inc.
**********************************************************************/
{
  // If reset was passed on the commandline, then turn highlight off and exit
  if ( Reset ) {
    SetSearchHighlightStr( "", 0 );
    Redraw;
    return ( );
  }
  // If a search string was passed on the command line, then process the search
	// without a dialog.
  if ( SearchStr != "" ) {

  	int SearchFlags = ( CaseSen != 0 ) | 0x80000000;
		int Prompted		= g_HighlightFlags & 0x10;

    switch ( ExpOn ) {

      case 1 :
				SearchFlags |= 0x02;
        break;

      case 2 :
				SearchFlags |= 0x04;
    }
  	if ( SearchFlags & 0x06 ) {
    	SearchStr = ReTranslate( SearchStr, 0 );
		}
  	SetSearchHighlightStr( SearchStr, SearchFlags );
		// Save values
		g_SearchStr = SearchStr;
		g_HighlightFlags = SearchFlags | Prompted;
  	Redraw;
    return ( );
  }
	// Show dialog
	Rm( "SearchTabDlg /T#=" + Str( _tab_sr_Highlight ) );

}  // GlobalExpHighlight

int Create_SR_Dialog(
	int Search_Mode,
	int MultiFile,
	int Prompted,
	int Search_All_Windows
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  00:03

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int X;
  int Ctrl;
	int Dlg;
	int RetVal;
	int TRefresh = Refresh;

	Refresh = True;
	Redraw;
  DlgCreate( Dlg );
	if ( Search_Mode ) {
    X = 1;
    DlgAddCtrl( Dlg, dlg_PushButton, "&Replace",
				X, 1,
				dlg_StanBtnWidth, 0,
        Repl_Ctrl, dlgf_DefButton, '/R=101');
    X += Dlg_StanBtnWidth + 2;
		Ctrl = Repl_Ctrl;

		if ( Prompted ) {
      DlgAddCtrl(dlg, Dlg_PushButton, '&Skip',
      		X, dlg_PosOffset + 0,
					Dlg_StanBtnWidth, 0,
          Skip_Ctrl, 0, '/R=103' );
    	X += Dlg_StanBtnWidth + 2;
		}

		if ( search_all_windows ) {
      DlgAddCtrl(dlg, Dlg_PushButton, 'Skip &Window',
      		X, dlg_PosOffset + 0,
					dlg_StanBtnWidth + 4, 0,
          SkipWindow_Ctrl, 0, '/R=107' );
      X += Dlg_StanBtnWidth + 6;
		}

    DlgAddCtrl(dlg, Dlg_PushButton, 'Cancel',
    		X, dlg_PosOffset + 0,
				dlg_StanBtnWidth, 0,
        Cancel_Ctrl, 0, '/R=102');
    x += Dlg_StanBtnWidth + 2;

		if ( prompted ) {
      DlgAddCtrl( Dlg, Dlg_PushButton, '&Non Stop',
      		X, 1,
					Dlg_StanBtnWidth + 1, 0,
          NonStop_Ctrl, 0, '/R=104');
      x += Dlg_StanBtnWidth + 3;
		}

		if ( MultiFile ) {
      DlgAddCtrl( Dlg, Dlg_PushButton, 'Skip &File',
      		X, 1,
					Dlg_StanBtnWidth, 0,
          SkipFile_Ctrl, 0, '/R=106');
      X += Dlg_StanBtnWidth + 2;

      DlgAddCtrl(dlg, Dlg_PushButton, "A&ll Files",
          X, 1,
					Dlg_StanBtnWidth, 0,
          AllFiles_Ctrl, 0, '/R=105');
      X += Dlg_StanBtnWidth + 2;
		}
	}
	else {
    X = 1;
    DlgAddCtrl(dlg, Dlg_PushButton, '&Search Again',
    		x, 1, Dlg_StanBtnWidth + 5, 0,
        SearchAgain_Ctrl, DLGF_DefButton, '/R=101');
    X += Dlg_StanBtnWidth + 7;
		Ctrl = SearchAgain_Ctrl;

		if ( Search_All_Windows ) {
      DlgAddCtrl( Dlg, Dlg_PushButton, 'Skip &Window',
      		x, 1, Dlg_StanBtnWidth + 4, 0,
          SkipWindow_Ctrl, 0, '/R=103');
      X += Dlg_StanBtnWidth + 6;
		}
    DlgAddCtrl( Dlg, Dlg_PushButton, '&Cancel',
    		X, 1, Dlg_StanBtnWidth, 0,
    		Cancel_Ctrl, 0, '/R=102');
	}
  RetVal = DlgExecute( Dlg, Ctrl, "Search Options", hc_SrPromptDlg,
			"/RPOS=" + _g_CSRDlgPos, 0 );

  DlgKill(dlg);

	Refresh = TRefresh;
  return ( RetVal );

}  // Create_SR_Dialog

int SrchStringProc(
	int &RetVal,
	int Window,
	int	Message,
	int WParam,
	int LParam,
	str Parms
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 06-Aug-97  15:31

	Function: Subclassing the search string so we can put the alias in when
						selected from list

	Entry   : `entry`
	Exit    : `exit`
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  switch ( Message ) {

    case wm_KillFocus :
//			SCaretPos = SendMessage( Window, cb_GetEditSel, 0, 0 );
      SCaretPos = SendMessage( Window, em_GetSel, 0, 0 );
//DebugLog( 1, "SrchStringProc", "%x", SCaretPos );
      break;
  }
  RetVal = 0;
  return ( false );

}  // SrchStringProc

macro S_And_R no_break trans2
/******************************************************************************
															 Multi-Edit Macro
															 17-Sep-97  15:52

	Function: Search and search/replace main macro.

	Entry   : /FR=1 			-	Flag that this macro was called by the multi-file
                    			search-and-replace routine.

	Exit    : Returns			- Return_Int ( Normal search )
							0 					- if <ESC> or Cancel was pressed at the prompts.
							1 					- if search was carried through.

						Return_Int	- File Replace ( /FR=1 )
							 0 					- Normal s/r occurred
							 1 					-	Non-Stop all files
	 				 	 	-1 					-	Abort remaining files

						Global_Int( "Found_Count" ) = # of occurrences found.
						Global_Int( "Replace_Count" ) = # of replaces.

	Globals	:
						Global_Str('Switches')  	The search switches
							A 	- Search all windows
							B 	- Search backwards
							C 	- Don't move cursor to the right after a replace has occurred
										between multiple searches and replaces. ( Replace only )
							G 	- Global, search entire file
							I 	- Ignore case
							J		- Search project
							K		- Kill dialog when no string found
							L 	- List all occurrences
							M		- Mark found string ( Find only )
							N 	- No prompts, search and replace unconditionally
							O		- Restrict to specified column
							P 	- Prompt for repeated searches/replaces
							R 	- Restrict search to marked block
							W 	- Word/Phrase search
							X 	- Regular expressions off.  Faster if regs not needed.

 						Global_Str('Repl_Switches') Replace switches - See above.
 						Global_Str('SEARCH_STR')		String to search for.
						Global_Str('REPLACE_STR')		String to replace with.
            Global_Int('SEARCH_MODE') 	Mode 0=search 1=search and replace
						Global_Int('REPSEARCH')			Simply repeat search or search/replace
																				according to previous search.  No box
																				with prompts.
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int SavRefresh 				= Refresh;
	int TInsert_Mode 			= Insert_Mode;
	int TSearch_Highlight	= Search_Highlight;
	int	T_Tab_Expand 			= Tab_Expand;
	int	Tpb 							= Persistent_Blocks;
	int	Active_Window 		= Window_Id;
	int	First_Window 			= Window_Id;
	int	List_Window_Num		= 0;
	int	Msg_Hit_Count			= 0;
	int	Making_List 			= false;
	int	File_Replace			= ( Parse_Int( "/FR=", MParm_Str ) > 0 );
	int All_Files 				= 0;
	int	Ev_Count 					= 0;

	int	Search_All_Windows 		= 0,
			All_Windows_Count 		= 0,
			All_Windows_FoundNum	= 0,
			All_Windows_Global 		= 0,
			Skip_All 							= 0,
      MarkFoundText 				= 0;

	int	S_Flags = 0;  // TMJ - 06-15-93 12:58pm - For Unix style expressions
	int TabNo;

	int FoundNum, count, jm, jz, JX, Start_Row, Box_Ofs,t_col,
			tp,
      hl,Back_Search, Search_Mode, Restrict, Restrict_Count, orig_line,
			orig_row;

  int RbC1 = 0;
	int	RbC2 = 0;

	int  GLOBALSEARCH, noprompt, S_Prompt,Searching, s_res,
					No_Cursor_Movement,New_Line_Num, Across_Lines,
					at_top = 0;

  str Search_Str,
      Replace_Str,
      SpareString[ 200 ],
      Switches_Str[ 20 ],
      Help_Str[ 20 ],
			Interface_Mac,
			List_File_Name[ 128 ];
  str SwitchesGlobal;
  str SearchLinks;

  if ( !g_SRModalDlg ) {
    if ( SReturn_Int == 0 ) {
      goto S_And_R_Exit;
    }
  }
//  if ( BriefMode ) {
//    Rm( "BRIEF^BrFindBuffer /ID=1/B=" + Str( Buffer_Id ) );
//    First_Window = Return_Int;
//  }
	Refresh 					= false;
	Persistent_Blocks = true;
	start_row   = parse_int('/Y=', MParm_Str);
	Box_Ofs = 0;

	Push_Undo;
	Help_Str 		= hc_Find;
	Search_Str  = g_SearchStr;
	Replace_Str = g_ReplaceStr;
	Search_Mode = g_SearchMode;

	if ( File_Replace ) {
		Search_Mode 	= true;
		g_SearchMode	= true;
		SwitchesGlobal = _g_FRSwitches;
	}
	else {
		if ( Search_Mode ) {
      SwitchesGlobal = _g_ReplSwitches;
		}
		else {
      SwitchesGlobal = _g_Switches;
		}
	}
  Switches_Str = Caps( Global_Str( SwitchesGlobal ) );

	FoundNum 	= 0;
	Count 		= 0;

  if ( g_RepSearch == false ) {
//		Jx = XPos( "R", Switches_Str, 1 );
//		if( !TPb && Block_Stat && !Jx ) {
//			Switches_Str += "R";
//		}
//		else if ( !Tpb && !Block_Stat && Jx ) {
//		if ( !Tpb && !Block_Stat && Jx ) {
//      if ( g_SRModalDlg ) {
//        Switches_Str = Str_Del( Switches_Str, Jx, 1 );
//      }
//		}
    Set_Global_Str( SwitchesGlobal, Switches_Str );
		if ( Search_Mode ) {
			Box_Ofs = 1;
			Help_Str = hc_Replace;
		}
		Set_Global_Int( "Menu_Result", false );

    Return_Int = SReturn_Int;
	}
  Return_Int = true;
  SearchLinks = " ";


Start_Search:
	Switches_Str = Caps( Switches_Str );
	Ignore_Case  = XPos( "I", Switches_Str, 1 ) != 0;
	GlobalSearch = XPos( "G", Switches_Str, 1 ) != 0;

  if ( g_RepSearch ) {
		GlobalSearch = false;
	}
	if ( Search_All_Windows && All_Windows_Global ) {
		GlobalSearch = true;
	}
	NoPrompt      = XPos( "N", Switches_Str, 1 ) != 0;
	Making_List   = XPos( "L", Switches_Str, 1 ) != 0;
	S_Prompt      = ( XPos( "P", Switches_Str, 1 ) != 0 ) | File_Replace;
	Back_Search   = XPos( "B", Switches_Str, 1 ) != 0;
	Across_Lines  = XPos( "W", Switches_Str, 1 ) != 0;

	// search_all_windows is not compatible with file_replace
	Search_All_Windows = ( XPos( "A", Switches_Str, 1 ) != 0 ) &&
			( File_Replace == 0 );
	No_Cursor_Movement = false;

	if ( XPos( "O", Switches_Str, 1 ) != 0 ) {
		// Set column restrict vars
  	RbC1 = g_SearchColBeg;
		RbC2 = g_SearchColEnd;
	}

	if ( Search_Mode == true ) {
		Making_List = false;
		SpareString = Search_Str;
		Return_Str 	= Replace_Str;
		if ( Ignore_Case ) {
			SpareString = Caps( SpareString );
			Return_Str 	= Caps( Return_Str );
		}
		if ( SpareString != Return_Str ) {
			/* Don't allow 'C' switch if search_str = replace_str.  This would cause
			 * a continuous loop
			 */
			No_Cursor_Movement = XPos( "C", Switches_Str, 1 ) != 0;
		}
	}
	else {
		if ( NoPrompt ) {
			Making_List = true;
		}
		if ( Making_List ) {
			NoPrompt = true;
		}
	}
  Reg_Exp_Stat 		= XPos( "X", Switches_Str, 1 ) == 0;
	Restrict_Count 	= 0;
	Orig_Line 			= C_Line;
  Orig_Row 				= C_Row;


	// 06-15-93 12:57pm
	// TMJ - Mods for UNIX style regular expressions
	if ( Reg_Exp_Stat ) {
    if ( Reg_Exp_Style ) {
			S_Flags |= _RegExp;
    }
		else {
			S_Flags |= _OldExp;
    }
    Search_Str = ReTranslate( g_SearchStr, 0 );
	}
	if ( !Ignore_Case ) {
		S_Flags |= _CaseSensitive;
	}
	if ( Back_Search ) {
		S_Flags |= _Backward;
	}
	Mark_Pos;
	Restrict = XPos( "R", Switches_Str, 1 ) != 0;
	if ( Restrict ) {
		Block_End;
		if(  Block_Stat == 0  ) {
			if ( Search_All_Windows ) {
				goto Search_Out;
			}
			Rm( "USERIN^Verify /H=SR/BL=NO BLOCK MARKED/T=Perform search on file?" );
      if ( Return_Int == 0 ) {
				Make_Message( "No block marked." );
        Goto_Mark;
				Error_Level = 0;
				goto S_And_R_Exit;
			}
      // Remove restrict option from switches
      if ( Jx = XPos( "R", Switches_Str, 1 ) ) {
      	Switches_Str = Str_Del( Switches_Str, Jx, 1 );
        Set_Global_Str( SwitchesGlobal, Switches_Str );
    	}
			Restrict = 0;
//      if ( !g_SRModalDlg ) {
//        if ( g_hSRDialog != 0 ) {
//          SendDlgItemMessage( g_hSRDialog, id_sr_BlockSrchCB, BM_SetCheck, False, 0 );
//          if ( XPos( "G", Switches_Str, 1 ) ) {
//            goto Restrict1;
//          }
//        }
//      }
		}
    else {
      if ( Block_Stat == _ColBlock ) {
        Rbc1 = Block_Col1;
        Rbc2 = Block_Col2;
      }
      if ( ( ( C_Line == Block_Line1 ) && ( C_Col < Block_Col1) ) ||
					( ( C_Line == Block_Line2 ) && ( C_Col >= Block_Col2 ) ) ||
					( C_Line < Block_Line1 ) || ( C_Line > Block_Line2 ) || !Tpb ) {
        if ( !g_SRModalDlg ) {   // for modeless dialog
          if ( g_RepSearch == false ) {
            goto Restrict1;
          }
        }
        else {
          goto Restrict1;
        }
      }
		}
	}
  if ( GlobalSearch == true ) {

Restrict1:
		if ( Back_Search ) {
			if ( Restrict ) {
				Goto_Line( Block_Line2 );
				Eol;
			}
			else {
				Eof;
			}
		}
		else {
			if ( Restrict ) {
				Goto_Line( Block_Line1 );
				Goto_Col( 1 );
				Goto_Col( Block_Col1 );
			}
			else {
				Goto_Line( 1 );
				Goto_Col( 1 );
			}
		}
	}
	Insert_Mode = true;
	Searching 	= true;

  if ( NoPrompt && Search_Mode ) {
    Refresh = false;
  }

	Error_Level = 0;

	while ( Searching ) {
		Refresh = false;
		if ( NoPrompt ) {
			if ( Msg_Hit_Count++ > 100 ) {
				Msg_Hit_Count = 0;
				if ( Search_Mode ) {
					Make_Message( "Searching... Replaces:" + Str( Count ) +
							" <CtrlBREAK> to abort." );
				}
				else {
					Make_Message( "Searching... Occurrences:" + Str( FoundNum ) +
							" <CtrlBREAK> to abort." );
				}
			}
		}
		else {
			Make_Message( "Searching...   <CtrlBREAK> to abort." );
		}
		Working;
		Orig_Line = C_Line;
    Orig_Row 	= C_Row;
		if ( Back_Search ) {
			if ( Restrict ) {

SAgain2:
				Restrict_Count = C_Line - Block_Line1 + 1;
				if ( Restrict_Count < 1 ) {
					goto Search_Out;
				}
				if ( Across_Lines ) {
					Return_Str = Search_Str;
					Rm( "Srch_Across_Line /R=" + Str( Restrict_Count ) +
							"/B=" + Str( Back_Search ) );
          S_Res = Return_Int;
				}
				else {
          S_Res = Find_Text_Ex( Search_Str, Restrict_Count, S_Flags, Rbc1, Rbc2 );
				}

				/* check to see if the last time we went through this loop we set the
					at_top flag.  If so, consider this find to have failed to avoid a
	 				continuous loop */

				if ( At_Top ) {
					S_Res = 0;
				}
				/* set special flag if we are already at the top of the file so we
					don't get into a continuous loop */

				At_Top = ( C_Line == 1 ) && ( C_Col == 1 );

				if ( S_Res ) {
          /*if(  block_stat == 2) {
						if(  (c_col < block_col1) | ((c_col + length(found_str) - 1) > block_Col2)  ) {
							call searchmove;
							goto sagain2;
						}
					}
          else */if(  block_stat == 3  ) {
						if(  ((c_line == block_line1) & (c_col < block_col1))  ) {
							call searchmove;
							goto sagain2;
						}
						else if(  ((c_line == block_line2) & ((c_col + length(found_str) - 1) > block_col2))  ) {
							call searchmove;
							goto sagain2;
						}
					}
				}
			}
			else {
				if ( Across_Lines ) {
					Return_Str = Search_Str;
					Rm( "Srch_Across_Line /R=" + Str( Restrict_Count ) +
							"/B=" + Str( Back_Search ) );
          S_Res = Return_Int;
				}
				else {
          S_Res = Find_Text_Ex(Search_Str, Restrict_Count, s_flags, rbc1, rbc2 );
				}

/* check to see if the last time we went through this loop we set the at_top
	 flag.  If so, consider this find to have failed to avoid a continuous loop */
				if (at_top)
					s_res = 0;
/* set special flag if we are already at the top of the file so we don't get
	 into a continuous loop */
				at_top = ((c_line == 1) && (c_col == 1));

			}
		}
		else {
			if ( Restrict ) {

sagain:
				Restrict_Count = Block_Line2 - C_Line + 1;
				if(  restrict_count < 1  ) {
					goto search_out;
				}
				if(  (Across_Lines)  ) {
					Return_Str = Search_Str;
					RM('SRCH_ACROSS_LINE /R=' + Str(Restrict_Count)
						 + '/B=' + Str(Back_Search));
          S_Res = Return_Int;
				} else {
          S_Res = Find_Text_Ex(Search_Str, Restrict_Count, s_flags, rbc1,rbc2 );
				}
				if(  s_res  ) {
         /* if(  block_stat == 2  ) {
						if(  (c_col < block_col1) | ((c_col + length(found_str) - 1) > block_Col2)  ) {
							call searchmove;
							goto sagain;
						}
					}
          else */if(  block_stat == 3  ) {
						if(  ((c_line == block_line1) & (c_col < block_col1))  ) {
							call searchmove;
							goto sagain;
						} else if(  ((c_line == block_line2) & ((c_col + length(found_str) - 1) > block_col2))  ) {
							call searchmove;
							goto sagain;
						}
					}
				}
			}
			else {
				if(  (Across_Lines)  ) {
					Return_Str = Search_Str;
					RM('SRCH_ACROSS_LINE /R=' + Str(Restrict_Count)
						 + '/B=' + Str(Back_Search));
          S_Res = Return_Int;
				}
				else {
          S_Res = Find_Text_Ex(Search_Str, Restrict_Count, s_flags, rbc1,rbc2 );
				}
			}
		}
    // This only occurs if user pressed <CTRL-BREAK>
    if ( Error_Level == 1015  ) {
			Make_message( "Search aborted by user." );
			Error_Level = 0;
			goto S_And_R_Exit;
		}
    if ( S_Res ) {
      if ( FoundNum == 0 ) {
				/* Only after the first successful find will we create a window to put
				 * our list
				 */
				++All_Windows_Count;
				if ( Making_List ) {
					SearchLstGetWin( true, _rwa_AddTab );
          if ( All_Windows_Count == 1 ) {
						List_File_Name 	= File_Name;
						List_Window_Num = Cur_Window;
            Erase_Window;
						File_Name		= List_File_Name;
						Window_Attr = _wa_System | _wa_Hidden;
					}
					Switch_Win_Id( Active_Window );

					Tab_Expand 	= true;
					SpareString = _sl_Hdr + File_Name;
					if ( All_Windows_Count == 1 ) {
						SpareString = _sl_SearchStr + g_SearchStr +
													_sl_Flags +  Str( S_Flags ) + SpareString;
					}
					Put_Line_To_Win( SpareString,
							All_Windows_Count + All_Windows_FoundNum,
							List_Window_Num,
							false );
					Tab_Expand = T_Tab_Expand;
					// Clear current flag
					g_SearchLstCur = -1;
				}
				else {
					Pop_Mark;
				}
			}
			++FoundNum;
			if ( Making_List ) {

				int T_Col = C_Col - ( 255 / 2 );

				if ( T_Col < 1 ) {
					T_Col = 1;
				}
				SpareString = Copy( Get_Line( ), T_Col, 255 );
				Tabs_To_Spaces( SpareString );
				Tab_Expand 	= true;
				SpareString = _sl_Path + Get_Path( File_Name ) +
											_sl_File + Truncate_Path( File_Name ) +
											_sl_LineNo + Str( C_Line ) +
											_sl_Data + SpareString;
				Put_Line_To_Win( SpareString,
						FoundNum + All_Windows_Count + All_Windows_FoundNum,
						List_Window_Num,
						false
						);
				Tab_Expand = T_Tab_Expand;
				// Clear current flag
				g_SearchLstCur = -1;

  			ProcessMsgQueue( 10 );          // *** ldh test ***
			}
			if ( Search_Mode ) {
				if ( Read_Only ) {
					Searching = false;
				}
				else {
					call Do_Replace_Prompt;
				}
			}
			else {
				call Do_Search_Prompt;
			}
		}
		else {
			Searching = false;
			if ( FoundNum == 0 ) {
				Goto_Mark;
			}
		}
	}

Search_Out:
	if ( Making_List && FoundNum ) {
		Switch_Window( List_Window_Num );
		Tab_Expand = true;
		Goto_Line( All_Windows_FoundNum + All_Windows_Count );
		if ( XPos( _sl_Hdr, Get_Line( ), 1 ) ) {
			Eol;
			Text( " -- " + Str( FoundNum ) + " match(es) found" );
		}
		Tab_Expand = T_Tab_Expand;
		Switch_Win_Id( Active_Window );
	}
	All_Windows_FoundNum += FoundNum;
	if ( Search_All_Windows ) {
		if ( !S_Prompt && FoundNum && !Making_List && !NoPrompt) {
			// we should only get here if we have stop on first occurrence selected
			Search_All_Windows = false;
			goto All_Windows_Found;
		}
		if ( !Skip_All ) {
			if ( All_Windows_Count > 1 ) {
				Goto_Mark;
			}
			Pop_Undo;
//      if ( BriefMode ) {
//        Rm( "BRIEF^BrFindBuffer /ID=1/B=" + Str( Buffer_Id ) );
//        Switch_Win_Id( Return_Int );
//      }
      if ( Link_Stat ) {
        if ( !XPos( " " + Str( Buffer_Id ) + " ", SearchLinks, 1 ) ) {
          SearchLinks += Str( Buffer_Id ) + " ";
        }
      }

NextWin:
      if ( Back_Search ) {
        Switch_Window( Cur_Window - 1 );
      }
			else {
        Switch_Window( Cur_Window + 1 );
      }
      Rm( "FindWin /HIDDEN=1/B=" + Str( Back_Search ) );
//      if ( BriefMode ) {
//        if ( ( Window_Attr & _wa_BrBuffer ) == 0 ) {
//          goto NextWin;
//        }
//      }
			Push_Undo;
			Active_Window = Window_Id;
			if ( Window_Id != First_Window ) {
        if ( Link_Stat ) {
          if ( XPos( " " + Str( Buffer_Id ) + " ", SearchLinks, 1 ) ) {
            goto NextWin;
          }
        }
				All_Windows_Global = true;
				FoundNum = 0;
				goto Start_Search;
			}
		}
	}

All_Windows_Found:
	Set_Global_Int( "Menu_Result", true );
	if ( Making_List && ( FoundNum || All_Windows_FoundNum ) ) {
		Switch_Window( List_Window_Num );
//		Set_Global_Str( "!SR_LST_WN", "/SS=" + g_SearchStr );
    Tof;
		SpareString = Get_Line( );
		if ( XPos( _sl_Hdr, SpareString, 1 ) ) {
			SpareString = _sl_NumFiles + Str( All_Windows_Count ) + _sl_NumFound +
										Str( All_Windows_FoundNum ) + SpareString;
			Put_Line( SpareString );
		}
		Switch_Win_Id( Active_Window );
    Goto_Mark;
		Rm( "Search_List" );
	}
	else {
		SpareString = "\"" + g_SearchStr + "\"";
		if ( Search_All_Windows ) {
			SpareString += " found " + Str( All_Windows_FoundNum ) + " time(s) in " +
										Str( All_Windows_Count ) + " file(s).";
		}
		else {
			if ( Search_Mode ) {
				SpareString += " replaced " + Str( Count ) + " time(s).";
			}
			else {
				SpareString += " found " + Str( FoundNum ) + " time(s).";
			}
		}
		Make_Message( SpareString );
	}
	goto S_And_R_Exit;


Do_Replace_Prompt:

Replace_Loop:
	if ( NoPrompt == false ) {
		call Highlight_Find;
		if ( !S_Prompt ) {
			Searching = false;
		}
//    Make_Message( "" );

Replace_Loop1:
    if ( g_SRModalDlg ) {
      Return_Int = Create_SR_Dialog( Search_Mode, File_Replace, S_Prompt,
					Search_All_Windows );
    }
		else {
      Return_Int = SReturn_Int;
      if ( Return_Int == 555 ) {
				if ( g_hSRDialog ) {
					if ( GetActiveWindow( ) != g_hSRDialog ) {
						SetActiveWindow( g_hSRDialog );
					}
					SReturn_Int = 0;
					Return_Int = 0;
				}
				else {
					TSearch_Highlight = Search_Highlight;
					if ( g_SearchMode ) {
						TabNo = _tab_sr_Replace;
					}
					else {
						TabNo = _tab_sr_Search;
					}
					Rm( "SearchTabDlg /T#=" + Str( TabNo ) + "/SRG=" + _g_SearchStr +
							"/RPG=" + _g_ReplaceStr );
					Search_Highlight = TSearch_Highlight;
				}
      }
    }
    if ( Return_Int == 103 ) {
      call SearchMove;
    }
		else if ( Return_Int == 104 ) {
			NoPrompt = true;
    }
		else if ( Return_Int == 105 ) {
			NoPrompt = true;
			All_Files = 1;
    }
		else if ( Return_Int == 106 ) {
			Searching = false;
    }
		else if ( Return_Int == 107 ) {
      Searching = false;
    }
		else if ( ( Return_Int == 102 ) || ( Return_Int == 0 ) ) { //value of -100 is used because
      All_Files = -1;
      Skip_All = 1;                                           //we subtract 100 from the value
      Searching = False;                                      //in Create_SR_Dialog
    }
		else if ( ( Return_Int == 101 ) || ( Return_Int == 555 ) ) {
      if ( !g_SRModalDlg ) {
        SReturn_Int = 0;
      }
			T_Col = C_Col;
			if ( Across_Lines ) {
				Return_Str = Replace_Str;
				Rm( "Repl_Across_Line " );
			}
			else {
				Replace( Replace_Str );
			}
      if ( No_Cursor_Movement ) {
        Goto_Col( T_Col );
      }
			else {
				if ( Back_Search ) {
					Goto_Col( T_Col );
					Left;
				}
				else {
					while ( !At_Eol && ( Cur_Char == "\xFF" ) ) {
						Right;
					}
					if ( At_Eol ) {
						Right;
					}
				}
			}
			++Count;
		}
		else {
			goto Replace_Loop1;
		}
		if ( NoPrompt == true ) {
			goto NonStop;
		}
	}
	else {

NonStop:
		T_Col = C_Col;
		if ( Across_Lines ) {
			Return_Str = Replace_Str;
			Rm( "Repl_Across_Line ");
		}
		else {
			Replace( Replace_Str );
		}
		if ( No_Cursor_Movement ) {
			Goto_Col(T_Col);
		}
		else {
			if ( Back_Search ) {
				Goto_Col( T_Col );
				Left;
			}
			else {
				while ( !At_Eol && ( Cur_Char == "\xFF" ) ) {
					Right;
				}
				if ( At_Eol ) {
					Right;
				}
			}
		}
		++Count;
	}
	ret;


Highlight_Find:
	Refresh = False;
	if ( Across_Lines ) {
		// This will scroll the screen to make as much of the phrase as possible visable
		jx = Parse_Int('/L=',Global_Str('@LINE_SEARCH_POS')) - c_line;
		if (jx > (win_y2 - win_y1))
			jx = (win_y2 - win_y1);
		goto_line(c_line + jx);
	}

	if(collapse_mode & 0x01)
	{
		if(line_stat & 0x04)
		{
			rm("Collapse^CollapseMouse /M=2");
		}
	}
	if(  c_line > orig_line  ) {
		if(  (c_line - orig_line) <= ((win_y2 - win_y1) - c_row)  ) {
			tp = c_line;
			goto_line(orig_line);
			while(  c_line < tp  ) {
				down;
			}
		}
		else {
			call Center_Line;
		}
	}
	else {
		if ( ( Orig_Line - C_Line ) < C_Row ) {
			tp = c_line;
			goto_line(orig_line);
			while(  c_line > tp  ) {
				up;
			}
		}
		else {
			call Center_Line;
		}
	}

  MarkFoundText = ( XPos( "M", Switches_Str, 1 ) != 0 );
	if ( Across_Lines ) {
		// This brings the cursor back to the right place after the scrolling above
		Refresh = True;
		Redraw;
		for ( Jx; Jx > 0; Jx-- ) {
			Up;
		}
		// Highlight the entire phrase
		Jx = Parse_Int('/#=',Global_Str('@LINE_SEARCH_POS'));
    if ( MarkFoundText && !Search_Mode )  {
      Mark_Pos;
      Str_Block_Begin;
      Goto_Line( Parse_Int( "/L=", Global_Str( "@LINE_SEARCH_STR" + Str( Jx ) ) ) );
      Goto_Col( Parse_Int( "/C=", Global_Str( "@LINE_SEARCH_STR" + Str( Jx ) ) ) +
      		Length( Parse_Str( "/S=", Global_Str( "@LINE_SEARCH_STR" + Str( Jx ) ) ) ) -
					Stream_Block_Mode );          // Adjust for inclusive blocks
      Block_End;
      Goto_Mark;
    }
		else {
      Set_Highlight( C_Line, C_Col,
					Parse_Int( "/L=", Global_Str( "@LINE_SEARCH_STR" + Str( Jx ) ) ),
        	Parse_Int( "/C=", Global_Str( "@LINE_SEARCH_STR" + Str( Jx ) ) ) +
        	Length( Parse_Str( "/S=", Global_Str( "@LINE_SEARCH_STR" + Str( Jx ) ) ) ) );
    }
	}
	else {
    if ( ( C_Line - C_Row ) != ( Orig_Line - Orig_Row ) ) {
      Redraw;
    }
		if ( MarkFoundText && !Search_Mode ) {
			Refresh = true;
			Hl = C_Line;
			Tp = C_Col;
			Goto_Line( Search_End_Line );
			Goto_Col( Search_End_Col - Stream_Block_Mode );  // Adjust for inclusive blocks
      Str_Block_Begin;                //mnb block stuff
			Goto_Line( Hl );
			Goto_Col( Tp );
      Block_End;                      //mnb block stuff
		}
		else {
      Search_Highlight = Buffer_Id; //mnb block stuff commented out
    }
    if ( Event_Macro != "" ) {
      Key1 = 0;
      Key2 = 0;
      Rm( Event_Macro );
    }
	}
	ret;


Do_Search_Prompt:
	if ( NoPrompt ) {
		call SearchMove;
		ret;
	}
	call Highlight_Find;
	if ( !S_Prompt ) {
		Make_Message( "String Found " + Str( FoundNum ) + " Times." );
		Searching = False;
		ret;
	}
  if ( g_SRModalDlg ) {
    Return_Int = Create_SR_Dialog( Search_Mode, File_Replace, S_prompt,
				Search_All_Windows );
  }
	else {
    Return_Int = SReturn_Int;
    if ( Return_Int == 555 ) {
			if ( g_hSRDialog ) {
				if ( GetActiveWindow( ) != g_hSRDialog ) {
					SetActiveWindow( g_hSRDialog );
				}
				SReturn_Int = 0;
				Return_Int = 0;
			}
			else {
				TSearch_Highlight = Search_Highlight;
				if ( g_SearchMode ) {
					TabNo = _tab_sr_Replace;
				}
				else {
					TabNo = _tab_sr_Search;
				}
				Rm( "SearchTabDlg /T#=" + Str( TabNo ) + "/SRG=" + _g_SearchStr +
						"/RPG=" + _g_ReplaceStr );
				Search_Highlight = TSearch_Highlight;
			}
    }
  }

Search_PromptX:
//  Make_Message('');
  if ( ( Return_Int == 102 ) || ( Return_Int == 0 ) ) {  //value of -100 is used because
    Searching = FALSE;                                 //we subtract 100 from the value
    Skip_All = 1;                                      //in Create_SR_Dialog
  }
	else if ( Return_Int == 103 ) {
		Searching = False;
	}
	else {
		call SearchMove;
	}
	ret;

SearchMove:
	if ( Back_Search ) {
		Left;
	}
	else {
		Right;
		while ( !At_Eol && ( Cur_Char == "\xFF" ) ) {
			Right;
		}
		if ( At_Eol ) {
			Right;
		}
	}
	ret;

Center_Line:
	{
		int TOldLine;

		New_Line_Num = C_Line;
		Tp = ( Win_Y2 - Win_Y1 ) / 2;
		// These 6 lines will center the selected line on the screen if possible
		while ( C_Row > Tp ) {
			TOldLine = C_Line;
			Up;
			if ( TOldLine == C_Line ) {
				break;
			}
		}
		while ( C_Row < Tp ) {
			TOldLine = C_Line;
			Down;
			if ( TOldLine == C_Line ) {
				break;
			}
		}
		Goto_Line( New_Line_Num );
		ret;
	}

S_And_R_Exit:
	Tab_Expand 				= T_Tab_Expand;
	Persistent_Blocks = TPb;

	if ( Search_All_Windows ) {
		g_FoundCount = All_Windows_FoundNum;
	}
	else {
		g_FoundCount = FoundNum;
	}
	g_ReplaceCount = Count;
	Pop_Undo;
	g_RepSearch 	= false;
	Reg_Exp_Stat 	= true;
  Rm( "Select_Window" );
	Refresh 		= SavRefresh;
	Insert_mode = TInsert_Mode;
	Redraw;
	if ( Across_Lines ) {
		Jx = Parse_Int( "/#=", Global_Str( "@LINE_SEARCH_POS" ) );
		while(  (Jx)  ) {
			Set_Global_Str( "@LINE_SEARCH_STR" + Str( Jx ), "" );
			--Jx;
		}
		Set_Global_Str('@LINE_SEARCH_POS','');
	}
	if ( File_Replace ) {
  	Return_Int = All_Files;
	}
  else {
  	if ( g_SearchMode ) {
    	if ( Jx = XPos( "N", Switches_Str, 1 ) ) {
      	Switches_Str = Str_Del( Switches_Str, Jx, 1 );
    	}
    	Set_Global_Str( SwitchesGlobal, Switches_Str );
  	}
  	else {
    	if ( Jx = XPos( "L", Switches_Str, 1 ) ) {
      	Switches_Str = Str_Del( Switches_Str, Jx, 1 );
    	}
    	Set_Global_Str( SwitchesGlobal, Switches_Str );
  	}
	}
}  // S_And_R

macro Srch_Across_Line trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Name: SRCH_ACROSS_LINE

Description: Performs Word/Phrase search

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	str
					Current_Word[80],
					T_Delimits[40] = Word_Delimits,
					Punctuation[5] = ',.?;:'
					;
	int
					Restrict_Count = Parse_Int('/R=',MParm_Str),
					Back_Search = Parse_Int('/B=',MParm_Str),
					Word_Index,
					Word_Count = 0,
					Check_Col,
					ret_val = 0
					;

	Reg_Exp_Stat = False;
//  Word_Delimits = ' |9|255';
	if (Global_Str('@PHRASE_SRCH_DELIM') != '') {
		Word_Delimits = Global_Str('@PHRASE_SRCH_DELIM');
	}

	if (Ignore_Case) {
		Return_Str = Caps(Return_Str);
	}
	Ret_Val = 0;

	Rm( "Parse_Phrase /M=0" );
	Word_Count = Return_Int;

	if ( Word_Count < 1 ) {
		goto Exit;
	}


Search_Again:
	Word_Index = 1;

	if (Back_Search) {
		if ((c_line == 1) && (c_col == 1)) {
			// if we are at the top of the file already, get out!
			goto exit;
		}
		if (Search_Bwd(Parse_Str('/S=',Global_Str('@LINE_SEARCH_STR1')),Restrict_Count) == 0) {
			Goto EXIT;
		}
	} else {
		if (at_eof) {
			// if we are at the end of the file already, get out!
			goto exit;
		}
		if (Search_Fwd(Parse_Str('/S=',Global_Str('@LINE_SEARCH_STR1')),Restrict_Count) == 0) {
			Goto EXIT;
		}
	}
	Set_Global_Str('@LINE_SEARCH_STR1','/S=' + Parse_Str('/S=',Global_Str('@LINE_SEARCH_STR1')) + '/L=' + Str(C_Line) + '/C=' + Str(C_Col));

/* Check to make sure that we found a whole word */
	Mark_Pos;
	if ((C_Col > 1) && (XPos(Cur_Char,Punctuation,1) == 0)){
		Left;
		// For the first word, we'll acccept default word delimiters as leading chars
		if (Xpos(Cur_Char,T_Delimits,1) == 0) {
			Pop_Mark;
      if ( !back_search )
				Word_Right;
			Goto SEARCH_AGAIN;
		}
		Right;
	}
	if (word_count > 1) {
		Goto_Col(C_Col + Length(Found_Str));
		if ((At_Eol == 0) & (Xpos(Cur_Char,Word_Delimits,1) == 0)) {
			Pop_Mark;
			Goto SEARCH_AGAIN;
		}
		Goto_Mark;
		Mark_Pos;
		Word_Right;
		if (At_Eol == 0) {
			Word_Left;
		}
	}
CHECK_NEXT_WORD:
	if (Word_Index == Word_Count) {
		// If we found all the words, then...
		if (Word_Count == 1) {
			Goto_Col(C_Col + Length(Found_Str));
			if ((At_Eol == 0) & (Xpos(Cur_Char,T_Delimits,1) == 0)) {
				if (back_search) {
					goto_mark;
					left;
				} else {
					Pop_Mark;
				}
				Goto SEARCH_AGAIN;
			}
		}
		Set_Global_Str('@LINE_SEARCH_POS','/L=' + Str(C_Line) + '/C=' + Str(C_Col) + '/#=' + Str(Word_Count));
		Goto_Mark;
		Ret_Val = 1;
		Goto EXIT;
	}
	++Word_Index;
EOL_DELIMITS:
	Word_Right;
	if (((Xpos(Cur_Char,Word_Delimits,1) | (At_Eol == True)) > 0) & (At_Eof == False)) {
		// We would only get here if there are word delimiters at the end of a line
		Goto EOL_DELIMITS;
	}
	Check_Col = C_Col;
	if (Word_Index == Word_Count) {
		// On the last word, allow trailing chars according to users word delimits
		Current_Word = Get_Word(T_Delimits);
	} else {
		Current_Word = Get_Word(Word_Delimits);
	}
	if (Ignore_Case) {
		Current_Word = Caps(Current_Word);
	}
	if (Current_Word != Parse_Str('/S=',Global_Str('@LINE_SEARCH_STR' + Str(Word_Index)))) {
		Goto_Mark;
		if (Back_Search) {
			Left;
		} else {
			Right;
		}
		Goto SEARCH_AGAIN;
	}
	Set_Global_Str('@LINE_SEARCH_STR' + Str(Word_Index),'/S=' + Current_Word + '/L=' + Str(C_Line) + '/C=' + Str(Check_Col));

	Goto CHECK_NEXT_WORD;

EXIT:
	Return_Int = Ret_Val;
	Word_Delimits = T_Delimits;
}

macro Parse_Phrase trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  00:15

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Search_Str = Return_Str,
			Current_Word[ 80 ],
			GStr[ 18 ];

	int Copy_Index = 1,
			Word_Count = 0;

	char Ch;

	if ( Parse_Int( "/M=", MParm_Str ) ) {
		GStr = "@Line_Replace_Str";
	}
	else {
		GStr = "@Line_Search_Str";
	}
	do {
		Current_Word = '';
		while ( Copy_Index <= Svl( Search_Str ) ) {
			Ch = Str_Char( Search_Str, Copy_Index );
			++Copy_Index;
			if ( XPos( Ch, Word_Delimits, 1 ) != 0 ) {
				break;
			}
			Current_Word += Ch;
		}
		if ( Svl( Current_Word ) != 0 ) {
			++Word_Count;
			Set_Global_Str( GStr + Str( Word_Count ), "/S=" + Current_Word );
		}
		// Find the beginning next word in Search_Str for next time
		while ( ( Copy_Index < Svl( Search_Str ) ) &&
				( XPos( Str_Char( Search_Str, Copy_Index ), Word_Delimits, 1 ) > 0 ) ) {
			++Copy_Index;
		}
	} while ( Copy_Index <= Svl( Search_Str ) );
	Return_Int = Word_Count;

}  // Parse_Phrase

macro Repl_Across_Line trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  00:15

	Function: Performs Word/Phrase replace.
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str T_Delimits[40] = Word_Delimits;

	int Search_Count = Parse_Int('/#=',Global_Str('@LINE_SEARCH_POS')),
			Done_Count,
			Replace_Count,
			T_line = C_Line,
			T_Row = C_Row
			;

	refresh = false;
	Word_Delimits = ' |9|255';
	if (Global_Str('@PHRASE_SRCH_DELIM') != '') {
		Word_Delimits = Global_Str('@PHRASE_SRCH_DELIM');
	}
	Rm( "Parse_Phrase /M=1" );
	Replace_Count = Return_Int;

	Mark_Pos;
	/* Place markers at the beginning of every found word, then at the end of the
	 * found phrase
	 */
	Goto_Line(Parse_Int('/L=',Global_Str('@LINE_SEARCH_POS')));
	Goto_Col(Parse_Int('/C=',Global_Str('@LINE_SEARCH_POS')));
	Insert_Mode = True;
	Text('|0');

	for (Done_count = 1;done_count <= search_count;done_count++) {
		Goto_Line(Parse_Int('/L=',Global_Str('@LINE_SEARCH_STR' + Str(Done_Count))));
		Goto_Col( Parse_Int('/C=',Global_Str('@LINE_SEARCH_STR' + Str(Done_Count))));
		Insert_Mode = False;
		Text('|0');
	}
	Goto_Mark;
	Insert_Mode = True;

	for (Done_count = 1;done_count <= search_count;done_count++) {
		Goto_Line(Parse_Int('/L=',Global_Str('@LINE_SEARCH_STR' + Str(Done_Count))));
		Goto_Col(1);
		search_Fwd('|0',1);
		Del_Chars(Length(Parse_Str('/S=',Global_Str('@LINE_SEARCH_STR' + Str(Done_Count)))));
		if (Done_Count <= Replace_Count) {
			Text(Parse_Str('/S=',Global_Str('@LINE_REPLACE_STR' + Str(Done_Count))));
		}
	}

	while (search_count < Replace_Count) {
		++search_Count;
		Text(" " + Parse_Str('/S=',Global_Str('@LINE_REPLACE_STR' + Str(Search_Count))));
	}

	// Get rid of end of found phrase mark
	if (Search_Fwd('|0',1)) {
		Del_Char;
	}

	// Fix it so the display does not scroll unless neccessary
	t_row = t_row + (c_line - t_line);
	t_line = c_line;
	while (c_row < t_row) {
		down;
	}
	goto_line(t_line);
	refresh = true;

	for (replace_count;replace_count > 0;replace_count--)
		Set_Global_Str('@LINE_REPLACE_STR' + Str(Replace_Count),"");

	Word_Delimits = T_Delimits;
}

macro Search_List trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Name: SEARCH_LIST

Description: Brings up the list of search occurrences created by S_AND_R

							 (C) Copyright 1995 by American Cybernetics, Inc.
*******************************************************************************/
{
  int Tw = Window_Id;

	if ( !g_SearchLstTab ) {
		// Create Search List dialog
		SearchLstGetWin( false, _rwa_AddTab );
	}
  if ( Parse_Int( "/NS=", MParm_Str ) ) {
    Switch_Win_Id( Tw );
  }
  else {
		if ( g_SearchLstTab ) {
			RwShow( _rws_Activate, g_SearchLstTab );
			SearchLstUpdate( );
		}
	}
}  // Search_List

macro Search trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  00:16

	Function: Calls S_and_R in search only mode.
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	g_RepSearch = false;
	Rm( "SearchTabDlg /T#=" + Str( _tab_sr_Search ) + "/SRG=" + _g_SearchStr );

}  // Search

macro S_Repl trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  00:16

	Function: Calls S_and_R in search and replace mode.
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	g_RepSearch = false;
	Rm( "SearchTabDlg /T#=" + Str( _tab_sr_Replace ) + "/SRG=" + _g_SearchStr +
			"/RPG=" + _g_ReplaceStr );

}  // S_Repl

macro RepSrch trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  00:16

	Function: Calls S_and_R in repeat mode.
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh = Refresh;
  int SavPBlocks = Persistent_Blocks;
  int OrgWinId   = Window_Id;
  int OrgBufId   = Buffer_Id;
	int Jx;

  Refresh = false;
	Persistent_Blocks = true;
	Push_Undo;
	Mark_Pos;
	if ( g_SearchMode ) {
		Jx = Xpos( "B", Caps( g_ReplSwitches ), 1 );
	}
	else {
		Jx = XPos( "B", Caps( g_Switches ), 1 );
	}
	if ( Jx ) {
		Left;
	}
	else {
		Right;
		while ( !At_Eol && ( Cur_Char == "\xFF" ) ) {
			Right;
		}
	}
	if ( g_SearchStr != "" ) {
		g_RepSearch = true;
	}
  if ( !g_SRModalDlg ) {
    SReturn_Int = 555;
  }
	Rm( "S_And_R " + MParm_Str );

  if ( BriefMode ) {
    Jx = Buffer_Id == OrgBufId;
  }
  else {
    Jx = Window_Id == OrgWinId;
  }
  if ( Jx ) {
  	if ( g_FoundCount == 0 ) {   // changed to not look at return_int
			Goto_Mark;
			Make_Message( "No more occurrences." );
			Beep;
		}
		else {
			Pop_Mark;
			if ( !g_SRModalDlg ) {
				g_RepSearch = true;
			}
		}
	}
  else {
    if ( BriefMode ) {
      // Switch to original buffer
      Rm( "BRIEF^BrFindBuffer /ID=1/B=" + Str( OrgBufId ) );
      Switch_Win_Id( Return_Int );
    }
    else {
      Jx = Window_Id;
      Switch_Win_Id( OrgWinId );
      OrgWinId = Jx;
    }
    Goto_Mark;
    Switch_Win_Id( OrgWinId );
    if ( !g_SRModalDlg ) {
      g_RepSearch = true;
    }
	}
	Pop_Undo;
  Persistent_Blocks = SavPBlocks;
  Refresh = SavRefresh;
  Redraw;

}  // RepSrch

void SearchWord( int Direction = Parse_Int( "/D=", MParm_Str ) ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 19-Sep-97  12:21

	Function: Search for the currently marked word.

	Entry   : int Direction		- 0 Search forward, 1 - Search backward  	( /D= )

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int TPb 		 = Persistent_Blocks;
  int TRefresh = Refresh;

	Persistent_Blocks = true;
  if ( ( Block_Stat > 0 ) && ( Block_Line1 == Block_Line2 ) ) {

    int TSearchMode = g_SearchMode;

    str TSwitches = g_Switches;   			// Save search option switches

    Refresh = false;
		Mark_Pos;
		Goto_Line( Block_Line1 );

    g_SearchStr = Copy( Get_Line, Block_Col1, Block_Col2 - Block_Col1 + 1 );
		Goto_Mark;
    g_SearchMode = 0;                   // Set for search only (no replace)
    if ( Direction ) {
      g_Switches = "IBX";
      if ( ( Block_Line1 == C_Line ) && ( C_Col > Block_Col1 ) ) {
				Goto_Col( Block_Col1 );
			}
			Left;
    }
    else {
      g_Switches = "IX";
			Right;
		}
    g_RepSearch = 1;
    SReturn_Int = 1;
    Rm( "S_And_R" );
    g_RepSearch = 0;
    g_Switches    = TSwitches;   // restore search option switches
    g_SearchMode  = TSearchMode; // restore search mode
    Refresh       = TRefresh;
  }
  else {
    Mark_Pos;
    Right;
    Word_Left;
    Str_Block_Begin;
    Get_Word( Word_Delimits );
    Block_End;
    Goto_Mark;
	}
  Persistent_Blocks = TPb;

}  // SearchWord

int _FileSearch(
	str &SearchStr,
	str FileSpec,
	str Mask,
	str &Root,
  int SearchDirs,
	int Sm,
	int Flags,
	int Sub,
	str Misc
	) trans2
/******************************************************************************
															 Multi-Edit Macro
                               31-Mar-98  12:08

	Function: Called by FS to perform the actual file search.

	Entry   : str SearchStr    	Search string
						str FileSpec 			Files(s) to search
						str Mask
						str Root         	Root path to search if no dir is specified in the
													 		paths
						int SearchDirs		1 = search subdirectories.
						int	Sm           	Search files in Memory.  If a file is already
															loaded, then search there instead.
            int Sub           "true" when called recursivly
						int	Flags     	 	Search flags
						int	Misc				 	Miscellaneous options
							/FL=id						List window id, used to search list of files
																specified in the window with id
							/BDFL=int					When > 0 will bypass the deletion of the file
																list window

	Exit    : int               Search results
							 0								Successful
							-1						 		Aborted

	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str Path[ 255 ];
	str TStr[ max_Line_Length ];
	str FSInfo = g_FSInfo;
	str TStr1;
	str MsgStr;

	int	T_Undo_Stat;
  int FoundWin      = g_FoundWin;
  int FoundWinNum;
	int	Jx;
	int	Pp;
	int FileOnly 		 	= SearchStr == "";
  int FindHandle   	= 0;
	int SearchWin 	 	= g_SearchWin;
	int SavTabExpand 	= Tab_Expand;
	int FndLn;
	int InMemory		 	= 0;
	int ListWin			 	= Parse_Int( "/FL=", Misc );
	int LineCnt;
	int MsgDlg 				= g_FsMsgDlg;

  struct Win32_Find_Data 	NewFd;
  struct Dos_Find_Data 		OldFd;

//DebugLog( 1, "_FileSearch", "Sm=%d F=%d Sub=%d R=%s SS=%s P=%s", Sm, Flags, Sub, Root, SearchStr, FileSpec );

	if ( FileOnly ) {
		MsgStr = "Searching for \"" + Truncate_Path( FileSpec ) + "\" in ";
	}
	else {
		MsgStr = "Searching for \"" + Copy( SearchStr, 1, 100 ) + "\" in ";
	}

	if ( Sub == 0 ) {
		T_Undo_Stat 	= Undo_Stat;
		Refresh 			= false;
		Undo_Stat 		= false;
		g_TotalFnd 		= 0;
		g_TotalFiles 	= 0;
    FoundWin      = Window_Id;
    g_FoundWin    = FoundWin;
		if ( !FileOnly ) {
			// Save search flags and string
			FsInfo 		= _sl_SearchStr + SearchStr + _sl_Flags + Str( Flags );
			g_FsInfo 	= FsInfo;
			// Translate regular expression aliases
      if ( Flags & _RegExp ) {
        SearchStr = ReTranslate( SearchStr, 1 );
      }
      else if ( Flags & _OldExp ) {
        SearchStr = ReTranslate( SearchStr, 2 );
      }
			// Setup to show all occurrences
			if ( Sm & 2 ) {
				Create_Window;
				SearchWin 	= Window_Id;
				g_SearchWin = SearchWin;
				Tab_Expand 	= true;
				Switch_Win_Id( FoundWin );
			}
		}
		// Show file list dialog
		if ( g_FsLstTab ) {
//DebugLog( 1, "_FileSearch-1", "%s", File_Name );
			RwShow( _rws_Activate, g_FsLstTab );
			Switch_Win_Id( FoundWin );        // *** ldh work around ***
//DebugLog( 1, "_FileSearch-2", "%s", File_Name );
			FsLstUpdateList( 0, 0 );
		}
		// Create message dialog
		MsgDlg = OutputDlgCreate( "File Search", "Searching...", "BT_SR_103",
					 	 13, 1, _od_Cancel );
		g_FsMsgDlg = MsgDlg;
		Return_Int = 0;
		Pp = 1;
		while ( true ) {
			Path = FileSpec;
//			if ( Pp < Svl( Path ) ) {
			if ( Pp <= Svl( Path ) ) {
				Jx = XPos( ' ', Path, Pp );
				if ( Jx == 0 ) {
					Jx = Svl( Path ) + 1;
				}
				Path = Remove_Space( Copy( Path, Pp, Jx - Pp ) );
				Pp = Jx + 1;
				Mask = Truncate_Path( Path );
				Path = Get_Path( Path );
				if ( Svl( Path ) == 0 ) {
					Path = Root;
				}
				Path = AddTrailingSlash( FExpand( Path ) );
				call _DoSearch;
				continue;
			}
			break;
		}
	}
	else {
		Path = FileSpec;
		call _DoSearch;
	}
	if ( Sub == 0 ) {
		// Kill message dialog
		OutputDlgKill( MsgDlg );
		// Delete temporary search window
		if ( Switch_Win_Id( SearchWin ) ) {
			Delete_Window;
		}
		Switch_Win_Id( FoundWin );
		Tof;
		if ( g_TotalFiles ) {
			TStr = _sl_NumFiles + Str( g_TotalFiles ) +
						 	_sl_NumFound + Str( g_TotalFnd ) + Get_Line( );
			Put_Line( TStr );
		}
		if ( File_Changed ) {
			Save_File;
		}
		// Set list changed flag
		g_FsLstCur = -1;
		// Clear global variables
		g_FsInfo 		 = '';
		g_TotalFiles = 0;
		g_TotalFnd 	 = 0;
		g_SearchWin  = 0;
    g_FoundWin   = 0;
		g_FsMsgDlg	 = 0;

		Tab_Expand 	 = SavTabExpand;
		Undo_Stat 	 = T_Undo_Stat;
	}
	return ( Return_Int );

// **** Internal Routines ****


_DoSearch:
	Working;
	FindHandle = 0;
	if ( ListWin ) {
		// Process file list
		if ( Switch_Win_Id( ListWin ) ) {
			Tof;
			while ( true ) {
				Switch_Win_Id( ListWin );
				TStr = Shorten_Str( Get_Line( ) );
				Down;
				if ( Svl( TStr ) != 0 ) {
					Path = Get_Path( TStr );
					NewFd.cFileName = Truncate_Path( TStr );

					Error_Level = 0;
					if ( !FileOnly ) {
						// Update message
						FsLstUpdateMsg( MsgStr + Path + NewFd.cFileName );
						// Now we are going to do the Search in Memory mode
						if ( Switch_File( Path + NewFd.cFileName ) ) {
							Jx = 0;
							Mark_Pos;
							Tof;
          		if ( Find_Text( SearchStr, 0, Flags ) ) {
								Jx = C_Line;
							}
							Goto_Mark;
							if ( Jx > 0 ) {
								InMemory = Cur_Window;
								call _PutSuccess;
								InMemory = 0;
							}
							Switch_Win_Id( FoundWin );
							if ( Error_Level == 1010 ) {
								break;
							}
							continue;
						}
      			Jx = Search_File( Path + NewFd.cFileName, SearchStr, Flags );
						if ( Jx > 0 ) {
							call _PutSuccess;
						}
						else {
							if ( Error_Level == 1010 ) {
								break;
							}
							Error_Level = 0;
						}
					}
					else {
						// Update file list message
						FsLstUpdateMsg( MsgStr + Path );
					}
				}
				else {
					break;
				}
  			ProcessMsgQueue( 10 );
			}
			if ( !Parse_Int( "/BDFL=", Misc ) ) {
				if ( Switch_Win_Id( ListWin ) ) {
					Delete_Window;
				}
			}
			Switch_Win_Id( FoundWin );
		}
	}
	else {
		if ( SearchDirs ) {
//    	FindHandle = FindFirstFile( Path + "*.*", &NewFd, &OldFd );
    	FindHandle = FindFirstFile( Path + "*", &NewFd, &OldFd );
    	if ( FindHandle ) {
      	do {
        	call _CheckAbort;
        	if ( Return_Int == -1 ) {
          	goto _SearchExit;
        	}
					if ( NewFd.dwFileAttributes & 0x10 ) {
        		if ( ( NewFd.cFileName != '.' ) && ( NewFd.cFileName != ".." ) ) {
            	if ( _FileSearch( SearchStr, Path + NewFd.cFileName + "\\",
									Mask, Root, 1, Sm, Flags, 1, Misc ) == -1 ) {
            		goto _SearchExit;
          		}
						}
        	}
      	} while ( FindNextFile( FindHandle, &NewFd, &OldFd ) );
				call _SearchExit;
    	}
		}
		// Update message to show path
		FsLstUpdateMsg( MsgStr + Path );

  	FindHandle = FindFirstFile( Path + Mask, &NewFd, &OldFd );
  	if ( FindHandle ) {
			do {
				call _CheckAbort;
				if ( Return_Int == -1 ) {
					break;
				}
				if ( NewFd.dwFileAttributes & 0x10 ) {
					// Ignore directory entries
					continue;
				}
				Error_Level = 0;
				if ( !FileOnly ) {
					// Update file list message
					FsLstUpdateMsg( MsgStr + Path + NewFd.cFileName );
					// Now we are going to do the Search in Memory mode
					if ( Switch_File( Path + NewFd.cFileName ) ) {
						Jx = 0;
						Mark_Pos;
						Tof;
          	if ( Find_Text( SearchStr, 0, Flags ) ) {
							Jx = C_Line;
						}
						Goto_Mark;
						if ( Jx > 0 ) {
							InMemory = Cur_Window;
							call _PutSuccess;
							InMemory = 0;
						}
						Switch_Win_Id( FoundWin );
						if ( Error_Level == 1010 ) {
							break;
						}
						continue;
					}
      		Jx = Search_File( Path + NewFd.cFileName, SearchStr, Flags );
					if ( Jx > 0 ) {
						call _PutSuccess;
					}
					else {
						if ( Error_Level == 1010 ) {
							break;
						}
					}
				}
				else {
					// Update file list message
					FsLstUpdateMsg( MsgStr + Path );
					Jx = 1;
					call _PutSuccess;
				}
	  	} while ( FindNextFile( FindHandle, &NewFd, &OldFd ) );
		}
	_SearchExit:
		if ( FindHandle ) {
  		FindClose( FindHandle );           // This is IMPORTANT!!!
			FindHandle = 0;
  	}
	}
	ret;


_PutSuccess:
	Switch_Win_Id( FoundWin );
  FoundWinNum = Cur_Window;
	Eof;
	if ( C_Col > 1 ) {
		Down;
	}
	if ( SearchWin ) {
		// Setup to search for all strings
		TStr = _sl_Hdr + Path + NewFd.cFileName;
	}
	else {
		TStr = _sl_Path + Path + _sl_File + NewFd.cFileName +
				 	 _sl_LineNo + Str( Jx ) + _sl_Data + Path + NewFd.cFileName;
	}
	if ( C_Line == 1 ) {
		TStr = FsInfo + TStr;
	}
	Put_Line( TStr );
	++g_TotalFiles;
	LineCnt = 1;
	if ( SearchWin ) {
		call _AddAllFound;
	}
	// Update file list
	FsLstUpdateList( LineCnt, C_Line );
	Working;
	ret;


_AddAllFound:
	FndLn = C_Line;
	if ( Switch_Win_Id( SearchWin ) ) {
		if ( InMemory ) {
			Link_Window( InMemory );
			Tof;
		}
		else {
      Rm( "LdFiles /NSW=1/NWS=1/NHA=1/NBF=1/NR=1/FN=" + Path + NewFd.cFileName );
		}
		if ( !Error_Level ) {
			TStr = _sl_Path + Path + _sl_File + NewFd.cFileName + _sl_LineNo;
			while ( Find_Text( SearchStr, 0, Flags ) ) {
				TStr1 = Copy( Get_Line( ), 1, 255 );
				Tabs_To_Spaces( TStr1 );
				Put_Line_To_Win( TStr + Str( C_Line ) + _sl_Data + TStr1, ++FndLn,
						FoundWinNum, false );
				++g_TotalFnd;
				Eol;
				++LineCnt;
			}
		}
		Error_Level = 0;
		Switch_Win_Id( FoundWin );
		TStr  = Get_Line( );
		TStr1 = Parse_Str( _sl_Hdr, TStr );
		TStr1 += " -- " + Str( FndLn - C_Line ) + " match(es) found";
		Var_Replace_Str( TStr, _sl_Hdr, TStr1 );
		Put_Line( TStr );
	}
	ret;


_CheckAbort:
	if ( !OutputDlgCheck( MsgDlg ) ) {
		Return_Int = -1;
	}
	ret;

}  // _FileSearch

void Fs( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 09-Sep-97  12:27

	Function: The file search/replace macro

	Entry   : /N=1				- Show the file list results dialog
						/M=int			- "true" for file replace otherwise file search
						/BD=1				- Bypass file search dialog

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Parse_Int( "/N=", MParm_Str ) ) {
		// Bring up the "FS list" results dialog
		call _ShowResults;
		return ( );
	}
  if ( XPos( "/N", MParm_Str, 1 ) ) {
    if ( !XPos( "/N=", MParm_Str, 1 ) ) {
			// Bring up the "FS list" results dialog
      call _ShowResults;
      return ( );
    }
  }

	int DoReplace = Parse_Int( "/M=", MParm_Str );

	if ( Parse_Int( "/BD=", MParm_Str ) == 0 ) {
		// Show file search/replace dialog
		if ( DoReplace ) {
			Rm( "SearchTabDlg /T#=" + Str( _tab_sr_ReplaceFiles ) );
		}
		else {
			Rm( "SearchTabDlg /T#=" + Str( _tab_sr_SearchFiles ) );
		}
		return ( );
	}
	// Generate list

	int ActiveWin 	= Window_Id;
	int SavRefresh	= Refresh;
	int ReplaceWin;
	int LstWin;

	int RegExp;
	int IgnoreCase;
	int	SearchDirs;
	int	LeaveOpen;
	int	ShowAllFind;
	int Flags;
	int AlreadyOpen;
	int Jx;
	int AllFiles;

	str Switches;
	str SearchStr;
	str ReplaceStr;
	str FileSpec;
	str SearchPath;
	str TStr;

	Refresh = false;
	if ( DoReplace ) {
		Switches 		= Caps( g_FRSwitches );
		ReplaceStr	= g_ReplaceStr;
		FileSpec		= g_FRFileSpec;
    SearchPath  = TranslateCmdLine( g_FRSearchPath, File_Name );
	}
	else {
		Switches 		= Caps( g_FSwitches );
		FileSpec  	= g_FFileSpec;
    SearchPath  = TranslateCmdLine( g_FSearchPath, File_Name );
	}
	SearchStr		= g_SearchStr;

	RegExp 			= XPos( "X", Switches, 1 ) == 0;
	IgnoreCase	= XPos( "I", Switches, 1 ) == 0;
	SearchDirs	= XPos( "S", Switches, 1 ) != 0;
	LeaveOpen		= XPos( "O", Switches, 1 ) != 0;
	ShowAllFind	= XPos( "L", Switches, 1 ) != 0;

	Reg_Exp_Stat 	= RegExp;
	// Setup flags for find_text
	Flags 				= 0;
	if ( RegExp ) {
		if ( Reg_Exp_Style ) {
			Flags |= _RegExp;
		}
		else {
			Flags |= _OldExp;
		}
	}
	if ( IgnoreCase ) {
		Flags |= _CaseSensitive;
	}
	if ( !DoReplace ) {
		ShowAllFind *= 2;
	}

	// Get file list window
	FsLstGetWin( true, _rwa_AddTab );
	Return_Str = File_Name;
	Erase_Window;
	File_Name	= Return_Str;
	LstWin 		= Window_Id;

	// Set update flag
  g_FsLstCur 	= -1;

	_FileSearch( SearchStr, FileSpec, "", SearchPath, SearchDirs, ShowAllFind,
			Flags, 0, MParm_Str );

	call _ShowResults;

	if ( DoReplace ) {
		g_SearchMode = true;
		g_FRSwitches = "P" + g_FRSwitches;
		AllFiles 		 = false;

		Switch_Window( Window_Count );
		Create_Window;
		ReplaceWin = Window_Id;

		Switch_Win_Id( LstWin );
		while ( true ) {
			AlreadyOpen = false;
			TStr = Get_Line( );
			if ( !Parse_Int( _sl_CheckMark, TStr ) ) {
				Put_Line( _sl_CheckMark + "1" + TStr );
				FsLstUpdate( C_Line );
			}
			File_Changed = false;
			FileSpec = FExpand( Parse_Str( _sl_Path, TStr ) +
								 Parse_Str( _sl_File, TStr ) );
			Jx = Parse_Int( _sl_LineNo, Get_Line( ) );
			if ( Switch_File( FileSpec ) ) {
				AlreadyOpen = true;
				Rm( "Select_Window" );
				Tof;
				Error_Level = 0;
			}
			else {
				Switch_Win_Id( ReplaceWin );
//        Rm( "LdFiles /NB=1/CW=" + Str( LeaveOpen ) + "/FN=" + FileSpec );
        Rm( "LdFiles /CW=" + Str( LeaveOpen ) + "/FN=" + FileSpec );
			}
			if ( Error_Level == 0 ) {
				if ( LeaveOpen ) {
					ActiveWin = Window_Id;
				}
				Down; Down; Down; Down;
      	Goto_Line( Jx );
				Goto_Col( 1 );
				Left;
//				TStr = "";
				Reg_Exp_Stat = ( Flags & ( _RegExp | _OldExp ) ) != 0;
//				if ( !Reg_Exp_Stat ) {
//					TStr += "X";
//				}
//				IgnoreCase = ( Flags & _CaseSensitive ) == 0;
//				if ( Ignore_Case ) {
//					TStr += "I";
//				}
				g_RepSearch 	= true;
				g_SRModalDlg	= true;
				Rm( "S_And_R /FR=1" );
				g_SRModalDlg 	= false;
			 	// Return_Int can have 3 values:
				// 	 0 = Normal s/r occurred
				//	 1 = Non-Stop all files
				//	-1 = Abort remaining files
				if ( ( Return_Int == 1 ) && !AllFiles ) {
					AllFiles = true;
					g_FRSwitches += "N";
				}
				if ( !AlreadyOpen ) {
					if ( File_Changed ) {
						Save_File;
					}
				}
				Refresh = false;
				Switch_Win_Id( LstWin );
				Down;
				if ( At_Eof || ( Return_Int == -1 ) ) {
					Tof;
					break;
				}
			}
			else {
				break;
			}
		}
		if ( Switch_Win_Id( ReplaceWin ) ) {
			if ( !LeaveOpen || ( File_Name == "?No-File?" ) ) {
				Delete_Window;
			}
		}
	}
	Switch_Win_Id( ActiveWin );
	Refresh = SavRefresh;

	return ( );

// **** Internal Routines ****


_ShowResults:
	if ( !g_FsLstTab ) {
		FsLstGetWin( false, _rwa_AddTab );
	}
  if ( g_FsLstTab && !Parse_Int( "/NS=", MParm_Str ) ) {
		RwShow( _rws_Activate, g_FsLstTab );
		FsLstUpdate( 0 );
	}
	ret;

}  // FS

macro IncSrch trans2
/************************************************************************

Module Name:  IncSrch

Description:  Incremental Search such as in Emacs and such.

Creation Date:  02-19-93 04:07pm
 MNB modified to make this usable for MEW 09-09-94

Key Assignments:		<Esc> - cancels search and returns cursor to
														original position prior to the search.
									 <AltP> - searches backwards (previous)
									 <AltN> - searches for next occurrence
							<Backspace> - removes the last char in the search
														string and searches for the new string
									 <AltW> - performs a word search
								   <AltC> - performs case sensitive searhing

************************************************************************/
{
	int t_reg_exp_Stat = reg_exp_Stat, // Save system vars so we can restore
			t_ignore_case = ignore_case,  // them to their original state on exit
			t_refresh = refresh,
			orig_line,
			tp,
			New_line_Num,
			newline,
			backward = parse_int('/BWD=', MParm_Str),
			case_sensitive = 0;
	int MsgChanged = True;
	int Found = True;
	int Again = 0;
	int Done = False;
	int Kx;
	int AddChar;

	str Search_Str = "",
			MStr,
			Word_Srch,
			Bwd,
			Cs;

	struct TMsg Msg;
	struct TKeyboardState KState;

	if ( Backward != 0 ) {
		Backward = _Backward;
		Bwd = "Bwd ";
	}
	Reg_Exp_Stat = False;
	Ignore_Case = True;
	Mark_Pos;
	while ( True ) {
		while ( !PeekMessage( &Msg, 0, 0, 0, PM_NOREMOVE ) );
		AddChar = false;
		if ( MsgChanged ) {
			Redraw;
			Orig_Line = C_Line;
			NewLine = 0;
			Make_Message( Bwd + Cs + "I-Search: " + Word_Srch + "\"" + Search_Str +
					"\" " + MStr );
			MsgChanged = False;
		}
		Refresh = False;
		switch ( Msg.Message ) {
			case WM_SYSKEYDOWN :
			case WM_KEYDOWN :
				if ( ( Msg.WParam == VK_Capital ) || ( Msg.WParam == VK_NumLock ) ) {
					PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
					TranslateMessage( &Msg );
					DispatchMessage( &Msg );
					break;
				}
      	if ( Msg.WParam == vk_Escape ) {
					PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
					Done = True;
					break;
				}
				if ( ( Msg.WParam == VK_Shift ) || ( Msg.WParam == VK_Control ) ||
						( Msg.WParam == VK_Menu ) )	{
					PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
					break;
				}
				if ( Msg.WParam == VK_Back ) {
					PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
					MsgChanged = True;
					Search_Str = Str_Del( Search_Str, Svl( Search_Str ), 1 );
					if ( Svl( Search_Str ) == 0 ) {
						break;
					}
					goto Search_Only;
				}
				if ( Msg.Message == wm_SysKeyDown ) {
					if ( Msg.WParam == 87 ) {  			// Alt W
						PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
						MsgChanged = True;
						if ( Global_Int( "Inc_Word_Srch" ) ) {
							Set_Global_Int( "Inc_Word_Srch", 0 );
							Word_Srch = "";
						}
						else {
							Set_Global_Int( "Inc_Word_Srch", 1 );
							Word_Srch = "Word ";
							if ( Svl( Search_Str ) != 0 ) {
								goto Search_Only;
							}
						}
					}
					else if ( Msg.WParam == 67 ) {	// Alt C
						PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
						MsgChanged = True;
						if ( Case_Sensitive ) {
							Case_Sensitive = 0;
							Ignore_Case = True;
							Cs = "";
						}
						else {
							Case_Sensitive = _CaseSensitive;
							Ignore_Case = False;
							Cs = "Case ";
							if ( Svl( Search_Str ) != 0 ) {
								goto Search_Only;
							}
						}
					}
					else if ( Msg.WParam == 78 ) {  // Alt N
						PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
						MsgChanged = True;
						Backward = 0;
						Bwd = "";
						Again = 1;
						Right;
						goto Search_Only;
					}
					else if ( Msg.WParam == 80 ) {	// Alt P
						PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
						MsgChanged = True;
						Backward = _Backward;
						Bwd = "Bwd ";
						Again = -1;
						Left;
						goto Search_Only;
					}
					else {
						Done = True;
						break;
					}
				}
				else {
					Kx = 0;
      		GetKeyboardState( &KState );
					if ( ToAscii( Msg.WParam, MapVirtualKey( Msg.WParam, 0 ), &KState.K,
							&Kx, 0 ) < 1 ) {
						Done = True;
						break;
					}
					PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
					TranslateMessage( &Msg );
				}
				break;

			case WM_CHAR :
				PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
				/*
				* All alphanumeric keys are added to the search string,
				* but only if the new search string finds something.
				*/
				str Jx = Char( Msg.WParam );

//				if ( !Found && Svl( Search_Str ) ) {
//					break;
//				}
				MsgChanged = True;
				Search_Str += Jx;
				AddChar = true;

	Search_Only:
				Mark_Pos;
				if ( Global_Int( "Inc_Word_Srch" ) ) {
					Return_Str = Search_Str;
					Rm( "Srch_Across_Line /B=" + Str( Backward ) );
				}
				else {
					Return_Int = Find_Text( Search_Str, 0, Backward | Case_Sensitive );
				}
				if ( Return_Int ) {
					Pop_Mark;
          if ( Collapse_Mode & 0x01 ) {
            if ( Line_Stat & 0x04 ) {
              Rm( "Collapse^CollapseMouse /M=2" );
            }
          }
					call Highlight_Find;
					MStr = "";
					Found = True;
				}
				else {
					Goto_Mark;
					if ( Again > 0 ) {
						Left;
						Find_Text( Search_Str, 0, Case_Sensitive );
						call Highlight_Find;
					}
					else if ( Again < 0 ) {
						Right;
						Find_Text( Search_Str, 0, Case_Sensitive );
						call Highlight_Find;
					}
					Rm( "MEERROR^Beeps /C=2" );
					MStr = " String not found";
					Found = False;
					if ( AddChar ) {
						Search_Str = Copy( Search_Str, 1, Svl( Search_Str ) - 1 );
					}
				}
				Again = 0;
				break;

			default:
				PeekMessage( &Msg, 0, 0, 0, PM_REMOVE );
      	if ( ( ( Msg.Message <= wm_MouseFirst ) || ( Msg.Message > wm_MouseLast ) ) &&
          	( ( Msg.Message < wm_NCLButtonDown ) || ( Msg.Message > wm_NCMButtonDblClk ) ) ) {
        	TranslateMessage( &Msg );
        	DispatchMessage( &Msg );
      	}
		}
		if ( Done ) {     // Cancel and return cursor to original
			break;
		}
	}
	if ( Msg.WParam == vk_Escape ) {     // Cancel and return cursor to original
		Goto_Mark;									// position if ESC is pressed
		Redraw;
	}
	else {
		Pop_Mark;
		// Set normal search to use the original search pattern
		g_SearchStr  = Search_Str;
		// Force search for repeat
		g_SearchMode = false;
	}
	reg_exp_stat = t_reg_exp_stat; // Restore system variables
	ignore_case = t_ignore_case;
	refresh = t_refresh;

  Make_Message( "" ); // Erase prompt
	goto Done;

/*
 * These subroutines were swiped from MEUTIL2 and modified a bit.
 */
highlight_find:
	if (  c_line > orig_line  ) {
		if(  (c_line - orig_line) <= (win_CHeight - c_row)  ) {
			tp = c_line;
			goto_line(orig_line);
			while(  c_line != tp  ) {
				down;
			}
		}
		else {
			call Center_line;
		}
	}
	else if ( newline == 0 ) {
//    if(  (orig_line - c_line) <= (win_CHeight - (win_CHeight - c_row))  ) {
		if ( ( Orig_Line - C_Line ) < C_Row ) {
			tp = c_line;
			goto_line(orig_line);
			while(  c_line != tp  ) {
				up;
			}
		}
		else {
			call Center_line;
		}
	}
  if ( Event_Macro != "" ) {
    Key1 = 0;
    Key2 = 0;
    Rm( Event_Macro );
  }
	Refresh = True;
//	tp = c_col;
//	goto_col(search_end_col);
//	goto_col(tp);
	Search_Highlight = Buffer_Id;
	ret;


/* will center the selected line on the screen if possible */
Center_line:
	New_line_Num = C_line;
//	tp = c_col;
	Tp = Win_CHeight / 2;

	while ( C_Row > Tp ) {
		Up;
	}
	while ( C_Row < Tp ) {
		Down;
	}
	Goto_line(New_line_Num);
//	goto_col(tp);
	ret;


done:
/* Comment out the line below if you want the status of Word search
	 to be restored */
	set_global_int('Inc_Word_Srch',0);
}

str ConvSL( str Cs[ max_Line_Length ] ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  00:17

	Function: Support macro for search list.  It finds occurrences of the "/"
						character and duplicates the character

	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Position = 0;

  Position = XPos( "/", Cs, 1 );
  while ( Position ) {
    Cs = Str_Ins("/", Cs, Position );
    Position = XPos( "/", Cs, Position + 2 );
  }
	return ( Cs );

}  // ConvSL

int ExportList( str FName, int Options ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 25-Mar-97  14:58

	Function: Export the data from the search or multi-file search list.

	Entry   : str FName 		- The filename to write the exported data to.
														Defaults to XLIST.TMP in the temp directory.

						int Options 	- Options specifying what data to export

							_xo_FSearch		- Set to export multi-file search list
							_xo_Search		- Set to export search list all occurrences
							_xo_Prompt		- Set to show the export option dialog
							_xo_XLine			- Set to export line number
							_xo_XData			- Set to export line data
							_xo_XCount		- Set to export file found count

 	Exit 		: int						- true if export done, otherwise false

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh 	= Refresh;
	int ActiveWin		= Window_Id;
	int FShow_Line 	= Options & _xo_XLine;
	int FShow_Data 	= Options & _xo_XData;
	int FShow_Count = Options & _xo_XCount;
	int Data_Col 	 	= _xl_LCol;
  int ListWin;
  int LineCnt;
	int Result;
	int Dlg;
  int Jx;

  str TStr[ max_Line_Length ];
  str Line[ max_Line_Length ];
	str LStr;
	str FName;

	if ( Svl( FName ) == 0 ) {
  	FName = TempFileName( _xlFileName ); 	// Name the export file list window
	}

	Result = true;
	if ( Options & _xo_Prompt ) {         // Show export option dialog
		DlgCreate( Dlg );
		DlgAddCtrl( Dlg, dlg_Static, "&File",
				1, 1,
				0, 0,
				100, 0, "" );
		DlgAddCtrl( Dlg, dlg_Text, FName,
				dlg_PosOffset + 5, dlg_PosOffset + 0,
				30, 0,
				1000, 0, "/W=30/ML=255" );

		DlgAddCtrl( Dlg, dlg_GroupBox, "Export",
				1, dlg_PosOffset + 1,
				40, 4,
				101, 0, "" );

		DlgAddCtrl( Dlg, dlg_CheckBox, "&Line numbers",
				dlg_PosOffset + 1, dlg_PosOffset + 1,
				30, 0,
				1100, 0, "" );
		DlgSetInt( Dlg, 1100, FShow_Line != 0 );

		DlgAddCtrl( Dlg, dlg_CheckBox, "Line &data",
				dlg_PosOffset, dlg_PosOffset + 1,
				30, 0,
				1101, 0, "" );
		DlgSetInt( Dlg, 1101, FShow_Data != 0 );

		DlgAddCtrl( Dlg, dlg_CheckBox, "Found &count",
				dlg_PosOffset, dlg_PosOffset + 1,
				30, 0,
				1102, 0, "" );
		DlgSetInt( Dlg, 1102, FShow_Count != 0 );

		DlgAddCtrl( Dlg, dlg_PushButton, "Ok",
				1, dlg_PosOffset | dlg_Units | ( dlg_Units_HLine * 3 ),
				dlg_StanBtnWidth, 0,
				2001, 0, "/R=1" );

		DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
				dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
				dlg_StanBtnWidth, 0,
				2000, 0, "/R=0" );

  	Result = DlgExecute( Dlg, 1000, "Export Search Found List", "", "", 0 );

		FName = DlgGetStr( Dlg, 1000 );
		FShow_Line = DlgGetInt( Dlg, 1100 );
		FShow_Data = DlgGetInt( Dlg, 1101 );
		FShow_Count = DlgGetInt( Dlg, 1102 );
		// Save options in global variable
		g_ExportOpts = ( FShow_Line * _xo_XLine ) | ( FShow_Data * _xo_XData ) |
				( FShow_Count * _xo_XCount );
		DlgKill( Dlg );
	}
	if ( Result ) {
  	Refresh = false;                      // Turn window refresh off
  	Rm( "CreateWindow" );               	// Create a new window for file list
  	ListWin 	= Cur_Window;	              // Save window number
  	File_Name = FName;  									// Name the new file list window
		if ( Options & _xo_Search ) {
			SearchLstGetWin( true, _rwa_None );
		}
		else {
			FsLstGetWin( true, _rwa_None );
		}
    Mark_Pos;                           // Save position in list
    Tof;                                // Go to top of list
    LineCnt = 1;                        // Set line count to first line
		if ( FShow_Line ) {
			Data_Col += _xl_LWidth;
		}
    if ( XPos( _sl_Hdr, Get_Line( ), 1 ) ) {
			// List all occurrences format
    	while ( !At_Eof ) {
      	Line = Get_Line( );           // Get line from list
      	Down;                         // Goto next line
        if ( XPos( _sl_Hdr, Line, 1 ) ) {  // Check for header line
        	// Extract path and filename from header line
        	TStr = Parse_Str( _sl_Hdr, Line );
					if ( !FShow_Count ) {
						if ( Jx = XPos( " --", TStr, 1 ) ) {
        			TStr = Copy( TStr, 1, Jx - 1 );
						}
					}
				}
				else {
					// Extract line number and line data
					if ( !FShow_Line && !FShow_Data ) {
          	continue;                 // Only process header lines
					}
					TStr = "         ";
					if ( FShow_Line ) {
						LStr = str( Parse_Int( _sl_LineNo, Line ) );
						TStr = Str_Ins( LStr, TStr, _xl_LCol +
								( _xl_LWidth - Svl( LStr ) ) );
					}
					if ( FShow_Data ) {
						TStr = Str_Ins( " |" + Parse_Str( _sl_Data, Line ), TStr,
								Data_Col );
					}
        }
      	// Put path and filename to new window
      	Put_Line_To_Win( TStr, LineCnt, ListWin, false );
      	++LineCnt;
    	}
		}
		else {
			// Files only format
			while ( !At_Eof ) {
      	Line = Get_Line( );           // Get line from list
      	Down;                         // Goto next line
				TStr = Parse_Str( _sl_Data, Line );
      	// Put path and filename to new window
      	Put_Line_To_Win( TStr, LineCnt, ListWin, false );
      	++LineCnt;
			}
		}
    Goto_Mark;                          // Restore postion in list
  	Switch_Window( ListWin );	          // Switch to the new file list window
  	Refresh = SavRefresh;               // Restore window refresh
	}
	return ( Result );

}  // ExportList

macro SearchTabDlg trans2
/******************************************************************************
															 Multi-Edit Macro
															 06-Aug-97  16:20

	Function: The main tabbed search dialog.

	Entry   : "/SETUP=1"	- Set when called from Customize dialog
 						"/T#="			- The number of the tab to show.

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int M				= Parse_Int( "/M=", MParm_Str );
  int Dlg 		= Parse_Int( "/DLG=", MParm_Str );
  int Result	= Parse_Int( "/RES=", MParm_Str );
	int Setup		= Parse_Int( "/SETUP=", MParm_Str );

  switch ( M ) {

		case 0 :
  		if ( g_hSRDialog != 0 ) {
        // don't allow multiple occurrences, switch to currently active dialog
    		SetActiveWindow( g_hSRDialog );
				// Select correct tab
				DlgActivateTab( g_SearchTabDlg, id_st_TabBar,
						Parse_Int( "/T#=", MParm_Str ) );
				return ( );
			}
  		SetSearchHistory( "", true, 0, 0 );

			call _BuildCtrls;
//			call _EndDlg;
//			DlgKill( Dlg );
			Return_Int = false;
			break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }
  return ( );

// **** Internal routines ****


_BuildCtrls:

	str TcStr = "/TC=" + Str( id_st_TabBar );

  if ( !Dlg ) {
    DlgCreate( Dlg );
	}
	if ( XPos( "/T#=", MParm_Str, 1 ) ) {
		g_SearchTabNo = Parse_Int( "/T#=", MParm_Str );
	}
  DlgAddCtrl( Dlg, dlg_TabBar, "",
			1,  dlg_Units,
			_stab_Width, _stab_Height,
			id_st_TabBar, 0, "/IL=1" );

  DlgAddCtrl( Dlg, dlg_SubDlg, "Find",
			dlg_PosOffset, dlg_PosOffset,
			0, 0,
			-1, 0,
			"/IM=BT_SR_100_S" + TcStr + "/BM=_SearchDlg //SM=0" +
			"//H=" + Parse_Str( "/H=", MParm_Str ) +
			"//SWG=" + Parse_Str( "/SWG=", MParm_Str ) +
			"//SRG=" + Parse_Str( "/SRG=", MParm_Str ) +
			"//SETUP=" + Str( Setup ) );

  DlgAddCtrl( Dlg, dlg_SubDlg, "Replace",
			dlg_PosOffset, dlg_PosOffset,
			0, 0,
			-1, 0,
			"/IM=BT_SR_101_S" + TcStr + "/BM=_SearchDlg //SM=1" +
			"//H=" + Parse_Str( "/H=", MParm_Str ) +
			"//SWG=" + Parse_Str( "/SWG=", MParm_Str ) +
			"//SRG=" + Parse_Str( "/SRG=", MParm_Str ) +
			"//RPG=" + Parse_Str( "/RPG=", MParm_Str ) +
			"//SETUP=" + Str( Setup ) );

  DlgAddCtrl( Dlg, dlg_SubDlg, "File find",
			dlg_PosOffset, dlg_PosOffset,
			0, 0,
			-1, 0,
			"/IM=BT_SR_103_S" + TcStr + "/BM=_FileSearchDlg //SM=0" +
			"//H=" + Parse_Str( "/H=", MParm_Str ) +
			"//SWG=" + Parse_Str( "/SWG=", MParm_Str ) +
			"//SRG=" + Parse_Str( "/SRG=", MParm_Str ) +
			"//SPG=" + Parse_Str( "/SPG=", MParm_Str ) +
			"//SETUP=" + Str( Setup ) );

  DlgAddCtrl( Dlg, dlg_SubDlg, "File replace",
			dlg_PosOffset, dlg_PosOffset,
			0, 0,
			-1, 0,
			"/IM=BT_SR_104_S" + TcStr + "/BM=_FileSearchDlg //SM=1" +
			"//H=" + Parse_Str( "/H=", MParm_Str ) +
			"//SWG=" + Parse_Str( "/SWG=", MParm_Str ) +
			"//SRG=" + Parse_Str( "/SRG=", MParm_Str ) +
			"//RPG=" + Parse_Str( "/RPG=", MParm_Str ) +
			"//SPG=" + Parse_Str( "/SPG=", MParm_Str ) +
			"//SETUP=" + Str( Setup ) );

  DlgAddCtrl( Dlg, dlg_SubDlg, "Hilite",
			dlg_PosOffset, dlg_PosOffset,
			0, 0,
			-1, 0,
			"/IM=BT_SR_117_S" + TcStr + "/BM=_GHighlightDlg " +
			"//H=" + Parse_Str( "/H=", MParm_Str ) + "//SETUP=" + Str( Setup ) );
  DlgSetInt( Dlg, id_st_TabBar, g_SearchTabNo );

  DlgAddCtrl( Dlg, dlg_SubDlg, "Options",
			dlg_PosOffset, dlg_PosOffset,
			0, 0,
			-1, 0,
			TcStr + "/BM=SrchOptionsDlg //H=" + Parse_Str( "/H=", MParm_Str ) +
			"//SETUP=" + Str( Setup ) );

  if ( M == 0 ) {
		DlgAddCtrl( Dlg, dlg_PushButton, "&Search",
				1, dlg_Units | ( ( _stab_Height * 12 ) + 3 ),
				dlg_StanBtnWidth, 0,
				id_sr_SearchBtn, dlgf_DefButton, "" );

  	DlgAddCtrl( Dlg, dlg_PushButton, "&Replace",
				dlg_PosOffset + dlg_StanBtnWidth + 1, dlg_PosOffset,
				dlg_StanBtnWidth, 0,
				id_sr_ReplaceBtn, 0, "" );

  	DlgAddCtrl( Dlg, dlg_PushButton, "&All",
				dlg_PosOffset + dlg_StanBtnWidth + 1, dlg_PosOffset,
				dlg_StanBtnWidth, 0,
				id_sr_AllBtn, 0, "" );

  	DlgAddCtrl( Dlg, dlg_PushButton, "",
				dlg_PosOffset + dlg_StanBtnWidth + 1, dlg_PosOffset,
				dlg_StanBtnWidth, 0,
				id_sr_DirSwitchBtn, 0, "" );


  	DlgAddCtrl( Dlg, dlg_PushButton, "Defaul&ts",
				_stab_Width - 34, dlg_PosOffset,
				dlg_StanBtnWidth, 0,
				id_sr_DefaultsBtn, 0, "" );

  	DlgAddCtrl( Dlg, dlg_PushButton, "Close",
				_stab_Width - 22, dlg_PosOffset,
				dlg_StanBtnWidth, 0,
				id_std_Close, 0, "/R=0" );

  	DlgAddCtrl( Dlg, dlg_PushButton, "Help",
				dlg_PosOffset | dlg_StanBtnWidth + 2, dlg_PosOffset,
				dlg_StanBtnWidth, 0,
				id_std_Help, 0, "/R=2" );

    Result = DlgExecute( Dlg, -1, "Search", "",
						 "/PARENT=" + Parse_Str( "/DLGHANDLE=", MParm_Str ) +
					 	 "/RPOS=" + _g_SearchTabDlgPos +
						 "/H=" + hc_SearchDlg +
						 "/HOOK=_SearchTabDlgProc",
						 dlg_Modeless | dlg_NoParDisable | dlg_MaximizeBtn );
  }
  ret;


_EndDlg:
  g_SearchTabNo = DlgGetInt( Dlg, id_st_TabBar );
	if ( Result && Setup ) {
		Set_Global_Int( "Setup_Changed", Global_Int( "Setup_Changed" ) | 0x01 );
	}
  ret;

}  // SearchTabDlg

int _SearchTabDlgProc(
	int &RetVal,
	int Window,
	int	Message,
	int WParam,
	int LParam,
	str Parms
	) trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  12:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Post = true;

//MsgLog( 1, "_SearchTabDlgProc", Window, Message, WParam, LParam );
	switch ( Message ) {

    case wm_Activate :
      if ( ( WParam & 0xffff ) != wa_Inactive ) {
				call _SendChildMsg;
			}
			break;

		case wm_Destroy :
			SCaretPos 			= 0;
      g_hSRDialog 		= 0;
			g_SearchTabDlg 	= 0;
			g_SrCollapsed		= false;
  		Set_Global_Str( "Search_History0", "" );
  		Set_Global_Str( "Replace_History0", "" );
			break;

		case wm_SysCommand :
			switch ( WParam & 0xfff0 ) {

				case sc_Close :
					call _DoClose;
					break;

				case sc_Maximize :
					call _SendChildMsg;
					RetVal = 0;
					return ( 1 );

				case sc_Restore :
					RetVal = 0;
					return ( 1 );
			}
			break;

    case wm_Command :
			if ( ( WParam >> 16 ) == bn_Clicked ) {
      	switch ( WParam & 0xffff ) {

        	case dlg_WCmd_Init :
          	g_hSRDialog 		= Window;
						g_SearchTabDlg 	= Parse_Int( "/DLG=", Parms );
          	break;

					case id_std_Close :
						call _DoClose;
						break;

					case id_sr_SearchBtn :
					case id_sr_ReplaceBtn :
					case id_sr_AllBtn :
					case id_sr_DirSwitchBtn :
					case id_sr_DefaultsBtn :
						call _SendChildMsg;
						break;
				}
			}
			break;
	}
  return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

// **** Internal Routines ****


_DoClose:
	g_SearchTabNo = DlgGetCurrentTabId( GetDlgItem( Window, id_st_TabBar ) );
	ret;


_SendChildMsg:

	str SubDlgInfo = DlgGetSubDlgInfo( 0, Window, id_st_TabBar, -1 );

	int SubDlgWin = Parse_Int( "/WH=", SubDlgInfo );

	PostMessage( SubDlgWin, Message, WParam, LParam );
	ret;

}  // _SearchTabDlgProc

macro _SearchDlg trans2
/******************************************************************************
															 Multi-Edit Macro
															 21-Aug-97  01:04

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int M 		 			= Parse_Int( "/M=", MParm_Str );
  int Dlg 	 			= Parse_Int( "/DLG=", MParm_Str );
  int Result 			= Parse_Int( "/RES=", MParm_Str );
	int SetupOnly		= Parse_Int( "/SETUP=", MParm_Str );
	int SearchMode	= g_SearchMode;

	str GSwitches		= Parse_Str( "/SWG=", MParm_Str );
	str GSearchStr 	= Parse_Str( "/SRG=", MParm_Str );
	str GReplaceStr	= Parse_Str( "/RPG=", MParm_Str );
	str GSColBeg;
	str GSColEnd;

  if ( XPos( "/SM=", MParm_Str, 1 ) )  {
    SearchMode = Parse_Int( "/SM=", MParm_Str );
  }
	if ( Svl( GSwitches ) == 0 ) {
		if ( SetupOnly ) {
			if ( SearchMode ) {
				GSwitches = _g_DefReplSwitches;
			}
			else {
				GSwitches = _g_DefSwitches;
			}
		}
		else {
			if ( SearchMode ) {
				GSwitches = _g_ReplSwitches;
			}
			else {
				GSwitches = _g_Switches;
			}
		}
	}
	if ( Svl( GSearchStr ) == 0 ) {
		GSearchStr = _g_SearchStr;
	}
	if ( Svl( GReplaceStr ) == 0 ) {
		GReplaceStr = _g_ReplaceStr;
	}
	if ( SetupOnly ) {
		GSColBeg = _g_DefSearchColBeg;
		GSColEnd = _g_DefSearchColEnd;
	}
	else {
		GSColBeg = _g_SearchColBeg;
		GSColEnd = _g_SearchColEnd;
	}
  switch ( M ) {

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }
  return ( );

// **** Internal routines ****


_BuildCtrls:

	int StrWidth 	= 57;
	int X;
	int Y;
	int FDisable;
	int Opt;
	int IgnoreCase;
	int GlobalSrch;
	int Restrict;
	int AllWindows;
	int Project;
	int Backwards;
	int Prompted;
	int ExitNoFind;
	int CursorStart;
	int MarkText;
	int Columns;

	str Bitmap;
	str HelpContext	= Parse_Str( "/H=", MParm_Str );

	if ( Svl( HelpContext ) == 0 ) {
		if ( SetupOnly ) {
			if ( SearchMode ) {
				HelpContext = hc_ReplaceDef;
			}
			else {
				HelpContext = hc_FindDef;
			}
		}
		else {
			if ( SearchMode ) {
				HelpContext = hc_Replace;
			}
			else {
				HelpContext = hc_Find;
			}
		}
	}
	call _SetCtrls;

	X = 1;
	Y = dlg_Units;

	if ( !SetupOnly ) {
    DlgAddCtrl( Dlg, dlg_Static, "Sear&ch for:",
				X, Y,
				0, 0,
        -1, 0, "" );

    DlgAddCtrl( Dlg, dlg_Text, Global_Str( GSearchStr ),
      	dlg_PosOffset + 14, dlg_PosOffset,
				StrWidth, 0,
        id_sr_SearchStr, 0, "/ML=256/HISTORY=Search_History" );

		if ( SearchMode ) {
      DlgAddCtrl( Dlg, dlg_Static, "Re&place with:",
      		dlg_NegOffset + 14, dlg_PosOffset + 1,
					0, 0,
          -1, 0, "" );

      DlgAddCtrl( Dlg, dlg_Text, Global_Str( GReplaceStr ),
      		dlg_PosOffset + 14, dlg_PosOffset,
					StrWidth, 0,
          id_sr_ReplaceStr, 0, "/ML=256/HISTORY=Replace_History" );
      Y = dlg_PosOffset | 1;
		}
    else
    {
      Y = dlg_PosOffset | 2;
    }
		X = dlg_NegOffset + 14;
	}
  DlgAddctrl( Dlg, Dlg_GroupBox, "Type",
    	X, Y,
			30, 4,
      id_sr_TypeGrp, 0, "" );

  DlgAddCtrl( Dlg, Dlg_RadioButton, "&Literal",
      dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
      id_sr_LiteralRB, 0, "" );
  DlgSetInt( Dlg, id_sr_LiteralRB, Opt == 1 );

  DlgAddCtrl( Dlg, Dlg_RadioButton, "Regular &expression",
      dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_RegExpRB, 0, "" );
  DlgSetInt( Dlg, id_sr_RegExpRB, Opt == 2 );

  DlgAddCtrl( Dlg, Dlg_RadioButton, "Wor&d/Phrase search",
      dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_WordSrchRB, 0, "" );
  DlgSetInt( Dlg, id_sr_WordSrchRB, Opt == 3 );

  DlgAddCtrl( Dlg, dlg_GroupBox, "Mode",
      dlg_NegOffset + 1, dlg_PosOffset | dlg_Units_5QLines - 1,
      30, 3,
      id_sr_ModeGrp, 0, "" );

	if ( SearchMode ) {
    DlgAddCtrl( Dlg, Dlg_CheckBox, "Pr&ompted replace",
        dlg_PosOffset + 1, dlg_PosOffset + 1,
				0, 0,
        id_sr_PromptSrchCB, 0, "" );
    DlgSetInt( Dlg, id_sr_PromptSrchCB, Prompted );

    DlgAddCtrl( Dlg, Dlg_CheckBox, "E&xit when nothing found",
        dlg_PosOffset + 0, dlg_PosOffset + 1,
				0, 0,
        id_sr_ExitNoFindCB, 0, "" );
    DlgSetInt( Dlg, id_sr_ExitNoFindCB, ExitNoFind );

	}
	else {
    DlgAddCtrl( Dlg, dlg_CheckBox, "Pr&ompted search",
      	dlg_PosOffset + 1, dlg_PosOffset + 1,
				0, 0,
        id_sr_PromptSrchCB, 0, "" );
    DlgSetInt( Dlg, id_sr_PromptSrchCB, Prompted );

    DlgAddCtrl( Dlg, dlg_CheckBox, "E&xit when nothing found",
        dlg_PosOffset + 0, dlg_PosOffset + 1,
				0, 0,
        id_sr_ExitNoFindCB, 0, "" );
    DlgSetInt( Dlg, id_sr_ExitNoFindCB, ExitNoFind );

	}
  DlgAddCtrl( Dlg, dlg_GroupBox, "",
      dlg_NegOffset + 1, dlg_PosOffset | dlg_units_5QLines,
      30, 3,
      id_sr_ColGrp, 0, "" );

	DlgAddCtrl( Dlg, dlg_CheckBox, "Col&umns",
			dlg_PosOffset + 1, dlg_PosOffset + 0,
			0, 0,
			id_sr_ColumnsCB, 0, "" );
    DlgSetInt( Dlg, id_sr_ColumnsCB, Columns );

	DlgAddCtrl( Dlg, dlg_Static, "Start",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_sr_BegColLbl, 0, "" );

	DlgAddCtrl( Dlg, dlg_Integer, "",
			dlg_PosOffset + 6, dlg_PosOffset,
			8, 0,
			id_sr_BegCol, 0, "/MIN=0/MAX=" + Str( max_Line_Length ) );
	DlgSetInt( Dlg, id_sr_BegCol, Global_Int( GSColBeg ) );

	DlgAddCtrl( Dlg, dlg_Static, "Stop",
			dlg_NegOffset + 6, dlg_PosOffset + 1,
			0, 0,
			id_sr_EndColLbl, 0, "" );

	DlgAddCtrl( Dlg, dlg_Integer, "",
			dlg_PosOffset + 6, dlg_PosOffset,
			8, 0,
			id_sr_EndCol, 0, "/MIN=0/MAX=" + Str( max_Line_Length ) );
	DlgSetInt( Dlg, id_sr_EndCol, Global_Int( GSColEnd ) );

	DlgGetXY( Dlg, id_sr_TypeGrp, X, Y );
  DlgAddCtrl( Dlg, dlg_GroupBox, "Options",
      dlg_Units | X + ( 32 * dlg_Units_Per_Col ), dlg_Units | Y,
      39, 8,
      id_sr_OptionGrp, 0, "" );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Backward search",
      dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
      id_sr_BackwardCB, 0, "" );
  DlgSetInt( Dlg, id_sr_BackwardCB, Backwards );


  DlgAddCtrl( Dlg, dlg_CheckBox, "Case sensiti&ve",
      dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_CaseCB, 0, "" );
  DlgSetInt( Dlg, id_sr_CaseCB, IgnoreCase );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Global search",
      dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_GlobalSrchCB, 0, "" );
  DlgSetInt( Dlg, id_sr_GlobalSrchCB, GlobalSrch );

  DlgAddCtrl( Dlg, dlg_CheckBox, "Restrict to &marked block",
      dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_BlockSrchCB, 0, '');
  DlgSetInt( Dlg, id_sr_BlockSrchCB, Restrict );

  DlgAddCtrl( Dlg, dlg_CheckBox, "Search all &windows",
      dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_AllWindowsCB, 0, "" );
  DlgSetInt( Dlg, id_sr_AllWindowsCB, AllWindows );

	FDisable = 0;
  DlgAddCtrl( Dlg, dlg_CheckBox, "Search pro&ject",
      dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_ProjectSrchCB, FDisable, "" );
  DlgSetInt( dlg, id_sr_ProjectSrchCB, Project );

	if ( SearchMode ) {
    DlgAddCtrl( Dlg, dlg_CheckBox, "Cursor le&ft at start of new text",
				dlg_PosOffset, dlg_PosOffset + 1,
				0, 0,
				id_sr_PosBegStrCB, 0, "" );
		DlgSetInt( Dlg, id_sr_PosBegStrCB, CursorStart );
	}
	else {
    DlgAddCtrl( Dlg, Dlg_CheckBox, "Mar&k found text",
        dlg_PosOffset + 0, dlg_PosOffset + 1,
        0, 0,
        id_sr_MarkFndTxtCB, 0, "" );
    DlgSetInt( Dlg, id_sr_MarkFndTxtCB, MarkText != 0 );
	}

	if ( !SetupOnly ) {
  	DlgAddCtrl( Dlg, dlg_PushButton, "Al&ias",
        _stab_Width - 33, dlg_Units | ( ( ( _stab_Height - 3 ) * 12 ) + 3 ),
      	dlg_StanBtnWidth, 0,
      	id_sr_AliasBtn, 0, "" );

  	DlgAddCtrl( Dlg, dlg_PushButton, "Reg Ex &Help",
				dlg_PosOffset | dlg_StanBtnWidth + 2, dlg_PosOffset,
      	dlg_StanBtnWidth + 4, 0,
      	id_sr_RegExpHlpBtn, 0, "" );

		Return_Str = "/H=" + HelpContext +
							 	 "/HOOK=_SearchDlgProc //SM=" + Str( SearchMode );
	}
	ret;


_EndDlg:
	if ( !SetupOnly ) {
		// Always save settings
		Result = true;
	}
	if ( Result ) {

  	str Switches[ 40 ] = "";

    if ( DlgGetInt( Dlg, id_sr_RegExpRB ) == 0 ) {
      Switches += "X";
    }
    if ( DlgGetInt( Dlg, id_sr_WordSrchRB ) != 0 ) {
      Switches += "W";
    }
    if ( DlgGetInt( Dlg, id_sr_PromptSrchCB ) != 0 ) {
			Switches += "P";
    }
    if ( DlgGetInt( Dlg, id_sr_ExitNoFindCB ) != 0 ) {
      Switches += "K";
    }
		if ( DlgGetInt( Dlg, id_sr_ColumnsCB ) != 0 ) {
			Switches += "O";
		}
    if ( DlgGetInt( Dlg, id_sr_BackwardCB ) != 0 ) {
      Switches += "B";
    }
    if ( DlgGetInt( Dlg, id_sr_CaseCB ) == 0 ) {
      Switches += "I";
    }
    if ( DlgGetInt( Dlg, id_sr_GlobalSrchCB ) != 0 ) {
      Switches += "G";
    }
    if ( DlgGetInt( Dlg, id_sr_BlockSrchCB ) != 0) {
      Switches += "R";
    }
    if ( DlgGetInt( Dlg, id_sr_AllWindowsCB ) != 0) {
      Switches += "A";
    }
		if ( DlgGetInt( Dlg, id_sr_ProjectSrchCB ) != 0 ) {
			Switches += "J";
		}
    if ( SearchMode ) {
      if ( DlgGetInt( Dlg, id_sr_PosBegStrCB ) != 0 ) {
        Switches += "C";
      }
    }
		else {
    	if ( DlgGetInt( Dlg, id_sr_MarkFndTxtCB ) ) {
      	Switches += "M";
    	}
		}
    Set_Global_Str( GSwitches, Switches );
    Set_Global_Int( GSColBeg, DlgGetInt( Dlg, id_sr_BegCol ) );
    Set_Global_Int( GSColEnd, DlgGetInt( Dlg, id_sr_EndCol ) );
	}
	if ( !SetupOnly ) {
  	// Save Search str and add to history list
		Return_Str = DlgGetStr( Dlg, id_sr_SearchStr );
  	Set_Global_Str( GSearchStr, Return_Str );
  	Rm( "History_List /M=1/HISTORY=SEARCH_HISTORY" );
  	if ( SearchMode ) {
    	// Save Replace str and add to history list
  		Return_Str = DlgGetStr( Dlg, id_sr_ReplaceStr );
    	Set_Global_Str( GReplaceStr, Return_Str );
  		Rm( "History_List /M=1/HISTORY=REPLACE_HISTORY" );
  	}
		g_RepSearch = false;
	}
	ret;


_SetCtrls:

  str Switches[ 40 ] = Global_Str( GSwitches );

	IgnoreCase 	= XPos( "I", Switches, 1 ) == 0;
	GlobalSrch 	= XPos( "G", Switches, 1 ) != 0;
  Restrict		= XPos( "R", Switches, 1 ) != 0;
	AllWindows	= XPos( "A", Switches, 1 ) != 0;
	Project			= XPos( "J", Switches, 1 ) != 0;
	Backwards 	= XPos( "B", Switches, 1 ) != 0;
	Prompted 		= XPos( "P", Switches, 1 ) != 0;
  ExitNoFind	= XPos( "K", Switches, 1 ) != 0;
	CursorStart	= XPos( "C", Switches, 1 ) != 0;
  MarkText		= XPos( "M", Switches, 1 ) != 0;
	Columns			= XPos( "O", Switches, 1 ) != 0;

	if ( !XPos( "X", Switches, 1 ) ) {
		Opt = 2;
	}
	else if ( XPos( "W", Switches, 1 ) ) {
		Opt = 3;
	}
	else {
		Opt = 1;
	}
	ret;

}  // _SearchDlg

int _SearchDlgProc(
	int &RetVal,
	int Window,
	int	Message,
	int WParam,
	int LParam,
	str Parms
	) trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  12:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SearchMode 	= Parse_Int( "/SM=", Parms );
	int BlkOn 			= Block_Stat > 0;
	int Parent			= GetParent( Window );
  int ExitNoFind;
	int Jx;
	int EnableFlag;
	int HideFlag;
  int Lock;

	str TStr;

	switch ( Message ) {

    case wm_Activate :
      if ( ( WParam & 0xffff ) != wa_Inactive ) {
				if ( !g_RepSearch ) {
					// Add current word to the top of the search history list
					TStr = SetSearchHistory( "", true, Window, id_sr_SearchStr );
					if ( SearchMode ) {
						// Add current word to the top of the replace history list
						SetSearchHistory( TStr, false, Window, id_sr_ReplaceStr );
					}
				}
				else {
					if ( SearchMode ) {
        		EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), true );
//						if ( !g_SrCollapsed ) {
//							call _Collapse;
//						}
					}
				}
        EnableWindow( GetDlgItem( Window, id_sr_BlockSrchCB ), BlkOn );
				if ( SearchMode ) {
					if ( XPos( "R", Caps( g_DefReplSwitches ), 1 ) ) {
						SendDlgItemMessage( Window, id_sr_BlockSrchCB, bm_SetCheck, BlkOn,
								0 );
					}
					// Set direction checkbox
					if ( XPos( "B", Caps( g_ReplSwitches), 1 ) ) {
						Jx = true;
					}
					else {
						Jx = false;
					}
					SendDlgItemMessage( Window, id_sr_BackwardCB, bm_SetCheck, Jx, 0 );
				}
				else {
					if ( XPos( "R", Caps( g_DefSwitches ), 1 ) ) {
						SendDlgItemMessage( Window, id_sr_BlockSrchCB, bm_SetCheck, BlkOn,
								0 );
					}
					// Set direction checkbox
					if ( XPos( "B", Caps( g_Switches), 1 ) ) {
						Jx = true;
					}
					else {
						Jx = false;
					}
					SendDlgItemMessage( Window, id_sr_BackwardCB, bm_SetCheck, Jx, 0 );
				}
      }
			return ( true );

		case wm_ShowWindow :
			if ( WParam ) {

				str TStr = "&Replace";

				g_SearchMode = SearchMode;
				// Search button
				EnableWindow( GetDlgItem( Parent, id_sr_SearchBtn ), true );
				ShowWindow( GetDlgItem( Parent, id_sr_SearchBtn ), sw_Show );
				// Replace button
				SendMessageStr( GetDlgItem( Parent, id_sr_ReplaceBtn ), wm_SetText, 0,
						TStr );
				if ( SearchMode && g_RepSearch ) {
					EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), true );
				}
				else {
					EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), false );
				}
				ShowWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), sw_Show );
				// All button
				EnableWindow( GetDlgItem( Parent, id_sr_AllBtn ), true );
				ShowWindow( GetDlgItem( Parent, id_sr_AllBtn ), sw_Show );

				// Direction Switch button
				EnableWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), sw_Hide );
				// Defaults button
				EnableWindow( GetDlgItem( Parent, id_sr_DefaultsBtn ), true );
				ShowWindow( GetDlgItem( Parent, id_sr_DefaultsBtn ), sw_Show );
			}
			else if ( g_SrCollapsed ) {
        g_RepSearch = false;
				call _Collapse;
			}
			break;

		case wm_SysCommand :
			switch ( WParam & 0xfff0 ) {

				case sc_Maximize :
					call _Collapse;
					RetVal = 0;
					return ( 1 );

				case sc_Restore :
					RetVal = 0;
					return ( 1 );
			}
			break;

    case wm_Command :
      switch ( WParam & 0xffff ) {

        case dlg_WCmd_Init :
          SetFocus( GetDlgItem( Window, id_sr_SearchStr ) );
          SCaretPos = 0;
          Subclass_With_Macro( GetWindow( GetDlgItem( Window, id_sr_SearchStr ),
              gw_Child ), "SrchStringProc", "/CRS=1" );
          if ( SearchMode ) {
            if ( g_RepSearch ) {
              SendMessage( Parent, dm_SetDefId, id_sr_ReplaceBtn, 0 );
            }
            else {
              EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), false );
            }
          }
          EnableWindow( GetDlgItem( Window, id_sr_BlockSrchCB ), BlkOn );
          if ( SearchMode ) {
            if ( XPos( "R", Caps( g_DefReplSwitches ), 1 ) ) {
              SendDlgItemMessage( Window, id_sr_BlockSrchCB, bm_SetCheck,
                  BlkOn, 0 );
            }
          }
          else {
            if ( XPos( "R", Caps( g_DefSwitches ), 1 ) ) {
              SendDlgItemMessage( Window, id_sr_BlockSrchCB, bm_SetCheck,
                  BlkOn, 0 );
            }
          }
          EnableWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), false );
          ShowWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), sw_Hide );
          call _EnableColumns;
          g_SrCollapsed = 0;
          break;

        case id_sr_SearchStr :
          switch ( WParam >> 16 ) {

            case cbn_EditChange :
              g_RepSearch = false;
              if ( SearchMode ) {
                EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), false );
                SendMessage( Parent, dm_SetDefId, id_sr_SearchBtn, 0 );
              }
              break;
          }
          break;

        case id_sr_ColumnsCB :
          if ( ( WParam >> 16 ) == bn_Clicked ) {
            call _EnableColumns;
          }
          break;

        case id_sr_GlobalSrchCB :
          if ( ( WParam >> 16 ) == bn_Clicked ) {
            if ( SendDlgItemMessage( Window, id_sr_GlobalSrchCB, bm_GetCheck, 0, 0 ) ) {
              g_RepSearch = false;
            }
          }
          break;

        case id_sr_AliasBtn :
          if ( ( WParam >> 16 ) == bn_Clicked ) {
            SearchGetAlias( Window, id_sr_SearchStr, 1 );
          }
          break;

        case id_sr_RegExpHlpBtn :
          if ( ( WParam >> 16 ) == bn_Clicked ) {
            Rm( "MewHelp^RegExpHelp" );
          }
          break;

        // Main tab dlg buttons

        case id_sr_DirSwitchBtn :
          if ( ( WParam >> 16 ) == bn_Clicked ) {
            Jx = SendDlgItemMessage( Window, id_sr_BackwardCB, bm_GetCheck, 0, 0 );
            call _SetDirBtn;
            if ( SearchMode ) {
              SendMessage( Parent, dm_SetDefId, id_sr_ReplaceBtn, 0 );
            }
            else {
              SendMessage( Parent, dm_SetDefId, id_sr_SearchBtn, 0 );
            }
            SetFocus( GetDlgItem( Window, id_sr_SearchStr ) );
            call _DoSearch;
          }
          break;

        case id_sr_SearchBtn :
          if ( ( WParam >> 16 ) == bn_Clicked ) {
            call _DoSearch;
          }
          break;

        case id_sr_AllBtn :
        case id_sr_ReplaceBtn :
          if ( ( WParam >> 16 ) == bn_Clicked ) {
            int CloseDlgFlag = false;

            SReturn_Int = 101;
            call _SetFlags;
            call _SetHistory;
            if ( ( WParam & 0xffff ) == id_sr_AllBtn ) {
              if ( g_SearchOpts & _so_GlobalAllBtn ) {
                g_ReplSwitches += "G";
              }
              if ( g_SearchMode ) {
                g_ReplSwitches += "N";
                if ( g_SearchOpts & _so_GlobalAllBtn ) {
                  g_ReplSwitches += "G";
                }
              }
              else {
                g_Switches += "L";
                if ( g_SearchOpts & _so_GlobalAllBtn ) {
                  g_Switches += "G";
                }
              }
              CloseDlgFlag = true;
            }
            else {
              if ( g_SearchMode ) {
                CloseDlgFlag = XPos( "P", Caps( g_ReplSwitches ), 1 ) == 0;
              }
              else {
                CloseDlgFlag = false;
              }
            }
            if ( XPos( "J", Caps( g_Switches ), 1 ) ) {
              // Search project file list
              g_FSwitches = g_Switches;

              if ( SearchMode ) {
                g_SearchMode = true;
              }
              call _HideParent;
              call _SearchPrj;
              call _CloseParent;
              RetVal = 0;
              return ( true );
            }
            if ( CloseDlgFlag ) {
              call _HideParent;
            }
            else if ( !g_SrCollapsed ) {
              call _Collapse;
            }
            call _SearchAll;
            if ( CloseDlgFlag ||
                ( ExitNoFind && ( g_FoundCount == g_ReplaceCount ) ) )
            {
              call _CloseParent;
              RetVal = 0;
              return ( true );
            }
            g_RepSearch = true;
          }
          break;

        case id_sr_DefaultsBtn :
          if ( ( WParam >> 16 ) == bn_Clicked ) {
            if ( g_SrCollapsed ) {
              call _Collapse;
            }
            call _SetDefaults;
          }
          break;
      }
			break;
	}
  return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

// **** Internal Routines ****

_DoSearch:
  int SR_Prompt;

  str OrigSwitches;

  SReturn_Int = 1;
  call _SetFlags;
  call _SetHistory;
  OrigSwitches  = g_Switches;
  if ( SearchMode ) {
    g_Switches = g_ReplSwitches;
  }
  if ( SR_Prompt = XPos( "P", Caps( g_Switches ), 1 ) ) {
    g_Switches = Str_Del( g_Switches, SR_Prompt, 1 );
  }
  if ( !g_SrCollapsed && ( SR_Prompt || SearchMode ) ) {
    call _Collapse;
  }
  g_SearchMode = false;
  if ( XPos( "J", Caps( g_Switches ), 1 ) ) {
    // Search project file list
    g_FSwitches = g_Switches;

    if ( SearchMode ) {
      g_SearchMode = true;
    }
    g_SearchMode  = SearchMode;
    g_Switches    = OrigSwitches;
    call _HideParent;
    call _SearchPrj;
    call _CloseParent;
    RetVal = 0;
    return ( true );
  }
  else if ( g_RepSearch ) {
    Rm( "RepSrch" );
  }
  else {
    Rm( "S_And_R" );
  }
  g_SearchMode  = SearchMode;
  g_Switches    = OrigSwitches;
  if ( ( !SR_Prompt && !SearchMode ) ||
      ( ExitNoFind && !g_FoundCount ) )
  {
    // Destroy the dialog if not a prompted search and not in replace
    call _CloseParent;
    RetVal = 0;
    return ( true );
  }
  if ( ( g_FoundCount != 0 ) && SearchMode ) {
    // Don't enable Replace button until search
    EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), true );
    if ( g_SrCollapsed ) {
      SendMessage( Parent, dm_SetDefId, id_sr_ReplaceBtn, 0 );
    }
  }
  g_RepSearch = true;
  ret;


_Collapse:
	if ( Message != wm_ShowWindow ) {
//    SendMessage( Parent, wm_SetRedraw, false, 0);
    Lock = LockWindowUpdate( Parent );
	}
  else {
    Lock = false;
  }
	EnableFlag = g_SrCollapsed;
	EnableWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), !EnableFlag );
	if ( EnableFlag ) {
  	HideFlag = sw_Show;
		TStr = "";
		SendMessageStr( GetDlgItem( Window, id_sr_DirSwitchBtn ), wm_SetText, 0,
				TStr );
		ShowWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), sw_Hide );
	}
	else {
  	HideFlag = sw_Hide;
		SendDlgItemMessage( Window, id_sr_SearchStr, cb_ShowDropDown, false, 0 );
		if ( g_SearchMode ) {
			SendDlgItemMessage( Window, id_sr_ReplaceStr, cb_ShowDropDown, false, 0 );
			if ( IsWindowEnabled( GetDlgItem( Window, id_sr_ReplaceBtn ) ) ) {
				SendMessage( Parent, dm_SetDefId, id_sr_ReplaceBtn, 0 );
			}
		}
		Jx = !SendDlgItemMessage( Window, id_sr_BackwardCB, bm_GetCheck, 0, 0 );
		call _SetDirBtn;
		ShowWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), sw_Show );
		SetFocus( GetDlgItem( Window, id_sr_SearchStr ) );
	}
  EnableWindow( GetDlgItem( Window, id_sr_TypeGrp ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_TypeGrp ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_LiteralRB ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_LiteralRB ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_RegExpRB), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_RegExpRB ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_WordSrchRB), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_WordSrchRB ), HideFlag );

	// Mode group
  EnableWindow( GetDlgItem( Window, id_sr_ModeGrp ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_ModeGrp ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_PromptSrchCB ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_PromptSrchCB ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_ExitNoFindCB ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_ExitNoFindCB ), HideFlag );

	// Columns group
  Jx = SendDlgItemMessage( Window, id_sr_ColumnsCB, bm_GetCheck, 0, 0 );
	if ( !EnableFlag ) {
		Jx = false;
	}
  EnableWindow( GetDlgItem( Window, id_sr_ColumnsCB ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_ColumnsCB ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_BegCol ), Jx );
  ShowWindow( GetDlgItem( Window, id_sr_BegCol ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_EndCol ), Jx );
  ShowWindow( GetDlgItem( Window, id_sr_EndCol ), HideFlag );

	// Option group
  EnableWindow( GetDlgItem( Window, id_sr_OptionGrp ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_OptionGrp ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_BackwardCB), EnableFlag);
  ShowWindow( GetDlgItem( Window, id_sr_BackwardCB ), HideFlag );

  EnableWindow( GetDlgItem (Window, id_sr_GlobalSrchCB), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_GlobalSrchCB ), HideFlag );

  EnableWindow( GetDlgItem (Window, id_sr_CaseCB), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_CaseCB ), HideFlag );

	if ( EnableFlag ) {
		Jx = BlkOn;
	}
	else {
		Jx = false;
	}
  EnableWindow( GetDlgItem( Window, id_sr_BlockSrchCB ), Jx );
  ShowWindow( GetDlgItem( Window, id_sr_BlockSrchCB ), HideFlag );

  EnableWindow( GetDlgItem (Window, id_sr_AllWindowsCB), EnableFlag);
  ShowWindow( GetDlgItem( Window, id_sr_AllWindowsCB ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_ProjectSrchCB ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_ProjectSrchCB ), HideFlag );


  if ( SearchMode ) {
    EnableWindow( GetDlgItem( Window, id_sr_PosBegStrCB ), EnableFlag);
    ShowWindow( GetDlgItem( Window, id_sr_PosBegStrCB ), HideFlag);
  }
	else {
  	EnableWindow( GetDlgItem( Window, id_sr_MarkFndTxtCB ), EnableFlag );
  	ShowWindow( GetDlgItem( Window, id_sr_MarkFndTxtCB ), HideFlag );
  }

  EnableWindow( GetDlgItem( Window, id_sr_AliasBtn ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_AliasBtn ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_RegExpHlpBtn ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_RegExpHlpBtn ), HideFlag );

  struct TRect 	Rect;
	struct TPoint PParent;
  struct TPoint PTab;
	struct TPoint PWin;

	int Bottom;
	int HeightDiff;
	int CtrlWin;

	// Get resize location
  GetWindowRect( GetDlgItem( Window, id_sr_TypeGrp ), &Rect );
  Bottom = Rect.Top;

	// Get Parent window size
	GetWindowRect( Parent, &Rect );
	PParent.X = Rect.Right - Rect.Left;
	PParent.Y = Rect.Bottom - Rect.Top;

	// Get Search dialog window size
  GetWindowRect( Window, &Rect );
	PWin.X = Rect.Right - Rect.Left;
	PWin.Y = PParent.Y - ( Rect.Bottom - Rect.Top );

	// Get Tab ctrl window size
  GetWindowRect( GetDlgItem( Parent, id_st_TabBar ), &Rect );
	PTab.X = Rect.Right - Rect.Left;
	PTab.Y = PParent.Y - ( Rect.Bottom - Rect.Top );

  if ( EnableFlag ) {
		HeightDiff 		= -g_SrCollapsed;
		g_SrCollapsed = 0;
  }
	else {
		HeightDiff 		= Rect.Bottom - Bottom - 6;
		g_SrCollapsed = HeightDiff;
  }
	// Resize Search dialog
  SetWindowPos( Window, 0,
			0, 0,
			PWin.X, PParent.Y - PWin.Y - HeightDiff,
			swp_NoActivate | swp_NoZOrder | swp_NoMove );

	// Resize TabBar control
  SetWindowPos( GetDlgItem( Parent, id_st_TabBar ), 0,
			0, 0,
			PTab.X, PParent.Y - PTab.Y - HeightDiff,
			swp_NoActivate | swp_NoZOrder | swp_NoMove );

	// Move Search button
	CtrlWin = GetDlgItem( Parent, id_sr_SearchBtn );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Replace button
	CtrlWin = GetDlgItem( Parent, id_sr_ReplaceBtn );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move All button
	CtrlWin = GetDlgItem( Parent, id_sr_AllBtn );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Direction switch button
	CtrlWin = GetDlgItem( Parent, id_sr_DirSwitchBtn );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Defaults button
	CtrlWin = GetDlgItem( Parent, id_sr_DefaultsBtn );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Cancel button
	CtrlWin = GetDlgItem( Parent, id_std_Close );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Help button
	CtrlWin = GetDlgItem( Parent, id_std_Help );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	if ( Message != wm_ShowWindow ) {
//    SendMessage( Parent, wm_SetRedraw, true, 0 );  // turn refresh of dialog back on
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
	}
	// Resize SearchTab dialog
  SetWindowPos( Parent, 0, 0, 0, PParent.X, PParent.Y - HeightDiff,
			swp_NoActivate | swp_NoZOrder | swp_NoMove );

	if ( Message != wm_ShowWindow ) {
  	RedrawWindow( Parent, 0, 0, rdw_Invalidate | rdw_Erase | rdw_UpdateNow );
	}
  ret;


_SetFlags:
	// Simply sets the flags depending on what is selected in the dialog

  // Sets value for search str
  GetWindowText( GetDlgItem( Window, id_sr_SearchStr ), TStr, 256 );
  g_SearchStr = TStr;
  if ( g_SearchMode ) {
    // Sets value for replace str
    GetWindowText( GetDlgItem( Window, id_sr_ReplaceStr ), TStr, 256 );
    g_ReplaceStr = TStr;
  }
	// Set the begin column restrict global
	GetWindowText( GetDlgItem( Window, id_sr_BegCol ), TStr, 256 );
	Val( Jx, TStr );
	g_SearchColBeg = Jx;

	// Set the end column restrict global
	GetWindowText( GetDlgItem( Window, id_sr_EndCol ), TStr, 256 );
	Val( Jx, TStr );
	g_SearchColEnd = Jx;

  TStr = "";
	if ( !SendDlgItemMessage( Window, id_sr_RegExpRB, bm_GetCheck, 0, 0 ) ) {
    TStr += "X";
  }
  if ( SendDlgItemMessage( Window, id_sr_WordSrchRB, bm_GetCheck, 0, 0 ) ) {
    TStr += "W";
  }
  if ( SendDlgItemMessage( Window, id_sr_PromptSrchCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "P";
  }
  if ( SendDlgItemMessage( Window, id_sr_ExitNoFindCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "K";
    ExitNoFind = true;
  }
  else {
    ExitNoFind = false;
  }
  if ( SendDlgItemMessage( Window, id_sr_ColumnsCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "O";
  }
  if ( SendDlgItemMessage( Window, id_sr_BackwardCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "B";
  }
  if ( SendDlgItemMessage( Window, id_sr_CaseCB, bm_GetCheck, 0, 0 ) == 0 ) {
    TStr += "I";
  }
  if ( SendDlgItemMessage( Window, id_sr_GlobalSrchCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "G";
  }
  if ( SendDlgItemMessage( Window, id_sr_BlockSrchCB, bm_GetCheck, 0, 0 ) ) {
    if ( Block_Stat > 0 ) {
      TStr += "R";
    }
  }
  if ( SendDlgItemMessage( Window, id_sr_AllWindowsCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "A";
  }
  if ( SendDlgItemMessage( Window, id_sr_ProjectSrchCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "J";
  }
  if ( g_SearchMode ) {
		// These options only appear on search and replace
    if ( SendDlgItemMessage( Window, id_sr_PosBegStrCB, bm_GetCheck, 0, 0 ) ) {
      TStr += "C";
		}
    g_ReplSwitches = TStr;
  }
	else {
  	if ( SendDlgItemMessage( Window, id_sr_MarkFndTxtCB, bm_GetCheck, 0, 0 ) ) {
    	TStr += "M";
  	}
    g_Switches = TStr;
  }
  ret;  // _SetFlags


_SetDirBtn:
	SendDlgItemMessage( Window, id_sr_BackwardCB, bm_SetCheck, !Jx, 0 );
	if ( Jx ) {
		TStr = "B&wd";
	}
	else {
		TStr = "F&wd";
	}
	SendMessageStr( GetDlgItem( Parent, id_sr_DirSwitchBtn ), wm_SetText, 0, TStr );
	ret;  // _SetDirBtn


_SetHistory:
	//add items to history list
  Return_Str = g_SearchStr;
  Rm( "History_List /M=1/HISTORY=SEARCH_HISTORY" );
	if ( g_SearchMode ) {
		//add items to history list
  	Return_Str = g_ReplaceStr;
  	Rm( "History_List /M=1/HISTORY=REPLACE_HISTORY" );
	}
	ret;


_SearchPrj:
  Return_Int = GetProjectListFile (1);
	if ( Return_Int ) {
		Rm( "FS /BD=1/FL=" + Str( Return_Int ) + "/M=" + Str( g_SearchMode ) );
	}
	ret;


_SearchAll:
  Rm( "S_And_R" );
	if ( g_FoundCount == g_ReplaceCount ) {
    TStr = "No more occurrences.";
    if ( g_SearchMode ) {
      TStr += " " + Str( g_ReplaceCount ) + " replacement(s).";
    }
    Make_Message( TStr );
	}
	ret;


_EnableColumns:
	// Enable/Disable the column fields
  Jx = SendDlgItemMessage( Window, id_sr_ColumnsCB, bm_GetCheck, 0, 0 );
  EnableWindow( GetDlgItem( Window, id_sr_BegColLbl ), Jx );
  EnableWindow( GetDlgItem( Window, id_sr_BegCol ), Jx );
  EnableWindow( GetDlgItem( Window, id_sr_EndColLbl ), Jx );
  EnableWindow( GetDlgItem( Window, id_sr_EndCol ), Jx );
	ret;


_HideParent:
	// Hide parent dialog
  ShowWindow( Parent, sw_Hide );
	ret;


_CloseParent:
	// Close parent dialog
	PostMessage( Parent, wm_SysCommand, sc_Close, 0 );
	ret;


_SetDefaults:
	// Reset the options to the defaults
	if ( g_SearchMode ) {
		TStr = g_DefReplSwitches;
		Jx = XPos( "C", TStr, 1 );
		SendDlgItemMessage( Window, id_sr_PosBegStrCB, bm_SetCheck, Jx, 0 );
	}
	else {
		TStr = g_DefSwitches;
		Jx = XPos( "M", TStr, 1 );
		SendDlgItemMessage( Window, id_sr_MarkFndTxtCB, bm_SetCheck, Jx, 0 );
	}
	Jx = XPos( "X", TStr, 1 ) == 0;
	SendDlgItemMessage( Window, id_sr_RegExpRB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "W", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_WordSrchRB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "X", TStr, 1 ) && !Jx;
	SendDlgItemMessage( Window, id_sr_LiteralRB, bm_SetCheck, Jx, 0 );

	Jx = xpos( "P", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_PromptSrchCB, bm_SetCheck, Jx, 0 );

	Jx = xpos( "K", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_ExitNoFindCB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "O", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_ColumnsCB, bm_SetCheck, Jx, 0 );

	Jx = g_DefSearchColBeg;
	SetWindowText( GetDlgItem( Window, id_sr_BegCol ), Str( Jx ) );

	Jx = g_DefSearchColEnd;
	SetWindowText( GetDlgItem( Window, id_sr_EndCol ), Str( Jx ) );
	call _EnableColumns;

	Jx = xpos( "B", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_BackwardCB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "I", TStr, 1 ) == 0;
	SendDlgItemMessage( Window, id_sr_CaseCB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "G", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_GlobalSrchCB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "R", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_BlockSrchCB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "A", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_AllWindowsCB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "J", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_ProjectSrchCB, bm_SetCheck, Jx, 0 );
	ret;

}  // _SearchDlgProc

macro _FileSearchDlg trans2
/******************************************************************************
															 Multi-Edit Macro
															 21-Aug-97  01:04

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int M						= Parse_Int( "/M=", MParm_Str );
  int Dlg 				= Parse_Int( "/DLG=", MParm_Str );
  int Result			= Parse_Int( "/RES=", MParm_Str );
	int SetupOnly		= Parse_Int( "/SETUP=", MParm_Str );
	int SearchMode	= g_SearchMode;

	str GSwitches		= Parse_Str( "/SWG=", MParm_Str );
	str GSearchStr 	= Parse_Str( "/SRG=", MParm_Str );
	str GReplaceStr	= Parse_Str( "/RPG=", MParm_Str );
	str GFileSpec		= Parse_Str( "/FSG=", MParm_Str );
	str GSearchPath = Parse_Str( "/SPG=", MParm_Str );

  if ( XPos( "/SM=", MParm_Str, 1 ) )  {
    SearchMode = Parse_Int( "/SM=", MParm_Str );
  }
	if ( Svl( GSwitches ) == 0 ) {
		if ( SetupOnly ) {
			if ( SearchMode ) {
				GSwitches = _g_DefFRSwitches;
			}
			else {
				GSwitches = _g_DefFSSwitches;
			}
		}
		else {
			if ( SearchMode ) {
				GSwitches = _g_FRSwitches;
			}
			else {
				GSwitches = _g_FSwitches;
			}
		}
	}
	if ( !SetupOnly ) {
		if ( Svl( GSearchStr ) == 0 ) {
//			GSearchStr = _g_FSearchStr;
			GSearchStr = _g_SearchStr;
		}
		if ( Svl( GReplaceStr ) == 0 ) {
//			GReplaceStr = _g_FReplaceStr;
			GReplaceStr = _g_ReplaceStr;
		}
		if ( Svl( GFileSpec ) == 0 ) {
			if ( SearchMode ) {
				GFileSpec = _g_FRFileSpec;
			}
			else {
				GFileSpec = _g_FFileSpec;
			}
		}
	}
	if ( Svl( GSearchPath ) == 0 ) {
		if ( SetupOnly ) {
			if ( SearchMode ) {
				GSearchPath = _g_DefFRSearchPath;
			}
			else {
				GSearchPath = _g_DefFSearchPath;
			}
		}
		else {
			if ( SearchMode ) {
				GSearchPath = _g_FRSearchPath;
			}
			else {
				GSearchPath = _g_FSearchPath;
			}

		}
	}
  switch ( M ) {

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }
  return ( );

// **** Internal routines ****


_BuildCtrls:

	int StrWidth = 57;
	int X;
	int Y;
	int RegExp;
	int IgnoreCase;
	int	SearchDirs;
	int	LeaveOpen;
	int	ShowAllFind;

	str Bitmap;
	str HelpContext	= Parse_Str( "/H=", MParm_Str );

	if ( Svl( HelpContext ) == 0 ) {
		if ( SetupOnly ) {
			if ( SearchMode ) {
				HelpContext = hc_FileReplaceDef;
			}
			else {
				HelpContext = hc_FileFindDef;
			}
		}
		else {
			if ( SearchMode ) {
				HelpContext = hc_FileReplace;
			}
			else {
				HelpContext = hc_FileFind;
			}
		}
	}
	call _SetCtrls;

	X = 1;
	Y = dlg_Units;

	if ( !SetupOnly ) {
  	DlgAddCtrl( Dlg, dlg_Static, "Sear&ch for:",
    		X, Y,
				0, 0,
      	-1, 0, "" );

  	DlgAddCtrl( Dlg, dlg_Text, Global_Str( GSearchStr ),
    		dlg_PosOffset + 14, dlg_PosOffset,
				StrWidth, 0,
      	id_sr_SearchStr, 0, "/ML=256/HISTORY=Search_History" );

		if ( SearchMode ) {
    	DlgAddCtrl( Dlg, Dlg_Static, "Re&place with:",
      		dlg_NegOffset + 14, dlg_PosOffset + 1,
					0, 0,
        	-1, 0, "" );

    	DlgAddCtrl( Dlg, dlg_Text, Global_Str( GReplaceStr ),
        	dlg_PosOffset + 14, dlg_PosOffset,
					StrWidth, 0,
        	id_sr_ReplaceStr, 0, "/ML=256/HISTORY=Replace_History" );
		}
  	DlgAddCtrl( Dlg, dlg_Static, "&Filespec:",
    		dlg_NegOffset + 14, dlg_PosOffset + 1,
				0, 0,
      	-1, 0, "" );

  	DlgAddCtrl( Dlg, dlg_Text, Global_Str( GFileSpec ),
      	dlg_PosOffset + 14, dlg_PosOffset,
				StrWidth, 0,
      	id_sr_FileSpecStr, 0, "/ML=260/HISTORY=Filespec_History" );

		X = dlg_NegOffset + 14;
		Y = dlg_PosOffset + 1;

	}
  DlgAddCtrl( Dlg, dlg_Static, "Starting &path:",
    	X, Y,
			0, 0,
      -1, 0, "" );

  DlgAddCtrl( Dlg, dlg_Text, Global_Str( GSearchPath ),
      dlg_PosOffset + 14, dlg_PosOffset,
			StrWidth, 0,
      id_sr_PathStr, 0, "/ML=260/HISTORY=FSPath_History" );

	DlgAddCtrl( Dlg, dlg_DirButton, "...",
			dlg_PosOffset + StrWidth + 1, dlg_PosOffset + 0,
			4, 0,
			id_sr_DirBtn, 0, "/SID=" + Str( id_sr_PathStr ) );

  DlgAddCtrl( Dlg, dlg_Groupbox, "Options",
    	dlg_NegOffset + StrWidth + 15, dlg_PosOffset + 1,
			30, 5,
      id_sr_OptionGrp, 0, "" );

  DlgAddCtrl( Dlg, Dlg_Checkbox, "Regular &expressions",
    	dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
      id_sr_RegExpCB, 0, "" );
  DlgSetInt( Dlg, id_sr_RegExpCB, RegExp );

  DlgAddCtrl( Dlg, Dlg_Checkbox, "Case sensiti&ve",
			dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_CaseCB, 0, "" );
  DlgSetInt( Dlg, id_sr_CaseCB, IgnoreCase );

  DlgAddCtrl( Dlg, dlg_Checkbox, "Search sub-&directories",
			dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
      id_sr_SearchDirCB, 0, "" );
  DlgSetInt( Dlg, id_sr_SearchDirCB, SearchDirs );

	if ( SearchMode ) {
    DlgAddCtrl( Dlg, Dlg_Checkbox, "&Leave all files open",
      	dlg_PosOffset, dlg_PosOffset + 1,
				0, 0,
        id_sr_LeaveOpenCB, 0, "" );
    DlgSetInt( Dlg, id_sr_LeaveOpenCB, LeaveOpen );
	}
	else {
    DlgAddCtrl( Dlg, dlg_Checkbox, "&List all occurrences",
				dlg_PosOffset, dlg_PosOffset + 1,
				0, 0,
				id_sr_ShowAllCB, 0, "" );
		DlgSetInt( Dlg, id_sr_ShowAllCB, ShowAllFind );
	}
	if ( !SetupOnly ) {
  	DlgAddCtrl( Dlg, dlg_PushButton, "Al&ias",
        _stab_Width - 33, dlg_Units | ( ( ( _stab_Height - 3 ) * 12 ) + 3 ),
      	dlg_StanBtnWidth, 0,
      	id_sr_AliasBtn, 0, "" );

  	DlgAddCtrl( Dlg, dlg_PushButton, "Reg Ex &Help",
				dlg_PosOffset | dlg_StanBtnWidth + 2, dlg_PosOffset,
      	dlg_StanBtnWidth + 4, 0,
      	id_sr_RegExpHlpBtn, 0, "" );
	}
	if ( !SetupOnly ) {
		Return_Str = "/H=" + HelpContext +
							 	 "/HOOK=_FileSearchDlgProc //SM=" + Str( SearchMode );
	}
	ret;


_EndDlg:
	if ( !SetupOnly ) {
		// Always save settings
		Result = true;
	}
	if ( Result ) {

  	str Switches[ 40 ] = "";

    if ( DlgGetInt( Dlg, id_sr_RegExpCB ) == 0 ) {
      Switches += "X";
    }
    if ( DlgGetInt( Dlg, id_sr_CaseCB ) == 0 ) {
      Switches += "I";
    }
    if ( DlgGetInt( Dlg, id_sr_SearchDirCB ) != 0 ) {
      Switches += "S";
    }
		if ( SearchMode ) {
    	if ( DlgGetInt( Dlg, id_sr_LeaveOpenCB ) != 0 ) {
      	Switches += "O";
    	}
		}
		else {
    	if ( DlgGetInt( Dlg, id_sr_ShowAllCB ) != 0 ) {
      	Switches += "L";
    	}
		}
    Set_Global_Str( GSwitches, Switches );

		Return_Str = DlgGetStr( Dlg, id_sr_PathStr );
		Set_Global_Str( GSearchPath, Return_Str );

		if ( !SetupOnly ) {
			// Add search path to history list
  		Rm( "History_List /M=1/HISTORY=FSPath_History" );
  		// Save Search str and add to history list
			Return_Str = DlgGetStr( Dlg, id_sr_SearchStr );
  		Set_Global_Str( GSearchStr, Return_Str );
  		Rm( "History_List /M=1/HISTORY=Search_History" );
  		if ( SearchMode ) {
    		// Save Replace str and add to history list
  			Return_Str = DlgGetStr( Dlg, id_sr_ReplaceStr );
    		Set_Global_Str( GReplaceStr, Return_Str );
  			Rm( "History_List /M=1/HISTORY=Replace_History" );
  		}
			// Save filespec str and add to history list
			Return_Str = DlgGetStr( Dlg, id_sr_FileSpecStr );
			Set_Global_Str( GFileSpec, Return_Str );
  		Rm( "History_List /M=1/HISTORY=FileSpec_History" );
		}
	}
	ret;


_SetCtrls:

  str Switches[ 40 ] = Global_Str( GSwitches );

	RegExp			= XPos( "X", Switches, 1 ) == 0;
	IgnoreCase	= XPos( "I", Switches, 1 ) == 0;
	SearchDirs	= XPos( "S", Switches, 1 ) != 0;
	if ( SearchMode ) {
		LeaveOpen 	= XPos( "O", Switches, 1 ) != 0;
	}
	else {
		ShowAllFind	= XPos( "L", Switches, 1 ) != 0;
	}
	ret;

}  // _FileSearchDlg

int _FileSearchDlgProc(
	int &RetVal,
	int Window,
	int	Message,
	int WParam,
	int LParam,
	str Parms
	) trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  12:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SearchMode 	= Parse_Int( "/SM=", Parms );
	int Parent			= GetParent( Window );
	int EnableFlag;
	int HideFlag;
	int Jx;

	str TStr;

	switch ( Message ) {

    case wm_Activate :
      if ( ( WParam & 0xffff ) != wa_Inactive ) {
				SetSearchHistory( "", true, Window, id_sr_SearchStr );
      }
      break;

		case wm_ShowWindow :
			if ( WParam ) {

				int Parent = GetParent( Window );

				// Search button
				EnableWindow( GetDlgItem( Parent, id_sr_SearchBtn ), true );
				ShowWindow( GetDlgItem( Parent, id_sr_SearchBtn ), sw_Show );
				// Replace button
				EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), sw_Hide );
				// All button
				EnableWindow( GetDlgItem( Parent, id_sr_AllBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_AllBtn ), sw_Hide );
				// Direction Switch button
				EnableWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), sw_Hide );
				// Defaults button
				EnableWindow( GetDlgItem( Parent, id_sr_DefaultsBtn ), true );
				ShowWindow( GetDlgItem( Parent, id_sr_DefaultsBtn ), sw_Show );
			}
			break;

		case wm_SysCommand :
			switch ( WParam & 0xfff0 ) {

				case sc_Maximize :
					RetVal = 0;
					return ( 1 );

				case sc_Restore :
					RetVal = 0;
					return ( 1 );
			}
			break;

    case wm_Command :
			if ( ( WParam >> 16 ) == bn_Clicked ) {
      	switch ( WParam & 0xffff ) {

        	case dlg_WCmd_Init :
						SetFocus( GetDlgItem( Window, id_sr_SearchStr ) );
          	break;

					case id_sr_SearchBtn :
						call _SetFlags;
						call _HideParent;
 						Rm( "FS /BD=1/M=" + Str( SearchMode ) );
						call _CloseParent;
						RetVal = 0;
						return ( true );

					case id_sr_AliasBtn :
          	SearchGetAlias( Window, id_sr_SearchStr, 1 );
						break;

					case id_sr_RegExpHlpBtn :
						Rm( "MewHelp^RegExpHelp" );
						break;

					case id_sr_DefaultsBtn :
						call _SetDefaults;
						break;
				}
			}
			break;
	}
  return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

// **** Internal Routines ****


_SetFlags:

	str GFileSpec;
	str GSearchPath;
	str GSwitches;

	// Set value for search str
	GetWindowText( GetDlgItem( Window, id_sr_SearchStr ), TStr, 256 );
	g_SearchStr = TStr;
	if ( SearchMode ) {
		// Set value for replace str
    GetWindowText( GetDlgItem( Window, id_sr_ReplaceStr ), TStr, 256 );
    g_ReplaceStr 	= TStr;
		GFileSpec 		= _g_FRFileSpec;
		GSearchPath 	= _g_FRSearchPath;
		GSwitches			= _g_FRSwitches;
	}
	else {
		GFileSpec 	= _g_FFileSpec;
		GSearchPath = _g_FSearchPath;
		GSwitches		= _g_FSwitches;
	}
	// Set value for filespec str
  GetWindowText( GetDlgItem( Window, id_sr_FileSpecStr ), TStr, 256 );
	Set_Global_Str( GFileSpec, TStr );
	// Set value for search path str
  GetWindowText( GetDlgItem( Window, id_sr_PathStr ), TStr, 256 );
	Set_Global_Str( GSearchPath, TStr );


  TStr = "";
  if ( !SenddlgItemMessage( Window, id_sr_RegExpCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "X";
  }
  if ( !SendDlgItemMessage( Window, id_sr_CaseCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "I";
  }
  if ( SendDlgItemMessage( Window, id_sr_SearchDirCB, bm_GetCheck, 0, 0 ) ) {
    TStr += "S";
  }
	if ( SearchMode ) {
    if ( SendDlgItemMessage( Window, id_sr_LeaveOpenCB, bm_GetCheck, 0, 0 ) ) {
      TStr += "O";
    }
	}
	else {
    if ( SendDlgItemMessage( Window, id_sr_ShowAllCB, bm_GetCheck, 0, 0 ) ) {
      TStr += "L";
    }
	}
  Set_Global_Str( GSwitches, TStr );
	ret;

/*
_SetHistory:

	// Add search path to history list
	Return_Str = DlgGetStr( Dlg, id_sr_PathStr );
	Set_Global_Str( GSearchPath, Return_Str );
  Rm( "History_List /M=1/HISTORY=FSPath_History" );
  // Save Search str and add to history list
	Return_Str 	= DlgGetStr( Dlg, id_sr_SearchStr );
  g_SearchStr = Return_Str;
  Rm( "History_List /M=1/HISTORY=Search_History" );
  if ( SearchMode ) {
    // Save Replace str and add to history list
  	Return_Str 		= DlgGetStr( Dlg, id_sr_ReplaceStr );
    g_ReplaceStr 	= Return_Str;
  	Rm( "History_List /M=1/HISTORY=Replace_History" );
  }
	Return_Str = DlgGetStr( Dlg, id_sr_FileSpecStr );
	// Save filespec str and add to history list
	Set_Global_Str( GFileSpec, Return_Str );
  Rm( "History_List /M=1/HISTORY=FileSpec_History" );
	ret;
*/

_HideParent:
	// Hide parent dialog
  ShowWindow( Parent, sw_Hide );
	ret;


_CloseParent:
	// Close parent dialog
	PostMessage( Parent, wm_SysCommand, sc_Close, 0 );
	ret;


_SetDefaults:
	// Reset the options to the defaults
	if ( SearchMode ) {
		TStr = g_DefFrSearchPath;
		SetWindowText( GetdlgItem( Window, id_sr_PathStr ), TStr );
		TStr = g_DefFrSwitches;
		Jx = XPos( "O", TStr, 1 );
		SendDlgItemMessage( Window, id_sr_LeaveOpenCB, bm_SetCheck, Jx, 0 );
	}
	else {
		TStr = g_DefFSearchPath;
		SetWindowText( GetdlgItem( Window, id_sr_PathStr ), TStr );
		TStr = g_DefFsSwitches;
		Jx = XPos( "L", TStr, 1 );
		SendDlgItemMessage( Window, id_sr_ShowallCB, bm_SetCheck, Jx, 0 );
	}
	Jx = XPos( "X", TStr, 1 ) == 0;
	SendDlgItemMessage( Window, id_sr_RegExpCB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "I", TStr, 1 ) == 0;
	SendDlgItemMessage( Window, id_sr_CaseCB, bm_SetCheck, Jx, 0 );

	Jx = XPos( "S", TStr, 1 );
	SendDlgItemMessage( Window, id_sr_SearchDirCB, bm_SetCheck, Jx, 0 );
	ret;

}  // _FileSearchDlgProc

macro _GHighlightDlg trans2
/******************************************************************************
															 Multi-Edit Macro
															 06-Aug-97  18:15

	Function: Called by the SearchTab macro to display the Global Expression
						Highlighting dialog.

	Entry   : /SETUP=1			- Set true to only show the customize fields

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int M					= Parse_Int( "/M=", MParm_Str );
  int Dlg 			= Parse_Int( "/DLG=", MParm_Str );
  int Result		= Parse_Int( "/RES=", MParm_Str );
	int SetupOnly	= Parse_Int( "/SETUP=", MParm_Str );

	str	GFlags;

	if ( SetupOnly ) {
    GFlags = _g_DefHiliteFlags;
	}
	else {
		GFlags = _g_HighlightFlags;
	}
  switch ( M ) {

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }
  return ( );

// **** Internal routines ****


_BuildCtrls:

  int SearchFlags = Global_Int( GFlags );
	int Prompted		= SearchFlags & 0x10;
	int StrWidth 		= 57;
	int X;
	int Y;

	str SearchStr = g_SearchStr;
  str TStr;
	str HelpContext = Parse_Str( "/H=", MParm_Str );

	if ( Svl( HelpContext ) == 0 ) {
		HelpContext = hc_GEHighlight;
	}
  if ( !SearchFlags ) {
    SearchFlags = 0x80000000;
    TStr = g_DefSwitches;
    if ( !XPos( "I", TStr, 1 ) ) {
      SearchFlags |= 1;
		}
    if ( !XPos( "X", TStr, 1 ) ) {
      SearchFlags |= 6;
    }
  }

	X = 1;
	Y = dlg_Units;

	if ( !SetupOnly ) {
  	DlgAddCtrl( Dlg, dlg_Static, "Hi&ghlight:",
				X, Y,
				0, 0,
				-1, 0, "" );
  	DlgAddCtrl( Dlg, dlg_Text, g_SearchStr,
      	dlg_PosOffset + 14, dlg_PosOffset,
				StrWidth, 0,
				id_sr_SearchStr , 0,
				"/ML=255/HISTORY=Search_History" );

		X = dlg_NegOffset + 14;
		Y = dlg_PosOffset + 1;
	}

  DlgAddCtrl( Dlg, dlg_GroupBox, "Options",
			X, Y,
			30, 3,
			id_sr_OptionGrp, 0, "" );

  DlgAddCtrl( Dlg, dlg_CheckBox, "Regular &expressions",
			dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
			id_sr_RegExpCB, 0, "" );
  DlgSetInt( Dlg, id_sr_RegExpCB, ( SearchFlags & 6 ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "Case sensiti&ve",
			dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
			id_sr_CaseCB, 0, "" );
  DlgSetInt( Dlg, id_sr_CaseCB, SearchFlags & 1 );

  DlgAddCtrl( Dlg, dlg_GroupBox, "Mode",
      dlg_NegOffset + 1, dlg_PosOffset | dlg_Units_5QLines,
			30, 2,
			id_sr_ModeGrp, 0, "" );

  DlgAddCtrl( Dlg, dlg_CheckBox, "Pr&ompted search",
			dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
			id_sr_PromptSrchCB, 0, "" );
  DlgSetInt( Dlg, id_sr_PromptSrchCB, Prompted != 0 );

	if ( !SetupOnly ) {
  	DlgAddCtrl( Dlg, dlg_PushButton, "Al&ias",
        _stab_Width - 33, dlg_Units | ( ( ( _stab_Height - 3 ) * 12 ) + 3 ),
      	dlg_StanBtnWidth, 0,
      	id_sr_AliasBtn, 0, "" );

  	DlgAddCtrl( Dlg, dlg_PushButton, "Reg Ex &Help",
				dlg_PosOffset | dlg_StanBtnWidth + 2, dlg_PosOffset,
      	dlg_StanBtnWidth + 4, 0,
      	id_sr_RegExpHlpBtn, 0, "" );
	}
	if ( !SetupOnly ) {
		Return_Str = "/H=" + HelpContext + "/HOOK=_GHighlightDlgProc";
	}
	ret;


_EndDlg:
	if ( !SetupOnly ) {
		// Always save settings
		Result = true;
	}
	if ( Result ) {
		// Add items to search history list
  	Return_Str = DlgGetStr( Dlg, id_sr_SearchStr );
  	g_SearchStr = Return_Str;
  	Rm( "History_List /M=1/HISTORY=SEARCH_HISTORY" );
  	SearchFlags = DlgGetInt( Dlg, id_sr_CaseCB ) | 0x80000000;
  	if ( DlgGetInt( Dlg, id_sr_RegExpCB ) ) {
    	if ( Global_Int( "Reg_Exp_Style" ) ) {
      	SearchFlags |= 0x02;
    	}
    	else {
      	SearchFlags |= 0x04;
    	}
  	}
		if ( DlgGetInt( Dlg, id_sr_PromptSrchCB ) ) {
			SearchFlags |= 0x10;
		}
		Set_Global_Int( GFlags, SearchFlags );
	}
	ret;

}  // _GHighlightDlg

int _GHighlightDlgProc(
	int &RetVal,
	int Window,
	int	Message,
	int WParam,
	int LParam,
	str Parms
	) trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  12:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Parent = GetParent( Window );
	int ExpOn;
	int CaseSen;
	int Prompted;
	int EnableFlag;
	int HideFlag;
  int Lock;

	str SearchStr;

	switch ( Message ) {

    case wm_Activate :
      if ( ( WParam & 0xffff ) != wa_Inactive ) {
				SetSearchHistory( "", true, Window, id_sr_SearchStr );
      }
      break;

		case wm_ShowWindow :
			if ( WParam ) {

				str TStr = "&Reset";

				// Search button
				EnableWindow( GetDlgItem( Parent, id_sr_SearchBtn ), true );
				ShowWindow( GetDlgItem( Parent, id_sr_SearchBtn ), sw_Show );
				// Reset button
				SendMessageStr( GetDlgItem( Parent, id_sr_ReplaceBtn ), wm_SetText, 0,
						TStr );
				EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), true );
				ShowWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), sw_Show );
				// All button
				EnableWindow( GetDlgItem( Parent, id_sr_AllBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_AllBtn ), sw_Hide );
				// Direction Switch button
				EnableWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), sw_Hide );
				// Defaults button
				EnableWindow( GetDlgItem( Parent, id_sr_DefaultsBtn ), true );
				ShowWindow( GetDlgItem( Parent, id_sr_DefaultsBtn ), sw_Show );
			}
			else if ( g_SrCollapsed ) {
				call _Collapse;
			}
			break;

		case wm_SysCommand :
			switch ( WParam & 0xfff0 ) {

				case sc_Maximize :
					call _Collapse;
					RetVal = 0;
					return ( 1 );

				case sc_Restore :
					RetVal = 0;
					return ( 1 );
			}
			break;

    case wm_Command :
			if ( ( WParam >> 16 ) == bn_Clicked ) {
      	switch ( WParam & 0xffff ) {

        	case dlg_WCmd_Init :
						SetFocus( GetDlgItem( Window, id_sr_SearchStr ) );
						SCaretPos = 0;
          	Subclass_With_Macro( GetWindow( GetDlgItem( Window, id_sr_SearchStr ),
								gw_Child ), "SrchStringProc", "" );
          	break;

					case id_sr_AliasBtn :
          	SearchGetAlias( Window, id_sr_SearchStr, 1 );
						break;

					case id_sr_RegExpHlpBtn :
						Rm( "MewHelp^RegExpHelp" );
						break;

					// Main tab dlg buttons
					case id_sr_SearchBtn :
						call _CloseParent;
						GlobalExpHighlight( SearchStr, ExpOn, CaseSen, false );
						break;

					case id_sr_ReplaceBtn :
						call _CloseParent;
						GlobalExpHighlight( "", 0, 0, true );
						break;

					case id_sr_DefaultsBtn :
						if ( g_SrCollapsed ) {
							call _Collapse;
						}
						call _SetDefaults;
						break;
				}
			}
			break;
	}
  return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );


// **** Internal Routines ****


_Collapse:
	EnableFlag 		= g_SrCollapsed;
	if ( EnableFlag ) {
  	HideFlag = sw_Show;
	}
	else {
  	HideFlag = sw_Hide;
		SendDlgItemMessage( Window, id_sr_SearchStr, cb_ShowDropDown, false, 0 );
	}
	if ( Message != wm_ShowWindow ) {
//    SendMessage( Parent, wm_SetRedraw, false, 0);
    Lock = LockWindowUpdate( Parent );
	}
  else {
    Lock = false;
  }

  EnableWindow( GetDlgItem( Window, id_sr_OptionGrp ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_OptionGrp ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_RegExpCB), Enableflag );
  ShowWindow( GetDlgItem( Window, id_sr_RegExpCB ), HideFlag );

  EnableWindow( GetDlgItem (Window, id_sr_CaseCB), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_CaseCB ), HideFlag );


  EnableWindow( GetDlgItem( Window, id_sr_ModeGrp ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_ModeGrp ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_PromptSrchCB ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_PromptSrchCB ), HideFlag );


  EnableWindow( GetDlgItem( Window, id_sr_AliasBtn ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_AliasBtn ), HideFlag );

  EnableWindow( GetDlgItem( Window, id_sr_RegExpHlpBtn ), EnableFlag );
  ShowWindow( GetDlgItem( Window, id_sr_RegExpHlpBtn ), HideFlag );

  struct TRect 	Rect;
	struct TPoint PParent;
  struct TPoint PTab;
	struct TPoint PWin;

	int Bottom;
	int HeightDiff;
	int CtrlWin;

	// Get resize location
  GetWindowRect( GetDlgItem( Window, id_sr_OptionGrp ), &Rect );
  Bottom = Rect.Top;

	// Get Parent window size
	GetWindowRect( Parent, &Rect );
	PParent.X = Rect.Right - Rect.Left;
	PParent.Y = Rect.Bottom - Rect.Top;

	// Get Highlight dialog window size
  GetWindowRect( Window, &Rect );
	PWin.X = Rect.Right - Rect.Left;
	PWin.Y = PParent.Y - ( Rect.Bottom - Rect.Top );

	// Get Tab ctrl window size
  GetWindowRect( GetDlgItem( Parent, id_st_TabBar ), &Rect );
	PTab.X = Rect.Right - Rect.Left;
	PTab.Y = PParent.Y - ( Rect.Bottom - Rect.Top );

  if ( EnableFlag ) {
		HeightDiff 		= -g_SrCollapsed;
		g_SrCollapsed = 0;
  }
	else {
		HeightDiff 		= Rect.Bottom - Bottom - 6;
		g_SrCollapsed = HeightDiff;
  }
	// Resize Highlight dialog
  SetWindowPos( Window, 0,
			0, 0,
			PWin.X, PParent.Y - PWin.Y - HeightDiff,
			swp_NoActivate | swp_NoZOrder | swp_NoMove );

	// Resize TabBar control
  SetWindowPos( GetDlgItem( Parent, id_st_TabBar ), 0,
			0, 0,
			PTab.X, PParent.Y - PTab.Y - HeightDiff,
			swp_NoActivate | swp_NoZOrder | swp_NoMove );

	// Move Search button
	CtrlWin = GetDlgItem( Parent, id_sr_SearchBtn );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Reset button
	CtrlWin = GetDlgItem( Parent, id_sr_ReplaceBtn );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Defaults button
	CtrlWin = GetDlgItem( Parent, id_sr_DefaultsBtn );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Cancel button
	CtrlWin = GetDlgItem( Parent, id_std_Close );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	// Move Help button
	CtrlWin = GetDlgItem( Parent, id_std_Help );
  GetWindowRect( CtrlWin, &Rect );
  ScreenToClient( Parent, &Rect );
  SetWindowPos( CtrlWin, 0, Rect.Left, Rect.Top - HeightDiff, 0, 0,
			swp_NoSize | swp_NoZOrder );

	if ( Message != wm_ShowWindow ) {
//    SendMessage( Parent, wm_SetRedraw, true, 0 );  // turn refresh of dialog back on
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
	}
	// Resize SearchTab dialog
  SetWindowPos( Parent, 0, 0, 0, PParent.X, PParent.Y - HeightDiff,
			swp_NoActivate | swp_NoZOrder | swp_NoMove );

	if ( Message != wm_ShowWindow ) {
  	RedrawWindow( Parent, 0, 0, rdw_Invalidate | rdw_Erase | rdw_UpdateNow );
	}
  ret;


_SetFlags:
  GetWindowText( GetDlgItem( Window, id_sr_SearchStr ), SearchStr, 256 );
	ExpOn 		= SendDlgItemMessage( Window, id_sr_RegExpCB, bm_GetCheck, 0, 0 );
	CaseSen		= SendDlgItemMessage( Window, id_sr_CaseCB, bm_GetCheck, 0, 0 );
	Prompted 	= SendDlgItemMessage( Window, id_sr_PromptSrchCB, bm_GetCheck, 0, 0 );

  g_SearchStr 			= SearchStr;
  g_HighlightFlags	= CaseSen | 0x80000000 | ( Prompted * 0x10 );
  if ( ExpOn ) {
    if ( Global_Int( "Reg_Exp_Style" ) ) {
      g_HighlightFlags |= 0x02;
      ExpOn = 1;
    }
    else {
      g_HighlightFlags |= 0x04;
      ExpOn = 2;
    }
  }
  RetVal = 0;
	ret;


_CloseParent:
	call _SetFlags;
	if ( !Prompted ) {
		// Close parent dialog
		PostMessage( GetParent( Window ), wm_SysCommand, sc_Close, 0 );
	}
	else if ( !g_SrCollapsed ) {
		call _Collapse;
	}
	ret;


_SetDefaults:
	// Reset the options to the defaults
	CaseSen = ( g_DefHiliteFlags & 0x01 ) != 0;
	SendDlgItemMessage( Window, id_sr_CaseCB, bm_SetCheck, CaseSen, 0 );

	ExpOn = ( g_DefHiliteFlags & 0x06 ) != 0;
	SendDlgItemMessage( Window, id_sr_RegExpCB, bm_SetCheck, ExpOn, 0 );

	Prompted = ( g_DefHiliteFlags & 0x10 ) != 0;
	SendDlgItemMessage( Window, id_sr_PromptSrchCB, bm_SetCheck, Prompted, 0 );
	ret;

}  // _GHighlightDlgProc

macro SrchOptionsDlg trans2
/******************************************************************************
															 Multi-Edit Macro
															 07-Aug-97  16:37

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int M 		 		= Parse_Int( "/M=", MParm_Str );
  int Dlg 	 		= Parse_Int( "/DLG=", MParm_Str );
  int Result 		= Parse_Int( "/RES=", MParm_Str );
	int SetupOnly	= Parse_Int( "/SETUP=", MParm_Str );

	str	GOptions;

	if ( SetupOnly ) {
		GOptions = _g_DefSearchOpts;
	}
	else {
		GOptions = _g_SearchOpts;
	}
  switch ( M ) {

		case 0 :
			Rm( "SearchTabDlg /T#=" + Str( _tab_sr_SearchOptions ) );
			break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }
  return ( );

// **** Internal routines ****


_BuildCtrls:

	int Options = Global_Int( GOptions );

	str HelpContext = Parse_Str( "/H=", MParm_Str );

	if ( Svl( HelpContext ) == 0 ) {
		HelpContext = hc_SearchOptions;
	}
	DlgAddCtrl( Dlg, dlg_GreyFrame, "",
			1, 2,
			50, 4,
			-1, 0, "" );

	DlgAddCtrl( Dlg, dlg_CheckBox, "Uni&x-style regular expressions",
			dlg_PosOffset + 1, dlg_PosOffset,
			0, 0,
			id_sr_RegExpCB, 0, "" );
	DlgSetInt( Dlg, id_sr_RegExpCB, Global_Int( "Reg_Exp_Style" ) );

	DlgAddCtrl( Dlg, dlg_CheckBox, "All button does a &global search",
			dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
			id_sopt_AllBtnCB, 0, "" );
	DlgSetInt( Dlg, id_sopt_AllBtnCB, ( Options & _so_GlobalAllBtn ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Hide FS list results on select",
			dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
			id_sopt_FsLstHideCB, 0, "" );
	DlgSetInt( Dlg, id_sopt_FsLstHideCB, ( Options & _so_FsLstHide ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "H&ide Search list results on select",
			dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
			id_sopt_SLstHideCB, 0, "" );
	DlgSetInt( Dlg, id_sopt_SLstHideCB, ( Options & _so_SearchLstHide ) != 0 );

	if ( !SetupOnly ) {
		Return_Str = "/H=" + HelpContext + "/HOOK=_SrchOptionsDlgProc";
	}
  else {
    DlgAddCtrl( Dlg, dlg_PushButton, "&Update current session settings",
        _stab_Width - 34, dlg_Units | ( ( ( _stab_Height - 3 ) * 12 ) + 3 ),
        0, 0,
        id_sr_DefaultsBtn, 0, "/M=_SrchOptionsSet" );
  }
  ret;


_EndDlg:

	int Options;

	Set_Global_Int( "Reg_Exp_Style", DlgGetInt( Dlg, id_sr_RegExpCB ) );
	Options = DlgGetInt( Dlg, id_sopt_AllBtnCB ) * _so_GlobalAllBtn;
	Options |= DlgGetInt( Dlg, id_sopt_FsLstHideCB ) * _so_FsLstHide;
	Options |= DlgGetInt( Dlg, id_sopt_SLstHideCB ) * _so_SearchLstHide;
	Set_Global_Int( GOptions, Options );
  if ( Result && SetupOnly ) {
  }
  ret;

}  // SrchOptionsDlg

void _SrchOptionsSet(
  int Dlg    = Parse_Int( "/DATAHANDLE=", MParm_Str ),
  int Window = Parse_Int( "/DLGHANDLE=", MParm_Str )
  ) trans2
/******************************************************************************
                               Multi-Edit Macro
                               05-Jan-98  14:46

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( Dlg ) {

    int Jx;
    int Options;

    Jx = SendDlgItemMessage( Window, id_sopt_AllBtnCB, bm_GetCheck, 0, 0 );
    Options = Jx * _so_GlobalAllBtn;

    Jx = SendDlgItemMessage( Window, id_sopt_FsLstHideCB, bm_GetCheck, 0, 0 );
    Options |= Jx * _so_FsLstHide;

    Jx = SendDlgItemMessage( Window, id_sopt_SLstHideCB, bm_GetCheck, 0, 0 );
    Options |= Jx * _so_SearchLstHide;
    g_SearchOpts = Options;
  }
}  //  _SrchOptionsSet

int _SrchOptionsDlgProc(
	int &RetVal,
	int Window,
	int	Message,
	int WParam,
	int LParam,
	str Parms
	) trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 08-Aug-97  12:50

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	switch ( Message ) {

		case wm_ShowWindow :
			if ( WParam ) {

				int Parent = GetParent( Window );

				// Search button
				EnableWindow( GetDlgItem( Parent, id_sr_SearchBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_SearchBtn ), sw_Hide );
				// Replace/Reset button
				EnableWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_ReplaceBtn ), sw_Hide );
				// All button
				EnableWindow( GetDlgItem( Parent, id_sr_AllBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_AllBtn ), sw_Hide );
				// Direction Switch button
				EnableWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), false );
				ShowWindow( GetDlgItem( Parent, id_sr_DirSwitchBtn ), sw_Hide );
			}
			break;

		case wm_SysCommand :
			switch ( WParam & 0xfff0 ) {

				case sc_Maximize :
					RetVal = 0;
					return ( 1 );

				case sc_Restore :
					RetVal = 0;
					return ( 1 );
			}
			break;

    case wm_Command :
			if ( ( WParam >> 16 ) == bn_Clicked ) {
      	switch ( WParam & 0xffff ) {

        	case dlg_WCmd_Init :
						SetFocus( GetDlgItem( Window, id_sr_RegExpCB ) );
          	break;

					case id_sr_RegExpCB :

						int RegExp = SendDlgItemMessage( Window, id_sr_RegExpCB,
											 	 bm_GetCheck, 0, 0 );

						Set_Global_Int( "Reg_Exp_Style", RegExp );
						break;

					case id_sopt_AllBtnCB :

						int Jx = SendDlgItemMessage( Window, id_sopt_AllBtnCB, bm_GetCheck,
									 	 0, 0 );
						if ( Jx ) {
							g_SearchOpts |= _so_GlobalAllBtn;
						}
						else {
							g_SearchOpts &= 0xffffffff ^ _so_GlobalAllBtn;
						}
						break;

					case id_sr_DefaultsBtn :
						call _SetDefaults;
						break;
				}
			}
			break;
	}
  return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

// **** Internal Routines ****


_SetDefaults:
	// Reset the options to the defaults

	int Options = g_DefSearchOpts;
	int Jx;

	g_SearchOpts = Options;
	Jx = ( Options & _so_GlobalAllBtn ) != 0 ;
	SendDlgItemMessage( Window, id_sopt_AllBtnCB, bm_SetCheck, Jx, 0 );

	Jx = ( Options & _so_FsLstHide ) != 0;
	SendDlgItemMessage( Window, id_sopt_FsLstHideCB, bm_SetCheck, Jx, 0 );

	Jx = ( Options & _so_SearchLstHide ) != 0;
	SendDlgItemMessage( Window, id_sopt_SLstHideCB, bm_SetCheck, Jx, 0 );
	ret;

}  // _SrchOptionsDlgProc

int SearchLstGetWin(
		int SwitchWin = Parse_Int( "/S=", MParm_Str ),
		int Action 		= Parse_Int( "/A=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 29-Aug-97  14:07

	Function: Create and return the window number of the search list results
						window.  If an Action is set then also create or delete the results
						window dialog.

	Entry   : int SwitchWin		- true to return with fs list window current
						int	Action			- Results window action
							_rwa_None				- No action
							_rwa_AddTab		 	- Add tab to results window if not already there
							_rwa_DelTab			- Delete tab from results window if there

	Exit    : int							- The window number of the Fs List window

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int OrgWin 		= Window_Id;
  int TRefresh	= Refresh;
  int LstWin 		= 0;

	str FName[ 260 ] = TempFileName( _slFileName );

  Refresh = false;
	if ( Action ) {
		if ( !g_SearchLstTab ) {
			if ( Action & _rwa_AddTab ) {
				g_SearchLstTab = RwAddDlg( "Search list", 0,
                         "/CM=1/RESTR=SEARCH_LIST //NS=1" +
												 "/IM=BT_SR_115_S/BM=SearchLstDlg" );
			}
		}
		else if ( Action & _rwa_DelTab ) {
			RwRemoveDlg( g_SearchLstTab );
		}
	}
  if ( !Switch_Win_Id( g_SearchLstWin ) ) {
    Create_Window;
		Load_File( FName );
		Error_Level = 0;
  }
  File_Name 			= FName;
  Window_Attr 		= _wa_System | _wa_Hidden;
  g_SearchLstWin 	= Window_Id;
  LstWin 					= Cur_Window;
  if ( !SwitchWin ) {
    Switch_Window( OrgWin );
	}
  Refresh = TRefresh;
  return ( LstWin );

}  // SearchLstGetWin

void SearchLstDlg( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 29-Aug-97  00:32

	Function: Create the Search List Result dialog. ( Only called by RwAddDlg ).
	Entry   : `entry`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int M 	= Parse_Int( "/M=", MParm_Str );
  int Dlg = Parse_Int( "/DLG=", MParm_Str );

  switch ( M ) {

    case 1 :
			DlgAddCtrl( Dlg, dlg_PushButton, "&Select",
					1, dlg_Units,
					10, dlg_Units | 10,
					id_sl_SelectBtn, dlgf_DefButton, "" );

			DlgAddCtrl( dlg, dlg_PushButton, "&View",
					dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
					10, dlg_Units | 10,
          id_sl_ViewBtn, 0, "" );

			DlgAddCtrl( dlg, dlg_PushButton, "&Export...",
					dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
					10, dlg_Units | 10,
					id_sl_ExportBtn, 0, "" );

			DlgAddCtrl( Dlg, dlg_BlackFrame, "",
					dlg_PosOffset + 11, dlg_Units | 3,
					55, dlg_Units | 7,
					id_sl_MessageFrm, 0, "" );

			DlgAddCtrl( Dlg, dlg_Static, "",
					dlg_PosOffset + 2, dlg_NegOffset | dlg_Units + 2,
					53, 0,
					id_sl_MessageStr, 0, "" );

    	DlgAddCtrl( Dlg, dlg_ListBox, _sl_CheckMark + "/T=4/HT=15/W=15" +
//					_sl_LineNo + "/W=9/T=5" + _sl_Data + "/W=255/T=5",
					_sl_LineNo + "/W=9" + _sl_Data + "/W=255",
					1, 2,
					85, 3,
					id_sl_Listbox, dlgf_lb_HScroll,
					"/WIN=" + Str( SearchLstGetWin( false, _rwa_None ) ) );

      Return_Str = "/HOOK=SearchLstDlgProc //TC=" +
								 	 Parse_Str( "/TC=", MParm_Str ) + "/H=" + hc_FoundList;
      break;

    case 2 :
      break;

    case 3 :
//DebugLog( 1, "SearchLstDlg", "Closing tab %d...", g_SearchLstTab );
      g_SearchLstTab = 0;
      break;
  }
}  // SearchLstDlg

int SearchLstDlgProc(
	int &RetVal,
	int Window,
	int	Message,
	int	WParam,
	int	LParam,
	str Parms
	) trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 29-Aug-97  00:34

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Result = 0;

  switch ( Message ) {

    case wm_Command :
      switch ( WParam & 0xffff ) {

        case dlg_WCmd_Init :
					g_SearchLstDlg = Window;
          break;

				case id_sl_ExportBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {
						ExportList( "", _xo_Search | _xo_Prompt | g_ExportOpts );
            Rm( "Select_Window" );
					}
					break;

        case 998 :
				case id_sl_SelectBtn :
				case id_sl_ViewBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {

						int SavRefresh	= Refresh;
						int ActiveWin		= Window_Id;
						int TFocus			= GetFocus( );
						int ViewBtn			= ( WParam & 0xffff ) == id_sl_ViewBtn;
          	int Jx;
						int Flags;

						str TStr[ 1024 ];
						str FName[ 260 ];
						str SearchStr;
						str Switches;

						Refresh = false;
						SearchLstGetWin( true, _rwa_None );
						TStr = Get_Line( );
						if ( Svl( TStr ) == 0 ) {
							// No strings found so abort
							break;
						}
						if ( !Parse_Int( _sl_CheckMark, TStr ) ) {
							Put_Line( _sl_CheckMark + "1" + TStr );
              RedrawWindow( GetDlgItem( Window, id_sl_Listbox ), 0, 0,
                  rdw_Invalidate );
						}
          	File_Changed = false;

          	Jx		= Parse_Int( _sl_LineNo, TStr );
          	FName = FExpand( Parse_Str( _sl_Path, TStr ) +
										Parse_Str( _sl_File, TStr ) );

						Mark_Pos;
						Tof;
						TStr = Get_Line( );
						Goto_Mark;

//            if ( Switch_File( FName ) ) {
            if ( SwitchBestFile( ActiveWin, FName ) ) {
							TFocus = Window_Handle;
            	Goto_Line( Jx );
							Goto_Col( 1 );

							SearchStr = Parse_Str( _sl_SearchStr, TStr );
							Flags			= Parse_Int( _sl_Flags, TStr );

							// The following code resets the SearchStr and Switches globals
							TStr = g_Switches;
							// Add/remove regular expression flag from normal search flags
							if ( Flags & ( _RegExp | _OldExp ) ) {
								if ( Jx = XPos( "X", TStr, 1 ) ) {
									TStr = Str_Del( TStr, Jx, 1 );
								}
							}
							else if ( XPos( "X", TStr, 1 ) == 0 ) {
								TStr += "X";
							}
							// Add/remove ignore case flag from normal search flags
							if ( Flags & _CaseSensitive ) {
								if ( Jx = XPos( "I", TStr, 1 ) ) {
									TStr = Str_Del( TStr, Jx, 1 );
								}
							}
							else if ( XPos( "I", TStr, 1 ) == 0 ) {
								TStr += "I";
							}
							// Force forward search
							if ( Jx = XPos( "B", TStr, 1 ) ) {
								TStr = Str_Del( TStr, Jx, 1 );
							}
							g_Switches = TStr;
							// Set normal search to use the original search pattern
							g_SearchStr = SearchStr;

							// Force forward search
							Flags &= 0xFFFFFFFF ^ _Backward;
        			if ( Flags & _RegExp ) {
          			SearchStr = ReTranslate( SearchStr, 1 );
        			}
        			else if ( Flags & _OldExp ) {
          			SearchStr = ReTranslate( SearchStr, 2 );
        			}
        			Find_Text( SearchStr, 0, Flags );
							Set_Highlight( C_Line, C_Col, C_Line, C_Col + Length( Found_Str ) );
          	}
          	else {
            	Switch_Win_Id( ActiveWin );
          	}
            Rm( "Select_Window" );

						if ( ViewBtn ) {
							SetFocus( GetDlgItem( Window, id_sl_Listbox ) );
						}
						else {
							if ( g_SearchOpts & _so_SearchLstHide ) {
          			RwShow( _rws_Hide, -1 );
							}
							SetFocus( TFocus );
						}
          	Refresh = SavRefresh;
          	Redraw;
					}
					break;
      }
      break;

    case wm_Destroy :
      RetVal = 0;
      // Deallocate globals
			g_SearchLstDlg = 0;
			g_SearchLstCur = 0;
      break;

    case wm_ShowWindow :
			if ( WParam ) {

				int LstCtrl = GetDlgItem( Window, id_sl_Listbox );

				if ( g_SearchLstCur < 1 ) {

					int SavRefresh	= Refresh;
					int ActiveWin		= Window_Id;
					int Dlg 				= Parse_Int( "/DLG=", Parms );
					int FoundCount 	= 0;
					int WinCount		= 0;
					int MaxLen 			= 0;
					int Jx;

					int Lh = 0;
					int	Fh = 0;
					int	Fw = 0;
					int	Df = 0;

					str SearchStr;
					str TStr;

					Refresh = false;
					SearchLstGetWin( true, _rwa_None );
    			Tof;
					TStr = Get_Line( );

					SearchStr  	= Parse_Str( _sl_SearchStr, TStr );
					FoundCount 	= Parse_Int( _sl_NumFound, TStr );
					WinCount 	 	= Parse_Int( _sl_NumFiles, TStr );
					if ( FoundCount ) {
						TStr = "\"" + SearchStr + "\" found " + Str( FoundCount ) +
							 	 	 " time(s) in " + Str( WinCount ) + " file(s).";
						EnableWindow( GetDlgItem( Window, id_sl_SelectBtn ), true );
						EnableWindow( GetDlgItem( Window, id_sl_ExportBtn ), true );
					}
					else {
						TStr = "Nothing found.";
						EnableWindow( GetDlgItem( Window, id_sl_SelectBtn ), false );
						EnableWindow( GetDlgItem( Window, id_sl_ExportBtn ), false );
					}
					Make_Message( TStr );
      		SetDlgItemText( Window, id_sl_MessageStr, TStr );

					Get_MEW_Dlg_Metrics( Window, Lh, Fh, Fw, Df );
					// Set list count to 0
					SendMessage( LstCtrl, lb_ResetContent, 0, 0 );
					// Add nul strings and get max line length till done
					while ( !At_Eol ) {
						SendMessage( LstCtrl, lb_AddString, 0, 0 );
						if ( ( Jx = Length( Parse_Str( _sl_Data, Get_Line( ) ) ) ) > MaxLen ) {
							MaxLen = Jx;
						}
						Down;
					}
					MaxLen += 20;
					LbSetHScroll( LstCtrl, MaxLen * Fw );

					Tof;
					Down;
					SendMessage( LstCtrl, lb_SetCurSel, 1, 0 );

					Switch_Win_Id( ActiveWin );
					Refresh 				= SavRefresh;
				}
				if ( g_SearchLstCur != 0 ) {
					SetFocus( LstCtrl );
				}
				g_SearchLstCur = 1;
			}
      break;

    case wm_Size :

      struct TRect Tr;

      int W = ( LParam & 0xffff );
      int H = ( LParam >> 16 );
			int Bw;
			int	Bh;

      GetWindowRect( GetDlgItem( Window, id_sl_SelectBtn ), &Tr );
      Bw = Tr.Right - Tr.Left;
      Bh = Tr.Bottom - Tr.Top;

      SetWindowPos( GetDlgItem( Window, id_sl_Listbox ), 0, 1, Bh + 7, W, H - Bh - 6,
					swp_NoActivate | swp_NoZOrder );

      SetWindowPos( GetDlgItem( Window, id_sl_MessageFrm ), 0, ( Bw * 3 ) + 16,
					5, W - ( Bw * 3 ) - 16, Bh, swp_NoActivate | swp_NoZOrder );

      GetWindowRect( GetDlgItem( Window, id_sl_MessageStr ), &Tr );

			SetWindowPos( GetDlgItem( Window, id_sl_MessageStr ), 0, 0, 0,
					W - ( Bw * 3 ) - 16 - 12, Tr.Bottom - Tr.Top,
					swp_NoActivate | swp_NoZOrder | swp_NoMove );
      break;
  }
	return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

}  // SearchLstDlgProc

void SearchLstUpdate( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Sep-97  11:28

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_SearchLstDlg ) {
		PostMessage( g_SearchLstDlg, wm_ShowWindow, 1, sw_OtherUnzoom );
	}
}  // SearchLstUpdate

void SearchLstUpdateMsg( str Msg ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Sep-97  16:23

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_SearchLstDlg ) {
  	SendDlgItemMessageStr( g_SearchLstDlg, id_sl_MessageStr ,wm_SetText, 0, Msg );
	}
  ProcessMsgQueue( 10 );

}  // SearchLstUpdateMsg

void SearchLstUpdateList( int LineCnt, int TotalLines ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Sep-97  16:23

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_SearchLstDlg ) {

		int LstCtrl = GetDlgItem( g_SearchLstDlg, id_sl_Listbox );
    int Lock    = LockWindowUpdate( g_SearchLstDlg );

//    SendMessage( LstCtrl, wm_SetRedraw, 0, 0 );
		if ( LineCnt == 0 ) {
			// Set list count to 0
			SendMessage( LstCtrl, lb_ResetContent, 0, 0 );
			SendMessage( LstCtrl, lb_SetCurSel, 0, 1 );
		}
		else {
			while ( LineCnt ) {
				SendMessage( LstCtrl, lb_AddString, 0, 0 );
				--LineCnt;
			}
			SendMessage( LstCtrl, lb_SetCurSel, TotalLines - 1, 1 );
		}
//    SendMessage( LstCtrl, wm_SetRedraw, 1, 0 );
//    SendMessage( LstCtrl, wm_ml2_Redraw, 0, 0 );
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
	}
  ProcessMsgQueue( 10 );

}  // SearchLstUpdateList

int FsLstGetWin(
	int SwitchWin = Parse_Int( "/S=", MParm_Str ),
	int Action 		= Parse_Int( "/A=", MParm_Str )
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 29-Aug-97  12:58

	Function: Create and return the window number of the file search list results
						window.  If an Action is set then also create or delete the results
						window dialog.

	Entry   : int SwitchWin		- true to return with fs list window current
						int	Action			- Results window action
							_rwa_None				- No action
							_rwa_AddTab		 	- Add tab to results window if not already there
							_rwa_DelTab			- Delete tab from results window if there

	Exit    : int							- The window number of the Fs List window

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int OrgWin 		= Window_Id;
  int TRefresh	= Refresh;
  int LstWin 		= 0;

	str FName[ 260 ] = TempFileName( _fsFileName );

  Refresh = false;
	if ( Action ) {
		if ( !g_FsLstTab ) {
			if ( Action & _rwa_AddTab ) {
        g_FsLstTab = RwAddDlg( "FS list", 0,
									 	 "/CM=1/RESTR=FS //N=1//NS=1/IM=BT_SR_105_S/BM=FsLstDlg" );
			}
		}
		else if ( Action & _rwa_DelTab ) {
			RwRemoveDlg( g_FsLstTab );
		}
	}
  if ( !Switch_Win_Id( g_FsLstWin ) ) {
    Create_Window;
		Load_File( FName );
		Error_Level = 0;
  }
  File_Name 	= FName;
  Window_Attr = _wa_System | _wa_Hidden;
  g_FsLstWin 	= Window_Id;
  LstWin 			= Cur_Window;
  if ( !SwitchWin ) {
    Switch_Window( OrgWin );
	}
  Refresh = TRefresh;
  return ( LstWin );

}  // FsLstGetWin

void FsLstDlg( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 29-Aug-97  00:32

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int M 	= Parse_Int( "/M=", MParm_Str );
  int Dlg = Parse_Int( "/DLG=", MParm_Str );

  switch ( M ) {

    case 1 :
			DlgAddCtrl( Dlg, dlg_PushButton, "&Select",
					1, dlg_Units,
					10, dlg_Units | 10,
          id_sl_SelectBtn, dlgf_DefButton, "" );

			DlgAddCtrl( dlg, dlg_PushButton, "&View",
					dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
					10, dlg_Units | 10,
          id_sl_ViewBtn, 0, "" );

			DlgAddCtrl( dlg, dlg_PushButton, "&Export...",
					dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
					10, dlg_Units | 10,
          id_sl_ExportBtn, 0, "" );

			DlgAddCtrl( Dlg, dlg_Choice, "Default()Dos()Unix()Binary()",
					dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
					12, dlg_Units | 8,
					id_sl_FTypeCL, 0, "" );
			DlgSetInt( Dlg, id_sl_FTypeCL, g_FType + 1 );

			DlgAddCtrl( Dlg, dlg_BlackFrame, "",
					dlg_PosOffset + 13, dlg_Units | 3,
					55, dlg_Units | 7,
          id_sl_MessageFrm, 0, "" );

			DlgAddCtrl( Dlg, dlg_Static, "",
					dlg_PosOffset + 1, dlg_NegOffset | dlg_Units + 2,
					53, 0,
					id_sl_MessageStr, 0, "" );

    	DlgAddCtrl( Dlg, dlg_ListBox, _sl_CheckMark + "/T=4/HT=15/W=15" +
					_sl_LineNo + "/W=9" + _sl_Data + "/W=255",
          1, 2,
					85, 3,
					id_sl_Listbox, dlgf_lb_HScroll | dlgf_lb_ExtendedSel,
					"/WIN=" + Str( FsLstGetWin( false, _rwa_None ) ) );

      Return_Str = "/HOOK=FsLstDlgProc //TC=" + Parse_Str( "/TC=", MParm_Str ) +
								 	 "/H=" + hc_FileList;
      break;

    case 2 :
      break;

    case 3 :
//DebugLog( 1, "FsLstDlg", "Closing tab %d...", g_FsLstTab );
      g_FsLstTab = 0;
      break;
  }
}  // FsLstDlg

int FsLstDlgProc(
	int &RetVal,
	int Window,
	int	Message,
	int	WParam,
	int	LParam,
	str Parms
	) trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 29-Aug-97  00:34

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Result = 0;

  switch ( Message ) {

    case wm_Command :
      switch ( WParam & 0xffff ) {

        case dlg_WCmd_Init :
					g_FsLstDlg = Window;
          break;

				case id_sl_FTypeCL :
					if ( ( WParam >> 16 ) == cbn_SelChange ) {
						g_FType = SendDlgItemMessage( Window, id_sl_FTypeCL, cb_GetCurSel,
											0, 0 );
					}
					break;

				case id_sl_ExportBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {
						ExportList( "", _xo_FSearch | _xo_Prompt | g_ExportOpts );
            Rm( "Select_Window" );
					}
					break;

				case 998 :
				case id_sl_SelectBtn :
				case id_sl_ViewBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {

						int SavRefresh	= Refresh;
						int ActiveWin		= Window_Id;
						int TFocus			= GetFocus( );
						int FirstTime		= true;
						int ViewBtn			= ( WParam & 0xffff ) == id_sl_ViewBtn;
            int Jx;
						int Jy;
						int Flags;
						int ListCnt;
						int LstWin;
						int ListAll;
            int Lock;

						str TStr[ 1024 ];
						str FName[ 260 ];
						str SearchStr;
						str Switches;
						str CurFName[ 260 ];

						Refresh = false;
						FsLstGetWin( true, _rwa_None );
						LstWin = Window_Id;
						TStr 	 = Get_Line( );
						if ( Svl( TStr ) == 0 ) {
							// No files listed so abort
							break;
						}

						Mark_Pos;
						Tof;
						TStr = Get_Line( );
						Goto_Mark;

						ListAll = XPos( _sl_Hdr, TStr, 1 );
						// The following code resets the SearchStr and Switches globals
						SearchStr = Parse_Str( _sl_SearchStr, TStr );
						Flags			= Parse_Int( _sl_Flags, TStr );

						TStr = g_Switches;
						// Add/remove regular expression flag from normal search flags
						if ( Flags & ( _RegExp | _OldExp ) ) {
							if ( Jx = XPos( "X", TStr, 1 ) ) {
								TStr = Str_Del( TStr, Jx, 1 );
							}
						}
						else if ( XPos( "X", TStr, 1 ) == 0 ) {
							TStr += "X";
						}
						// Add/remove ignore case flag from normal search flags
						if ( Flags & _CaseSensitive ) {
							if ( Jx = XPos( "I", TStr, 1 ) ) {
								TStr = Str_Del( TStr, Jx, 1 );
							}
						}
						else if ( XPos( "I", TStr, 1 ) == 0 ) {
							TStr += "I";
						}
						// Force forward search
						if ( Jx = XPos( "B", TStr, 1 ) ) {
							TStr = Str_Del( TStr, Jx, 1 );
						}
						g_Switches = TStr;
						// Set normal search to use the original search pattern
						g_SearchStr  = SearchStr;
						// Force search for repeat
						g_SearchMode = false;

						// Force forward search
						Flags &= 0xFFFFFFFF ^ _Backward;
  					if ( Flags & _RegExp ) {
    					SearchStr = ReTranslate( SearchStr, 1 );
  					}
  					else if ( Flags & _OldExp ) {
    					SearchStr = ReTranslate( SearchStr, 2 );
  					}
						// Get the number of entries in the list and load selected ones
						ListCnt	= SendDlgItemMessage( Window, id_sl_Listbox, lb_GetCount, 0, 0 );
						// Turn window redraw off to stop flashing when loading files
//            SetWinRedraw( false );
            Lock = LockWindowUpdate( Frame_Handle );
						for ( Jy = 0; Jy < ListCnt ; ++Jy ) {
							if ( SendMessage( GetDlgItem( Window, id_sl_Listbox ), lb_GetSel, Jy, 0 ) ) {
								Switch_Win_Id( LstWin );
								Goto_Line( Jy + 1 );

								TStr 	= Get_Line( );
  							Jx		= Parse_Int( _sl_LineNo, TStr );
  							FName = FExpand( Parse_Str( _sl_Path, TStr ) +
												Parse_Str( _sl_File, TStr ) );

								if ( ListAll ) {
									if ( XPos( _sl_Hdr, TStr, 1 ) ) {
										continue;
									}
									// If listing all, show  the first marked string in each file
									if ( FName == CurFName ) {
										continue;
									}
									CurFName = FName;
								}
								if ( !Parse_Int( _sl_CheckMark, TStr ) ) {
									Put_Line( _sl_CheckMark + "1" + TStr );
								}
  							File_Changed = false;

								// Load file and position cursor on found string
//                if ( Switch_File( FName ) ) {
                if ( SwitchBestFile( ActiveWin, FName ) ) {
                  Rm( "Select_Window /NSW=1" );
									Tof;
								}
								else {
                  Rm( "LdFiles /NSW=1/NBF=1/NR=1/NWS=1/FTO=" + Str( g_FType ) +
											"/CW=1/FN=" + FName );
								}
								if ( Error_Level == 0 ) {
									TFocus = Window_Handle;
									Down; Down; Down; Down;
    							Goto_Line( Jx );
									Goto_Col( 1 );

    							Find_Text( SearchStr, 0, Flags );
									Set_Highlight( C_Line, C_Col, C_Line, C_Col +
											Length( Found_Str ) );
									if ( BriefMode ) {
										Window_Attr &= 0xFF7F;
									}
									if ( FirstTime ) {
										ActiveWin = Window_Id;
										FirstTime = false;
									}
  							}
							}
						}
						// Window redraw back on
//            SetWinRedraw( true );
            RedrawWindow( GetDlgItem( Window, id_sl_Listbox ), 0, 0, rdw_Invalidate );
            if ( Lock ) {
              LockWindowUpdate( 0 );
            }
    				Switch_Win_Id( ActiveWin );
            Rm( "Select_Window" );
						SortWindows( 0 );
						if ( ViewBtn ) {
							SetFocus( GetDlgItem( Window, id_sl_Listbox ) );
						}
						else {
							if ( g_SearchOpts & _so_FsLstHide ) {
          			RwShow( _rws_Hide, -1 );
							}
							SetFocus( TFocus );
						}
            Refresh = SavRefresh;
            Redraw;
					}
					break;
				}
      	break;

    case wm_Destroy :
      RetVal = 0;
      // Deallocate globals
			g_FsLstDlg	= 0;
			g_FsLstCur	= 0;
      break;

    case wm_ShowWindow :
			if ( WParam ) {

				int LstCtrl = GetDlgItem( Window, id_sl_Listbox );

        if ( g_FsLstCur < 1 ) {

					int SavRefresh	= Refresh;
					int ActiveWin		= Window_Id;
					int Dlg 				= Parse_Int( "/DLG=", Parms );
					int FoundCount 	= 0;
					int WinCount		= 0;
					int MaxLen 			= 0;
					int Jx;

					int Lh = 0;
					int	Fh = 0;
					int	Fw = 0;
					int	Df = 0;

					str SearchStr;
					str TStr;

					Refresh = false;
          FsLstGetWin( true, _rwa_None );
    			Tof;
					TStr = Get_Line( );

					SearchStr  	= Parse_Str( _sl_SearchStr, TStr );
					FoundCount	= Parse_Int( _sl_NumFound, TStr );
					WinCount 	 	= Parse_Int( _sl_NumFiles, TStr );
					if ( WinCount ) {
						TStr = "\"" + SearchStr + "\" found ";
						if ( FoundCount ) {
							TStr += Str( FoundCount ) + " time(s) ";
						}
						TStr +=	"in " + Str( WinCount ) + " file(s).";
						EnableWindow( GetDlgItem( Window, id_sl_SelectBtn ), true );
						EnableWindow( GetDlgItem( Window, id_sl_ExportBtn ), true );
					}
					else {
						TStr = "Nothing found.";
						EnableWindow( GetDlgItem( Window, id_sl_SelectBtn ), false );
						EnableWindow( GetDlgItem( Window, id_sl_ExportBtn ), false );
					}

      		SetDlgItemText( Window, id_sl_MessageStr, TStr );

					Get_MEW_Dlg_Metrics( Window, Lh, Fh, Fw, Df );
					// Set list count to 0
					SendMessage( LstCtrl, lb_ResetContent, 0, 0 );
					// Add nul strings and get max line length till done
					while ( !At_Eol ) {
						SendMessage( LstCtrl, lb_AddString, 0, 0 );
						if ( ( Jx = Length( Parse_Str( _sl_Data, Get_Line( ) ) ) ) > MaxLen ) {
							MaxLen = Jx;
						}
						Down;
					}
					MaxLen += 20;
					LbSetHScroll( LstCtrl, MaxLen * Fw );

					Tof;
					if ( XPos( _sl_Hdr, Get_Line( ), 1 ) ) {
						Down;
					}
					SendMessage( LstCtrl, lb_SetSel, true, C_Line - 1 );
					Switch_Win_Id( ActiveWin );
					Refresh = SavRefresh;
				}
				if ( g_FsLstCur != 0 ) {
					SetFocus( LstCtrl );
				}
        g_FsLstCur = 1;
			}
      break;

    case wm_Size :

      struct TRect Tr;

      int W = ( LParam & 0xffff );
      int H = ( LParam >> 16 );
			int Bw;
			int	Bh;

      GetWindowRect( GetDlgItem( Window, id_sl_ExportBtn ), &Tr );
      Bw = Tr.Right - Tr.Left;
      Bh = Tr.Bottom - Tr.Top;

      SetWindowPos( GetDlgItem( Window, id_sl_Listbox ), 0, 1, Bh + 7, W, H - Bh - 6,
					swp_NoActivate | swp_NoZOrder );

      SetWindowPos( GetDlgItem( Window, id_sl_MessageFrm ), 0, ( Bw * 4 ) + 26,
					5, W - ( Bw * 4 ) - 26, Bh, swp_NoActivate | swp_NoZOrder );

      GetWindowRect( GetDlgItem( Window, id_sl_MessageStr ), &Tr );

			SetWindowPos( GetDlgItem( Window, id_sl_MessageStr ), 0, 0, 0,
					W - ( Bw * 4 ) - 26 - 24, Tr.Bottom - Tr.Top,
					swp_NoActivate | swp_NoZOrder | swp_NoMove );
      break;
  }
	return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

}  // FsLstDlgProc

void FsLstUpdate( int Line ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Sep-97  11:28

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_FsLstDlg ) {
		if ( Line ) {
			SendMessage( GetDlgItem( g_FsLstDlg, id_sl_Listbox ), lb_SetCurSel, Line - 1, 1 );
		}
		PostMessage( g_FsLstDlg, wm_ShowWindow, 1, sw_OtherUnzoom );
	}
}  // FsLstUpdate

void FsLstUpdateMsg( str Msg ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Sep-97  16:23

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_FsLstDlg ) {
  	SendDlgItemMessageStr( g_FsLstDlg, id_sl_MessageStr ,wm_SetText, 0, Msg );
	}
  ProcessMsgQueue( 10 );

}  // FsLstUpdateMsg

void FsLstUpdateList( int LineCnt, int TotalLines ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-Sep-97  16:23

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_FsLstDlg ) {

		int LstCtrl = GetDlgItem( g_FsLstDlg, id_sl_Listbox );
    int Lock    = LockWindowUpdate( g_FsLstDlg );

//    SendMessage( LstCtrl, wm_SetRedraw, 0, 0 );
		if ( LineCnt == 0 ) {
			// Set list count to 0
			SendMessage( LstCtrl, lb_ResetContent, 0, 0 );
			SendMessage( LstCtrl, lb_SetCurSel, 0, 1 );
		}
		else {
			while ( LineCnt ) {
				SendMessage( LstCtrl, lb_AddString, 0, 0 );
				--LineCnt;
			}
			SendMessage( LstCtrl, lb_SetCaretIndex, TotalLines - 1, 1 );
		}
//    SendMessage( LstCtrl, wm_SetRedraw, 1, 0 );
//    SendMessage( LstCtrl, wm_ml2_Redraw, 0, 0 );
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
	}
  ProcessMsgQueue( 10 );

}  // FsLstUpdateMsg

int SwitchBestFile( int ActiveWinId, str FileName )
{
  int SRefresh = Refresh;
  int SWindow  = Window_Id;
  int FileOk   = false;

  Refresh = false;
  if ( !g_SWinMode ) {
    if ( Switch_Win_Id( ActiveWinId ) ) {
      if ( Caps( FileName ) == Caps( File_Name ) ) {
        FileOk = true;
      }
      else {

        int ActScreenNum = Screen_Num;

        if ( ActScreenNum != 0 ) {
          do {
            Switch_Window( Cur_Window + 1 );
            if ( Screen_Num == ActScreenNum ) {
              if ( Caps( FileName ) == Caps( File_Name ) ) {
                FileOk = true;
                break;
              }
            }
          } while ( Window_Id != SWindow );
        }
      }
    }
  }
  if ( !FileOk ) {
    FileOk = Switch_File( FileName );
  }
  Refresh = SRefresh;
  return ( FileOk );

}  // SwitchBestFile

