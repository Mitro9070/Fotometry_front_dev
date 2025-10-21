// $Header: /MeWin32/Src/window.s 40    4/09/98 4:08p Dan $

macro_file Window;

#ifdef _Mew32_
	#include Win32.sh
	#include Messages.sh
	#include MewLib32.sh
#else
	#include Windows.sh
	#include MewLib.sh
#endif

#include Window.sh
#include MeTools.sh
#include Mew_Dlgs.sh
#include MewList2.sh
#include Dialog.sh
#include Mewhelp.sh
#include Mew.sh
#include Menus.sh
#include CommDlg.sh
#include StdDlgs.sh
#include Print.sh
#include Hex.sh
#include Fc.sh

#ifdef _Debug_
	#include MsgLog.sh
  #include SPrintF.sh
#endif

//#define SPLIT_MODE          Global_Int( 'SPLIT_EDGE_MODE' )
#define AUTO_ARRANGE_ICONS  g_AutoArrangeIcons

#define SAVEFILE_HELPLINK   "SAVE"
#define LINKWIN_HELPLINK    "LINK"
#define WINLIST_HELPLINK    "LIST"
#define WINCOPY_HELPLINK    "WINDOW COPY"
#define WINMOVE_HELPLINK    "WINDOW MOVE"

/*******************************************************************************
												MULTI-EDIT MACRO FILE

NAME: WINDOW

This file contains all of the window oriented macros.

WINMENU				- The general purpose window list (menu) routine
SELECT_WINDOW _ Takes the current window and makes it non hidden/minimized
FINDWIN				- If the current window is hidden, finds one that isn't
NEXTWIN				- Switches to the next non hidden window.
LASTWIN				- Switches to the preceding non hidden window.
ADJACENT_WIN	- Switches to an adjacent window
SCREEN_SHARE	- Routine used by ADJACENT_WIN.
SWITWIN				- The SWITCH WINDOW menu.  Uses WINMENU.
COPYBL				- Interwindow copy menu.  Uses WINMENU.
MOVEBL				- Interwindow move menu.  Uses WINMENU.
LINKWIN				- Link window menu.  Uses WINMENU.
DELWIN				- Delete window with verify.
MAKEWIN				- Creates a new window.
ZOOM					- ZOOMs a window.
SPLITWIN			- Creates a new window and splits it vertically  or horizontally
WORGANIZE			- Organizes windows by tiling, cascading or icons.
WIN_OP				- Performs various window operations.

										Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

#DEFINE _WL_SELECT_BUTTON     1
#DEFINE _WL_CANCEL_BUTTON     2
#DEFINE _WL_CLOSEFILE_BUTTON  1003
#DEFINE _WL_HIDE_BUTTON       1004
#DEFINE _WL_UNHIDE_BUTTON     1005
#DEFINE _WL_SAVE_BUTTON       1006
#DEFINE _WL_MINIMIZE_BUTTON   1009
#DEFINE _WL_RESTORE_BUTTON    1011
#DEFINE _WL_FP_BUTTON         1013
#DEFINE _WL_PT_BUTTON         1014
#define _wl_Sort_Button				1015
#DEFINE _WL_HELP_BUTTON       1100


#define WINMENU_MAX_W         750

global {
	str g_WinMenuBufId			"!WinMenuBufId";
}

#define id_ws_OffRB     	1000
#define id_ws_FileRB			1001
#define id_ws_PathRB			1002
#define id_ws_ExtRB 			1003

#define id_ws_DefaultCB		1100

int NoWinResize( ) trans2
/******************************************************************************
                               Multi-Edit Macro
                               26-Feb-98  15:35

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  return ( g_SWinMode );

}  // NoWinResize

int _WinSortDlg( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 31-Jul-97  15:06

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result;
	int Dlg;
	int CtrlId = 100;
	int RButton = g_WinSort;

	str Title = "Windows Sort";

	DlgCreate( Dlg );
	DlgAddCtrl( Dlg, dlg_GroupBox, "Sort",
			1, 1,
			34, 5,
			++CtrlId, 0, "" );

	DlgAddCtrl( Dlg, dlg_RadioButton, "&No sort",
			dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
			id_ws_OffRB, 0, "" );
	DlgSetInt( Dlg, id_ws_OffRB, RButton == _ws_Off );

	DlgAddCtrl( Dlg, dlg_RadioButton, "&Filename",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_ws_FileRB, 0, "" );
	DlgSetInt( Dlg, id_ws_FileRB, RButton == _ws_File );

	DlgAddCtrl( Dlg, dlg_RadioButton, "&Path",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_ws_PathRB, 0, "" );
	DlgSetInt( Dlg, id_ws_PathRB, RButton == _ws_Path );

	DlgAddCtrl( Dlg, dlg_RadioButton, "&Extension",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_ws_ExtRB, 0, "" );
	DlgSetInt( Dlg, id_ws_ExtRB, RButton == _ws_Ext );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Default",
			dlg_NegOffset + 1, dlg_PosOffset | dlg_Units_5QLines,
			0, 0,
			id_ws_DefaultCB, 0, "" );
	DlgSetInt( Dlg, id_ws_DefaultCB, true );

  DlgAddCtrl( Dlg, dlg_PushButton, "OK",
      1, dlg_PosOffset | dlg_Units_5QLines,
			dlg_StanBtnWidth, 0,
      id_std_Ok, dlgf_DefButton, "" );

  DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
      dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
			dlg_StanBtnWidth, 0,
      id_std_Cancel, 0, "" );

  DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
      dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
			dlg_StanBtnWidth, 0,
      id_std_Help, 0, "" );

  Result = DlgExecute( Dlg, id_std_Ok, Title, "", "", 0 );
	if ( Result == id_std_Ok ) {
		if ( DlgGetInt( Dlg, id_ws_OffRB ) ) {
			Result = _ws_Off;
		}
		else if ( DlgGetInt( Dlg, id_ws_FileRB ) ) {
			Result = _ws_File;
		}
		else if ( DlgGetInt( Dlg, id_ws_PathRB ) )  {
			Result = _ws_Path;
		}
		else if ( DlgGetInt( Dlg, id_ws_ExtRB ) ) {
			Result = _ws_Ext;
		}
		else {
			Result = _ws_Off;
		}
		if ( DlgGetInt( Dlg, id_ws_DefaultCB ) ) {
			g_WinSort = Result;
		}
	}
	else {
		Result = _ws_Off;
	}
	DlgKill( Dlg );
	return ( Result );

}  // _WinSortDlg

// Return_int will be -2 if a new file was loaded
void WinMenu( int WParent = Parse_Int( "/PAR=", MParm_Str ) ) {

	int main_dlg, list_hwnd,
			list_win_num, list_win_id, record_count,
			line_height, font_height, font_width, dfont,
			jx,jy,jz,
      xstyle,
      button_height,
      button_space,
      th, ell, half_line,
      Temp_Window,
      Num_Hidden            = 0,
      Num_Minimized         = 0,
      Field_Count           = 0,
      Result_Int            = 0,
      tr                    = refresh,
      Start_Win_Id          = window_id,
      Active_Win_Id         = window_id,
      Active_Win_Num        = cur_window,
      Active_Win_Line       = 1,
      Call_Fp               = 0,
      ActiveBufId           = Buffer_Id,
      Letter_First          = ( Global_Int( "@Window_List_Mode@" ) != 0 ),
      Hide_Enable           = Parse_Int( "/HE=", MParm_Str ),
      Display_Current       = Parse_Int( "/DC=", MParm_Str ),
      Display_Blocked_Only  = Parse_Int( "/DB=", MParm_Str ),
      Show_System_Windows   = Parse_Int( "/SYSTEM=", MParm_Str ),
      ShowNoLink            = Parse_Int( "/NL=", MParm_Str ),
      NoResize              = Parse_Int( "/NR=", MParm_Str ),
      NoHide                = Parse_Int( "/NH=", MParm_Str ),
			Switch_mode 					= Parse_Int( "/SW=", Mparm_Str );


	str Attr_Str[ 80 ],
			Temp_Str,
			vis_str[2048]   = "",
      Help_Str[ 40 ]  = Parse_Str('/HS=',MParm_Str),
      Title[ 132 ]    = Parse_Str('/WT=',MParm_Str);

	if ( !WParent ) {
		WParent = Frame_Handle;
	}

	Refresh = False;
	Create_Window;
	List_Win_Num = Cur_Window;
	List_Win_Id = Window_Id;

	// Build the window list
	call Build_WList;

	if ( Record_Count < 1 ) {

		str Error_Msg;

		if ( Display_Blocked_Only ) {
			Error_Msg = "No other windows with marked blocks available.";
		}
		else {
			Error_Msg = "No other windows available.";
		}
		Rm( "MEERROR^MessageBox /B=1/T=" + Title + "/M=" + Error_Msg );

		Result_Int = 0;
		goto Abort;
	}

	if( Svl( Title ) == 0 ) {
		Title = "Window List";
	}
	if( Svl( Help_Str ) == 0 ) {
		Help_Str = "WINLIST";
	}

	// Create the main dialog
	Main_Dlg = Create_MEW_Dlg( title, help_str, wparent, DLG_NOSIZE | DLG_NOCENTER );
	Get_MEW_Dlg_Metrics( main_dlg, line_height, font_height, font_width, dfont );

  xstyle        = bs_pushbutton | ws_tabstop | ws_visible;
	button_height = ((DLG_DefBtnHeight * font_height) / 8) + 1; //line_height + ( font_height / 4 );
  button_space  = button_height / 9;
  half_line     = button_height / 2;

  struct Trect  rcDlg;
  struct Tmsg   msg;

  int origin_x  = 5, origin_y = line_height + line_height;
	int select_min;
	int btn_width = font_width * 14;
	int button_x, list_x;


	if( BtnOnRight )
	{
		list_x = origin_x;
	}
	else
	{
		list_x = origin_x + btn_width + font_width + 1;
	}
	jz = list_x;


	int disp_height = font_height + 1;
	if( disp_height < 15)
	{
		disp_height = 15;
	}

  ell = 16;
	ell = (ell * disp_height) + 10;

	jy = origin_y;

  GetWindowRect( GetDesktopWindow( ), &rcdlg );
  int fn_width;
  if ( UseLongNames )
  {                    // if  longnames use a wider width
    fn_width = 40;
  } else {
    fn_width = 20;
  }
  str disp_str  = "I1=/W=15/T=3I2=/W=15/T=3I3=/W=15/T=3";
	if ( !letter_first )
	{
    disp_str += "FN=/IS=1/W=" + str (fn_width) +"/T=0L=/W=15/T=0";
	}
	else
	{
    disp_str += "L=/IS=1/W=15/T=0FN=/W=" + str (fn_width) + "/T=0";
	}
  disp_str += "P=/W=255/T=0";

  int list_width_fixed  =  (15 + 15 + 15) + ((fn_width + 15) * font_width);
  int dlg_width         =  origin_x + btn_width + font_width + 1;

  int list_width_full;
  int window_max_width = rcdlg.right;
  if ( rcdlg.right > WINMENU_MAX_W)
  {
    window_max_width = WINMENU_MAX_W;
  }
  if ( (dlg_width + (70 * font_width) + list_width_fixed) > window_max_width )
  {
    list_width_full = list_width_fixed + (window_max_width - (list_width_fixed + dlg_width) - 50);
  }
  else
  {
    list_width_full = list_width_fixed + (70 * font_width);
  }

	List_hWnd = ListBoxCreate( list_win_num,          // The edit buffer/window number
										1,                    // The starting line in the buffer
									 record_count,          // The number of lines
                   list_x, jy, list_width_full, ell + button_height + 1,
									 100,                   // Ctrl id
							 		 _LB_FLAG_EXTENDEDSEL | // MNB-adding this causes 1st item to always be seleccted upon init.
							 		 _LB_FLAG_HSCROLL |
                   _LB_FLAG_INCSEARCH,
									 1,                     // Field number to use for  inc search
									 main_dlg,              // Parent window
									 disp_str               // display string
									 );

	GetClientRect(list_hwnd, &rcDlg);

	// Build the reference line
	jy = font_height;

	Create_MEW_Ctrl( "STATIC", "", ws_visible | ws_child | ss_blackframe,
			jz, jy - (font_height / 2),
      rcdlg.right - rcdlg.left,
      line_height + (font_height / 2),
			main_dlg, 2002 , app_handle, 0 );

	jz += font_width;

	if ( !NoHide ) {
		DlgCreateBitmapStatic( main_dlg, "WINDOW_HIDDEN", jz,jy-3,2001);

		jz += 18;
		Create_MEW_Ctrl( "STATIC", "Hidden", ws_visible | ws_child,
				jz, jy, font_width * 10, font_height,
				main_dlg, 2002 , app_handle, 0 );

		jz += (font_width * 8 );
	}
	DlgCreateBitmapStatic( main_dlg, "WINDOW_CHANGED", jz,jy-3,2003);
	jz += 18;
	Create_MEW_Ctrl( "STATIC", "Modified", ws_visible | ws_child,
			jz, jy, font_width * 10, font_height,
			main_dlg, 2004, app_handle, 0 );

	Jz += ( Font_Width * 11 );
	if ( !ShowNoLink ) {
		DlgCreateBitmapStatic( main_dlg, "WINDOW_LINKED", jz,jy-3,2005);
		jz += 18;
		Create_MEW_Ctrl( "STATIC", "Linked", ws_visible | ws_child,
				jz, jy, font_width * 8, font_height,
				main_dlg, 2006, app_handle, 0 );

		Jz += ( Font_Width * 9 );
	}
	DlgCreateBitmapStatic( main_dlg, "WINDOW_READONLY", jz,jy-3,2007);
	Jz += 18;
	Create_MEW_Ctrl( "STATIC", "Read-only", ws_visible | ws_child,
			jz, jy, font_width * 10, font_height,
			main_dlg, 2008 , app_handle, 0);

	jz += (font_width * 12);
	DlgCreateBitmapStatic( main_dlg, "BT_FL_102_S", jz,jy-3,2009);
	jz += 18;
	Create_MEW_Ctrl( "STATIC", "Minimized", ws_visible | ws_child,
			jz, jy, font_width * 10, font_height,
			main_dlg, 2010 , app_handle, 0 );

	if(show_system_windows)
	{
		jz += (font_width * 12);
		DlgCreateBitmapStatic( main_dlg, "WINDOW_SYSTEM", jz,jy-3,2011);
		jz += 18;
		Create_MEW_Ctrl( "STATIC", "System", ws_visible | ws_child,
				jz, jy, font_width * 8, font_height,
				main_dlg, 2012 , app_handle, 0 );
	}

		// Build the command buttons
	jy = origin_y + 5;

	if(BtnOnRight)
	{
		button_x = origin_x + rcDlg.right + 5;
	}
	else
	{
		button_x = origin_x;
	}
	jz = button_x;

	DlgCreateBitmapStatic( Main_Dlg, "BT_WN_104",
			Button_X + ( Btn_Width / 2 ) - 13, 9, 2500 );

	int delete_button = Create_MEW_Ctrl( "BUTTON", "&Close File",
			xstyle | ws_tabstop, jz, jy, btn_width, button_height,
      main_dlg, _WL_CLOSEFILE_BUTTON , app_handle, 0 );

	if ( !Hide_Enable ) {
		// hide_enable actually affects more than just hiding.
		EnableWindow( Delete_Button, False );
	}

	Jy += Button_Height + Half_Line;
	int Hide_Button = Create_MEW_Ctrl( "BUTTON", "H&ide",
					xstyle | ws_tabstop, jz, jy, btn_width, button_height,
					Main_Dlg, _WL_HIDE_BUTTON , App_Handle, 0 );

	Jy += Button_Height + Button_Space;
  int Unhide_Button = Create_MEW_Ctrl( "BUTTON", "&Un-Hide",
					xstyle | ws_tabstop, jz, jy, btn_width, button_height,
          Main_Dlg, _WL_UNHIDE_BUTTON , App_Handle, 0 );

	if ( NoHide ) {
		EnableWindow( Hide_Button, False );
    EnableWindow( Unhide_Button, False );
	}

	Jy += Button_Height + Half_Line;
	int Minimize_Button = Create_MEW_Ctrl( "BUTTON", "&Minimize",
					xstyle | ws_tabstop, jz, jy, btn_width, button_height,
					Main_Dlg, _WL_MINIMIZE_BUTTON , App_Handle, 0 );

	Jy += Button_Height + Button_Space;
  int Restore_Button = Create_MEW_Ctrl( "BUTTON", "&Restore",
					xstyle | ws_tabstop, jz, jy, btn_width, button_height,
          Main_Dlg, _WL_RESTORE_BUTTON , App_Handle, 0 );

	if ( NoResize ) {
		EnableWindow( Minimize_Button, False );
    EnableWindow( Restore_Button, False );
	}

	Jy += Button_Height + Half_Line;

	int Save_Button = Create_MEW_Ctrl( "BUTTON", "&Save", xstyle | ws_tabstop,jz,jy,btn_width,button_height,
			main_dlg,_WL_SAVE_BUTTON , app_handle, 0);

  jy += button_height + button_space;
  int pt_button = Create_MEW_Ctrl( "BUTTON", "&Print", xstyle | ws_tabstop,jz,jy,btn_width,button_height,
      main_dlg,_WL_PT_BUTTON , app_handle, 0);


  jy += button_height + button_space;

  int fp_button = Create_MEW_Ctrl( "BUTTON", "&File Prompt", xstyle | ws_tabstop,jz,jy,btn_width,button_height,
      main_dlg,_WL_FP_BUTTON , app_handle, 0);

	Jy += Button_Height + Half_Line;

	int Sort_Button = Create_MEW_Ctrl( "BUTTON", "S&ort",
					XStyle | ws_TabStop, Jz, Jy, Btn_Width, Button_Height,
					Main_Dlg, _wl_Sort_Button , App_Handle, 0 );

	jy = origin_y + rcDlg.bottom + half_line;

	jz = origin_x;
	int select_button = Create_MEW_Ctrl( "BUTTON", "Se&lect", xstyle | ws_tabstop | bs_defpushbutton,
		jz,jy,btn_width,button_height,main_dlg,_WL_SELECT_BUTTON , app_handle, 0);

	jz +=  btn_width + font_width;
  int cancel_button = Create_MEW_Ctrl( "BUTTON", "Close", xstyle | ws_tabstop,jz,jy,btn_width,
		button_height,main_dlg,_WL_CANCEL_BUTTON , app_handle, 0);

	int maxlength = 0;

	mark_pos;
	tof;
	while ( !at_eof ) {
		if ( length(parse_str("P=", get_line) ) > maxlength) {
			maxlength = length(parse_str("P=", get_line));
		}
		down;
	}
	goto_mark;
  LBSetHScroll (list_hwnd, (maxlength * font_width) + list_width_fixed + font_width);
	//SendDlgItemMessage(main_dlg, 100, LB_SETSEL, true, active_win_line - 1);


	Auto_Size_MEW_Dlg( main_dlg, 10, 10 );
	GetClientRect(main_dlg, &rcDlg);

	if(BtnOnRight)
	{
		jz = button_x;
	}
	else
	{
		jz =  rcdlg.right - btn_width - 2;
	}
	int help_button = Create_MEW_Ctrl( "BUTTON", "&Help", xstyle | ws_tabstop,jz,jy,btn_width,button_height,main_dlg,_WL_HELP_BUTTON , app_handle, 0);

	// Enable Delete key
  SendMessage( list_hwnd, WM_ML2_SETKEYWCMD, _WL_CLOSEFILE_BUTTON , 1);



	Center_MEW_Dlg( main_dlg, false );

	EnableWindow( main_dlg, TRUE );


	BringWindowToTop( main_dlg );
	goto_line(active_win_line);
	goto_col(1);
  senddlgitemmessage( main_dlg, 100, WM_ML2_SETCARET, 1, active_win_line - 1 );

	ShowWindow( main_dlg, TRUE );

	SetDefaultButton( main_dlg, _WL_SELECT_BUTTON );

	SetFocus( list_hwnd );
	update_status_line;

	int hide_button_stat = 0;
	int minimize_button_stat = 0, tint = 0, j = 0;
	int maxitems = 0;

  int downer = GetWindow( main_dlg, GW_OWNER );
	Result_Int = -1;
	while( GetMessage( &Msg, 0, 0, 0 ) && ( Result_Int == -1 ) ) {
		if (( Msg.Message == WM_MEW_DLGRETURN ) && (Msg.hWnd == downer)) {
			switch ( (Msg.WParam & 0xffff) ) {
        case _WL_FP_BUTTON :
          Call_Fp = True;

				case _WL_CANCEL_BUTTON :
				case 999 :
					Result_Int = 0;
					break;

				case 998 :
				case _WL_SELECT_BUTTON :
					Result_Int = 1;
					Active_Win_Id = Parse_Int( "ID=", Get_Line( ) );
					break;

        case _WL_CLOSEFILE_BUTTON :
					for ( J = 0; J < Record_Count; ++J ) {
						if ( LBIsItemSelected( List_Hwnd, J ) > 0 ) {
							if ( !TInt ) {
								TInt = J;
							}
							Goto_Line( J + 1 );
							Jx = Parse_Int( "ID=", Get_Line( ) );
							if( Switch_Win_Id( Jx ) ) {
                DelWin( 0, 0, 0 );
								Update_Status_Line;
                Switch_Win_Id( Jx );    // Check if window was actualy deleted
								Jy = Window_Id;
								Switch_Win_Id( List_Win_Id );
								List_Win_Num = Cur_Window;
								if ( Jy != Jx ) {
									Del_Line;
									--Record_Count;
									Goto_Col( 1 );
									if ( At_Eof ) {
										Up;
									}
									SendMessage( List_Hwnd, LB_DELETESTRING, J, 0 );
									--J;
									call Redraw_List;
									Active_Win_Id = Parse_Int( "ID=", Get_Line( ) );
								}
							}
						}
					}
					if ( ( TInt + 1 ) > Record_Count ) {
						TInt = Record_Count - 1;
					}
          SendDlgItemMessage( Main_Dlg, 100, WM_ML2_SETCARET, 1,TInt );
					for ( J = 0; J < Record_Count; ++J ) {
						SendMessage( List_Hwnd, LB_SETSEL, False, J );
					}
					SendMessage( List_Hwnd, LB_SETSEL, True, TInt );
					TInt = 0;
					Rm( "SetWindowNames" );
					call Build_WList;
					call Redraw_List;
					Result_Int = -1;
					break;

				case _WL_HELP_BUTTON :
					MewHelp_Context( ); //(help_str);
					Result_Int = -1;
					break;

				case _WL_SAVE_BUTTON :
					maxitems = SendDlgItemMessage(main_dlg, 100, LB_GETCOUNT, 0, 0);
					for ( j=0; j < maxitems; ++j )
					{
						if ( LBIsItemSelected(GetDlgItem(main_dlg, 100), j) ) {
							goto_line(j + 1);
							jx = parse_int("ID=", get_line );
							if(switch_win_id(jx))
							{
								RM("SAVEFILE /NP=1");
								call Rebuild_Win_Line;
							}
						}
					}
					break;

				case _WL_MINIMIZE_BUTTON :
        case _WL_RESTORE_BUTTON :
					for ( J=0; J < Record_Count; ++J ) {
						if ( LBIsItemSelected( List_hWnd, J ) > 0 ) {
							Goto_Line( J + 1 );
							Jx = Parse_Int( "ID=", Get_Line( ) );
							if ( Switch_Win_Id( Jx ) ) {
                if ( (Msg.WParam & 0xffff)  == _WL_RESTORE_BUTTON ) {
									Rm( "WinOP /T=8" );
								}
								else {
									Rm( "WinOp /T=10" );
								}
								call Rebuild_Win_Line;
							}
						}
					}
					Result_Int = -1;
					break;

				case _WL_HIDE_BUTTON :
        case _WL_UNHIDE_BUTTON :
					MaxItems = SendDlgItemMessage( Main_Dlg, 100, LB_GETCOUNT, 0, 0 );
					for ( J = 0; J < MaxItems; ++J ) {
						if ( LBIsItemSelected( GetDlgItem( Main_Dlg, 100 ), J ) ) {
							Goto_Line( J + 1 );
							Jx = Parse_Int( "ID=", Get_Line( ) );
							if ( Switch_Win_Id( Jx ) ) {

								int Flag = 0;

                if ( (Msg.WParam & 0xffff)  == _WL_UNHIDE_BUTTON ) {
//                  if ( BriefMode ) {
//                    if ( ( Window_Attr & _wa_BrHidden ) ) {
//                      // BriefHidden make it visible
//                      Window_Attr &= 0xFFFF ^ _wa_BrHidden;
//                      Flag = 1;
//                    }
//                  }
//                  else
                  if ( Window_Attr & _wa_Hidden ) {
										Window_Attr &= 0xFFFF ^ ( _wa_BrHidden | _wa_Hidden );
										Flag = 1;
									}
								}
								else {
//                  if ( BriefMode ) {
//                    if ( ( Window_Attr & _wa_BrHidden ) == 0 ) {
//                      // Visible set BriefHidden
//                      Window_Attr |= _wa_BrHidden;
//                      Flag = 1;
//                    }
//                  }
//                  else
                  if ( !( Window_Attr & _wa_Hidden ) ) {
										Window_Attr |= ( _wa_BrHidden | _wa_Hidden );
										Flag = 1;
									}
								}
								if ( Flag ) {           // Setup a list of windows to update later.
									if ( Parse_Int( "/" + Str( Window_Id ), Vis_Str ) ) {
										Var_Remove_Str( "/" + Str( Window_Id ), Vis_Str );
									}
									else {
										Vis_Str = Vis_Str + "/" + Str( Window_Id );
									}
								}
					 			call Rebuild_Win_Line;
							}
						}
					}
					result_int = -1;
					break;

					case _wl_Sort_Button :
						Return_Int = _WinSortDlg( );
						if ( Return_Int ) {
							SortWindows( Return_Int );
							call Build_WList;
						}
						Result_Int = -1;
						break;

#ifndef _NoPrint_
        case _WL_PT_BUTTON :
					MaxItems = SendDlgItemMessage( Main_Dlg, 100, LB_GETCOUNT, 0, 0 );
          if ( MaxItems )
          {
            struct TPrintDlg pds;
            if ( PrintDialog (frame_handle, 0, pds) )
            {
              for ( J = 0; J < MaxItems; ++J ) {
                if ( LBIsItemSelected( GetDlgItem( Main_Dlg, 100 ), J ) ) {
                  Goto_Line( J + 1 );
                  Jx = Parse_Int( "ID=", Get_Line( ) );
                  if ( Switch_Win_Id( Jx ) ) {
                    PrintWindowRaw (frame_handle, cur_window, pds);

                    call Rebuild_Win_Line;
                  }
                }
              }
            }
          }
					result_int = -1;
					break;
#endif

				default:
					goto do_isdialog;
			}
			SetFocus(List_hwnd);
			SetDefaultButton( main_dlg, _WL_SELECT_BUTTON );

			refresh = false;
			if ( record_count < 1 ) {
        EnableWindow (GetDlgItem (main_dlg, _WL_CLOSEFILE_BUTTON), FALSE);
				EnableWindow (GetDlgItem (main_dlg, _WL_HIDE_BUTTON), FALSE);
        EnableWindow (GetDlgItem (main_dlg, _WL_UNHIDE_BUTTON), FALSE);
				EnableWindow (GetDlgItem (main_dlg, _WL_MINIMIZE_BUTTON), FALSE);
        EnableWindow (GetDlgItem (main_dlg, _WL_RESTORE_BUTTON), FALSE);
				EnableWindow (GetDlgItem (main_dlg, _WL_SAVE_BUTTON), FALSE);
				EnableWindow (GetDlgItem (main_dlg, _WL_SELECT_BUTTON), FALSE);
        EnableWindow (GetDlgItem (main_dlg, _WL_PT_BUTTON), FALSE);
				EnableWindow( GetDlgItem( Main_Dlg, _wl_Sort_Button ), false );
			}
			else {
        EnableWindow (GetDlgItem (main_dlg, _WL_CLOSEFILE_BUTTON), TRUE);
        if ( !NoHide ) {
          EnableWindow (GetDlgItem (main_dlg, _WL_HIDE_BUTTON), TRUE);
          EnableWindow (GetDlgItem (main_dlg, _WL_UNHIDE_BUTTON), TRUE);
        }
        if ( !NoResize ) {
          EnableWindow (GetDlgItem (main_dlg, _WL_MINIMIZE_BUTTON), TRUE);
          EnableWindow (GetDlgItem (main_dlg, _WL_RESTORE_BUTTON), TRUE);
        }
				EnableWindow (GetDlgItem (main_dlg, _WL_SAVE_BUTTON), TRUE);
				EnableWindow (GetDlgItem (main_dlg, _WL_SELECT_BUTTON), TRUE);
        EnableWindow (GetDlgItem (main_dlg, _WL_PT_BUTTON), TRUE);
				EnableWindow( GetDlgItem( Main_Dlg, _wl_Sort_Button ), true );
			}
		}
		else
		{
			do_isdialog:
			if( !IsDialogMessage( main_dlg, &msg) )
			{
					translatemessage( &msg );
					dispatchmessage( &msg );
			}
		}
	}
	Destroy_Mew_Dlg( Main_Dlg );
  while ( PeekMessage( &Msg, 0, WM_MEW_DLGRETURN, WM_MEW_DLGRETURN, PM_REMOVE ) ) {

	}

Abort:
	Switch_Win_Id( List_Win_Id );
	Delete_Window;

	Switch_Win_Id( Active_Win_Id );
	if ( Result_Int == 1 ) {
		Result_Int = Cur_Window;
		if ( switch_mode)
		{
			Refresh = Tr;
			RM('Select_Window');
			goto done;
		}
	}
	Switch_Win_Id( Start_Win_Id );
	if ( !Show_System_Windows ) {
		Rm( "FindWin" );
	}

	Refresh = Tr;
  if ( Call_Fp != 0 ) {
		Rm( "LoadFile /E=1" );
    if(return_int)
      Result_Int = -2;
  }
done:

	jx = cur_window;
	jy = 1;
	while (jy <= svl (vis_str))
	{
		jy++;
		jz = XPos( "/", vis_str, jy );
		if ( jz == 0)
		{
			jz = svl (vis_str) + 1;
		}
		Val( th, Copy (vis_str, jy, jz - jy) )
		switch_win_id ( th);
		make_window_visible ( 1);
		jy = jz;
	}
	Switch_window (jx);

	Return_Int = Result_Int;
	g_WinMenuBufId = "";
	return ( );

// *** Internal Routines ***


Reset_List:
	jx = SendMessage( list_hwnd, LB_GETCOUNT, 0, 0 );
	while(  jx < record_count )
	{
		SendMessage( list_hwnd, LB_ADDSTRING, 0, 0 );
		++jx;
	}
	while(  jx > record_count )
	{
		SendMessage( list_hwnd, LB_DELETESTRING, jx - 1, 0 );
		--jx;
	}
	sendmessage( list_hwnd, LB_SETCURSEL, c_line - 1, 0);
	ret;


Redraw_List:
	RedrawWindow( List_Hwnd, 0, 0, rdw_Invalidate );
	ret;


Rebuild_Win_Line:
	Switch_Win_Id( List_Win_Id );
	List_Win_Num = Cur_Window;
	Switch_Win_Id( Jx );
	call Build_Win_Line;
	Switch_Win_Id( List_Win_Id );
	call Redraw_List;
	Result_Int = -1;
	ret;


Build_WList:

	int Tx;
	int BufId;

	Active_Win_Line = 1;
	Switch_Win_Id( List_Win_Id );
	List_Win_Num = Cur_Window;
	Window_Attr = _wa_System | _wa_Hidden;
	Tof;
	Switch_Window( 1 );
	Working;
	do {
		Temp_Window = Cur_Window;
//    if ( ( Window_Id != List_Win_Id ) && ( ( Window_Attr & 0x8000 ) == 0 ) ) {
    if ( Window_Id != List_Win_Id ) {
			if ( ( ( ( Display_Current == True ) || ( Window_Id != Active_Win_ID ) ) &&
					( ( Display_Blocked_Only == False ) || ( Block_Stat != False ) ) ) &&
					( ( ( Window_Attr & _wa_System ) == 0 ) || ( Show_System_Windows ) ) ) {
				Jy = Window_Id;
				BufId = Buffer_Id;
				if ( ShowNoLink && Link_Stat ) {
					// Check for redundant members of a group of linked windows
					if ( XPos( " " + Str( Buffer_Id ) + " ", g_WinMenuBufId, 1 ) ) {
						if ( BriefMode ) {
							Rm( "BRIEF^BrSpecialWindow" );
							if ( Return_Int == FALSE ) {
								Jy = 0;
							}
						}
						else {
							Jy = 0;
						}
					}
					else {
						// set globals to keep track of linked windows
						g_WinMenuBufId += " " + Str( Buffer_Id ) + " ";
					}
				}
				if ( Jy != 0 ) {
					call Build_Win_Line;
					if ( BriefMode ) {
						if ( BufId == ActiveBufId ) {
							Active_Win_Line = C_Line;
						}
					}
					else if ( Jy == Active_Win_Id ) {
						Active_Win_Line = C_Line;
					}
					Down;
				}
			}
		}
		Switch_Window( Temp_Window + 1 );
	} while ( Cur_Window != 1 );

	Switch_Window( List_Win_Num );
	Record_Count = C_Line - 1;
	Tof;
	ret;


Build_Win_Line:
	Attr_Str = "";
	Tx = 0;
	if ( Read_Only ) {
		++Tx;
		Attr_Str = "\x7F" + "I" + Str( Tx ) + "=WINDOW_READONLY";
	}
	else if ( File_Changed ) {
		++Tx;
		Attr_Str = "\x7F" + "I" + Str( Tx ) + "=WINDOW_CHANGED";
	}
	if ( Link_Stat && !ShowNoLink ) {
		++Tx;
		Attr_Str += "\x7F" + "I" + Str( Tx ) + "=WINDOW_LINKED";
	}
	if ( Window_Attr & _wa_System ) {
		++Tx;
		Attr_Str += "\x7F" + "I" + Str( Tx ) + "=WINDOW_SYSTEM";
	}
	if ( BriefMode ) {
		if ( Window_Attr & _wa_BrHidden ) {
			++Tx;
			Attr_Str += "\x7F" + "I" + Str( Tx ) + "=WINDOW_HIDDEN";
		}
	}
	else if ( ( Window_Attr & _wa_Hidden ) && !NoHide ) {
		++Tx;
		Attr_Str += "\x7F" + "I" + Str( Tx ) + "=WINDOW_HIDDEN";
	}
	if ( Window_Attr & _wa_Minimized ) { // minimized
		++Tx;
		Attr_Str += "\x7F" + "I" + Str( Tx ) + "=BT_FL_102_S";
	}
	Temp_Str = "FN=" + Truncate_Path( File_Name ) + "L=" + Window_Name +
			Attr_Str + "ATTR=" + Str( Window_Attr) + "P=" + Get_Path( File_Name ) +
			"ID=" + Str( Window_Id );
	Switch_Window( List_Win_Num );
	Put_Line( Temp_Str );
	ret;

}  // WinMenu

void Select_Window( ) trans2
/****************************Multi-Edit Macro********************************

 NAME:         Select_Window

 DESCRIPTION:  Takes the current window and makes it non-hidden and
							 non-minimized

 PARAMETERS:   /MAX=1
							 /NSW=1			Do not do special Single Window processing

 RETURNS:      Nothing

*****************************06-30-93 05:29pm*******************************/
{
	int SavWindowAttr = Window_Attr;
  int NoSWin        = Parse_Int( "/NSW=", MParm_Str );
  int Lock          = LockWindowUpdate( Frame_Handle );

	Window_Attr &= 0xFFFF ^ _wa_Hidden;
	if ( !Window_Handle || ( SavWindowAttr & _wa_Hidden ) ) {
		if ( Parse_Int( "/MAX=", MParm_Str ) ) {
			Make_Window_Visible( 3 );
		}
		else {
			Make_Window_Visible( 1 );
		}
	}
  if ( SavWindowAttr & _wa_Minimized ) {
    Rm( "Zoom" );
	}
  if ( g_SWinMode && !NoSWin ) {
    SWinSelect( true, "/SW=1" + MParm_Str );
    if ( SavWindowAttr & _wa_Hidden ) {
      TabWindow_Redraw( );
    }
	}
  if ( Lock ) {
    LockWindowUpdate( 0 );
  }
}  // Select_Window

void CreateNoFileWin( ) trans2
/******************************************************************************
															 Multi-Edit Macro
																12/4/97 2:36PM

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( NoFile_Hidden ) {
		Create_Window;
		Window_Attr = _wa_System | _wa_Hidden;
	}
	else {
		Rm( "CreateWindow" );
		Rm( "ExtSetup /PRE=1" );
	}
}  // CreateNoFileWin

void FindWin( ) trans2
/*******************************************************************************
																MULTI_EDIT MACRO
Name: FINDWIN

Description:  Finds the next non system/hidden window window
              also skips the error window and no-file windows.

Flags:  /B=       Finds the previous window
        /HIDDEN=  Find hidden windows
        /NM=      Don't find minimized windows

          Copyright 1995 by American Cybernetics, Inc.
*******************************************************************************/
{
  int No_Min = Parse_Int( "/NM=", MParm_Str );
  int Back   = Parse_Int( "/B=", MParm_Str);
  int M      = _wa_System | _wa_Hidden;
  int Tr     = Refresh;
	int Jx;

  if ( Parse_Int( "/HIDDEN=", MParm_Str ) ) {
    M = _wa_System;
	}
	if ( No_Min ) {
    M |= _wa_Minimized;
	}
  Refresh = false;

Again:
	Jx = Cur_Window;
  while ( ( Window_Handle == 0 ) || ( ( Window_Attr & M ) != 0 ) ) {
    if ( Back ) {
      Switch_Window( Cur_Window - 1 );
    }
    else {
      Switch_Window( Cur_Window + 1 );
		}
    if ( Jx == Cur_Window ) {
      if ( No_Min ) {
        M      = _wa_System | _wa_Hidden;
        No_Min = false;
        goto Again;
			}

      for ( Jx = 1; Jx <= Window_Count; Jx++ ) {
        Switch_Window( Jx );
        if ( ( Caps( File_Name ) == "?NO-FILE?" ) && !File_Changed ) {
          if ( ( Lines_In_Mem == 0 ) && Eof_In_Mem ) {
            goto Exit;
					}
				}
			}
      CreateNoFileWin( );
		}
	}

Exit:
  Refresh = Tr;

}  // FindWin

void NextWin( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Dec-97  14:17

	Function: Switch to next window

	Entry   : /ZO=1       Switch by z order
						/NSW=1			No Single Window mode processing

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int NoSWin = Parse_Int( "/NSW=", MParm_Str );
  int Lock   = LockWindowUpdate( Frame_Handle );

  if ( Parse_Int( "/ZO=", MParm_Str ) && Window_Handle ) {
    SendMessage( Client_Handle, wm_MdiNext, Window_Handle, 0 );
  }
  else {

		int SavRefresh = Refresh;
    int OldWin     = Cur_Window;

		Refresh = false;
    Switch_Window( Cur_Window + 1 );
    Rm( "FindWin /NM=1" + MParm_Str );
    if ( Cur_Window == OldWin ) {
      Rm( "FindWin" );
    }
		Refresh = SavRefresh;
  }
  if ( g_SWinMode && !NoSWin ) {
    SWinSelect( true, MParm_Str );
	}
  if ( Lock ) {
    LockWindowUpdate( 0 );
  }
}  // NextWin

void LastWin( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Dec-97  14:17

	Function: Switch to previous window

	Entry   : /ZO=1       Switch by z order
						/NSW=1			No Single Window mode processing

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int NoSWin = Parse_Int( "/NSW=", MParm_Str );
  int Lock   = LockWindowUpdate( Frame_Handle );

  if ( Parse_Int( "/ZO=", MParm_Str ) && Window_Handle ) {
    SendMessage( Client_Handle, wm_MdiNext, Window_Handle, 1 );
  }
  else {

		int SavRefresh = Refresh;
		int OldWin 		 = Cur_Window;

    Refresh = false;
    Switch_Window( Cur_Window - 1 );
    Rm( "FindWin /NM=1/B=1" + MParm_Str );
    if ( Cur_Window == OldWin ) {
      Rm( "FindWin /B=1" );
    }
    Refresh = SavRefresh;
  }
  if ( g_SWinMode && !NoSWin ) {
    SWinSelect( false, MParm_Str );
	}
  if ( Lock ) {
    LockWindowUpdate( 0 );
  }
}  // LastWin

int Abs( int t_int )
{

	if (t_int < 0) {
		t_int = 0 - t_int;
	}
	return(t_int);
}

int Adj_Btn_Proc(
	int &RetVal,
	int Window,
	int Message,
	int WParam,
	int LParam,
	str Parms
  ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 28-Oct-97  15:15

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = 0;
	switch ( Message ) {

		case wm_GetDlgCode :
			RetVal = dlgc_WantArrows;
			Result = 1;
			break;

		case wm_KeyDown :
			switch ( WParam ) {

				case vk_Up :  // up arrow
					if ( IsWindowEnabled( g_hAdjacentUp ) ) {
						PostMessage( g_hAdjacentDlg, wm_Command , id_adj_Up, g_hAdjacentUp );
					}
					break;

				case vk_Down :  // down arrow
					if ( IsWindowEnabled( g_hAdjacentDn ) ) {
						PostMessage( g_hAdjacentDlg, wm_Command , id_adj_Down, g_hAdjacentDn );
					}
					break;

				case vk_Left :  // left arrow
					if ( IsWindowEnabled( g_hAdjacentLf ) ) {
						PostMessage( g_hAdjacentDlg, wm_Command , id_adj_Left, g_hAdjacentLf );
					}
					break;

				case vk_Right :  // right arrow
					if ( IsWindowEnabled( g_hAdjacentRt ) ) {
						PostMessage( g_hAdjacentDlg, wm_Command , id_adj_Right, g_hAdjacentRt );
					}
					break;
			}
			break;
	}
	return ( Result );
}

int Adjacent_Hook(
	int &RetVal,
	int Window,
	int Message,
	int WParam,
	int LParam,
	str Parms
  ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 28-Oct-97  15:13

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	switch ( Message ) {

		case wm_Destroy :
			g_hAdjacentDlg = 0;
			g_hAdjacentUp = 0;
			g_hAdjacentDn = 0;
			g_hAdjacentLf = 0;
			g_hAdjacentRt = 0;
			break;

		case wm_Command :
			switch( WParam ) {

				case dlg_WCmd_Init :
					// this message is similar to wm_InitDialog
					g_hAdjacentDlg = Window;
					g_hAdjacentUp = GetDlgItem( Window, id_adj_Up );
					g_hAdjacentDn = GetDlgItem( Window, id_adj_Down );
					g_hAdjacentLf = GetDlgItem( Window, id_adj_Left );
					g_hAdjacentRt = GetDlgItem( Window, id_adj_Right );
					Subclass_With_Macro( g_hAdjacentUp, "Adj_Btn_Proc", "" );
					Subclass_With_Macro( g_hAdjacentDn, "Adj_Btn_Proc", "" );
					Subclass_With_Macro( g_hAdjacentLf, "Adj_Btn_Proc", "" );
					Subclass_With_Macro( g_hAdjacentRt, "Adj_Btn_Proc", "" );
					Subclass_With_Macro( GetDlgItem( Window, 1001 ), "Adj_Btn_Proc", "" );
				break;
			}
			break;
	}
	return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );
}

int SplitWinDlg( str Title, int Enables ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 21-Aug-95  23:49

  Function:
  Entry   :
  Exit    :
  Globals :
  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int Dlg;
	int Result;
	int DefCtrl = 1001;

	if ( Enables == 0 ) {
		Enables = 0x0F;
	}
	DlgCreate( Dlg);
	DlgAddCtrl( Dlg, dlg_BitmapBtn, "~obm_UpArrow",
			dlg_Units | 38, 1, 0, 0,
			id_adj_Up, ( Enables & 1 ) == 0, "/R=13" );

	DlgAddCtrl( Dlg, dlg_BitmapBtn, "~obm_DnArrow",
			dlg_Units | 38, dlg_Units | 40, 0, 0,
			id_adj_Down, ( Enables & 2 ) == 0, "/R=14" );

	DlgAddCtrl( Dlg, dlg_BitmapBtn, "~obm_LfArrow",
			1, dlg_Units | 20, 0, 0,
			id_adj_Left, ( Enables & 4 ) == 0, "/R=12" );

	DlgAddCtrl( Dlg, dlg_BitmapBtn, "~obm_RGArrow",
			20, dlg_Units | 20, 0, 0,
			id_adj_Right, ( Enables & 8 ) == 0, "/R=11" );

	DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
			dlg_Units | 27, dlg_PosOffset, dlg_StanBtnWidth, 0,
			1001, 0, "/R=0");

	if ( Enables & 0x10 ) {
		DefCtrl = 1002;
		DlgAddCtrl( Dlg, dlg_PushButton, "&Full Screen",
				dlg_Units | 18, dlg_Units | 60,
				dlg_StanBtnWidth + 4, 0,
				1002, 0, "/R=15");
	}
	Result = DlgExecute( Dlg, DefCtrl, Title, "", "/HOOK=Adjacent_Hook", 0 );
	DlgKill( Dlg );
	return ( Result );

}  // SplitWinDlg

void Adjacent_Win( ) trans2
/*******************************************************************************
															MULTI-EDIT MACRO
Name: Adjacent_Win

Description:	On a split window, prompts for and switches to an adjacent
							window.

									Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	int Active_Window = Window_Id;
	int New_Window = Window_Id;
	int TRefresh = Refresh;
	int Result = -1;

	str Direction = Parse_Str( "/DIR=", MParm_Str );

	Refresh = False;
	Rm( "Screen_Share" );
	if ( ( Return_Int & 0x7F ) != 0 ) {
		if ( Svl( Direction ) != 0 ) {
			switch ( Direction ) {
				case "RIGHT" :
					if ( Return_Int & 8 ) {
						Result = 11;
					}
					break;

				case "LEFT" :
					if ( Return_Int & 4 ) {
						Result = 12;
					}
					break;

				case "UP" :
					if ( Return_Int & 1 ) {
						Result = 13;
					}
					break;

				case "DOWN" :
					if ( Return_Int & 2 ) {
						Result = 14;
					}
					break;
			}
		}
		else {
			switch ( Return_Int ) {
				case 1 :
					Result = 13;
					break;

				case 2 :
					Result = 14;
					break;

				case 4 :
					Result = 12;
					break;

				case 8 :
					Result = 11;
					break;

				default:
					Result = SplitWinDlg( "Switch to Window", Return_Int );
			}
		}
	}
	if ( Result > 0 ) {
		New_Window = Parse_Int( "/" + Str( Result - 10 ) + "=",
				Global_Str( "!Screen_Share" ) );
		Make_Message( "" );
	}
	else if ( Result ) {
		Make_Message( "No adjacent window there." );
	}
	Set_Global_Str( "!Screen_Share", "" );
	Refresh = TRefresh;
	Switch_Win_Id( New_Window );

}  // Adjacent_Win

int Win_Is_Visible( int ScreenNum ) trans2
{

	// if the window is minimized or hidden, no need to check any further
  if (( Window_Attr & 1 ) || (!window_handle)) {
    return ( 0 );
  }

  if ( IsIconic( Window_Handle ) ) {
    return ( 0 );
  }
	if ( ScreenNum ) {
		return ( True );
	}

  int ret_value = 0,
      t_win_num = cur_window,
      t_update_time = last_update_time,
      t_refresh = refresh,
      win_count,
      cur_window_area,
      intersect_area = 0
      ;

struct tRECt cur_window_rect, t_window_rect, intersect_rect;

  GetWindowRect(window_handle,&cur_window_rect);

  cur_window_area = (cur_window_rect.bottom - cur_window_rect.top) *
                    (cur_window_rect.right - cur_window_rect.left);
  refresh = false;

  for (win_count = 1; win_count <= window_count; win_count++) {
    if (win_count != t_win_num) {
      switch_window( win_count );
      if (!(window_attr & 0x81)) {
        if (last_update_time > t_update_time) {
          GetWindowRect(window_handle,&t_window_rect);
          IntersectRect(&intersect_rect, &cur_window_rect, &t_window_rect);
          intersect_area += (intersect_rect.bottom - intersect_rect.top) *
                            (intersect_rect.right - intersect_rect.left);
        }
      }
    }
  }


  if (cur_window_area > intersect_area) {
    ret_value = 1;
  } else {
    ret_value = 0;
  }

  refresh = t_refresh;

  switch_window(t_win_num);

  return ( Ret_value );

}  // Win_Is_Visible

macro Screen_Share trans2
/*******************************************************************************
															MULTI-EDIT MACRO
Name: SCREEN_SHARE

Description:	Determines if the current window's screen is shared by another
							window.

Returns:
							Return_Int := 0, window is not shared
								OTHERWISE:
								Bit 0 = We can switch to window above
								Bit 1 = We can switch to window below
								Bit 2 = We can switch to window left
								Bit 3 = We can switch to window right
								BIT 7 = This is the ONLY available window

									Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	int upw = 0, downw = 0, leftw = 0, rightw = 0,
			upt = 0, downt = 0, leftt = 0, rightt = 0,
			upl = 0, downl = 0, leftl = 0, rightl = 0,
			ups = 0, downs = 0, lefts = 0, rights = 0,
			visible_count = 0,
			sn = screen_num,
			jx = 0,
			jy,
			jz,
			tr = refresh,
			tw = cur_window,
			x1, x2, y1, y2,
//      maybe_count = 0,
			maybe_win,
			maybe_update_time,
			maybe_x1,
			maybe_x2,
			maybe_y1,
			maybe_y2,
			distance_to_caret
			;
	int OrgScreenNum = Screen_Num;

	struct trect Cur_Window_Rect;
	struct tpoint Cur_Caret_Pos;

	Return_Int = 0;
	if ( IsZoomed( Window_Handle ) ) {
		goto None;
	}
	if ( OrgScreenNum ) {
		X1 = 0;
		for ( Jx = 1; Jx <= Window_Count; ++Jx ) {
			if ( Jx != Tw ) {
				Switch_Window( Jx );
				if ( OrgScreenNum == Screen_Num ) {
					++X1;
				}
			}
		}
		Switch_Window( Tw );
		if ( X1 == 0 ) {
			Screen_Num = 0;
			OrgScreenNum = 0;
		}
	}

	GetCaretPos( &Cur_Caret_Pos );
	ClientToScreen( Window_Handle, &Cur_Caret_Pos );
	GetWindowRect( Window_Handle, &Cur_Window_Rect );
	X1 = Cur_Window_Rect.Left;
	X2 = Cur_Window_Rect.Right;
	Y1 = Cur_Window_Rect.Top;
	Y2 = Cur_Window_Rect.Bottom;

	/*
 	proposed logic:
 	example is for looking for a window to the right

 	the premise is that we will create a list of possible candidates,
 	then decide which candidate is the best choice

	STEP ONE: Find the candidates
		if the new window's right border is to the right of old window

	STEP TWO: eliminate the ones that are not currently visible
		based on coordinates and last_update_time, we can find out which
		windows are obscured by others
			get coordinates of candidate.
			create a composite set of coordinates based on all other
			windows that have last_update_time greater that the candidate

	STEP THREE: Find the one who's right border is closest to the right
	border of the old window.  If two windows are identical in this
	respect, check the caret position against the coordinates to
	determine which is better.

	*/

	// **************** RIGHT DIRECTION
	Maybe_X2 = 65535;
	Maybe_Win = 0;
	Maybe_Y1 = 65535;
	Maybe_Y2 = -65534;
	for ( Jx = 1; Jx <= Window_Count; ++Jx ) {
		if ( Jx != Tw ) {
			Switch_Window( Jx );
			if ( !( Window_Attr & 0x81 ) ) {
				if ( OrgScreenNum ) {
					if ( OrgScreenNum != Screen_Num) {
						continue;
					}
				}
				++Visible_Count;
				GetWindowRect( Window_Handle, &Cur_Window_Rect );
				if ( Cur_Window_Rect.Right > X2 ) {
          if ( ( Cur_Window_Rect.Bottom > Y1 ) && ( Cur_Window_Rect.Top < Y2 ) ) {
						if ( Win_Is_Visible( OrgScreenNum ) ) {
              if ( ( Cur_Window_Rect.Left == X2 ) ||
                	( Cur_Window_Rect.Right <= Maybe_X2 ) ) {
								if ( Cur_Window_Rect.Right == Maybe_X2 ) {
									call Get_Best_X;
								}
								else {
									Maybe_X2 = Cur_Window_Rect.Right;
									Maybe_Y1 = Cur_Window_Rect.Top;
									Maybe_Y2 = Cur_Window_Rect.Bottom;
									Maybe_Win = Window_Id;
								}
							}
						}
					}
				}
			}
		}
	}
	RightW = Maybe_Win;

	// ****************** LEFT DIRECTION
	Maybe_X1 = -65534;
	Maybe_Win = 0;
	Maybe_Y1 = 65535;
	Maybe_Y2 = -65534;
	for ( Jx = 1; Jx <= Window_Count; ++Jx ) {
		if ( Jx != Tw ) {
			Switch_Window( Jx );
			if ( !( Window_Attr & 0x81 ) ) {
				if ( OrgScreenNum ) {
					if ( OrgScreenNum != Screen_Num) {
						continue;
					}
				}
				GetWindowRect( Window_Handle, &Cur_Window_Rect );
				if ( Cur_Window_Rect.Left < X1 ) {
          if ( ( Cur_Window_Rect.Bottom > Y1 ) && ( Cur_Window_Rect.Top < Y2 ) ) {
						if ( Win_Is_Visible( OrgScreenNum ) ) {
              if ( ( Cur_Window_Rect.Right == X1 ) ||
              		( Cur_Window_Rect.Left >= Maybe_X1 ) ) {
								if ( Cur_Window_Rect.Left == Maybe_X1 ) {
									call Get_Best_X;
								}
								else {
									Maybe_X1 = Cur_Window_Rect.Left;
									Maybe_Y1 = Cur_Window_Rect.Top;
									Maybe_Y2 = Cur_Window_Rect.Bottom;
									Maybe_Win = Window_Id;
								}
							}
						}
					}
				}
			}
		}
	}
	LeftW = Maybe_Win;

	// **************** DOWN DIRECTION
	Maybe_Y2 = 65535;
	Maybe_Win = 0;
	Maybe_X1 = 65535;
	Maybe_X2 = -65534;
	for ( Jx = 1; Jx <= Window_Count; ++Jx ) {
		if ( Jx != Tw ) {
			Switch_Window( Jx );
			if ( !( Window_Attr & 0x81 ) ) {
				if ( OrgScreenNum ) {
					if ( OrgScreenNum != Screen_Num) {
						continue;
					}
				}
				GetWindowRect( Window_Handle, &Cur_Window_Rect );
				if ( Cur_Window_Rect.Bottom > Y2 ) {
          if ( ( Cur_Window_Rect.Right > X1 ) && ( Cur_Window_Rect.Left < X2 ) ) {
						if ( Win_Is_Visible( OrgScreenNum ) ) {
              if ( ( Cur_Window_Rect.Top == Y2) ||
                	( Cur_Window_Rect.Bottom <= Maybe_Y2 ) ) {
								if ( Cur_Window_Rect.Bottom == Maybe_Y2 ) {
									call Get_Best_Y;
								}
								else {
									Maybe_Y2 = Cur_Window_Rect.Bottom;
									Maybe_X1 = Cur_Window_Rect.Left;
									Maybe_X2 = Cur_Window_Rect.Right;
									Maybe_Win = Window_Id;
								}
							}
						}
					}
				}
			}
		}
	}
	DownW = Maybe_Win;

	// ****************** TOP DIRECTION
	Maybe_Y1 = -65534;
	Maybe_Win = 0;
	Maybe_X1 = 65535;
	Maybe_X2 = -65534;
	for ( Jx = 1; Jx <= Window_Count; ++Jx ) {
		if ( Jx != Tw ) {
			Switch_Window( Jx );
			if ( !( Window_Attr & 0x81 ) ) {
				if ( OrgScreenNum ) {
					if ( OrgScreenNum != Screen_Num) {
						continue;
					}
				}
				GetWindowRect( Window_Handle, &Cur_Window_Rect );
				if ( Cur_Window_Rect.Top < Y1 ) {
          if ( ( Cur_Window_Rect.Right > X1 ) && ( Cur_Window_Rect.Left < X2 ) ) {
						if ( Win_Is_Visible( OrgScreenNum ) ) {
              if ( ( Cur_Window_Rect.Bottom == Y1 ) ||
              	  ( Cur_Window_Rect.Top >= Maybe_Y1 ) ) {
								if ( Cur_Window_Rect.Top == Maybe_Y1 ) {
									call Get_Best_Y;
								}
								else {
									Maybe_Y1 = Cur_Window_Rect.Top;
									Maybe_X1 = Cur_Window_Rect.Left;
									Maybe_X2 = Cur_Window_Rect.Right;
									Maybe_Win = Window_Id;
								}
							}
						}
					}
				}
			}
		}
	}
	UpW = Maybe_Win;

None:
	Switch_Window( Tw );
	if ( UpW ) {
	 	Return_Int |= 0x01;
	}
	if ( DownW ) {
	 	Return_Int |= 0x02;
	}
	if ( LeftW ) {
	 	Return_Int |= 0x04;
	}
	if ( RightW ) {
	 	Return_Int |= 0x08;
	}
	if ( Visible_Count == 0 ) {
	 	Return_Int |= 0x80;
	}
	Set_Global_Str( "!SCREEN_SHARE", "/3=" + Str( UpW ) + "/4=" + Str( DownW ) +
			"/2=" + Str( LeftW ) + "/1=" + Str( RightW ) );
	goto Exit;


Get_Best_X:
	Distance_To_Caret = 65535;
	if ((maybe_y1 < cur_caret_pos.y) && (maybe_y2 > cur_caret_pos.y)) {
		distance_to_caret = abs(cur_caret_pos.y - maybe_y1);
		if (abs(cur_caret_pos.y - maybe_y2) < distance_to_caret) {
			distance_to_caret = abs(cur_caret_pos.y - maybe_y2);
		}
	}
	if ((cur_window_rect.top < cur_caret_pos.y) && (cur_window_rect.bottom > cur_caret_pos.y)) {
		if (abs(cur_caret_pos.y - cur_window_rect.top) < distance_to_caret) {
			distance_to_caret = abs(cur_caret_pos.y - cur_window_rect.top);
			maybe_win = window_id;
		}
		if (abs(cur_caret_pos.y - cur_window_rect.bottom) < distance_to_caret) {
			distance_to_caret = abs(cur_caret_pos.y - cur_window_rect.bottom);
			maybe_win = window_id;
		}
	}
	if ( Maybe_Win == Window_Id ) {
		Maybe_X1 = Cur_Window_Rect.Left;
		Maybe_X2 = Cur_Window_Rect.Right;
		Maybe_Y1 = Cur_Window_Rect.Top;
		Maybe_Y2 = Cur_Window_Rect.Bottom;
	}
	ret;


Get_Best_Y:
	Distance_To_Caret = 65535;
	if ((maybe_x1 < cur_caret_pos.x) && (maybe_x2 > cur_caret_pos.x)) {
		distance_to_caret = abs(cur_caret_pos.x - maybe_x1);
		if (abs(cur_caret_pos.x - maybe_x2) < distance_to_caret) {
			distance_to_caret = abs(cur_caret_pos.x - maybe_x2);
		}
	}
	if ((cur_window_rect.left < cur_caret_pos.x) && (cur_window_rect.right > cur_caret_pos.x)) {
		if (abs(cur_caret_pos.x - cur_window_rect.left) < distance_to_caret) {
			distance_to_caret = abs(cur_caret_pos.x - cur_window_rect.left);
			maybe_win = window_id;
		}
		if (abs(cur_caret_pos.x - cur_window_rect.right) < distance_to_caret) {
			distance_to_caret = abs(cur_caret_pos.x - cur_window_rect.right);
			maybe_win = window_id;
		}
	}
	if ( Maybe_Win == Window_Id ) {
		Maybe_X1 = Cur_Window_Rect.Left;
		Maybe_X2 = Cur_Window_Rect.Right;
		Maybe_Y1 = Cur_Window_Rect.Top;
		Maybe_Y2 = Cur_Window_Rect.Bottom;
	}
	ret;


Exit:
	Refresh = Tr;

}  // Screen_Share

macro SwitWin trans2
/*******************************************************************************
															MULTI-EDIT MACRO
Name: SWITWIN

Description:	Brings up a menu of all windows for the purpose of switching
							directly to a new window without toggling through those in
							between

 Parameters:

								Copyright 1994 by American Cybernetics, Inc.
*******************************************************************************/
{
	// ldh <<< Remove when Single Window mode working
	if ( BriefMode ) {
		Rm( "BRIEF^BrBufferList " + MParm_Str );
	}
	else {
	// ldh >>>
		Rm( "WinMenu /WT=Window List" + "/HS=" + WINLIST_HELPLINK +
				"/HE=1/DB=0/DC=1/SW=1" + MParm_Str );
		Redraw;
	}
}  // SwitWin

macro CopyBl trans2 {
/*******************************************************************************
															MULTI-EDIT MACRO
Name: COPYBL

Description:	Brings up a menu of all windows who have a block defined for
							inter-window block copying

								Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	RM( 'WINMENU /WT=Inter-Window Copy/HS=' + WINCOPY_HELPLINK +
			'/HE=0/DB=1/DC=0' + MParm_Str);
	Window_Attr = Window_Attr & 0xFFFE;
	if ( Return_Int != 0 ) {
		Window_Copy( Return_Int );
		if ( Global_Int( "BlockOffAfterPaste" ) ) {
			Block_Off;
		}
	}
}

macro MoveBl trans2 {
/*******************************************************************************
															MULTI-EDIT MACRO
Name: MOVEBL

Description:	Brings up a menu of all windows who have a block defined for
							inter-window block moving

								Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	RM( 'WINMENU /WT=Inter-Window Move/WH=Select window to move from and press <ENTER>, or <ESC> to abort/HS=' +
			WINMOVE_HELPLINK + '/EM=No windows with marked blocks available/HE=0/DB=1/DC=0' + MParm_Str);
	Window_Attr = Window_Attr & 0xFFFE;
	if ( Return_Int != 0 ) {
		Window_Move( Return_Int );
		if ( Global_Int( "BlockOffAfterPaste" ) ) {
			Block_Off;
		}
	}
}

void LinkWin( ) trans2
/*******************************************************************************
															MULTI-EDIT MACRO
Name: LINKWIN

Description:	Brings up a menu of all windows for linking

Parameters:

								Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	int jx, mr;

	MR = Parse_Int('/Y=',MParm_Str);
	if (MR == 0) {
		MR = 2;
	}
	if (link_stat == 0) {
		if (global_str('@DEL_VERIFY_MACRO') != '') {
			rm( global_str('@DEL_VERIFY_MACRO'));
		}
		if (File_Changed) {
			RM('USERIN^CHECKFILE /H=' + LINKWIN_HELPLINK + '/Y=' + str(mr) + '/X=' +
					parse_str('/X=',mparm_str));
			if (return_int <= 0) {
				Return_Int = 0;
				GOTO Exit;
			}
		}
	}

	RM( 'WINMENU /WT=Link Window/WH=Select window to link to and press <ENTER>, or <ESC> to abort/HS=' +
			LINKWIN_HELPLINK + '/HE=0/DB=0/DC=0' + MParm_Str);
	if (Return_Int != 0) {
		Link_Window(Return_Int);
		Return_Int = 1;
		RM('SetWindowNames');
	}
  Window_Attr = Window_Attr & 0xFFFFFFFE;

	return_int = 100;
EXIT:

}

int DelWin(
	int NoDel = Parse_Int( "/NODEL=", MParm_Str ),
	int Mr 		= Parse_Int( "/Y=", MParm_Str ),
	int Bc 		= Parse_int( "/BC=", MParm_Str )
	) trans2
/******************************************************************************
															MULTI-EDIT MACRO
Name: DelWin

Description:	Deletes a window after checking to see if file has been saved

Parameters:
							/NODEL=1  Perform all operations as if the window was
												deleted (like resizing other windows) but do not
												actually delete the window.
              /NSW=1    Do not do special Single Window mode processing

								Copyright 1991-95 by American Cybernetics, Inc.
******************************************************************************/
{
  int OrgWin     = Window_Id;
  int SavRefresh = Refresh;
  int NewWin     = 0;
  int EventFound = Event_Mode & event_Delete_Win;
  int NewFocus   = 0;
  int NoSWin     = Parse_Int( "/NSW=", MParm_Str );
  int Lock       = LockWindowUpdate( Frame_Handle );

  if ( Window_Handle && GetMdiEdit( Cur_Window ) ) {
    NewFocus = GetWindow( Window_Handle, gw_HWndNext );
  }
  if ( Mr == 0 ) {
    Mr = 2;
  }
  Return_Int = false;
  if ( !NoDel && ( Link_Stat == 0 ) ) {
    Rm( "USERIN^CheckFile /H=" );
    if ( Return_Int <= 0 ) {
      Return_Int = false;
      goto Exit;
    }
  }
  Return_Int = true;
  Working;
  Refresh = false;
  if ( NoDel ) {
    Switch_Win_Id( OrgWin );
  }
  else {
    if ( !EventFound ) {
      if ( Screen_Num != 0 ) {
        if ( g_SWinMode && !NoSWin ) {
          NewFocus = SWinSetNextWin( );
        }
        else {
          UnSplitWin( 0, "", _usw_flag_DelWin );
        }
      }
    }
    Delete_Window;
    if ( !EventFound ) {
      if ( NewFocus ) {
        if ( g_SWinMode ) {
          Switch_Win_Id( NewFocus );
        }
        else {
          Switch_Window( GetMDIWindowNum( NewFocus ) );
        }
        NewWin = Window_Id;
      }
    }
  }
  Rm( "FindWin /NM=1" );
  Rm( "SetWindowNames" );
  New_Screen;
  if ( Auto_Arrange_Icons ) {
    Win_Icon_Arrange( );
  }
  Return_Int = NewWin;
  Refresh = SavRefresh;

Exit:
  if ( Lock ) {
    LockWindowUpdate( 0 );
  }
  return ( Return_Int );

}  // DelWin

void Win_Icon_Arrange( ) trans2
/*******************************************************************************
																MULTI_EDIT MACRO

Name: WIN_ICON_ARRANGE

Description:  Arranges window icons at the bottom of the screen.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
  if ( !NoWinResize ) {
    SendMessage( Client_Handle, wm_MdiIconArrange, 0, 0 );
  }
	return ( );

}  // Win_Icon_Arrange

void MakeWin( ) trans2
/*******************************************************************************
															MULTI-EDIT MACRO
Name: MAKEWIN

Description:	Creates a new window after checking to see if the window limit
							has been reached

Parameters:
							/NL=1		Will not load a file or attempt a link.  Use this if you
											just want to create a window with a window name and you'll
											take care of loading a file yourself.

							/L=1		Will cause the new window to be linked to the
											original window if the file is already loaded AND
											the user has requested the file NOT be reloaded.

							/NC=1		Will bypass the creation of the window, and just prompt
											for loading a file and taking care of linking if the file
											is already loaded.

								Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	int  tw1, tw2, jx;

	if (Window_Count >= 100) {
		Error_Level = 1001;
		Goto Exit;
	}
	int nc = parse_int('/NC=', mparm_str);
	int nl = parse_int ('/NL=', mparm_str);

	refresh = FALSE;
	if (nc == 0) {
		tw2 = window_id;
		RM('CreateWindow');
		tw1 = cur_window;
		switch_win_id( tw2);
		refresh = true;
		switch_window( tw1 );
		tw1 = window_id;
		RM('EXTSETUP /PRE=1');
	} else {
		tw1 = window_id;
	}

	if (nl) {
		Goto NL_EXIT;
	}
Bypass_Create:
	RM('MEUTIL1^LOADFILE /X=' + Str(win_x1) + '/Y=' + str(win_y1) + '/E=' + Str(nc == 0));
	tw2 = window_id;
	if (tw2 != tw1) {
		refresh = false;
		jx = cur_window;
		if (switch_win_id( tw1 )) {
			if (caps(file_name) == '?NO-FILE?') {
				if (parse_int('/L=',mparm_str)) {
					link_window( jx );
					make_message('Window linked.');
				} else if (nc == 0) {
					delete_window;
					new_screen;
					if (switch_win_id( tw2 )) {
					}
				}
			}
		}
	}
NL_EXIT:
	RM('SetWindowNames');
Exit:
}

void Zoom( ) trans2
/*******************************************************************************
															 MULTI-EDIT MACRO

NAME:  ZOOM

DESCRIPTION: Replaces the ZOOM macro command.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	int Temp;
  int AWin = SendMessage( Client_Handle, wm_MdiGetActive, 0, &Temp ) ;

	if ( ( Window_Attr & 0x40 ) != 0 ) {
		if ( Temp ) {
      Make_Window_Visible( sw_Maximize );
    }
    else {
			SendMessage( Client_Handle, wm_MdiRestore, Window_Handle, 0 );
    }
		if ( g_SWinMode ) {
			SWinSet( );
		}
    if ( Auto_Arrange_Icons ) {
      Win_Icon_Arrange( );
    }
	}
	else {
		if ( Temp ) {
			SendMessage( Client_Handle, wm_MdiRestore, Window_Handle, 0 );
		}
		else {
      Make_Window_Visible( sw_Maximize );
		}
		if ( g_SWinMode ) {
			SWinSet( );
		}
	}
}  // Zoom

void Minimize( ) trans2
{
  if ( NoWinReSize( ) ) {
    return ( );
  }

	int Temp;
  int AWin = SendMessage( Client_Handle, wm_MdiGetActive, 0, &Temp ) ;

  if ( Temp ) {
//    SendMessage( Client_Handle, wm_SetRedraw, 0, 0);

    int TWin      = Cur_Window;
    int TRefresh  = Refresh;
    int Lock      = LockWindowUpdate( Frame_Handle );

    Refresh = false;

		g_CurWindow = Window_Id;

    Switch_Window( Cur_Window + 1 );
    Rm( "FindWin /NM=1" );
    if ( TWin == Cur_Window ) {
//			if ( g_SWinMode ) {
//				Temp = SWinSetNextWin( );
//				Switch_Win_Id( Temp );
//			}
			SendMessage( Client_Handle, wm_MdiRestore, Window_Handle, 0 );
      Make_Window_Visible( sw_Minimize );
      Temp = 1;
    }
    else {
      Switch_Window( TWin );
			if ( g_SWinMode ) {
				Temp = SWinSetNextWin( );
    		Make_Window_Visible( sw_Minimize );
				Switch_Win_Id( Temp );
			}
			else {
      	Make_Window_Visible( sw_Minimize );
   	//   switch_window (cur_window + 1);
      	Rm( "FindWin /NM=1" );
      	Make_Window_Visible( sw_Maximize );
			}
      Temp = 0;
    }
    Refresh = tRefresh;
//    SendMessage (Client_Handle, WM_SETREDRAW, 1, 0);
//    RedrawWindow (window_handle, 0, 0, RDW_ALLCHILDREN | RDW_INVALIDATE);

  //  if ( temp) {
//      RedrawWindow (frame_handle, 0, 0, RDW_ALLCHILDREN | RDW_INVALIDATE | RDW_UPDATENOW);
  //  }
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
  }

  else {
		if ( g_SWinMode ) {
			Temp = SWinSetNextWin( );
    	Make_Window_Visible( sw_Minimize );
			Switch_Win_Id( Temp );
		}
		else {
    	Make_Window_Visible( sw_Minimize );
    	Rm( "FindWin /NM=1" );
		}
  }
  if ( Auto_Arrange_Icons ) {
    Win_Icon_Arrange( );
  }
	return ( );

}  // Minimize

void Maximize( ) trans2
{

  Make_Window_Visible( sw_Maximize );
	return ( );

}  // Maximize

void MinimizeAll( ) trans2
/******************************************************************************
															 Multi-Edit Macro
																12/4/97 2:39PM

	Function: Minimize all displayed MDI windows

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( NoWinReSize( ) ) {
    return ( );
  }

	int tr = refresh;
	int tid = window_id;
	int jx;

	refresh = false;
	for(jx = 1; jx <= window_count; jx++)
	{
		switch_window( jx );
		if(window_handle && !(window_attr & 0x01))
		{
      make_window_visible (SW_MINIMIZE);
		}
	}

	switch_window(tid);
	refresh = tr;


}  // MinimizeAll

int WinViewCount( ) trans2
/****************** Multi-Edit INTEGER Macro Function ***********************

 NAME:         WinViewCount()

 DESCRIPTION:  Returns the total number of windows that are NOT defined with
							 the $80 attribute.

*****************************07-19-93 10:25am*******************************/
{
	int r = refresh, tw = cur_window,
			count = 0;
	refresh = false;

	do
	{
		switch_window( cur_window + 1 );
		if(!(window_attr & $80))
			++count;
	} while ( cur_window != tw );

	refresh = r;
	return(count);
}

void SplitWin(
	int Split_Size 			= Parse_Int( "/LN#=", MParm_Str ),
	str Direction[ 10 ] = Parse_Str( "/DIR=", MParm_Str ),
	int Win2_Id 				= Parse_Int( "/ID=", MParm_Str )
	) trans2
/*******************************************************************************
																MULTI_EDIT MACRO

Name: SPLITWIN

Description: Splits a window horizontally or vertically.

Parameters:  Prompts the user if no parameters are passed.

						/DIR=str	Direction (str is NOT case sensitive)
									str = Up
									str = Down
									str = Left
									str = Right
						/LN#=n   Number of lines (or columns) in the new window.
									 0 means use half of the original window.
						/ID=     ID of window to split with, bypasses user in put of file
										 name to split with.
						/WL=1 Show window list.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	if ( HexEnabled || FcEnabled) {
		// Do not allow hex mode and fc windows to be further split
		Make_Message( "Can not split this window!" );
		return ( );
	}

	int cur_window_width,
			cur_window_height,
			cur_window_left,
			cur_window_top,
			t_int,
			new_window_left,
			new_window_top,
			window1_left,
			window1_top,
			window1_width,
			window1_height,
			window2_left,
			window2_top,
			window2_width,
			window2_height,
			line_height, font_height, font_width, dfont,
			cur_screen,
			x_offset,
			y_offset,
			tw1,
			tw2,
			j1,
			old_win = cur_window
			;
  int WinZoomed;

	str DirStr = "RIGHTLEFT UP   DOWN ";

	struct TRECT cur_window_rect, client_rect;
	struct TWindowPlacement Twp;


  SetMdiResizeMessages( false );
  if ( !Screen_Num ) {
		// Make window fill client area
    GetClientRect( Client_Handle, &Client_Rect );
    Twp.Length = SizeOf( Twp );
		if ( GetWindowPlacement( Window_Handle, &Twp ) ) {
			Twp.rcNormPos_Left   = 0;
			Twp.rcNormPos_Top    = 0;
      Twp.rcNormPos_Right  = Client_Rect.Right;
      Twp.rcNormPos_Bottom = Client_Rect.Bottom;
			SetWindowPlacement( Window_Handle, &Twp );
		}
  }
	Direction = Caps( Direction );
	if ( Svl( Direction ) == 0 ) {
		if ( Return_Int = SplitWinDlg( "Split Window", 0 ) ) {
			Direction = Remove_Space( Copy( DirStr, ( ( Return_Int - 11 ) * 5 ) + 1, 5 ) );
		}
	}
	Return_Int = true;
	if ( Svl( Direction ) != 0 ) {
		// Check to see if window large enough to be split
		switch ( Direction ) {

			case "UP" :
			case "DOWN" :
				if ( ( Win_Y2 - Win_Y1 ) < 5 ) {
					Return_Int = false;
		 		}
				break;

			case "LEFT" :
			case "RIGHT" :
				if ( ( Win_X2 - Win_X1 ) < 21 ) {
					Return_Int = false;
				}
				break;
		}
		if ( Return_Int == false ) {
			// current window is already too small
			Make_Message( "Window too small to split!" );
			return ( );
		}
    GetClientRect( Window_Handle, &Client_Rect );
    if ( WinZoomed = IsZoomed( Window_Handle ) ) {
      SendMessage( Client_Handle, wm_MdiRestore, Window_Handle, 0 );
		}
    GetWindowRect( Window_Handle, &Cur_Window_Rect );
    Cur_Window_Width  = Cur_Window_Rect.Right - Cur_Window_Rect.Left;
    Cur_Window_Height = Cur_Window_Rect.Bottom - Cur_Window_Rect.Top;

    // Convert coordinates for MoveWindow function
    ScreenToClient( Client_Handle, &Cur_Window_Rect );
    Cur_Window_Left = Cur_Window_Rect.Left;
    Cur_Window_Top  = Cur_Window_Rect.Top;

		if ( Split_Size > 0 ) {
			if ( ( Direction == "LEFT" ) || ( Direction == "RIGHT" ) ) {
				++Split_Size;  // this is to sort of compensate for the space at the left of the window
			}
			int TFont;
			int Xdc;

			struct TTextMetric xTextMetrics;

      // fonts_get(0,tfont,xdc,xdc);
      Get_Window_Font_Handle (0, tfont, xdc, xdc, xdc);

			Xdc = GetDc( window_handle );
			SelectObject( xdc, tfont );
			GetTextMetrics(xDC, &xTextMetrics);
			ReleaseDC(window_handle, xDC);
//      font_height = xTextMetrics.tmHeight;
//      font_width = xTextMetrics.tmAveCharWidth;



			y_offset = ((cur_window_height - (client_rect.bottom - client_rect.top)) +
									(xTextMetrics.tmHeight * split_size));

			x_offset = ((cur_window_width - (client_rect.right - client_rect.left)) +
									(xTextMetrics.tmAveCharWidth * split_size));

			switch ( Direction ) {
				case "UP" :
					window1_left = cur_window_left;
					window1_top = cur_window_top + y_offset;
					window1_width = cur_window_width;
					window1_height = cur_window_height - y_offset;

					window2_left = cur_window_left;
					window2_top = cur_window_top;
					window2_width = cur_window_width;
					window2_height = y_offset;
					break;

				case "DOWN" :
					window1_left = cur_window_left;
					window1_top = cur_window_top;
					window1_width = cur_window_width;
					window1_height = cur_window_height - y_offset;

					window2_left = cur_window_left;
					window2_top = cur_window_top + cur_window_height - y_offset;
					window2_width = cur_window_width;
					window2_height = y_offset;
					break;

				case "LEFT" :
					window1_left = cur_window_left + x_offset;
					window1_top = cur_window_top;
					window1_width = cur_window_width - x_offset;
					window1_height = cur_window_height;

					window2_left = cur_window_left;
					window2_top = cur_window_top;
					window2_width = x_offset;
					window2_height = cur_window_height;
					break;

				case "RIGHT" :
					window1_left = cur_window_left;
					window1_top = cur_window_top;
					window1_width = cur_window_width - x_offset;
					window1_height = cur_window_height;

					window2_left = cur_window_left + cur_window_width - x_offset;
					window2_top = cur_window_top;
					window2_width = x_offset;
					window2_height = cur_window_height;
					break;

				default:
					goto Exit;
					break;
			}
		}
		else {
			switch ( Direction ) {
				case "UP" :
					window1_left = cur_window_left;
					window1_top = cur_window_top + (cur_window_height / 2);
					window1_width = cur_window_width;
          window1_height = cur_window_height / 2 + (cur_window_height % 2);

					window2_left = cur_window_left;
					window2_top = cur_window_top;
					window2_width = cur_window_width;
					window2_height = cur_window_height / 2;
					break;

				case "DOWN" :
					window1_left = cur_window_left;
					window1_top = cur_window_top;
					window1_width = cur_window_width;
					window1_height = cur_window_height / 2;

					window2_left = cur_window_left;
					window2_top = cur_window_top + (cur_window_height / 2);
					window2_width = cur_window_width;
          window2_height = cur_window_height / 2 + (cur_window_height % 2);
					break;

				case "LEFT" :
					window1_left = cur_window_left + (cur_window_width / 2);
					window1_top = cur_window_top;
          window1_width = cur_window_width / 2 + (cur_window_width % 2);
					window1_height = cur_window_height;

					window2_left = cur_window_left;
					window2_top = cur_window_top;
					window2_width = cur_window_width / 2;
					window2_height = cur_window_height;
					break;

				case "RIGHT" :
					window1_left = cur_window_left;
					window1_top = cur_window_top;
					window1_width = cur_window_width / 2;
					window1_height = cur_window_height;

					window2_left = cur_window_left + (cur_window_width / 2);
					window2_top = cur_window_top;
          window2_width = cur_window_width / 2 + (cur_window_width % 2);
					window2_height = cur_window_height;
					break;

				default:
					goto Exit;
					break;
			}
		}
    MoveWindow( Window_Handle, Window1_Left, Window1_Top, Window1_Width,
        Window1_Height, true );
    if ( Screen_Num == 0 ) {
      Screen_Num = Global_Int( "@SCREEN_COUNT" ) + 1;
      if ( Screen_Num <= 1 ) {
        Screen_Num = 2;
      }
      Set_Global_Int( "@SCREEN_COUNT", Screen_Num );
    }
    Cur_Screen = Screen_Num;

    if ( Win2_Id ) {
      Switch_Win_Id( Win2_Id );
    }
    else {
      Rm( "CreateWindow" );
    }
    MoveWindow( Window_Handle, Window2_Left, Window2_Top, Window2_Width,
        Window2_Height, true );
    Screen_Num = Cur_Screen;

    if ( Win2_Id ) {
      goto Exit;
    }

    tw1 = window_id;
    return_int = 0;
    if (parse_int('/WL=', mparm_str)) {
      if( WinViewCount() > 2 ) {
        RM( "WINMENU /WT=Link Window/HE=0/DB=0/DC=0" +
            "/WH=Select window to link to and press <ENTER>, or <ESC> to abort" +
            "/HS=" + LINKWIN_HELPLINK  + MParm_Str);
        if ( Return_Int > 0 ) {
          Link_Window(Return_Int);
          // This is a work-around for a bug in link_window that sets screen
          // num to the same as the window you are linking to.  It should not
          // do this.
          Screen_Num = Cur_Screen;

          Return_Int = 1;
          Rm( "SetWindowNames" );
          Return_Int = 1;
        }
        else
        if (return_int == -2)
        {
          tw2 = window_id;
          j1 = cur_window;
          if (tw2 != tw1) {
            refresh = false;
            if (switch_win_id( tw1 )) {
              if (caps(file_name) == '?NO-FILE?') {
                link_window( j1 );
                make_message( 'Window linked.');
              }
            }
          }
        }
      }
      else
      {
        Rm( "MEUTIL1^LOADFILE /X=" + Str( Win_X1 ) + "/Y=" + Str( Win_Y1 ) );
      }
    }
    if ( Return_Int == 0 ) {
        link_window(old_win);
        make_message( 'Window linked.');
    }
    refresh = false;
    if ( g_WinSort ) {
      Rm( "SortWindows" );
    }
    else {
      Rm( "SetWindowNames" );
    }
		Return_Int = 1;
	}
	else {
		Return_Int = 0;
	}

Exit:
  SetMdiResizeMessages( true );

}  // SplitWin

int UnSplitWin(
	int Win2Id 					= Parse_Int( "/ID=", MParm_Str ),
	str Direction[ 10 ] = Parse_Str( "/DIR=", MParm_Str ),
	int Flags			 			= Parse_Int( "/F=", MParm_Str )
  ) trans2
/******************************************************************************
															 Multi-Edit Macro
																9/20/95 3:12PM

  Function:
  Entry   :
  Exit    :
  Globals :
  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int Result = false;
	int Resize;
	int Jx;
	int DoRemove;
  int Lock;

	struct TWindowPlacement OrgTwp;
	struct TWindowPlacement CurTwp;
	struct TWinSplits				WinSplits;

	if ( Screen_Num != 0 ) {

		int ActiveWinId	= Window_Id;
		int SavRefresh	= Refresh;
		int ResetScrNum = false;
		int Win1Id;
		int Edge;

		Refresh = false;
    Lock    = LockWindowUpdate( Frame_Handle );
		if ( GetWinSplits( WinSplits ) < 3 ) {
			ResetScrNum = true;
		}
    OrgTwp.Length = SizeOf( OrgTwp );
    CurTwp.Length = SizeOf( CurTwp );
    SetMdiResizeMessages( false );
		if ( Switch_Win_Id( Win2Id ) ) {
			GetWindowPlacement( Window_Handle, &OrgTwp );
			if ( ResetScrNum ) {
				Screen_Num = 0;
			}
			Switch_Win_Id( ActiveWinId );
			GetWindowPlacement( Window_Handle, &CurTwp );
			if ( ResetScrNum ) {
				Screen_Num = 0;
			}
			Jx = 0;
			call CheckResize;
			if ( Result ) {
				SetWindowPlacement( Window_Handle, &CurTwp );
			}
		}
		else {
			if ( WinSplits.Count > 1 ) {
				if ( Flags & _usw_flag_DelWin ) {
					GetWindowPlacement( Window_Handle, &OrgTwp );
					if ( ResetScrNum ) {
						Screen_Num = 0;
					}
					Resize = _usr_None;
					for ( Jx = 0; Jx < WinSplits.Count; ++Jx ) {
						if ( Switch_Win_Id( WinSplits.WinIds[ Jx ] ) ) {
							GetWindowPlacement( Window_Handle, &CurTwp );
							if ( ResetScrNum ) {
								Screen_Num = 0;
							}
							call CheckResize;
						}
					}
					switch ( Resize ) {

						case _usr_None :
							break;

						case _usr_Left :
						case _usr_Right :
						case _usr_Up :
						case _usr_Down :
							for ( Jx = 0; Jx < WinSplits.Count; ++Jx ) {
								if ( WinSplits.Resize[ Jx ] ) {
									if ( Switch_Win_Id( WinSplits.WinIds[ Jx ] ) ) {
										GetWindowPlacement( Window_Handle, &CurTwp );
										switch ( WinSplits.Resize[ Jx ] ) {

											case _usr_Left :
												CurTwp.rcNormPos_Left = OrgTwp.rcNormPos_Left;
												break;

											case _usr_Right :
												CurTwp.rcNormPos_Right = OrgTwp.rcNormPos_Right;
												break;

											case _usr_Up :
												CurTwp.rcNormPos_Top = OrgTwp.rcNormPos_Top;
												break;

											case _usr_Down :
												CurTwp.rcNormPos_Bottom = OrgTwp.rcNormPos_Bottom;
												break;
										}
										SetWindowPlacement( Window_Handle, &CurTwp );
									}
								}
							}
							break;

						case _usr_LeftRight :
						case _usr_UpDown :

							int LeftUpFnd 	 = 0;
							int RightDownFnd = 0;

							Edge = 0;
							for ( Jx = 0; Jx < WinSplits.Count; ++Jx ) {
								switch ( WinSplits.Resize[ Jx ] ) {

									case _usr_Left :
									case _usr_Up :
										if ( !LeftUpFnd ) {
											Edge += WinSplits.Edge[ Jx ];
											++LeftUpFnd;
										}
										break;

									case _usr_Right :
									case _usr_Down :
										if ( !RightDownFnd ) {
											Edge += WinSplits.Edge[ Jx ];
											++RightDownFnd;
										}
										break;
								}
							}
							Edge = Edge / 2;

							for ( Jx = 0; Jx < WinSplits.Count; ++Jx ) {
								if ( WinSplits.Resize[ Jx ] ) {
									if ( Switch_Win_Id( WinSplits.WinIds[ Jx ] ) ) {
										GetWindowPlacement( Window_Handle, &CurTwp );
										switch ( WinSplits.Resize[ Jx ] ) {

											case _usr_Left :
												CurTwp.rcNormPos_Left = Edge;
												break;

											case _usr_Right :
												CurTwp.rcNormPos_Right = Edge;
												break;

											case _usr_Up :
												CurTwp.rcNormPos_Top = Edge;
												break;

											case _usr_Down :
												CurTwp.rcNormPos_Bottom = Edge;
												break;
										}
										SetWindowPlacement( Window_Handle, &CurTwp );
									}
								}
							}
							break;

						default:

					}
					Switch_Win_Id( ActiveWinId );
				}
				else {
					if ( HexEnabled || FcEnabled ) {
						Make_Message( "Can't delete edge from this window." );
					}
					else {

						str DirStr = "RIGHTLEFT UP   DOWN ";

						Direction = Caps( Direction );
						Rm( "Screen_Share" );
						if ( Return_Int & 0x7F ) {
              if ( Svl( Direction ) == 0 ) {
                switch ( Return_Int ) {
                  case 1 :
                    Direction = "UP";
                    break;

                  case 2 :
                    Direction = "DOWN";
                    break;

                  case 4 :
                    Direction = "LEFT";
                    break;

                  case 8 :
                    Direction = "RIGHT";
                    break;
                }
              }
							if ( Svl( Direction ) != 0 ) {
								Jx = XPos( Direction, DirStr, 1 );
								if ( Jx ) {
									Jx = ( Jx / 5 ) + 11;
								}
							}
							else {
								Jx = SplitWinDlg( "Edge to delete", Return_Int );
							}
							if ( Jx != 0 ) {
								Jx -= 10;
								Switch_Win_Id( Parse_Int( "/" + Str( Jx ) + "=",
										Global_Str( "!Screen_Share" ) ) );
								UnSplitWin( 0, "", _usw_flag_DelWin );
								if ( Link_Stat ) {
									Delete_Window;
								}
								Switch_Win_Id( ActiveWinId );
							}
						}
					}
				}
			}
		}
    if ( g_SWinMode && ( Screen_Num == 0 ) ) {
      SendMessage( Client_Handle, wm_MdiMaximize, Window_Handle, 0 );
    }
    SetMdiResizeMessages( true );
    if ( Lock ) {
      LockWindowUpdate( 0 );
    }
		Refresh = SavRefresh;
	}
	return ( Return_Int = Result );

// **** Internal routines ****


CheckResize:
	Result = false;
	WinSplits.Resize[ Jx ] = _usr_None;
	WinSplits.Edge[ Jx ] 	 = 0;
	WinSplits.NewPos[ Jx ] = 0;
	if ( CurTwp.rcNormPos_Left == OrgTwp.rcNormPos_Right ) {
		if ( !( CurTwp.rcNormPos_Top < OrgTwp.rcNormPos_Top ) &&
				!( CurTwp.rcNormPos_Bottom > OrgTwp.rcNormPos_Bottom ) ) {
			// Expand left
      if ( !( Resize & ( _usr_Down | _usr_Up ) ) ) {
        Resize |= _usr_Left;
        WinSplits.Resize[ Jx ] = _usr_Left;
        WinSplits.Edge[ Jx ]   = CurTwp.rcNormPos_Right;
        WinSplits.NewPos[ Jx ] = OrgTwp.rcNormPos_Left;
        CurTwp.rcNormPos_Left  = OrgTwp.rcNormPos_Left;
        Result = true;
      }
		}
	}
	else if ( CurTwp.rcNormPos_Right == OrgTwp.rcNormPos_Left ) {
		if ( !( CurTwp.rcNormPos_Top < OrgTwp.rcNormPos_Top ) &&
				!( CurTwp.rcNormPos_Bottom > OrgTwp.rcNormPos_Bottom ) ) {
			// Expand right
      if ( !( Resize & ( _usr_Down | _usr_Up ) ) ) {
        Resize |= _usr_Right;
        WinSplits.Resize[ Jx ] = _usr_Right;
        WinSplits.Edge[ Jx ]   = CurTwp.rcNormPos_Left;
        WinSplits.NewPos[ Jx ] = OrgTwp.rcNormPos_Right;
        CurTwp.rcNormPos_Right = OrgTwp.rcNormPos_Right;
        Result = true;
      }
		}
	}
	else if ( CurTwp.rcNormPos_Top == OrgTwp.rcNormPos_Bottom ) {
		if ( !( CurTwp.rcNormPos_Left < OrgTwp.rcNormPos_Left ) &&
				!( CurTwp.rcNormPos_Right > OrgTwp.rcNormPos_Right ) ) {
			// Expand up
      if ( !( Resize & ( _usr_Left | _usr_Right ) ) ) {
        Resize |= _usr_Up;
        WinSplits.Resize[ Jx ] = _usr_Up;
        WinSplits.Edge[ Jx ]   = CurTwp.rcNormPos_Bottom;
        WinSplits.NewPos[ Jx ] = OrgTwp.rcNormPos_Top;
        CurTwp.rcNormPos_Top   = OrgTwp.rcNormPos_Top;
        Result = true;
      }
		}
	}
	else if ( CurTwp.rcNormPos_Bottom == OrgTwp.rcNormPos_Top ) {
		if ( !( CurTwp.rcNormPos_Left < OrgTwp.rcNormPos_Left ) &&
				!( CurTwp.rcNormPos_Right > OrgTwp.rcNormPos_Right ) ) {
      // Expand down
      if ( !( Resize & ( _usr_Left | _usr_Right ) ) ) {
        Resize |= _usr_Down;
        WinSplits.Resize[ Jx ]  = _usr_Down;
        WinSplits.Edge[ Jx ]    = CurTwp.rcNormPos_Top;
        WinSplits.NewPos[ Jx ]  = OrgTwp.rcNormPos_Bottom;
        CurTwp.rcNormPos_Bottom = OrgTwp.rcNormPos_Bottom;
        Result = true;
      }
		}
	}
	ret;

}  // UnSplitWin

void WinCustomize( ) trans2 {
/******************************************************************************
 * Allow  for customization of the MDI window for attached to current ME Buffer
 *
 *
 *****************************************************************************/
	int jx, jy, id;
	int flags, k1, k2;
	str tstr1, tstr2;
	int numItems;
  int hSysMenu;
	str sMenuText [80];
	str passedstr = global_str('ACTIVE_MDI');

	if ( passedstr == '' )
		passedstr = 'MDI';

	if ( window_handle )
	{
    hSysMenu = GetSystemMenu (window_handle, FALSE);

    if ( hSysMenu != 0)
    {
      numItems =  GetMenuItemCount (hSysMenu);
      if((numItems > 0) && (numItems < 32000))
      {
        jy = 0;
        for ( jx = 0; jx < numItems; jx++ )
        {
          id = GetMenuItemID (hSysMenu, jy);
          switch (id )
          {
            case SC_CLOSE :
              if (Wcmd_Find (0, Global_Int ("~CLOSE_WCMD_ID"), flags, k1, k2, tstr1, tstr2)) {
                if ( k1 | k2 )
                {
                  tstr1 = "&Close\t" + Make_Key_Name (k1 | (k2 << 8));
                  ModifyMenu (hSysMenu, jy, MF_STRING | MF_BYPOSITION, id, tstr1);
                }
              }
              jy++;
              break;
            case SC_MINIMIZE :
              if (Wcmd_Find (0, Global_Int ("~MIN_WCMD_ID"), flags, k1, k2, tstr1, tstr2)) {
                if ( k1 | k2 )
                {
                  tstr1 = "Mi&nimize\t" + Make_Key_Name (k1 | (k2 << 8));
                  ModifyMenu (hSysMenu, jy, MF_STRING | MF_BYPOSITION, id, tstr1);
                }
              }
              jy++;
              break;
            case SC_MAXIMIZE :
              if (Wcmd_Find (0, Global_Int ("~MAX_WCMD_ID"), flags, k1, k2, tstr1, tstr2)) {
                if ( k1 | k2 )
                {
                  tstr1 = "Ma&ximize\t" + Make_Key_Name (k1 | (k2 << 8));
                  ModifyMenu (hSysMenu, jy, MF_STRING | MF_BYPOSITION, id, tstr1);
                }
              }
              jy++;
              break;
            case SC_RESTORE :
              if (Wcmd_Find (0, Global_Int ("~RESTORE_WCMD_ID"), flags, k1, k2, tstr1, tstr2)) {
                if ( k1 | k2 )
                {
                  tstr1 = "&Restore\t" + Make_Key_Name (k1 | (k2 << 8));
                  ModifyMenu (hSysMenu, jy, MF_STRING | MF_BYPOSITION, id, tstr1);
                }
              }
              jy++;
              break;
            case SC_MOVE :
              if (Wcmd_Find (0, Global_Int ("~MOVE_WCMD_ID"), flags, k1, k2, tstr1, tstr2)) {
                if ( k1 | k2 )
                {
                  tstr1 = "&Move\t" + Make_Key_Name (k1 | (k2 << 8));
                  ModifyMenu (hSysMenu, jy, MF_STRING | MF_BYPOSITION, id, tstr1);
                }
              }
              jy++;
              break;
            case SC_SIZE :
              if (Wcmd_Find (0, Global_Int ("~SIZE_WCMD_ID"), flags, k1, k2, tstr1, tstr2)) {
                if ( k1 | k2 )
                {
                  tstr1 = "&Size\t" + Make_Key_Name (k1 | (k2 << 8));
                  ModifyMenu (hSysMenu, jy, MF_STRING | MF_BYPOSITION, id, tstr1);
                }
              }
              jy++;
              break;
            case 0 :
              jy++;
              break;
            default:
              DeleteMenu ( hSysMenu, jy, MF_BYPOSITION);
          }
        }

        tstr2 = WCmdMapName;
        CreateMenuFromDBEx(tstr2, passedstr, MENU_PopUp, hSysMenu);
      }
    //  DrawMenuBar (hSysMenu);
    }
    else
    {
      beep;
    }

    if (g_DefaultRuler) // if ruler to default on
    {
      if ( window_name != "OUTPUT")
      {
        RulerOn (cur_window);
      }
    }
    else if ( g_DefaultAllRuler ) // default all control
    {
      int jx;
      int t_win = cur_window;
      int t_refresh = refresh;
      refresh = False;
      // Check for any window with ruler on, if so we will turn on
      for ( jx = 1; jx <= Window_Count; jx++ )
      {
        switch_window (jx);
        if ( window_name != "OUTPUT")
        {
          if ( window_handle && (RulerStatus(jx) != 0))
          {
            break;
          }
        }
      }
      switch_window (t_win);
      refresh = t_refresh;
      if ( jx <= Window_Count )
      {
        RulerOn (cur_window);
      }
    }
	}
}


void WOrganize( int Op = Parse_Int( "/M=", MParm_Str ) ) trans2
/*******************************************************************************
																MULTI_EDIT MACRO

Name:				WOrganize

Description:	Organizes all non hidden windows on the screen by either
							cascading, tiling or minimizing them.

Parameters:   /M=0		Cascade
							/M=1    Tile vertical
							/M=2		Minimize
							/M=3    Tile horizontal

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
  if ( NoWinReSize( ) ) {
    return ( );
  }

  switch (op)
	{
		case 0 :
			SendMessage (client_handle, WM_MDICASCADE, 0, 0);
			break;
		case 1 :
			SendMessage (client_handle, WM_MDITILE, MDITILE_VERTICAL, 0);
			break;
		case 2 :
			break;
		case 3 :
			SendMessage (client_handle, WM_MDITILE, MDITILE_HORIZONTAL, 0);
			break;
	}
}  // WOrganize

void WinOp( int Op = Parse_Int( "/T=", MParm_Str ) ) trans2
/*******************************************************************************
																MULTI_EDIT MACRO

Name: WINOP

Description:  Performs various window operations

Parameters:		/T=0	Create window
							/T=1  Delete window
							/T=2  Hide window
							/T=3  Window list
							/T=4  Split window
							/T=5  Resize window
							/T=6  Link window
							/T=7  Unlink window
							/T=8  Zoom window
							/T=9  Delete all windows
							/T=10 Minimize Window
              /T=11 Maximize Window
              /T=12 Minimze All Windows
              /T=14 Unsplit Window
              /T=15 Window Customize

               (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************************/
{
  int Tt, OldWin = Window_Id;
  int treturn_int = return_int;
  str treturn_str[max_line_length] = return_str;
  int tr = refresh;
  int scid = GetSysCmdWid();

  if( scid )
  {
    if(scid != window_id)
    {
      refresh = false;
      switch_window(scid);
    }
    else
    {
      scid = 0;
    }
  }

	switch ( Parse_Int( "/T=", MParm_Str ) ) {
		case 0 :
			Rm( "MakeWin" );
			break;

		case 1 :
			Rm( "DelWin " + MParm_Str );
			break;

		case 2 :
      if ( g_SWinMode ) {
        Tt = SWinSetNextWin( );
        if ( Link_Stat ) {
          Delete_Window;
        }
        else {
          Window_Attr |= _wa_Hidden;
          Make_Window_Visible( 0 );
        }
        Switch_Win_Id( Tt );
			}
			else {
				Window_Attr |= _wa_Hidden;
				Make_Window_Visible( 0 );
				Rm( "FindWin /NM=1" );
			}
			break;

		case 3 :
			Rm( "SwitWin " + MParm_Str );
			break;

		case 4 :
      Rm( "SplitWin /WL=" + Str( !g_SWinMode ) );
			break;

		case 5 :
			// Mod_Win(0,0,0);
			break;

		case 6 :
			if ( !BriefMode ) {
				Rm( "Linkwin " + MParm_Str );
			}
			break;

		case 7 :
			if ( !BriefMode ) {
				Unlink_Window;
			}
			break;

		case 8 :
			Zoom( );
			break;

		case 9 :
			do {
				Tt = Window_Count;
				DelWin( 0, 0, 0 );
			}	while ( Tt > Window_Count );
			break;

		case 10 :
			Minimize( );
			break;

		case 11 :
			Maximize( );
			break;

    case 12 :
      Tt = Window_Count;
      do {
        Switch_Window( Tt );
        if ( !( Window_Attr & _wa_System ) && !( Window_Attr & _wa_Hidden ) ) {
          Minimize( );
        }
        Tt--;
      } while ( Tt > 0 );
      Switch_Win_Id( OldWin );
      break;

    case 14 :                           // Unsplit
      UnSplitWin( 0, "", 0 );
      break;

		case 15 :
			WinCustomize( );
			break;
	}
  if ( ScId ) {
    Refresh = Tr;
    Switch_Window( OldWin );
  }

  Return_Int = TReturn_Int;
  Return_Str = TReturn_Str;

}  // WinOp

void SortWindows( int WinSort = Parse_Int( "/S=", MParm_Str ) ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 24-Jul-97  16:02

	Function: Sort windows based upon the WinSort global variable.  Can sort
						by Filename, Path or Extension.

	Entry		: int WinSort			- Flag to override the "Auto sort windows setting
															in configure.  														( /S= )
							_ws_Off					- Use "Auto sort windows" setting from configure
							_ws_File				- Sort by filename
							_ws_Path				- Sort by path
							_ws_Ext					- Sort by extension

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( WinSort == 0 ) {
		WinSort	= g_WinSort;
		if ( WinSort == 0 ) {
      return ( );
    }
	}

	int OrgWin 			= Window_Id;
	int SavRefresh 	= Refresh;
	int Jx;
	int FirstWin;
	int LastWin;
	int CurWin;
	int LastSwap = 1;
	int Swap;

	str FName;
	str TStr;
	str TStr2;

	Refresh = false;
	Jx = Window_Count + 1;
	FirstWin = LastSwap;
	call PrevWin;
	if ( Jx ) {
		LastWin = Jx;
		while ( true ) {
			CurWin = LastWin;
			FirstWin = LastSwap;
			LastSwap = 0;
			Jx = LastWin;
			while ( CurWin > FirstWin ) {
				Switch_Window( CurWin );
				FName = File_Name;
				call PrevWin;
				if ( Jx == 0 ) {
					break;
				}
				call DoCompare;
				if ( Swap ) {
					SwapWindows( CurWin, Jx );
					LastSwap = CurWin;
				}
				CurWin = Jx;
			}
			if ( LastSwap == 0 ) {
				break;
			}
		}
	}
	Switch_Win_Id( OrgWin );
	Rm( "SetWindowNames" );
  TabWindow_Redraw( );
	Refresh = SavRefresh;
	return ( );

// Internal routines


PrevWin:
	while ( --Jx >= FirstWin ) {
		Switch_Window( Jx );
		if ( !( Window_Attr & _wa_System ) ) {
			break;
		}
	}
	if ( Jx < FirstWin ) {
		Jx = 0;
	}
	ret;


DoCompare:
	Swap = false;
	switch ( WinSort ) {

		case _ws_File:
			TStr = Caps( Truncate_Path( FName ) );
			TStr2 = Caps( Truncate_Path( File_Name ) );
			Swap = TStr < TStr2;
			if ( !Swap ) {
				if ( TStr == TStr2 ) {
					TStr = Caps( Get_Path( FName ) );
					TStr2 = Caps( Get_Path( File_Name ) );
					Swap = TStr < TStr2;
				}
			}
			break;

		case _ws_Path :
			TStr = Caps( Get_Path( FName ) );
			TStr2 = Caps( Get_Path( File_Name ));
			Swap = TStr < TStr2;
			if ( !Swap ) {
				if ( TStr == TStr2 ) {
					TStr = Caps( Truncate_Path( FName ) );
					TStr2 = Caps( Truncate_Path( File_Name ) );
					Swap = TStr < TStr2;
				}
			}
			break;

		case _ws_Ext :
			TStr = Caps( Get_Extension( FName ) );
			TStr2 = Caps( Get_Extension( File_Name ) );
			Swap = TStr < TStr2;
			if ( !Swap ) {
				if ( TStr == TStr2 ) {
					TStr = Caps( Truncate_Path( FName ) );
					TStr2 = Caps( Truncate_Path( File_Name ) );
					Swap = TStr < TStr2;
				}
			}
			break;
	}
	ret;

}  // SortWindows

int SpecialWindow( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 01-Dec-97  14:40

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{

	Return_Int = ( ( Window_Name == "BUFFER" ) || FcEnabled( ) || HexEnabled( ) );
	return ( Return_Int );

}  // SpecialWindow

int SetCurWindow( ) trans2
/******************************************************************************
															 Multi-Edit Macro
																9/13/95 4:54PM

  Function:
  Entry   :
  Exit    :
  Globals :
  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	if ( !SpecialWindow && ( Caps( File_Name ) != "?NO-FILE?" ) ) {
		g_CurWindow = Window_Id;
	}
}  // SetCurWindow

void SWinSelect(
	int NextWin,
	str Params
  ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Oct-97  13:00

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
//  if ( HexEnabled || FcEnabled ) {
  if ( SpecialWindow( ) ) {
		return ( );
	}
  if ( Parse_Int( "/SW=", Params ) ) {
    if ( Screen_Num && Link_Stat ) {
      return ( );
    }
  }

	int SRefresh	= Refresh;
	int OrgWin 		= Window_Id;
	int	WinZoomed	= IsZoomed( Window_Handle );
	int Linked		= false;
  int SBufferId = 0;
	int SScreen_Num;

	struct TWindowPlacement Twp;
	struct TRect 						ClientRect;

	Refresh = false;
	// Switch to previous window
	Switch_Win_Id( g_CurWindow );
//DebugLog( 0, "SWinSelect", "F=%s WA=%x SN=%d", File_Name, Window_Attr, Screen_Num );

	if ( HexEnabled || FcEnabled ) {
		Switch_Win_Id( OrgWin );
		Refresh = SRefresh;
		return ( );
	}
  SetMdiResizeMessages( false );
  Twp.Length = SizeOf( Twp );
	GetWindowPlacement( Window_Handle, &Twp );

	if ( SScreen_Num = Screen_Num ) {
		Screen_Num = 0;
		if ( Linked = Link_Stat ) {
      SBufferId = Buffer_Id;
			Delete_Window;
		}
	}
	Switch_Win_Id( OrgWin );
  if ( Linked ) {
    if ( SBufferId == Buffer_Id ) {
//      Refresh = true;
      if ( NextWin ) {
        Rm( "NextWin /NSW=1" + Params );
      }
      else {
        Rm( "LastWin /NSW=1" + Params );
      }
//      Refresh = false;
    }
  }
	if ( SScreen_Num ) {
		if ( Screen_Num ) {
			OrgWin = Cur_Window;
			Create_Window;
      Screen_Num = SScreen_Num;
      Make_Window_Visible( 1 );
			Link_Window( OrgWin );
			SwapWindows( Cur_Window, OrgWin );
			Switch_Window( OrgWin );
      SetWindowPlacement( Window_Handle, &Twp );
      SortWindows( 0 );
		}
    else {
      SetWindowPlacement( Window_Handle, &Twp );
      Screen_Num = SScreen_Num;
    }
	}
	else {
		// Make window fill client area
		GetClientRect( Client_Handle, &ClientRect );
		if ( GetWindowPlacement( Window_Handle, &Twp ) ) {
			Twp.rcNormPos_Left   = 0;
			Twp.rcNormPos_Top    = 0;
			Twp.rcNormPos_Right  = ClientRect.Right;
			Twp.rcNormPos_Bottom = ClientRect.Bottom;
			SetWindowPlacement( Window_Handle, &Twp );
      if ( WinZoomed ) {
        SendMessage( Client_Handle, wm_MdiMaximize, Window_Handle, 0 );
      }
      else {
        SendMessage( Client_Handle, wm_MdiRestore, Window_Handle, 0 );
      }
		}
	}
  SetMdiResizeMessages( true );
	Rm( "SetWindowNames" );
	Refresh = SRefresh;

}  // SWinSelect

void SWinSet( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Oct-97  13:00

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( Screen_Num ) {
    // Window is already visible or is a special window, so we are done
    return ( );
  }

	int SRefresh		 = Refresh;
	int OrgWin 			 = Window_Id;
	int	WinZoomed		 = IsZoomed( Window_Handle );
	int SScreen_Num;

	struct TWindowPlacement Twp;
	struct TRect 						ClientRect;

	Refresh = false;
	// Switch to previous window
	Switch_Win_Id( g_CurWindow );
//Make_Message( File_Name + " WA=" + Hex_Str( Window_Attr ) + " SN=" + Str( Screen_Num ) );

  SetMdiResizeMessages( false );
  Twp.Length = SizeOf( Twp );
	GetWindowPlacement( Window_Handle, &Twp );
	if ( SScreen_Num = Screen_Num ) {
		Screen_Num = 0;
	}
	Switch_Win_Id( OrgWin );
	if ( SScreen_Num ) {
		SetWindowPlacement( Window_Handle, &Twp );
		SendMessage( Client_Handle, wm_MdiRestore, Window_Handle, 0 );
		Screen_Num = SScreen_Num;
	}
	else {
		// Make window fill client area
		GetClientRect( Client_Handle, &ClientRect );
		if ( GetWindowPlacement( Window_Handle, &Twp ) ) {
			Twp.rcNormPos_Left   = 0;
			Twp.rcNormPos_Top    = 0;
			Twp.rcNormPos_Right  = ClientRect.Right;
			Twp.rcNormPos_Bottom = ClientRect.Bottom;
			SetWindowPlacement( Window_Handle, &Twp );
		}
		if ( WinZoomed ) {
			SendMessage( Client_Handle, wm_MdiMaximize, Window_Handle, 0 );
		}
		else {
			SendMessage( Client_Handle, wm_MdiRestore, Window_Handle, 0 );
		}
	}
  SetMdiResizeMessages( true );
	Refresh = SRefresh;

}  // SWinSet

int GetWinSplits( struct TWinSplits WinSplits ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Dec-97  13:43

	Function: Get the number of windows sharing a Screen_Num and their Window_Ids
	Entry   : `entry`
	Exit    : int					The number of shared windows
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
 	WinSplits.Count = 0;
	if ( Screen_Num != 0 ) {

		int SRefresh 		= Refresh;
		int OrgWin	 		= Window_Id;
		int SScreen_Num = Screen_Num;

		Refresh = false;
		do {
			Switch_Window( Cur_Window + 1 );
			if ( Screen_Num == SScreen_Num ) {
				WinSplits.WinIds[ WinSplits.Count ] = Window_Id;
				++WinSplits.Count;
			}
		} while ( Window_Id != OrgWin );
		Refresh = SRefresh;
	}
	return ( WinSplits.Count );

}  // GetWinSplits

int SWinSetNextWin( ) trans2
/******************************************************************************
															 Multi-Edit Macro
                               03-Apr-98  15:53

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Result;

	g_CurWindow = Window_Id;
  do {
    Result = Cur_Window;
    Switch_Window( Cur_Window + 1 );
    Rm( "FindWin /NM=1" );
  } while ( Screen_Num && ( Window_Id != g_CurWindow ) );
  if ( Window_Id == g_CurWindow ) {
    Switch_Window( Result );
    Create_Window;
    Make_Window_Visible( 1 );
    Link_Window( Result );
    Screen_Num = 0;
  }
	Result = Window_Id;
  SWinSet( );
	Switch_Win_Id( g_CurWindow );
	return ( Result );

}  // SWinSetNextWin

void Mew_MdiResize( ) trans2
/******************************************************************************
                               Multi-Edit Macro
                               05-Feb-98  10:35

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int WinNum   = Parse_Int( "/WN=", MParm_Str );
  int OWinPos  = Parse_Int( "/OWP=", MParm_Str );
  int NWinPos  = Parse_Int( "/NWP=", MParm_Str );
  int SRefresh = Refresh;
  int WinId;
  int Jx;
  int ORight;
  int OBottom;
  int NRight;
  int NBottom;

  struct TWindowPos       Owp;
  struct TWindowPos       Nwp;
  struct TWinSplits       WinSplits;
	struct TWindowPlacement Twp;

  CopyMem( OWinPos, &Owp, SizeOf( Owp ) );
  CopyMem( NWinPos, &Nwp, SizeOf( Nwp ) );

//  if ( ( Owp.Wnd == Nwp.Wnd ) && ( ( Nwp.Flags & swp_NoSize ) == 0 ) ) {
  if ( Owp.Wnd == Nwp.Wnd ) {
    if ( ( Owp.X < 0 ) || ( Nwp.X < 0 ) ) {
      return ( );
    }
    Refresh = false;
    if ( GetWinSplits( WinSplits ) ) {
      SetMdiResizeMessages( false );
      WinId = Window_Id;
      ORight  = Owp.Cx + Owp.X;
      OBottom = Owp.Cy + Owp.Y;
      NRight  = Nwp.Cx + Nwp.X;
      NBottom = Nwp.Cy + Nwp.Y;
      Twp.Length = SizeOf( Twp );
      for ( Jx = 0; Jx < WinSplits.Count; ++Jx ) {
        Switch_Win_Id( WinSplits.WinIds[ Jx ] );
        if ( GetWindowPlacement( Window_Handle, &Twp ) ) {
          if ( ( ( Owp.X + 5 ) > Twp.rcNormPos_Right ) &&
              ( ( Owp.X - 5 ) < Twp.rcNormPos_Right ) ) {
            // Adjust right edge
            Twp.rcNormPos_Right = Nwp.X;
          }
          else if ( ( ( Owp.X + 5 ) > Twp.rcNormPos_Left ) &&
              ( ( Owp.X - 5 ) < Twp.rcNormPos_Left ) ) {
            // Adjust commom left edge
            Twp.rcNormPos_Left = Nwp.X;
          }
          if ( ( ( ORight + 5 ) > Twp.rcNormPos_Left ) &&
              ( ( ORight - 5 ) < Twp.rcNormPos_Left ) ) {
            // Adjust left edge
            Twp.rcNormPos_Left = NRight;
          }
          else if ( ( ( ORight + 5 ) > Twp.rcNormPos_Right ) &&
              ( ( ORight - 5 ) < Twp.rcNormPos_Right ) ) {
            Twp.rcNormPos_Right = NRight;
          }
          if ( ( ( Owp.Y + 5 ) > Twp.rcNormPos_Bottom ) &&
              ( ( Owp.Y - 5 ) < Twp.rcNormPos_Bottom ) ) {
            // Adjust bottom edge
            Twp.rcNormPos_Bottom = Nwp.Y;
          }
          else if ( ( ( Owp.Y + 5 ) > Twp.rcNormPos_Top ) &&
              ( ( Owp.Y - 5 ) < Twp.rcNormPos_Top ) ) {
            // Adjust common top edge
            Twp.rcNormPos_Top = Nwp.Y;
          }
          if ( ( ( OBottom + 5 ) > Twp.rcNormPos_Top ) &&
              ( ( OBottom - 5 ) < Twp.rcNormPos_Top ) ) {
            // Adjust top edge
            Twp.rcNormPos_Top = NBottom;
          }
          else if ( ( ( OBottom + 5 ) > Twp.rcNormPos_Bottom ) &&
              ( ( OBottom - 5 ) < Twp.rcNormPos_Bottom ) ) {
            // Adjust common bottom edge
            Twp.rcNormPos_Bottom = NBottom;
          }
          SetWindowPlacement( Window_Handle, &Twp );
        }
      }
      Switch_Win_Id( WinId );
      SetMdiResizeMessages( true );
    }
    Refresh = SRefresh;
  }
}  // Mew_MdiResize

#define _max_Screens      40

#define _doneNone         0
#define _doneLeft         1
#define _doneRight        2
#define _doneTop          4
#define _doneBottom       8

#define _g_ScrList        "!ScrList_"

structure TResizeData {
  int Count;
  int WinId[ _max_Splits ];
  int Screen[ _max_Splits ];
  int Left[ _max_Splits ];
  int Right[ _max_Splits ];
  int Top[ _max_Splits ];
  int Bottom[ _max_Splits ];
  int Flags[ _max_Splits ];
  int NLeft[ _max_Splits ];
  int NRight[ _max_Splits ];
  int NTop[ _max_Splits ];
  int NBottom[ _max_Splits ];
}

structure TScreenData {
  int Count;
  int Screen[ _max_Screens ];
  int WinCnt[ _max_Screens ];
  int Left[ _max_Screens ];
  int Right[ _max_Screens ];
  int Top[ _max_Screens ];
  int Bottom[ _max_Screens ];
}

void Mew_ClientResize( ) trans2
/******************************************************************************
                               Multi-Edit Macro
                               12-Feb-98  15:39

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( !g_CWResize ) {
    return ( );
  }

  int NWidth     = Parse_Int( "/NW=", MParm_Str );
  int NHeight    = Parse_Int( "/NH=", MParm_Str );
  int SavRefresh = Refresh;
  int WindowId   = Window_Id;
  int DHeight;
  int DWidth;
  int WinAttr;
  int SplitCnt;
  int ScreenCnt;
  int ScrIndex;
  int Full;
  int Diff;
  int Jx;
  int Jy;
  int WinCnt;

  real Ratio;

  str Screens;
  str ScrList;
  str WinStk;
  str TStr;

  struct TWindowPlacement Wp;
  struct TResizeData      Rd;
  struct TScreenData      Sd;

  Wp.Length = SizeOf( Wp );

  DWidth  = NWidth - Parse_Int( "/OW=", MParm_Str );
  DHeight = NHeight - Parse_Int( "/OH=", MParm_Str );
  if ( DWidth || DHeight ) {
    Refresh = false;
    SetMdiResizeMessages( false );
    SplitCnt  = 0;
    ScreenCnt = 0;
    do {
      if ( GetMdiEdit( Window_Id ) && ( ( Window_Attr & _wa_Hidden ) == 0 ) ) {
        if ( GetWindowPlacement( Window_Handle, &Wp ) ) {
          if ( Screen_Num ) {
            // Save split window data
            call _SaveWinData;
          }
          else if ( !g_SWinMode || ( Window_Id == WindowId ) ) {
            // Resize normal window
            if ( DHeight ) {
              Wp.rcNormPos_Bottom += DHeight;
            }
            if ( DWidth ) {
              Wp.rcNormPos_Right += DWidth;
            }
            WinAttr = Window_Attr;
            SetWindowPlacement( Window_Handle, &Wp );
            Window_Attr = WinAttr;
          }
        }
      }
      Switch_Window( Cur_Window + 1 );
    } while ( Window_Id != WindowId );
    if ( SplitCnt ) {
      call _ResizeScreens;
      // Clear globals
      for ( Jx = 0; Jx < ScreenCnt; ++Jx ) {
        Set_Global_Str( _g_ScrList + Str( Sd.Screen[ Jx ] ), "" );
      }
    }
    Switch_Win_Id( WindowId );
    SetMdiResizeMessages( true );
    Refresh = SavRefresh;
  }
  return ( );


// **** Internal Routines ****


_SaveWinData:
  Rd.WinId[ SplitCnt ]  = Window_Id;
  Rd.Screen[ SplitCnt ] = Screen_Num;
  Rd.Left[ SplitCnt ]   = Wp.rcNormPos_Left;
  Rd.Right[ SplitCnt ]  = Wp.rcNormPos_Right;
  Rd.Top[ SplitCnt ]    = Wp.rcNormPos_Top;
  Rd.Bottom[ SplitCnt ] = Wp.rcNormPos_Bottom;
  Rd.Flags[ SplitCnt ]  = _doneNone;

  ++SplitCnt;
  Rd.Count = SplitCnt;

  if ( !XPos( "/" + Str( Screen_Num ) + "=", Screens, 1 ) ) {
    // Add Screen_Num to screens list
    Screens += "/" + Str( Screen_Num ) + "=" + Str( ScreenCnt );
    // Create list of windows with the current Screen_Num
    Set_Global_Str( _g_ScrList + Str( Screen_Num ), "/0=" + Str( SplitCnt - 1 ) );
    // Initialize ScreenData record for the current Screen_Num
    Sd.Screen[ ScreenCnt ]  = Screen_Num;
    if ( DHeight ) {
      Sd.Top[ ScreenCnt ]    = Wp.rcNormPos_Top;
      Sd.Bottom[ ScreenCnt ] = Wp.rcNormPos_Bottom;
    }
    if ( DWidth ) {
      Sd.Left[ ScreenCnt ]  = Wp.rcNormPos_Left;
      Sd.Right[ ScreenCnt ] = Wp.rcNormPos_Right;
    }
    Sd.WinCnt[ ScreenCnt ] = 1;
    ++ScreenCnt;
    Sd.Count = ScreenCnt;
  }
  else {
    // Get ScreenData index for current Screen_Num
    ScrIndex = Parse_Int( "/" + Str( Screen_Num ) + "=", Screens );
    // Add current window to Screen_Num window list
    TStr = Global_Str( _g_ScrList + Str( Screen_Num ) );
    TStr += "/" + Str( Sd.WinCnt[ ScrIndex ] ) + "=" + Str( SplitCnt - 1 );
    Set_Global_Str( _g_ScrList + Str( Screen_Num ), TStr );

    Sd.WinCnt[ ScrIndex ] = Sd.WinCnt[ ScrIndex ] + 1;
    if ( DHeight ) {
      if ( Wp.rcNormPos_Top < Sd.Top[ ScrIndex ] ) {
        Sd.Top[ ScrIndex ] = Wp.rcNormPos_Top;
      }
      if ( Wp.rcNormPos_Bottom > Sd.Bottom[ ScrIndex ] ) {
        Sd.Bottom[ ScrIndex ] = Wp.rcNormPos_Bottom;
      }
    }
    if ( DWidth ) {
      if ( Wp.rcNormPos_Left < Sd.Left[ ScrIndex ] ) {
        Sd.Left[ ScrIndex ] = Wp.rcNormPos_Left;
      }
      if ( Wp.rcNormPos_Right > Sd.Right[ ScrIndex ] ) {
        Sd.Right[ ScrIndex ] = Wp.rcNormPos_Right;
      }
    }
  }
  ret;


_ResizeScreens:
  if ( DHeight ) {
    // Adjust resize data for all top most windows
    for ( Jx = 0; Jx < SplitCnt; ++Jx ) {
      ScrIndex = Parse_Int( "/" + Str( Rd.Screen[ Jx ] ) + "=", Screens );
      Full     = Sd.Bottom[ ScrIndex ] - Sd.Top[ ScrIndex ];
      if ( Rd.Top[ Jx ] == Sd.Top[ ScrIndex ] ) {
        Rd.Flags[ Jx ] = Rd.Flags[ Jx ] | _doneTop | _doneBottom;
        Rd.NTop[ Jx ] = Rd.Top[ Jx ];

        Diff  = Rd.Bottom[ Jx ] - Rd.Top[ Jx ];
        Ratio = Real_I( DHeight ) / ( Real_I( Full ) / Real_I( Diff ) );
        Rd.NBottom[ Jx ] = Rd.Bottom[ Jx ] + Int_R( Ratio );
        // Adjust other windows
        WinCnt = Jx;
        while ( true ) {
          for ( Jy = 0; Jy < SplitCnt; ++Jy ) {
            if ( WinCnt == Jy ) {
              continue;
            }
            if ( Rd.Flags[ Jy ] & _doneTop ) {
              continue;
            }
            if ( Rd.Screen[ WinCnt ] == Rd.Screen[ Jy ] ) {
              if ( Rd.Bottom[ WinCnt ] == Rd.Top[ Jy ] ) {
                Rd.Flags[ Jy ] = Rd.Flags[ Jy ] | _doneTop | _doneBottom;
                Rd.NTop[ Jy ] = Rd.NBottom[ WinCnt ];
                if ( Rd.Bottom[ Jy ] == Sd.Bottom[ ScrIndex ] ) {
                  Rd.NBottom[ Jy ] = NHeight;
                }
                else {
                  Diff  = Rd.Bottom[ Jy ] - Rd.Top[ Jy ];
                  Ratio = Real_I( DHeight ) / ( Real_I( Full ) / Real_I( Diff ) );
                  Diff = Rd.NTop[ Jy ] - Rd.Top[ Jy ];
                  Rd.NBottom[ Jy ] = Rd.Bottom[ Jy ] + Diff + Int_R( Ratio );
                  WinStk += Str( Jy ) + " ";
                }
              }
            }
          }
          if ( Svl( WinStk ) ) {
            Jy = XPos( " ", WinStk, 1 );
            Val( WinCnt, Copy( WinStk, 1, Jy - 1 ) );
            WinStk = Copy( WinStk, Jy + 1, Svl( WinStk ) - Jy );
          }
          else {
            break;
          }
        }
      }
    }
  }
  if ( DWidth ) {
    // Adjust resize data for all left most windows
    for ( Jx = 0; Jx < SplitCnt; ++Jx ) {
      ScrIndex = Parse_Int( "/" + Str( Rd.Screen[ Jx ] ) + "=", Screens );
      Full     = Sd.Right[ ScrIndex ] - Sd.Left[ ScrIndex ];
      if ( Rd.Left[ Jx ] == Sd.Left[ ScrIndex ] ) {
        Rd.Flags[ Jx ] = Rd.Flags[ Jx ] | _doneLeft | _doneRight;
        Rd.NLeft[ Jx ] = Rd.Left[ Jx ];

        Diff  = Rd.Right[ Jx ] - Rd.Left[ Jx ];
        Ratio = Real_I( DWidth ) / ( Real_I( Full ) / Real_I( Diff ) );
        Rd.NRight[ Jx ] = Rd.Right[ Jx ] + Int_R( Ratio );
        // Adjust other windows
        WinCnt = Jx;
        while ( true ) {
          for ( Jy = 0; Jy < SplitCnt; ++Jy ) {
            if ( WinCnt == Jy ) {
              continue;
            }
            if ( Rd.Flags[ Jy ] & _doneLeft ) {
              continue;
            }
            if ( Rd.Screen[ WinCnt ] == Rd.Screen[ Jy ] ) {
              if ( Rd.Right[ WinCnt ] == Rd.Left[ Jy ] ) {
                Rd.Flags[ Jy ] = Rd.Flags[ Jy ] | _doneLeft | _doneRight;
                Rd.NLeft[ Jy ] = Rd.NRight[ WinCnt ];
                if ( Rd.Right[ Jy ] == Sd.Right[ ScrIndex ] ) {
                  Rd.NRight[ Jy ] = NWidth;
                }
                else {
                  Diff  = Rd.Right[ Jy ] - Rd.Left[ Jy ];
                  Ratio = Real_I( DWidth) / ( Real_I( Full ) / Real_I( Diff ) );
                  Diff  = Rd.NLeft[ Jy ] - Rd.Left[ Jy ];
                  Rd.NRight[ Jy ] = Rd.Right[ Jy ] + Diff + Int_R( Ratio );
                  WinStk += Str( Jy ) + " ";
                }
              }
            }
          }
          if ( Svl( WinStk ) ) {
            Jy = XPos( " ", WinStk, 1 );
            Val( WinCnt, Copy( WinStk, 1, Jy - 1 ) );
            WinStk = Copy( WinStk, Jy + 1, Svl( WinStk ) - Jy );
          }
          else {
            break;
          }
        }
      }
    }
  }
  for ( Jx = 0; Jx < SplitCnt; ++Jx ) {
    // Resize windows
    Switch_Win_Id( Rd.WinId[ Jx ] );
    if ( GetWindowPlacement( Window_Handle, &Wp ) ) {
      if ( DHeight ) {
        Wp.rcNormPos_Top    = Rd.NTop[ Jx ];
        Wp.rcNormPos_Bottom = Rd.NBottom[ Jx ];
      }
      if ( DWidth ) {
        Wp.rcNormPos_Left  = Rd.NLeft[ Jx ];
        Wp.rcNormPos_Right = Rd.NRight[ Jx ];
      }
      WinAttr = Window_Attr;
      SetWindowPlacement( Window_Handle, &Wp );
      Window_Attr = WinAttr;
    }
  }
  ret;

}  // Mew_ClientResize
