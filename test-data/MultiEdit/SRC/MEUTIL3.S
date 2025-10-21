macro_file MEUTIL3;
	#include win32.sh
	#include messages.sh
	#include mewhelp.sh
	#include dialog.sh
  #include mew.sh

	#define SORTTEXT_HELPLINK   'Sort Text'
	#define LOADMACRO_HELPLINK  'Load a Macro File'
	#define LISTMACS_HELPLINK   'List all Macros'
	#define LISTGLOB_HELPLINK   'List all Globals'
	#define LAYOUT_HELPLINK     "LAYOUT"

/*******************************************************************************
													MULTI-EDIT MACRO FILE MEUTIL3

SORTMENU				- The text sorting dialog box.
LOADMACRO				- Prompts for a macro file to load.
LISTMACS				- Creates a list of macros.
LISTGLOB				- Creates a list of global variables.
LAYOUT					- The layout dialog box.
OPEN_CLOSE_FILE	- Opens or closes a file or device.

 Note: All printer stuff is in Print.s

               (C) Copyright 1997 by American Cybernetics, Inc.
*******************************************************************************/

macro SORTMENU TRANS2 {
/*******************************************************************************
																MULTI_EDIT MACRO

Name: SORTMENU

Description:  The text sorting dialog box.

Global Variables:
							Global_Str('SORTPARMS') stores the following:
								/C= The starting column of sort key
								/L= Number of character in sort key
								/B The sort marked block flag
								/CASE Ignore case flag
								/D Descending order flag


							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	str  gstr[80], ustr[4] ;
	int  sort_col, sort_length, sort_mode, sort_case, sort_order ;
	int  jx, menu, dlg;

	gstr = Global_Str('SORTPARMS');
	sort_col = Parse_Int('/C=', gstr);
	sort_length = Parse_Int('/L=', gstr);
	sort_mode = (xpos('/B', gstr, 1) != 0);
	sort_case = (xpos('/CASE',gstr,1) != 0);
	sort_order = (xpos('/D', gstr, 1) == 0);

  if(block_stat)
  {
    sort_mode = TRUE;
    if(block_stat == 2)
    {
      sort_col = block_col1;
      sort_length = (block_col2 - block_col1) + 1;
    }
  }
  else
  {
    sort_mode = false;
  }


	DlgCreate(dlg);

	DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_ED_104", 1, 1, 0,0,2010,0, "" );
	DlgAddCtrl( dlg, Dlg_Static, "&Starting Column of Sort Key", 9, 1, 0, 0, 110, 0, "");
	DlgAddCtrl( dlg, Dlg_Integer, "", Dlg_PosOffset + 40, 1, 8, 0, 1201, 0, "");
	DlgSetInt( dlg, 1201, sort_col);
	DlgAddCtrl( dlg, Dlg_Static, "&Number of Characters in Sort Key (0 = All)", 9, Dlg_PosOffset + 1, 0, 0, 111, 0, "");
	DlgAddCtrl( dlg, Dlg_Integer, "", Dlg_PosOffset + 40, Dlg_PosOffset, 8, 0, 1202, 0, "");
	DlgSetInt( dlg, 1202, sort_length);

	DlgAddCtrl( dlg, DLG_GroupBox, 'Options',1, Dlg_PosOffset + 2, 30, 3, 2001, 0, "");
	DlgAddCtrl( dlg, DLG_CheckBox, "Sort Marked &Block Only", 2, Dlg_PosOffset + 1, 0, 0, 1301, 0, "");
	DlgSetInt( dlg, 1301, sort_mode);
	DlgAddCtrl( dlg, DLG_CheckBox, "&Ignore Case", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1302, 0, "");
	DlgSetInt( dlg, 1302, sort_case);

	DlgAddCtrl( dlg, DLG_GroupBox, 'Sort Order',Dlg_PosOffset + 33, Dlg_NegOffset | 2, 24, 3, 2002, 0, "" );
	DlgAddCtrl( dlg, DLG_RadioButton, "&Ascending", Dlg_PosOffset + 1, Dlg_PosOffset + 1, 0, 0, 1303, 0, "");
	DlgSetInt( dlg, 1303, sort_order);
	DlgAddCtrl( dlg, DLG_RadioButton, "&Descending", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1304, 0, "");
	DlgSetInt( dlg, 1304, sort_order == 0);

	DlgAddCtrl( dlg, DLG_PushButton, "OK", 1, Dlg_PosOffset + 2, Dlg_StanBtnWidth, 0, 101, 0, "/R=1");
	DlgAddCtrl( dlg, DLG_PushButton, "Cancel", Dlg_PosOffset + 12, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 102, 0, "/R=0");
	DlgAddCtrl( dlg, DLG_PushButton, "&Help", Dlg_PosOffset + 36, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 103, 0, "/R=2");

	return_int = DlgExecute( dlg, 101, "Text Sort", SORTTEXT_HELPLINK, "" ,0);
	if ( return_int == 1 ) {
		sort_order  = DlgGetInt( dlg, 1303);
		sort_case   = DlgGetInt( dlg, 1302);
		sort_mode   = DlgGetInt( dlg, 1301);
		sort_length = DlgGetInt( dlg, 1202);
		sort_col    = DlgGetInt( dlg, 1201);
	}

	DlgKill(dlg);
	gstr = '/C=' + str(sort_col) + '/L=' + str(sort_length);
	if(  (sort_case)  ) {
		gstr = gstr + '/CASE';
	}
	if(  sort_mode  ) {
		gstr = gstr + '/B';
	}
	if(  sort_order == 0  ) {
		gstr = gstr + '/D';
	}
	set_global_str('SORTPARMS', gstr);
	if(  return_int  ) {
		jx = parse_int('/BC=', mparm_str);
		RM('TEXT^TEXTSORT ' + gstr);
		return_int = 1;
	}
}

macro LOADMACRO TRANS {
/*******************************************************************************
																MULTI_EDIT MACRO

Name: LOADMACRO

Description:  Prompts for a macro to load.

Parameters:
							/BC= Number of boxes to kill upon exit

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
		int jx;

		set_global_str('!MAC_ISTR_1', '');
		set_global_str('!MAC_IPARM_1', '/HISTORY=MACRO_HISTORY/C=7/L=1/W=40/T=Name:/ML=80');
		set_global_str('!MAC_ISTR_2', 'BT_GN_118' );
		set_global_str('!MAC_IPARM_2', '/L=1/C=1/HT=2/TP=30/MD=1');
		rm('USERIN^Data_In /A=2/T=Load Macro File/#=2/PRE=!MAC_/H=' +
				LOADMACRO_HELPLINK);
		return_str = global_str('!MAC_ISTR_1');
		Set_Global_Str('!MAC_ISTR_1', '');
		if(  (Return_Int)  ) {
			Load_Macro_File(Return_Str);
			if(  error_level != 0  ) {
				RM('MEERROR');
				return_int = 0;
			} else {
				make_message('Macro file "' + return_str + '" loaded.');
				return_int = 100;
			}
		}
}

/****************************************************************
 *
 *  This macro is used solely to support the sorting capability
 *  in the "List All Macros" dialog.
 *
 ***************************************************************/
void MacListSort (int dlg = parse_int('/DLGHANDLE=', mparm_str))
{
	int Sortdlg, bl, el;
	mark_pos;
	tof;
	bl = c_line;
	eof;
	el = c_line;
	goto_mark;

	DlgCreate(Sortdlg);
	DlgAddCtrl( Sortdlg, Dlg_GroupBox, "Sort", 1, 1, 15, 4, 1100, 0, '');
	DlgAddCtrl( Sortdlg, Dlg_RadioButton, "&Ascend", Dlg_PosOffset + 1, Dlg_PosOffset + (Dlg_Units | 10), 0, 0, 1200, 0, '');
	DlgSetInt ( Sortdlg, 1200, global_int('MacListSort') == 1);
	DlgAddCtrl( Sortdlg, Dlg_RadioButton, "&Descend", Dlg_PosOffset, Dlg_PosOffset + (Dlg_Units | 11), 0, 0, 1201, 0, '');
	DlgSetInt ( Sortdlg, 1201, global_int('MacListSort') == 2);
	DlgAddCtrl( Sortdlg, Dlg_RadioButton, "&No Sort", Dlg_PosOffset, Dlg_PosOffset + (Dlg_Units | 11), 0, 0, 1202, 0, '');
	DlgSetInt ( Sortdlg, 1202, global_int('MacListSort') == 0);
	DlgAddCtrl( Sortdlg, Dlg_PushButton, "OK", Dlg_PosOffset + 18, 1, Dlg_StanBtnWidth, 0, 100, DLGF_DefButton, "/R=1");
	DlgAddCtrl( Sortdlg, Dlg_PushButton, "Cancel", Dlg_PosOffset, Dlg_PosOffset + (Dlg_Units | 18), Dlg_StanBtnWidth, 0, 101, 0, "/R=0");
	DlgAddCtrl( SortDlg, Dlg_PushButton, "&Help", Dlg_PosOffset, Dlg_PosOffset + (Dlg_Units | 18), Dlg_StanBtnWidth, 0, 102, 0, "/R=2");
	return_int = DlgExecute( Sortdlg, 1100, "Sort Macros", LISTMACS_HELPLINK, "", 0);

	if ( return_int == 1 ) {
		if ( DlgGetInt(Sortdlg, 1200) )
			set_global_int("MacListSort", 1);
		else if ( DlgGetInt(Sortdlg, 1201) )
			set_global_int("MacListSort", 2);
		else
			set_global_int("MacListSort", 0);

		qsort_lines( bl, el, global_int('MacListSort') == 1, 0, 0, 0 );
		struct TRect r;
		GetClientRect (GetDlgItem (dlg, 2100 ), &r);
		RedrawWindow (GetDlgItem (dlg, 2100 ), 0, 0, RDW_INVALIDATE | RDW_UPDATENOW | RDW_ALLCHILDREN);
	}
	SetFocus( GetDlgItem (dlg, 2100));
	DlgKill(SortDlg);
}

macro LISTMACS TRANS {
/*******************************************************************************
																MULTI_EDIT MACRO

Name: LISTMACS

Description:  Builds a list of macros currently in memory.


							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	str TStr[32];
	int Active_window,T_Refresh, Dlg;

	working;
	Active_Window = Window_Id;
	T_REfresh = Refresh;
	Refresh = False;
	Create_Window;
	if(  (Error_Level)  ) {
		RM('MEERROR');
		Goto EXIT;
	}
	TStr = First_Macro;
Loop:
	if(  TStr != ''  ) {
		Put_Line(TStr);
		Down;
		TStr = Next_Macro;
		Goto Loop;
	}
	tof;
	eof;
	int el = c_line;
	tof;
	int bl = c_line;
	if ( global_int('MacListSort') )
		qsort_lines( bl, el, global_int('MacListSort') == 1, 0, 0, 0 );

  int bpos, otherpos;
  if ( btnonright ) {
    bpos = 43;
    otherpos = 1;
  } else {
    bpos = 1;
    otherpos = 13;
  }

	DlgCreate(dlg);

  DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_GN_119", bpos + 2, 2, 0,0,2010,0, "" );
  DlgAddCtrl( dlg, Dlg_ListBox, "", otherpos, 1, 40, 0, 2100, DLGF_LBIncsearch, "/INCO=2/WIN=" + str(cur_window));
  DlgAddCtrl( dlg, DLG_PushButton, "Close", bpos, 4, Dlg_StanBtnWidth, 0, 102, DLGF_Defbutton, "/R=0");
  DlgAddCtrl( dlg, Dlg_PushButton, "&Sort...", bpos, Dlg_PosOffset | Dlg_Units | 16, Dlg_StanBtnWidth, 0, 101, 0, "/M=MACLISTSORT");
  DlgAddCtrl( dlg, DLG_PushButton, "&Help", bpos, Dlg_PosOffset | 9, Dlg_StanBtnWidth, 0, 103, 0, "/R=2");

	DlgExecute( dlg, 2100, "Loaded Macros", LISTMACS_HELPLINK, "" ,0);

	DlgKill( dlg );
	Delete_WIndow;
	Switch_Win_Id(Active_WIndow);

EXIT:

	Refresh = T_Refresh;
	Return_Int = 0;

}

/*******************************************************************
 *
 *	This macro is used solely in conjunction with the "List All Global"
 *	macro.
 ******************************************************************/
void Build_Glob_List ()
{
	int oim = insert_mode, bl, el, attr;
	str  astr[32], tstr;
	insert_mode = true;
	erase_window;
	tof;
	aStr =  First_Global( attr );
Loop:
	if(  aStr != ''  ) {
		if(  attr == 0  )
			tstr = "GV=" + astr + "TP=STRING";
		else
			tstr = "GV=" + astr + "TP=INTEGER";
		put_line( tstr );
		down;
		aStr = Next_Global( attr );
		Goto Loop;
	}
	el = c_line - 1;
	tof;
	bl = c_line;
	if ( global_int('GLOBLISTSORT') != 0 ) {
		if ( global_int('GLOBLISTSKIP') != 0 ) {
			while ( !at_eof ) {
				goto_col(5);
				if ( !xpos(cur_char, '!@#&~', 1 )	)
					text('*');
				down;
			}
			qsort_lines( bl, el, global_int('GlobListSort') == 1,
									global_int("GlobListSkip") + 4, 0, 0 );
			tof;
			while ( !at_eof ) {
				goto_col(5);
				if ( cur_char == '*' )
					del_char;
				down;
			}
		} else
			qsort_lines( bl, el, global_int('GlobListSort') == 1,	0, 0, 0 );
	}
	tof;
	insert_mode = oim;
}

/****************************************************************
 *
 *  This macro is used solely to support the sorting capability
 *	in the "List All Globals" dialog.
 *
 ***************************************************************/
void GlobListSort (int dlg = parse_int('/DLGHANDLE=', mparm_str))
{
	int Sortdlg;

	DlgCreate(Sortdlg);
	DlgAddCtrl( Sortdlg, Dlg_GroupBox, "Sort...", 1, 1, 15, 4, 1100, 0, '');
	DlgAddCtrl( Sortdlg, Dlg_RadioButton, "&Ascend", Dlg_PosOffset + 1, Dlg_PosOffset + (Dlg_Units | 10), 0, 0, 1200, 0, '');
	DlgSetInt ( Sortdlg, 1200, global_int('GlobListSort') == 1);
	DlgAddCtrl( Sortdlg, Dlg_RadioButton, "&Descend", Dlg_PosOffset, Dlg_PosOffset + (Dlg_Units | 11), 0, 0, 1201, 0, '');
	DlgSetInt ( Sortdlg, 1201, global_int('GlobListSort') == 2);
	DlgAddCtrl( Sortdlg, Dlg_RadioButton, "&No Sort", Dlg_PosOffset, Dlg_PosOffset + (Dlg_Units | 11), 0, 0, 1202, 0, '');
	DlgSetInt ( Sortdlg, 1202, global_int('GlobListSort') == 0);
	DlgAddCtrl( Sortdlg, Dlg_CheckBox, "&Skip Identifier", Dlg_PosOffset + 18, 2, 0, 0, 1300, 0, '');
	DlgSetInt ( Sortdlg, 1300, global_int('GlobListSkip') == 2);
	DlgAddCtrl( Sortdlg, Dlg_PushButton, "OK", 1, Dlg_PosOffset + 4, Dlg_StanBtnWidth, 0, 100, 0, "/R=1");
	DlgAddCtrl( Sortdlg, Dlg_PushButton, "Cancel", Dlg_PosOffset + Dlg_StanBtnWidth + 2, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 101, 0, "/R=0");
	DlgAddCtrl( SortDlg, Dlg_PushButton, "&Help", Dlg_PosOffset + (2 * Dlg_StanBtnWidth), Dlg_PosOffset, Dlg_StanBtnWidth, 0, 102, 0, "/R=2");
	return_int = DlgExecute( Sortdlg, 1100, "Sort Globals", LISTGLOB_HELPLINK, "", 0);

	if ( return_int == 1 ) {
		if ( DlgGetInt(Sortdlg, 1200) )
			set_global_int("GlobListSort", 1);
		else if ( DlgGetInt(Sortdlg, 1201) )
			set_global_int("GlobListSort", 2);
		else
			set_global_int("GlobListSort", 0);

		if ( DlgGetInt(Sortdlg, 1300) ) {
			set_global_int("GlobListSkip", 2);
		} else
			set_global_int("GlobListSkip", 0);

		build_glob_list();

		eof;
		int jx = SendDlgItemMessage( dlg, 2100, LB_GETCOUNT, 0, 0 );
		while(  jx < c_line )
		{
			SenddlgItemMessage( dlg, 2100, LB_ADDSTRING, 0, 0 );
			++jx;
		}
		while(  jx > c_line )
		{
			SendDlgItemMessage( dlg, 2100, LB_DELETESTRING, jx - 1, 0 );
			--jx;
		}
		SendDlgItemMessage(dlg, 2100, LB_SETCURSEL, 0, 0);
	}
	DlgKill(SortDlg);
}

/*******************************************************************
 *
 *	This macro is used solely to support the "List All Globals"
 *	option.  It brings up the "View" dialog.
 *
 ******************************************************************/
void view_global (int dlg = parse_int('/DLGHANDLE=', mparm_str))
{
	int viewdlg, attr;
	str gv, tp;
	DlgCreate(viewdlg);
	gv = parse_str("GV=", get_line);
	tp = parse_str("TP=", get_line);
	if ( tp == "STRING" ) {
		tp = "String";
		DlgAddCtrl( viewdlg, DLG_Static, "String &Value:", 1, 1, 0,0, 105,0, "" );
		DlgAddCtrl( viewdlg, DLG_Text, "", 15, 1,50, 0, 1101,0,"/ML=" + str(max_line_length) );
		DlgSetStr( viewdlg, 1101, global_str(gv));

	} else {
		tp = "Integer";
		DlgAddCtrl( viewdlg, DLG_Static, "Integer &Value:", 1, 1, 0,0, 105,0, "" );
		DlgAddCtrl( viewdlg, DLG_Text, str(global_int(gv)),15, 1,20, 0, 1101,0,"" );
	}
	DlgAddCtrl( viewdlg, DLG_PushButton, "OK", 1, 3, Dlg_StanBtnWidth, 0, 101, 0, "/R=1");
	DlgAddCtrl( viewdlg, DLG_PushButton, "Cancel", Dlg_Posoffset + 12, 3, Dlg_StanBtnWidth, 0, 102, 0, "/R=0");
	DlgAddCtrl( viewdlg, DLG_PushButton, "&Help", Dlg_Posoffset + 42, 3, Dlg_StanBtnWidth, 0, 103, 0, "/R=2");

	return_int = DlgExecute( viewdlg, 1101, gv, LISTGLOB_HELPLINK, "" ,0);

	if ( return_int == 1 ) {
		if ( tp == "String" ) {
			//make_message("WOW");
			set_global_str(gv, DlgGetStr( viewdlg, 1101));
			if ( global_str(gv) == '' ) {
				del_line;
			}
		} else {
			int tval, checkvar;
			if (val(tval, DlgGetStr( viewdlg, 1101)) == 0) {
				set_global_int(gv, tval);
				if ( global_int(gv) == 0 ) {
					del_line;
				}
			} else
				rm('messagebox /M=The value did not change due to an invalid entry!');
		}
	}
	DlgKill(viewdlg);
	struct TRect r;
	GetClientRect (GetDlgItem (dlg, 2100 ), &r);
	RedrawWindow (GetDlgItem (dlg, 2100 ), 0, 0, RDW_INVALIDATE | RDW_UPDATENOW | RDW_ALLCHILDREN);
	SetFocus( GetDlgItem(dlg, 2100));
}

macro Listglob TRANS {
/*******************************************************************************
																MULTI_EDIT MACRO

Name: LISTGLOB

Description:  Builds a list of globals currently in memory.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	str  astr[32], TStr[40] ;
	int  attr, twindow, tr, tbc ;

	tr = refresh;
	refresh = false;
	working;
	twindow = window_id;
	switch_window( window_count );
	create_window;
	build_glob_list();
	call clear_boxs;
	int dlg, sortdlg;
	str gv, tp;
  int bpos, otherpos;
  if ( btnonright ) {
    bpos = 60;
    otherpos = 1;
  } else {
    bpos = 1;
    otherpos = 13;
  }
	DlgCreate(dlg);

  DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_GN_113", bpos + 2, 2, 0,0,2010,0, "" );
  DlgAddCtrl( dlg, Dlg_ListBox, "GV=/W=40TP=/W=12", otherpos, 1, 57, 14, 2100, DLGF_LBIncsearch, "/WIN=" + str(cur_window));
	DlgAddCtrl( dlg, DLG_PushButton, "&View", bpos, Dlg_PosOffset | 3, Dlg_StanBtnWidth, 0, 101, DLGF_DEFBUTTON, "/M=VIEW_GLOBAL");
	DlgAddCtrl( dlg, DLG_PushButton, "Close", Dlg_PosOffset, Dlg_PosOffset | Dlg_Units | 14, Dlg_StanBtnWidth, 0, 103, 0, "/R=0");
  DlgAddCtrl( dlg, DLG_PushButton, "&Sort...",Dlg_PosOffset, Dlg_PosOffset | Dlg_Units | 21, Dlg_StanBtnWidth, 0, 102, 0, "/M=GlobListSort");
  DlgAddCtrl( dlg, DLG_PushButton, "&Help", Dlg_PosOffset, Dlg_PosOffset | 7, Dlg_StanBtnWidth, 0, 104, 0, "/R=2");

	return_int = DlgExecute( dlg, 2100, "Global Variables", LISTGLOB_HELPLINK, "" ,0);

	DlgKill( dlg );

	goto exit;

clear_boxs:
	ret;

exit:
	call clear_boxs;
	refresh = false;
	delete_window;
	switch_win_id( twindow );
	Return_Int = 0;
	refresh = tr;
}

macro Layout trans2 {
/*******************************************************************************
																MULTI_EDIT MACRO

Name: LAYOUT

Description:  The layout dialog box

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	int menu,
			jx  = xpos( '|16', format_line, 1 )
			;

	if(jx > 0)
		--jx;
	int dlg;
again:

	DlgCreate(dlg);

	DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_ED_110", 1, 1, 0,0,2010,0, "" );

	DlgAddCtrl( dlg, DLG_GroupBox, 'Edit Mode',Dlg_PosOffset + 7, 1, 15, 4, 2001, 0, "" );
	DlgAddCtrl( dlg, DLG_RadioButton, "Te&xt", Dlg_PosOffset + 1, Dlg_PosOffset + 1, 0, 0, 1301, 0, "");
	DlgSetInt( dlg, 1301, Doc_Mode == 0);
	DlgAddCtrl( dlg, DLG_RadioButton, "&Document", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1302, 0, "");
	DlgSetInt( dlg, 1302, Doc_Mode != 0);

	DlgAddCtrl( dlg, DLG_GroupBox, 'Indent Style',Dlg_PosOffset + 16, 1, 15, 4, 2002, 0, "" );
	DlgAddCtrl( dlg, DLG_RadioButton, "&Off", Dlg_PosOffset + 1, Dlg_PosOffset + 1, 0, 0, 1303, 0, "");
	DlgSetInt( dlg, 1303, Indent_Style == 0);
	DlgAddCtrl( dlg, DLG_RadioButton, "&Auto", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1304, 0, "");
	DlgSetInt( dlg, 1304, Indent_Style == 1);
	DlgAddCtrl( dlg, DLG_RadioButton, "&Smart", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1305, 0, "");
	DlgSetInt( dlg, 1305, Indent_Style == 2);

  DlgAddCtrl(dlg, Dlg_PushButton, "&Format Line...", Dlg_PosOffset + 17, Dlg_NegOffset | 2, 16, 0, 104, 0, "/R=10");
	DlgAddCtrl(dlg, Dlg_PushButton, "Auto S&etup", Dlg_PosOffset , Dlg_PosOffset + 2, 16, 0, 105, 0, "/R=4");

	DlgAddCtrl( dlg, Dlg_GroupBox, 'Options', 1, Dlg_PosOffset + 2, 61, 4, 2003, 0, "");
	DlgAddCtrl( dlg, DLG_CheckBox, "&Word Wrap", Dlg_PosOffset + 1, Dlg_PosOffset + 1, 0, 0, 1001, 0, "");
	DlgSetInt( dlg, 1001, wrap_stat);
	DlgAddCtrl( dlg, DLG_CheckBox, "Sa&ve Format Line with File", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1002, 0, "");
	DlgSetInt( dlg, 1002, format_stat);
	DlgAddCtrl( dlg, DLG_CheckBox, "D&isplay Tabs", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1003, 0, "");
	DlgSetInt( dlg, 1003, display_tabs);

	DlgAddCtrl( dlg, DLG_Static, "&Tab Spacing:", Dlg_PosOffset + 33, Dlg_NegOffset | 2, 16, 0, 120, 0, "" );
	DlgAddCtrl( dlg, Dlg_Integer, "", Dlg_PosOffset + 13, Dlg_PosOffset, 10, 0, 1201, 0, "" );
	DlgSetInt( dlg, 1201, jx);
	DlgAddCtrl( dlg, DLG_Static, "&Right Margin:", Dlg_NegOffset | 13, Dlg_PosOffset + 1, 16, 0, 121, 0, "" );
	DlgAddCtrl( dlg, Dlg_Integer, "", Dlg_PosOffset + 13, Dlg_PosOffset, 10, 0, 1202, 0, "" );
	DlgSetInt( dlg, 1202, right_margin);

	DlgAddCtrl( dlg, Dlg_GroupBox, "Tab Settings Mode", 1, Dlg_PosOffset + 3, 61, 3, 2004, 0, "");
	DlgAddCtrl( dlg, DLG_RadioButton, "Using Tab and &Margin Settings - Ignoring Format Line", Dlg_PosOffset + 1, Dlg_PosOffset + 1, 0, 0, 1306, 0, "");
	DlgSetInt( dlg, 1306, use_format_line == 0);
	DlgAddCtrl( dlg, DLG_RadioButton, "Using Format &Line - Ignoring Tab and Margin Settings", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1307, 0, "");
	DlgSetInt( dlg, 1307, use_format_line == 1);

	DlgAddCtrl( dlg, DLG_PushButton, "OK", 1, Dlg_PosOffset + 2, Dlg_StanBtnWidth, 0, 101, 0, "/R=1");
	DlgAddCtrl( dlg, DLG_PushButton, "Cancel", Dlg_PosOffset + 12, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 102, 0, "/R=0");
	DlgAddCtrl( dlg, DLG_PushButton, "&Help", Dlg_PosOffset + 39, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 103, 0, "/R=2");

	return_int = DlgExecute( dlg, 101, "Layout", LAYOUT_HELPLINK, "" ,0);
	if ( (return_int == 1) || (return_int == 4) ) {
		doc_mode = DlgGetInt( dlg, 1302 );
		if ( DlgGetInt( dlg, 1303 ))
			indent_style = 0;
		else if (DlgGetInt (dlg, 1304 ))
			indent_style = 1;
		else
			indent_style = 2;
		wrap_stat = DlgGetInt(dlg, 1001);
		format_stat = DlgGetInt(dlg, 1002);
		display_tabs = dlgGetInt(dlg, 1003);
		use_format_line = dlgGetInt(dlg, 1307);
		right_margin = DlgGetInt(dlg, 1202);
		if( !use_format_line )
			rm('SETTABS /RM=' + str(right_margin) + '/TS=' + str(DlgGetInt(dlg, 1201)));
		if(return_int == 4)
      rm('MEWSETUP^EXTSETUP');
	}

	DlgKill(dlg);
  if (return_int == 10) {
    RM("MEWSETUP^EDFORMAT_DLG");
  }
	redraw;

	if ( return_int == 3) {
		beep;
		rm('messagebox /M=This option not yet supported');
		goto again;
	}
}

macro Open_Close_File TRANS2 {
/*******************************************************************************
																MULTI_EDIT MACRO

Name: OPEN_CLOSE_FILE

Description:  Opens or closes a file or device.

Parameters:
							/M= Mode	If 1, create new file, if 2 open existing file, if 0,
									close the file.
							/FN= File name.  Required if M > 0.
							/H=n  Handle of file to close (/M=0);

Returns:
							RETURN_INT = the file handle
							Error_Level > 0 if an error occurred.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	int Open_Mode,Error,Handle;
	str F_Name[80];

	Return_Int = 0;
	Open_Mode = Parse_Int('/M=',MParm_Str);
	F_Name = Parse_Str('/FN=',MParm_Str);
	Handle = 0;
	if(  (Open_Mode == 1)  ) {
/* Create the file */
		Error = S_Create_File(F_Name,Handle);
	} else if(  (Open_Mode == 2)  ) {
		Error = S_Open_File(F_Name,1,Handle);
	} else {
		Error = S_Close_File(Parse_Int('/H=',MParm_Str));
	}

	if(  (Error)  ) {
		Error_Level = 3000 + Error;
	} else {
		Return_Int = Handle;
		Error_Level = 0;
	}

}
