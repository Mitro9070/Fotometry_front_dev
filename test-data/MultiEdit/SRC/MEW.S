macro_file Mew;
/******************************************************************************
														 Multi-Edit Macro File
															 01-May-97  13:25

	Function: Multi-Edit startup/entry macros
	Author  :

	$Header: /MEWIN32/SRC/MEW.S 39    4/09/98 2:19p Johnp $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
#ifdef _Mew32_
	#include Win32.sh
	#include Messages.sh
	#include MewLib32.sh
#else
	#include Windows.sh
	#include MewLib.sh
#endif

#include Mew.sh
#include MeTools.sh
#include DbTools.sh
#include Mew_Dlgs.sh
#include Dialog.sh
#include MewLogo.sh
#include Db.sh
#include stddlgs.sh
#include Menus.sh
#include Fonts.sh
#include Colors.sh
#include CommDlg.sh
#include Exit.sh
#include Window.sh
#include print.sh
#include reswin.sh
#include project.sh
#include weblair.sh
#include MeUtil.sh

#define KEYSCMNDS_HELPLINK "KEY MAPPING"

void ValidateDefaultPaths( )
/******************************************************************************
															 Multi-Edit Macro
															 31-Oct-97  12:54

	Function: Check and create the default directories.
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Path[ 260 ];

	// Check .TMP file path
  Path = Global_Str( "@TMP_FILE_PATH" );
	ValidatePath( Path, ".TMP file", _vp_Create );
	// Check backup file path
	if ( Backups & 2 ) {
  	Path = Global_Str( "!BACKUP_PATH" );
		ValidatePath( Path, "backup", _vp_Create );
	}
	// Check status file path
	Path = Global_Str( "@RESTORE_PATH" );
	ValidatePath( Path, "status file", _vp_Create );

}  // ValidateDefaultPaths

void ProcessMewInit( )
/******************************************************************************
															 Multi-Edit Macro
															 29-Apr-97  15:04

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( !LocateDBPage( _ConfigFile, "INIT.CFG", false ) ) {
		Load_Macro_File(  User_Id + "INIT" );
		if ( Error_Level != 0 ) {
			Error_Level = 0;
			Load_Macro_File( "INIT" );
			RM( "INIT" );
		}
		else {
			Rm( User_Id + "INIT" );
		}
		return ( );
	}

	str GN[ 80 ];
	str GV[ max_Line_Length ];

	int GI;

	Down;
	Goto_Col(1);

	int Loop_Done = false;

	while ( !Loop_Done && !At_Eof && ( Cur_Char != "\f" ) ) {
		if ( Cur_Char == "/" ) {
			Right;
			GN = Get_Word( "=" );
			Right;
			switch ( GN ) {

				case "MEMORY_PERCENTAGE" :
					call Get_Int;
					Memory_Percentage = GI;
					break;

				case "PAGE_STR" :
					Page_Str = Reconvert_String( Get_Word( "" ) );
					break;

				case "TRUNCATE_SPACES" :
					call Get_Int;
					Truncate_Spaces = GI;
					break;

				case "PERSISTENT_BLOCKS" :
					call Get_Int;
					Persistent_Blocks = GI;
					break;

				case "SAVE_RESETS_CHANGED" :
					call Get_Int;
					Save_Resets_Changed = GI;
					break;

				case "TYPING_OVERWRITES_BLOCK" :
					call Get_Int;
					Typing_Overwrites_Block = GI;
					break;

				case "STREAM_BLOCK_MODE" :
					call Get_Int;
					Stream_Block_Mode = GI;
					break;

				case "CTRL_Z" :
					call Get_Int;
					Ctrl_Z = GI;
					break;

				case "EOF_CR" :
					call Get_Int;
					Eof_Cr = GI;
					break;

				case "FILE_LOCKING" :
					call Get_Int;
					File_Locking = GI;
					break;
/*
				case "DISPLAY_TABS" :
					call get_int;
					display_tabs = gi;
					break;
*/
				case "TAB_EXPAND" :
					call Get_Int;
					Tab_Expand = GI;
					break;

				case "WORD_DELIMITS" :
					Word_Delimits = Reconvert_String( Get_Word( "" ) );
					break;

				case "MAX_UNDO" :
					call Get_Int;
					Max_Undo = GI;
					break;

				case "COLUMN_MOVE_STYLE" :
					call Get_Int;
					Column_Move_Style = GI;
					break;

				case "KEYWORD_HIGHLIGHTING" :
					call Get_Int;
					Keyword_Highlighting = GI;
					break;

				case "KEYWORD_CLINE_OVERRIDE" :
					call Get_Int;
					Keyword_CLine_Override = GI;
					break;

				case "CL_FOCUS_RECT" :
					call Get_Int;
					CL_Focus_Rect = GI;
					break;

				case "INSERT_MODE" :
					call Get_Int;
					Insert_Mode = GI;
					break;

				case "BACKUPS" :
					call Get_Int;
					Backups = GI;
					break;

				case "INS_CURSOR" :
					call Get_Int;
					Ins_Cursor = GI;
					break;

				case "OVR_CURSOR" :
					call Get_Int;
					Ovr_Cursor = GI;
					break;

				case "CURSORRESTRICT" :
					call Get_Int;
					SetCursorRestrict( GI );
					break;


				case "GLOBAL_VARIABLES" :
					Loop_Done = true;
					break;
			}
		}
		Down;
		Goto_Col( 1 );
	}

	Loop_Done = false;
	while ( !Loop_Done && !At_Eof && ( Cur_Char != "\f" ) ) {
		if ( Cur_Char == "/" ) {
			Right;
			GN = Get_Word( "=" );
			Right;
			switch ( GN ) {

				case  "GS" :
					GN = Get_Word( "=" );
					Right;
					Set_Global_Str( GN, ReConvert_String( Get_Word( "" ) ) );
					break;

				case  "GI" :
					GN = Get_Word( "=" );
					Right;
					Val( GI, Get_Word( "" ) );
					Set_Global_Int( GN, GI );
					break;
			}
		}
		Down;
		Goto_Col( 1 );
	}
	return ( );


Get_Int:
	Val( GI, Get_Word( " " ) );
	ret;

}  // ProcessMewInit

#DEFINE wflags_mindisable    0x00001000
#DEFINE wflags_modereset     0x00002000

void Load_WCmds ()
{
	str mstr, mcmd, keystr[80], keyname[80], wcmd_idname[32];
	int id,jx, key,k2, twin = window_id, trefresh = refresh, wcmd, type,wmode,wmode_reset;
	int mindisable;
	refresh = false;



//      rm("SETCONFIG /DB=" + wcmdmapname + "/T=WCMDMAP.DB");
	LocateDbPage( WCmdmapName, "WCMDMAP.DB", 0 );
	WCmd_Clear_List( 0 );

	// search_fwd("%@*@*@*@*START@*@*@*@*", 0);
	down;
	goto_col(1);
	while( !at_eof && (cur_char != ""))
	{
		mstr = get_line;

		if( copy(mstr, 1, 4) != "@þ=")
		{
			var_parse_str("CMD=", mstr, mcmd );
			var_parse_int("WCMD=", mstr, wcmd );
			var_parse_int("TYPE=", mstr, type );
			var_parse_int("XMIN=", mstr, mindisable);
			var_parse_int("MD=", mstr, wmode);
			var_parse_int("MR=", mstr, wmode_reset);
			var_parse_str("WCMDID=", mstr, wcmd_idname );


			var_parse_str("KEY=", mstr, keystr );
			key = make_word( parse_int("/K1=", keystr), parse_int("/K2=", keystr));

			var_parse_str("KEY2=", mstr, keystr );
			k2 = make_word( parse_int("/K1=", keystr), parse_int("/K2=", keystr));

			switch( type )
			{
				case 2 :
					type = 0;
	  mcmd = "CmdExec /P=" + double_slashes(mcmd) + parse_str("PROG=", mstr );
		      ;
							// let it fall through here

				case 0 :
				case 1 :
					type = 0;
					break;

	case 3 :
	  mcmd = "MEWHELP /H=" + mcmd;
	  type = 0;
	  break;

	case 4 :
	  mcmd = "LDFILES /CW=1/FN=" + mcmd;
	  type = 0;
	  break;

				case 5 :
					type = 1;
					var_parse_int("CMD=", mstr, jx );
					if( jx != 0 )
					{
						mcmd = char( jx );
					}
					break;

				case 6 :
					type = 3;
					var_parse_int("CMD=", mstr, jx );
					if( jx != 0 )
					{
						mcmd = char( jx );
	    set_global_int(_MODE_SHIFT_GLOBAL + str(jx), key );
					}
					else
				  {
						mcmd = '|0';
					}
					break;
			}

			if(wcmd != 0)
			{
				if(wmode_reset)
				{
					type |= wflags_modereset;
				}
				if ( mindisable )
				{
					type |= wflags_mindisable;
				}
				type |= (wmode << 16);

				var_remove_str( "CMD=", mstr  );
				Wcmd_Add( 0, wcmd, type, key, k2, mcmd, mstr  );

					// Handle wcmd identifier globals
				if(svl(wcmd_idname))
				{
					Set_Global_Int( wcmd_idname, wcmd );
				}
			}

		}
		down;
	}
	switch_win_id( twin );
	Rm( "BRIEF^BriefInit /D=1" );
  if(WcmdmapInit != "")
  {
    rm(WcmdmapInit);
  }
	refresh = trefresh;
}

void RebuildWcmds()
{
	Load_Wcmds ();
	LoadMenus (DefaultMenu);
	rm('Tbmgr^build_toolboxes');
	NeedLoadWcmds = FALSE;

  SetToolbarUpdate( TRUE );
}

/* GetAvailableWcmd

	Gets a temporary wcmd.

	is passed an existing wcmd (supposedly parsed from a global variable string
	(a container you could say)
	if the existing wcmd is non-zero, then use it, otherwise find a new one.

*/
int GetAvailableWcmd(int wcmdToUse, int startNum)
// int wcmdToUse    desired wcmd to use (previous value)
// int startNum     where to start looking in wcmdmap (for a series of cmds)
{
	str t[1];
	int k, s;

	int i = wcmdtouse;

	if ( !wcmdToUse )
	{
		if ( startNum == 0 )
		{
			s = 9999;
		}
		else
		{
			s = startNum-1;
		}
		for ( i = s; i > 0; i-- )
		{
			if(!global_int("~WCMD-" + str(i)))
			{
				if ( !Wcmd_Find(0,i,k,k,k,t,t) )
				{
					wcmdToUse = i;
					break;
				}
			}
		}
	}
	wcmdtouse = i;
	set_global_int("~WCMD-" + str(i), i );
	return (wcmdToUse);
}


/*
	ReleaseWcmd

		Removes a temporary wcmd from the list

*/
void ReleaseWcmd( int wcmd )
{
	set_global_int("~WCMD-" + str(wcmd), 0 );
	wcmd_del(0, wcmd );
}

void ProcessMsgQueue( int mcount )
/******************************************************************************
															 Multi-Edit Macro
															 29-Apr-97  15:07

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	struct TMsg tm;

	while ( mcount-- > 0 ) {
		if ( PeekMessage( &tm, 0, 0, 0, pm_Remove ) ) {
			TranslateMessage( &tm );
			DispatchMessage( &tm );
		}
		else {
			mcount = 0;
		}
	}
	return ( );

}  // ProcessMsgQueue

void RegisterDllList( )
{

	int tr = refresh,
			tw = window_id;

	refresh = false;

	str tstr;
	int r;

  if(LocateDbPage( _ConfigFile, "RESOURCES.DB", false ) )
	{
		down;
		goto_col(1);
		while(!at_eof && (cur_char != "\f"))
		{
			tstr = parse_str("DLL=", get_line);
			if( svl(tstr) != 0)
			{
				r = MEW_RegisterDLL( tstr );
				if(r)
				{
					RegisterMEWResource( r );
				}
			}
			down;
		}
	}
	switch_win_id( tw );
	refresh = tr;
}  // RegisterDllList

void EditDLLRegistry()
{
  DB(  _ConfigFile,
				 "RESOURCES.DB",
	 _Headers,
				 "RESOURCES.HDR",
				 "DLL Resource Registry",
				 "",
				 "",
				 0,
				 "/BMP=/NDF=1/NDH=1/MOVE=1/NOALPHA=1"
				 );
	if( Global_Int( '@DB_FILE_CHANGED' ) )
	{
		RegisterDLLList();
	}
}

int QueryPackage( str PackageName )
/******************************************************************************
															 Multi-Edit Macro
															 05-May-95  13:27

	Function: Check to see if an addon package is installed and enabled
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

						 Copyright (C) 1995-97 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int OrgWin = Window_Id;
	int TRefresh = Refresh;
	int FirstRec = 0;
	int NumRec;
	int CfgWin;
	int Result = False;

	str Line;

	Refresh = False;
  DbGetPage( _ConfigFile, "PACKAGES.DB", FirstRec, NumRec );
	if ( NumRec ) {
		CfgWin = Cur_Window;
		while ( NumRec-- ) {
			Line = Get_Line_From_Win( FirstRec++, CfgWin );
			if ( Caps( Parse_Str( "\x7F" + "PKG=", Line ) ) == Caps( PackageName ) ) {
				Result = Parse_Int( "\x7F" + "EN=", Line );
				break;
			}
		}
	}
	Switch_Win_Id( OrgWin );
	Refresh = TRefresh;
	return ( Result );

}  // QueryPackage

void ProcessPkgInit( int RegisterDlls )
/******************************************************************************
															 Multi-Edit Macro
															 29-Apr-97  15:09

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int OrgWin = Window_Id;
	int TRefresh = Refresh;
	int FirstRec = 0;
	int NumRec;
	int CfgWin;
	int Jx;
	int R;

  str Line[MAX_LINE_LENGTH];
  str TStr[1024];
  str InitMac[1024];

	Refresh = False;
  DbGetPage( _ConfigFile, "PACKAGES.DB", FirstRec, NumRec );
	if ( NumRec ) {
		CfgWin = Cur_Window;
		while ( NumRec-- ) {
			Line = Get_Line_From_Win( FirstRec++, CfgWin );
			if ( Parse_Int( "\x7F" + "EN=", Line ) == 0 ) {
				continue;
			}
			if ( RegisterDlls ) {
				TStr = Parse_Str( "\x7F" + "DLL=", Line );
				if ( Svl( TStr ) != 0 ) {
					TStr = TranslateCmdLine( TStr, "" );
					while ( Svl( TStr ) != 0 ) {
						Jx = XPos( ";", TStr, 1 );
						if ( Jx == 0 ) {
							Jx = Svl( TStr ) + 1;
						}
						if ( Jx > 1 ) {
							R = MEW_RegisterDLL( Copy( TStr, 1, Jx - 1 ) );
							if ( R ) {
								RegisterMEWResource( R );
							}
						}
						TStr = Str_Del( TStr, 1, Jx );
					}
				}
			}
			InitMac = Parse_Str( "\x7F" + "INIT=", Line );
			if ( Svl( InitMac ) != 0 ) {
				InitMac = TranslateCmdLine( InitMac, "" );
				while ( Svl( InitMac ) != 0 ) {
					Jx = XPos( ";", InitMac, 1 );
					if ( Jx == 0 ) {
						Jx = Svl( InitMac ) + 1;
					}
					if ( Jx > 1 ) {
						Rm( Copy( InitMac, 1, Jx - 1 ) );
					}
					InitMac = Str_Del( InitMac, 1, Jx );
				}
			}
		}
	}
	Switch_Win_Id( OrgWin );
	Refresh = TRefresh;

}  // ProcessPkgInit

void RunPkgPostMac( )
/******************************************************************************
															 Multi-Edit Macro
															 29-Apr-97  15:09

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int OrgWin = Window_Id;
	int TRefresh = Refresh;
	int FirstRec = 0;
	int NumRec;
	int CfgWin;
	int Jx;

  str Line[ MAX_LINE_LENGTH ];
  str PostMac[ 1024 ];

	Refresh = False;
  DbGetPage( _ConfigFile, "PACKAGES.DB", FirstRec, NumRec );
	if ( NumRec ) {
		CfgWin = Cur_Window;
		while ( NumRec-- ) {
			Line = Get_Line_From_Win( FirstRec++, CfgWin );
			if ( Parse_Int( "\x7F" + "EN=", Line ) == 0 ) {
				continue;
			}
			PostMac = Parse_Str( "\x7F" + "POST=", Line );
			if ( Svl( PostMac ) != 0 ) {
				PostMac = TranslateCmdLine( PostMac, "" );
				while ( Svl( PostMac ) != 0 ) {
					Jx = XPos( ";", PostMac, 1 );
					if ( Jx == 0 ) {
						Jx = Svl( PostMac ) + 1;
					}
					if ( Jx > 1 ) {
						Rm( Copy( PostMac, 1, Jx - 1 ) );
					}
					PostMac = Str_Del( PostMac, 1, Jx );
				}
			}
		}
	}
	Switch_Win_Id( OrgWin );
	Refresh = TRefresh;

}  // RunPkgPostMac

void CommandMacro (str r_str   = parse_str ('/GLO=',MParm_Str),
									 int bCreate = parse_int ('/CREATE=',MParm_Str),
									 int bAfter  = parse_int ('/P=', MParm_Str)) Trans2
{
	str record[1024], kstr;
	int wCmd, useWcmd;
	int tRegExp = reg_exp_stat;
	int tInsert = Insert_Mode;
	int tWin    = cur_window;
	int sortwin;
	int numSort = 0;
  int kMode;
  int rec_num;

	reg_exp_stat = TRUE;
	Insert_Mode  = TRUE;
	Mark_pos;

	if ( bAfter )
	{
		record = get_line;

    // Let's check for dulicate's
    kmode = Parse_Int ( "MD=", global_str (r_str));

    kstr  = Parse_Str ( "KEY=", global_str (r_str));
    rec_num = 0;
		if ( kstr != '' )
		{
      while (CheckDupFields ("WCMDMAP.DB", record, rec_num, kstr, "KEY=", "KEY2="))
			{
	// make sure mode is the same
	if ( kmode == Parse_Int( "MD=", get_line )) {
	  MsgDlg( "Primary Key: " + parse_str ("/KL=", kstr) +
		"\\nAlready assigned to: " + Parse_Str("NAME=", get_line),
		"Warning",
		"",
		1);
	  break;
	}
	rec_num = c_line;
			}
		}
		kstr =  parse_str ("KEY2=", global_str (r_str));
    rec_num = 0;
		if ( kstr != '' )
		{
      while (CheckDupFields ("WCMDMAP.DB", record, rec_num, kstr, "KEY=", "KEY2="))
			{
	if ( kmode == Parse_Int( "MD=", get_line )) {
	  MsgDlg( "Secondary Key: " + parse_str ("/KL=", kstr) +
		"\\nAlready assigned to: " + Parse_Str("NAME=", get_line),
		"Warning",
		"",
		1);
	  break;
	}
	rec_num = c_line;
			}
		}

		if ( parse_str("WCMD=", global_str( r_str )) == "" )
		{
			create_window;
			sortWin = cur_window;

			switch_window (tWin);
			tof;
			if (  search_fwd('%|12WCMDMAP.DB||$',0)  ) {  // find start of header
				down;
				while( !at_eof && (cur_char != ""))
				{
					record = get_line;
					wcmd   = parse_int ('WCMD=', record);
					down;
					if ( wcmd >= 10000 ) // if greater than reserved numbers
					{
						put_line_to_win (str (wcmd), numsort+1, sortwin, 0);
						++numSort;
					}
				}
			}
			useWcmd = 10000;
			if ( numSort )
			{
				switch_window (sortWin);
				qsort_lines (1, numSort, 1, 1, 5, 0);
				tof;
				useWcmd = 10000;
				while ( !at_eof )
				{
					val (wcmd, get_line);
					if ( wcmd > useWcmd )
					{
						break;
					}
					else
						useWcmd = wcmd + 1;
					down;
				}
				delete_window;
			}
	setwcmd:
			switch_window (tWin);

			record = global_str (r_str);
			record = record + 'WCMD=' + str(useWcmd);
			set_global_str (r_str, record);
		}
	}
	else
	{
		if ( parse_int("/COPY=", mparm_str) )
		{
			record = global_str (r_str);
			var_remove_str( 'WCMD=', record );
			set_global_str (r_str, record);
		}
	}
	goto_mark;
	Insert_Mode  = tInsert;
	reg_exp_stat = tRegExp;
}

void CommandMapEdit () Trans2
{
  Db( WcmdMapName,
      "WCMDMAP.DB",
      _Headers,
      "WCMDMAP.HDR",
      "Command Mapping",
      "",
      WCMDGloName,
      Parse_Int ("/LO=", mparm_str),
      mparm_str + "/H=" + KEYSCMNDS_HELPLINK
      + "/NCP=1/BMP=BT_SETUP_106/NDF=1/NDH=1/MOVE=1/NOALPHA=1/MACRO=CommandMacro"
      );
  // Clear globals
  Set_Global_Str( "!ProgParms", "" );
  if ( Global_Int( "@Db_File_Changed" ) ) {
    if ( Parse_Int( "/LO=", MParm_Str ) ) {
      NeedLoadWcmds = true;
		}
    else {
      RebuildWCmds( );
		}
	}
}  // CommandMapEdit


/*********************************************************************
 *
 *      NAME: NOT_YET_SUPP
 *
 *      DESC: This macro was written for use in the Beta release of MEW. It's
 *                              only purpose is to inform the user of features that are not
 *                              available to the product just yet.
 ********************************************************************/
void Not_Yet_Supp ()
{
  MsgDlg ("This feature is not completed yet", "NOTE", "", 0);
}



str FileDateTimeStr( int ftime )
{
	int  j1, j2, j3, jx ;
	str sTime[2],tstr;

	jx = ftime & $FFFF;
	j1 = jx >> 11;
	j2 = (jx >> 5) & $3F;
// this code supports all time formats
	tstr = Make_Time_Str( j1, j2, 0 );
	j3 = 6;
	GetProfileString("intl","sTime", ":",sTime,2);
	if (xpos(sTime,tstr,1) == 2) {
		j3 = 5;
	}
	tstr = Str_Del(tstr,j3,3);

	jx = ftime >> 16;
	j1 = (jx >> 9) + 1980;
	j2 = (jx >> 5) & $0F;
	j3 = (jx & 31);
	tstr = Make_Date_Str( j1, j2, j3 ) + ' ' + tstr;

	return(tstr);
}

void MewActivate( )
{
	int tr = refresh;
  int tw = window_id;
  int ttw;
	int jx;
	int c1,r1;
	int dlg;
	str tstr;
  str tn;
  int res, yesall = 0;
  int AutoReload = ((ActivateFlags & _ReloadOnActivate) != 0);
	int cfa;
  int find_handle;

  struct WIN32_FIND_DATA        new_fd;
  struct DOS_FIND_DATA          old_fd;

	Refresh = false;

	for ( Jx = 1; Jx <= Window_Count; Jx++ ) {
		Working;
		Switch_Window( Jx );
		if(((window_attr & 0x80) == 0) && (cur_file_time != 0) && (caps(file_name) != "?NO-FILE?"))
		{
      GetRealFileName( tn );
      find_handle = FindFirstFile(tn, &new_fd, &old_fd );
			if(find_handle == 0)
			{
				DlgCreate(dlg);
	DlgAddCtrl( dlg, DLG_Icon, str(IDI_EXCLAMATION), 1, 1, 0, 0, 1101, 0, "");
				DlgAddCtrl (dlg, DLG_Static,
					"This file has been deleted by another program!"
					,8, 2, 45, 1, 1100,  0, "");

				DlgAddCtrl (dlg, DLG_Static,
					DlgFitFileName(file_name, 44),
					3, DLG_PosOffset | 2, 45, 1, 1101,  0, "");


				if(eof_in_mem)
				{
					tstr = "The entire file is in memory and it may be saved without loss of data.";
				}
				else
				{
					tstr =  "The entire file is NOT in memory!! " +
					"In order for you to save this file without loss of data " +
					"you need to attempt to recover the deleted file before exiting Multi-Edit!"
					;
				}
					DlgAddCtrl (dlg, DLG_Static, tstr,
						3, DLG_PosOffset | 2, 51, 3, 1102,  0, "");

				DlgAddCtrl (dlg, DLG_PushButton,
					"OK",
					13, Dlg_PosOffset | 3, DLG_StanBtnWidth, 0, 100, DLGF_DefButton, "/R=1");

				DlgAddCtrl (dlg, DLG_PushButton,
					"&Close file",
					DLG_PosOffset | (DLG_Stanbtnwidth + 2), Dlg_PosOffset, 16, 0, 101, 0, "/R=10");

				res = DlgExecute (dlg, 100, "Warning!", "", "", 0);
				DlgKill( dlg );

				if(res == 10)
				{
					--jx;
	  ttw = window_id;
					RM("DelWin");
	 // RM("FINDWIN /BM=1");
	  if(ttw == tw)
	  {
	    tw = window_id;
	  }
					refresh = false;
				}

			}
			else
			{
				FindClose( find_handle );
        cfa = ((orig_file_attr) & 0x07) | (file_locking != 0);
				if(((old_fd.time != cur_file_time) && (ActivateFlags & _ChangedOnTime))
         || (((old_fd.attr & 0x07) != cfa)  && (ActivateFlags & _ChangedOnAttr)))
				{

	  if(!(yesall || AutoReload) || File_Changed)
					{
						tstr =  "This file has been modified by another program!";
						if(file_changed)
						{
							tstr += " This file has also been changed in Multi-Edit, and the changes have not been saved!";
						}

						DlgCreate(dlg);
	    DlgAddCtrl( dlg, DLG_Icon, "IC_STOP", 1, 1, 0, 0, 1601, 0, "");
						DlgAddCtrl (dlg, DLG_Static,
							tstr
							,8, 1, 45, 3, 1100,  0, "");



						DlgAddCtrl (dlg, DLG_Static,
							DlgFitFileName(file_name, 44),
							3, DLG_PosOffset | 3, 45, 1, 1101,  0, "");


						DlgAddCtrl (dlg, Dlg_Static, "Original:"
							, 3, DLG_PosOffset | 2,
							0,0, 1150, 0, "" );

						DlgGetCR( dlg, 1150, c1, r1 );

						DlgAddCtrl( dlg, Dlg_BlackFrame, "", DLG_PosOffset, DLG_PosOffset | 1,
						22, 3, 1151, 0, "" );

						tstr = FileDateTimeStr( cur_file_time ) + "\n\r" +
							Str( cur_file_size ) + " bytes";
						if(cur_file_attr & 1)
							tstr += "\r\nRead-Only";
						if(cur_file_attr & 0x20)
							tstr += "\r\nArchive";
	    if((cfa & 1) && (file_locking))
						{
							tstr += "\r\nLocked";
						}

						DlgAddCtrl (dlg, Dlg_Static,
							tstr
							, DLG_PosOffset | 1, DLG_PosOffset,
							20,3, 1152, 0, "" );

						DlgAddCtrl (dlg, Dlg_Static, "New:"
							, 28, r1,
							0,0, 1160, 0, "" );
						DlgAddCtrl( dlg, Dlg_BlackFrame, "", DLG_PosOffset, DLG_PosOffset | 1,
						22, 3, 1161, 0, "" );

						tstr = FileDateTimeStr( old_fd.time ) + "\n\r" +
							Str( old_fd.size ) + " bytes";
						if(old_fd.attr & 1)
							tstr += "\r\nRead-Only";
						if(old_fd.attr & 0x20)
							tstr += "\r\nArchive";
						if((old_fd.attr & 1) && (file_locking))
						{
							tstr += "\r\nLocked";
						}

						DlgAddCtrl (dlg, Dlg_Static,
							tstr
							, DLG_PosOffset + 1, DLG_PosOffset,
							20,3, 1162, 0, "" );


							/*
						DlgAddCtrl (dlg, Dlg_Static, "New:"
							, 1, DLG_PosOffset | 1,
							0,0, 1160, 0, "" );

						DlgAddCtrl (dlg, Dlg_Static,
							FileDateTimeStr( last_file_time ), 12, DLG_PosOffset,
							0,0, 1161, 0, "" );
							 */


	    DlgAddCtrl( dlg, DLG_Icon, str(IDI_QUESTION), 1, DLG_PosOffset | 4, 0, 0, 1602, 0, "");
						DlgAddCtrl (dlg, DLG_Static,
							"Do you wish to load the modified file?",
							10, DLG_PosOffset | DLG_Units | DLG_Units_QLine, 45, 0, 1102,  0, "");

							/*
						DlgAddCtrl (mdlg, DLG_CheckBox,
							"Don't show this warning anymore",
							8, Dlg_PosOffset + 2, 0, 0, 1200, 0, "")
							 */
						DlgAddCtrl (dlg, DLG_PushButton,
							"&Yes",
							9, Dlg_PosOffset | 1, DLG_StanBtnWidth, 0, 100, DLGF_DefButton, "/R=1");
						DlgAddCtrl (dlg, DLG_PushButton,
							"Yes to &All",
							DLG_PosOffset | (DLG_StanBtnWidth + 2), Dlg_PosOffset, 14, 0, 101, 0, "/R=11");
						DlgAddCtrl (dlg, DLG_PushButton,
							"&No",
							DLG_PosOffset | 16, DLG_PosOffset, DLG_StanBtnWidth, 0, 102, 0, "/R=0");
						res = DlgExecute (dlg, 100, "Warning!", "", "", 0);
						DlgKill( dlg );
						if(res == 11)
						{
							yesall = 1;
						}
					}
	  else
	  {
	    res = AutoReload;
	  }
					if((res == 1) || (yesall))
					{
						res = 0;
	    tstr = file_name;
	    int tl = GetFileSaveLock();
	    BufferLoadFile( tn, 0, TRUE );
	    file_name = tstr;
	    file_changed = false;
	    SetFileSaveLock(tl);

	    redraw;
						if(error_level)
						{
							rm("MEERROR");
						}
					}
					else
					{
						cur_file_time = old_fd.time;
						orig_file_attr = old_fd.attr & ((file_locking == 0) | $FFFE );
					}
				}
			}
		}
	}

  switch_win_id(tw);
	refresh = tr;

}  // MewActivate


void MewDeactivate()
{
	if ( ActivateFlags & _SaveOnDeactivate ) {
		RM("AutoSave /NF=1");
	}
}  // MewDeactivate



void MewSetTabOptions()
{
  struct TabDraw_Struct ts;

  str tstr,tstr2;

  if( g_TabBarSettings == "")           // Convert to new options (if using old)
  {
    if(g_TabColor == 0)
      g_TabColor = -1;

    g_TabBarSettings = "/EN=" + str(g_TabEnable) + "/OP=" + str(g_TabOptions) +
              "/BK=" + str( g_TabColor ) + "/FG=-1/SBK=-1/SFG=-1/FE=1/F=" + double_slashes( g_TabFont);

    g_TabEnable = 0;
    g_TabOptions = 0;
    g_TabFont = "";
    g_TabColor = 0;
  }

  tstr = g_TabBarSettings;

  int topt = parse_int( "/OP=", tstr);


  ts.textfont = 0;
  ts.select_textfont = 0;
  ts.flags = 0;
  if(topt & METWX_NOBITMAPS)
      ts.flags |= 8;
  ts.select_flags = 0;

  tstr2 = parse_str("/F=", g_TabBarSettings );
  if(tstr2 != "")
    ts.textfont = CreateFont( parse_int("/SIZETAB=", tstr2), 0, 0, 0,
                            parse_int("/WTTAB=", tstr2), 0, 0, 0, ANSI_CHARSET,
                            0, 0, 0, 0x20, parse_str("/NAMETAB=", tstr2) );

  ts.bkcolor = parse_int("/BK=", tstr );
  ts.textcolor = parse_int("/FG=", tstr );
  ts.select_bkcolor = parse_int("/SBK=", tstr );
  ts.select_textcolor = parse_int("/SFG=", tstr );



  SetTabDrawStruct( &ts );

  TabWindow_Set (parse_int("/EN=", tstr), parse_int("/OP=", tstr));

}


void Mew_Begin( )
{
	int Jx;
  int Lock;

	WCmdMapName = "WCMDMAP";

	RegisterMEWResource( GetModuleHandle("MEWLIB32") );
  int r = MEW_RegisterDLL( "MEWBMP32" );
	if ( r ) {
		RegisterMEWResource( r );
	}

  r = MEW_RegisterDLL( "USRBMP32" );
	if ( r ) {
		RegisterMEWResource( r );
	}

//  r = MEW_RegisterDLL( "WLBMP" );
//  if ( r ) {
//    RegisterMEWResource( r );
//  }

	RegisterDLLList( );

	Error_Level = 0;

	ProcessMewInit( );
  SendMessage( Frame_Handle, wm_StatPref, MsgOnLeft, 0 );

  MewSetTabOptions();

  // Set Ansi Font
  if ( Parse_Str( "/NAMEANSI=", DefaultFont ) != "" ) {
    Set_Window_Font( 0,  parse_str("/NAMEANSI=", DefaultFont),
			 parse_int("/SIZEANSI=", DefaultFont),
			 parse_int("/SETANSI=",  DefaultFont));
  }

  // Set Oem Font
  if ( parse_str( "/NAMEOEM=", DefaultFont) != "" ) {
    Set_Window_Font( -1, parse_str ("/NAMEOEM=", DefaultFont),
			 parse_int ("/SIZEOEM=", DefaultFont),
			 parse_int ("/SETOEM=" , DefaultFont));
  }

  // Set the Dialog Font
  if ( parse_str( "/NAMEDLG=", DefaultFont) != "" ) {
    SetDialogFont ( parse_str ("/NAMEDLG=", DefaultFont),
		    parse_int ("/SIZEDLG=", DefaultFont),
		    parse_int ("/WTDLG=",   DefaultFont),
		    0);
  }

  SetTemplateAttrs( 0, DefaultColor );

	SetPrintCfg( );

	ValidateDefaultPaths( );
	Rm("MEWSYS^PARMS1");

  LocateDBPage( _ConfigFile, "", 0 );
	Load_WCmds( );
	LoadMenus( DefaultMenu );

	RM( "MewProcStart" );
	MewLogo( 3 );

	CreateNoFileWin( );

	Jx = Window_Id;


  Wl_Init();                            // Init WebLair

  ProcessPkgInit( True );
	Rm("MEWSYS^PARMLOAD");
	RunPkgPostMac( );
  if ( !GetResHWnd( ) ) {
    RwRestore( );
  }
	if ( !RestoreResult ) {
//    SendMessage( Frame_Handle, wm_SetRedraw, 0, 0 );
    Lock = LockWindowUpdate( Frame_Handle );
    RM( 'TBMgr^Build_Toolboxes' );  // forced build accordingly to db file
    RM( 'WOrganize /M=0');
    Switch_Win_Id( Jx );
    if ( Global_Int( "@Maximize_Windows" ) ) {
      if ( !NoFile_Hidden || ( File_Name != "?No-File?" ) ) {
        Make_Window_Visible( sw_Maximize );
      }
    }
//    SendMessage( Frame_Handle, wm_SetRedraw, 1, 0 );
//    RedrawWindow( Frame_Handle, 0, 0, rdw_Invalidate | rdw_AllChildren |
//        rdw_UpdateNow );
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
	}

  // Enable window resize on client size change
  g_CWResize = true;

	if ( ( Global_Str( "!session_name" ) != "" ) && ( RestoreResult ) ) {
		Make_Message( "Session \"" + global_str("!session_name") + "\" restored.");
	}

  if(window_handle)
    setfocus( window_handle );
  if ( g_Config_Version < _ConfigVer ) {
    RM( "CmdUpd^UpdateMaps" );
  }


}  // Mew_Begin