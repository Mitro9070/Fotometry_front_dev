macro_file wlbrsmgr;

#include mew.sh
#include webrowse.sh
#include weblair.sh
#include dialog.sh
#include win32.sh
#include messages.sh
#include dbtools.sh
#include metools.sh
#include mewlib32.sh
#include wlbrsmgr.sh

#define h_brsmgr "WebLair^Browser Manager"

#define _BROWSER_IN_INTERVAL 1


prototype wlbrsmgr
{
  void _WL_BrowserEvent( int connect );
}

global
{
  int g_InTimerEvent        "!WL_InTimerEvent";
}


int _WL_savefile() trans2
{
  int result = 0;
  if( file_changed )
  {
    event_mode &= (0xffff ^ EVENT_POSTSAVE);
    save_file;
    event_mode |= EVENT_POSTSAVE;
    result = 1;
  }
  return(result);
}

void WL_ManBrowserUpdate() trans2
{
  _WL_savefile();
  WL_Updatebrowser( 1, 0, 1);
}


void _WL_KillInTimer() trans2
{
  if ( g_InTimerEvent )
  {
    kill_timer_event(g_InTimerEvent);
    g_InTimerEvent = 0;
  }
}


int _WL_StartInTimer( str parms ) trans2
{
  if ( g_InTimerEvent )
  {
    kill_timer_event(g_InTimerEvent);
    g_InTimerEvent = 0;
  }
  if(g_wl_BrowserAvail)
  {
    g_InTimerEvent = set_timer_event("_WL_InTimerEvent " + parms, int_r(18.2*real_i(_BROWSER_IN_INTERVAL)), $FF);
  }
  return(g_InTimerEvent);
}

void _WL_InTimerEvent () trans2
{
  if(!InqInMouseLoop)
  {
    kill_timer_event(g_InTimerEvent);
    if ( g_BrowserAutoUpdate && (event_macro == '_WL_BrowserEventProc'))
    {
      if(parse_int("/CK=", mparm_str))
      {
        if((System_timer - last_keypress_time) < (17 *_BROWSER_IN_INTERVAL) )
        {
          goto skip_update;
        }
      }
      wl_UpdateBrowser(0, !_WL_Savefile(), 0 );
    skip_update:
    }
  }
}


int _WL_BrowserEventProc (int M) trans2
{
  if ( g_BrowserAutoUpdate )
  {
    switch ( m )
    {
      case EVENT_CURSOR_LINE :
        if((!refresh) || (g_wlActiveWin != window_id))
          break;
        if ( file_changed )
        {
          if ( g_BrowserAutoUpdate & 2 )
            _WL_StartInTimer( "/CK=1" );
        }
        break;

      case EVENT_DELETE_WIN :
        if( g_wlActiveWin == window_id )
        {
          _WL_KillInTimer;
        }
        break;

      case EVENT_POSTSAVE :
        if( g_wlActiveWin != window_id )
          break;

      case EVENT_ACTIVATE_WIN :
        g_wlActiveWin = window_id;
        _WL_StartInTimer("");
        break;

      case EVENT_DEACTIVATE_WIN :
        _WL_KillInTimer();
        break;

     case EVENT_DEACTIVATE_APP :
      _WL_KillInTimer;
      _WL_BrowserEvent(0);
      break;
    }
  }
  return(0);
}

void _WL_BrowserEvent( int connect = parse_int("/CONNECT=", mparm_str)) trans2
{
  if ( event_macro == '' )
  {
    event_macro = '_WL_BrowserEventProc';
    event_mode = EVENT_MODE_ENHANCED
                 | EVENT_DELETE_WIN
                 | EVENT_ACTIVATE_WIN
                 | EVENT_CURSOR_LINE
                 | EVENT_CURSOR_COL
                 | EVENT_DEACTIVATE_WIN
                 | EVENT_POSTSAVE
                 | EVENT_DEACTIVATE_APP;
  }
  if ( g_BrowserAutoUpdate )
  {
    if(g_wl_BrowserAvail)
      WL_UpdateBrowser( connect, !_WL_Savefile(), 0 );
  }
}


void WL_SaveBrowserInfo() trans2
/********************************************************************
                                                       Multi-Edit Macro
                                                        3/20/96 10:02AM

  Function: Goes out to BROWSERS.DB and saves the browser DDE information
  Entry   : none
  Exit    : none

 1996 American Cybernetics, Inc
***********************************************************************/
{
  int jx = 1,
      recnum,
      flags,
      orgwinid = window_id;
  str dbdata,
      newdata;

  flags = 0;
  DBDelPage (_ConfigFile, 'BROWSERS.DB', flags);

  for ( jx = 1; jx <= MAX_BROWSERS; jx++ )
  {
		if (   ( Global_Str ( BROWSE_PATH + str (jx)) != "")
				|| ( Global_Str ( BROWSE_NAME + str (jx)) != "")
			 )
		{
    	recnum  = jx;
    	flags   = _sf_ErrorNoRec | _dbf_CreatePage | _dbf_Update | _dbf_NoSwitchWin | _dbf_NoDelWin;
    	newdata = '/PATH='    + Global_Str (BROWSE_PATH + str(jx)) +
              	'/SVC='     + Global_Str (BROWSE_NAME + str(jx)) +
              	'/ACTIVE='  + str (Global_Int (BROWSE_ACTIVE + str (jx)));

    	DbPutRecord(_ConfigFile, 'BROWSERS.DB', '', dbdata, recnum, flags, '', newdata);
		}
  }
  switch_win_id(orgwinid);
}


void WL_LoadBrowserInfo ( ) trans2
/********************************************************************
                                                       Multi-Edit Macro
                                                        3/20/96 10:02AM

  Function: Goes out to BROWSERS.DB and gets the browser DDE information
  Entry   : none
  Exit    : none

 by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int firstrec = 1,
      numrecs,
      jx = 0,
      flags,
      orgwinid = window_id;
  str dbdata;

	numrecs = 0;


  DbGetPage (_ConfigFile, 'BROWSERS.DB', firstrec, numrecs);
	if ( numrecs != 0) {
  	Set_Global_Int (BROWSE_ACTIVE + '0', numrecs);
  	while ( numrecs )
  	{
    	jx    = numrecs;
    	flags = _sf_ErrorNoRec | _dbf_NoSwitchWin | _dbf_NoDelWin;
    	DbGetRecord ('', 'BROWSERS.DB', '', dbdata, jx, flags, '');
    	Set_Global_Str(BROWSE_PATH    + str (numrecs), parse_str ('/PATH=', dbdata));
    	Set_Global_Str(BROWSE_NAME    + str (numrecs), parse_str ('/SVC=',  dbdata));
    	Set_Global_Int(BROWSE_ACTIVE  + str (numrecs), parse_int ('/ACTIVE=', dbdata) );
    	numrecs--;
  	}
	}
  Switch_Win_Id(orgwinid);
}

void _WL_SaveBrowse( int dlg, int browse_number )
/********************************************************************
                              Multi-Edit Macro
                               7/22/96 10:17AM

  Function: Saves the dialog browse info to globals.  This function depends on
              order of the Ctrl ids
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int id_base = 100 * browse_number;
  str tempstr;

  tempstr = DlgGetStr (dlg, id_base +  5);
  Set_Global_Str(BROWSE_PATH + str (browse_number), tempstr);
  tempstr = DlgGetStr (dlg, id_base + 10);
  Set_Global_Str(BROWSE_NAME + str (browse_number), tempstr);

  if ((Global_Str(BROWSE_NAME + str (browse_number)) != '') &&
      (Global_Str(BROWSE_PATH + str (browse_number)) != '')
    )
  {
    Set_Global_Int(BROWSE_ACTIVE + str (browse_number), DlgGetInt (dlg, id_base));
  }
  else
  {
    Set_Global_Int(BROWSE_ACTIVE + str (browse_number), 0);
  }
}  // _WL_SaveBrowse


int _WL_BrowserHookProc (int &retval, int window, message, wparam, lparam, str parms)
{
  switch ( message )
  {
    case WM_COMMAND :
      switch ( wparam )
      {
        case 107 :
        case 207 :
        case 307 :
        case 407 :
          return_str = "*.exe";
          RM('File_Prompt /T=Select Browser Path/H=helpstring/NHA=1');
          if ( return_int )
          {
            SetWindowText(GetDlgItem(window, (wparam - 2)), '"' + GetLongname (return_str) + '"');
          }
          return(1);
      }
      break;
  }
  return(DlgMessageProc(retval, window, message, wparam, lparam, parms));
}


#define _WBM_TOP            5
#define _WBM_OFFSET         1
#define _WBM_ACTIVE_COL     ( 3 + _WBM_OFFSET)
#define _WBM_PATH_COL       (10 + _WBM_OFFSET)
#define _WBM_SERVICE_COL    (64 + _WBM_OFFSET)
#define _WBM_BROWSE_COL     (_WBM_PATH_COL + _WBM_PATH_WIDTH + 1)
#define _WBM_PATH_WIDTH     46
#define _WBM_SERVICE_WIDTH  15

void WL_BrowserManager() trans2
/********************************************************************
                                                       Multi-Edit Macro
                                                        3/20/96 10:02AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

 by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int dlg;

  DlgCreate(dlg);
  DlgAddCtrl(dlg, Dlg_BitmapStatic, "BT_HTML_153", 1, 1, 0, 0, -1, 0, "");

  DlgAddCtrl(dlg, Dlg_Checkbox, "&Automatic update when switching HTML windows or apps",
    10, 1, 0, 0, 500, 0, "");
  DlgSetInt(dlg, 500, g_BrowserAutoUpdate & 1);

  DlgAddCtrl(dlg, Dlg_Checkbox, "A&utomatic update upon editing HTML file",
    10, DLG_PosOffset + 1, 0, 0, 505, 0, "");
  DlgSetInt(dlg, 505, (g_BrowserAutoUpdate & 2) != 0);

  DlgAddCtrl(dlg, Dlg_Checkbox, "&Manual update brings Browser to top",
    Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 501, 0, "");
  DlgSetInt(dlg, 501, g_BrowserToTop);


  DlgAddCtrl(dlg, Dlg_Static, "Active",
    _WBM_OFFSET + 1, _WBM_TOP, 0, 0, -1, 0, "");
  DlgAddCtrl(dlg, Dlg_Static, "Browser executable path",
    _WBM_PATH_COL, Dlg_PosOffset, 0, 0, -1, 0, "");
  DlgAddCtrl(dlg, Dlg_Static, "DDE service",
    _WBM_SERVICE_COL, Dlg_PosOffset, 17, 0, -1, 0, "");
  DlgAddCtrl(dlg, Dlg_BlackRect, "",
    _WBM_OFFSET + 1,_WBM_TOP + 1, 7, 4, -1, 0, "" );
  DlgAddCtrl(dlg, Dlg_BlackRect, "",
    Dlg_PosOffset |  8, Dlg_PosOffset, 53, 4, -1, 0, "" );
  DlgAddCtrl(dlg, Dlg_BlackRect, "",
    Dlg_PosOffset | 54, Dlg_PosOffset, 17, 4, -1, 0, "" );


  DlgAddCtrl(dlg, Dlg_Checkbox,  "",
    _WBM_ACTIVE_COL, _WBM_TOP + 1, 0, 0,
    100, 0, "");
  DlgSetInt (dlg, 100, Global_Int (BROWSE_ACTIVE + '1'));
  DlgAddCtrl(dlg, Dlg_Text, Global_Str(BROWSE_PATH + '1'),
    _WBM_PATH_COL, Dlg_PosOffset, _WBM_PATH_WIDTH, 1,
    105, 0, "/ML=260");
  DlgAddCtrl(dlg, Dlg_PushButton, "...",
    _WBM_BROWSE_COL, Dlg_PosOffset, 4, 1,
    107, 0, "");
  DlgAddCtrl(dlg, Dlg_Text, Global_Str(BROWSE_NAME + '1'),
    _WBM_SERVICE_COL, Dlg_PosOffset,  _WBM_SERVICE_WIDTH, 1, 110, 0, "");

  DlgAddCtrl(dlg, Dlg_Checkbox, "",
    _WBM_ACTIVE_COL, Dlg_PosOffset + (Dlg_Units | 12), 0, 0,
    200, 0, "");
  DlgSetInt (dlg, 200, Global_Int (BROWSE_ACTIVE + '2'));
  DlgAddCtrl(dlg, Dlg_Text, Global_Str(BROWSE_PATH + '2'),
    _WBM_PATH_COL, Dlg_PosOffset,  _WBM_PATH_WIDTH, 1,
    205, 0, "/ML=260");
  DlgAddCtrl(dlg, Dlg_PushButton, "...",
    _WBM_BROWSE_COL, Dlg_PosOffset, 4, 1,
    207, 0, "");
  DlgAddCtrl(dlg, Dlg_Text, Global_Str(BROWSE_NAME + '2'),
    _WBM_SERVICE_COL, Dlg_PosOffset, _WBM_SERVICE_WIDTH, 1,
    210, 0, "");

  DlgAddCtrl(dlg, Dlg_Checkbox, "",
    _WBM_ACTIVE_COL, Dlg_PosOffset + (Dlg_Units | 12), 0, 0,
    300, 0, "");
  DlgSetInt (dlg, 300, Global_Int (BROWSE_ACTIVE + '3'));
  DlgAddCtrl(dlg, Dlg_Text, Global_Str(BROWSE_PATH + '3'),
    _WBM_PATH_COL, Dlg_PosOffset,  _WBM_PATH_WIDTH, 1,
    305, 0, "/ML=260");
  DlgAddCtrl(dlg, Dlg_PushButton, "...",
    _WBM_BROWSE_COL, Dlg_PosOffset, 4, 1,
    307, 0, "");
  DlgAddCtrl(dlg, Dlg_Text, global_str(BROWSE_NAME + '3'),
    _WBM_SERVICE_COL, Dlg_PosOffset, _WBM_SERVICE_WIDTH, 1,
    310, 0, "");

  DlgAddCtrl(dlg, Dlg_Checkbox, "",
    _WBM_ACTIVE_COL, Dlg_PosOffset + (Dlg_Units | 12),
    0, 0, 400, 0, "");
  DlgSetInt (dlg, 400, Global_Int (BROWSE_ACTIVE + '4'));
  DlgAddCtrl(dlg, Dlg_Text, global_str(BROWSE_PATH + '4'),
    _WBM_PATH_COL, Dlg_PosOffset,  _WBM_PATH_WIDTH, 1,
    405, 0, "/ML=260");
  DlgAddCtrl(dlg, Dlg_PushButton, "...",
    _WBM_BROWSE_COL, Dlg_PosOffset, 4, 1,
    407, 0, "");
  DlgAddCtrl(dlg, Dlg_Text, global_str(BROWSE_NAME + '4'),
    _WBM_SERVICE_COL, Dlg_PosOffset, _WBM_SERVICE_WIDTH, 1,
    410, 0, "");

  DlgAddCtrl(dlg, Dlg_PushButton, "OK",
    71 - ((Dlg_StanBtnWidth + 1) * 2) - 1, Dlg_PosOffset + (Dlg_Units | 18)| 2, Dlg_StanBtnWidth, 0,
    1000, 0, "/R=1");
  DlgAddCtrl(dlg, Dlg_PushButton, "Cancel",
    71 - ((Dlg_StanBtnWidth + 2)), Dlg_PosOffset, Dlg_StanBtnWidth, 0,
    1005, 0, "/R=0");
  DlgAddCtrl(dlg, Dlg_PushButton, "&Help",
    71 , Dlg_PosOffset, Dlg_StanBtnWidth, 0,
    1010, 0, "/R=2");

  int result = DlgExecute(dlg, 1000, "WebLair Browser Manager", h_brsmgr, "/HOOK=_WL_BrowserHookProc", 0);
  if ( result)
  {
    _WL_SaveBrowse (dlg, 1);
    _WL_SaveBrowse (dlg, 2);
    _WL_SaveBrowse (dlg, 3);
    _WL_SaveBrowse (dlg, 4);

    g_BrowserAutoUpdate = DlgGetInt (dlg, 500);
    if ( DlgGetInt ( dlg, 505))
      g_BrowserAutoUpdate |= 2;
    g_BrowserToTop      = DlgGetInt (dlg, 501);

    _WL_KillInTimer;
    wl_SaveConfig();
    wl_LoadBrowserInfo ( );

  }

  DlgKill(dlg);
}

void Wl_SetupBrowser(  )
/********************************************************************
															Multi-Edit Macro
															11/26/97 11:38AM

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`


********************************************************************/
{
  int firstrec,
      numrecs,
      orgwinid = window_id;

	int tRefresh = refresh;
	refresh = false;

	int firstrec = 0;
  DbGetPage ( _ConfigFile, 'BROWSERS.DB', firstrec, numrecs);
	if (( numrecs == 0) && ( !g_BrowseSetup ))
	{

		// Warn user and ask if they want to setup now?
		int dlg;
		DlgCreate ( dlg);

		DlgAddCtrl( dlg, DLG_Icon, str(IDI_EXCLAMATION),
				1, 1, 0, 0, -1, 0, "");

		DlgAddCtrl( dlg, DLG_Static, "Weblair has no Web Browsers defined, setup now?",
				10, 1, 40, 2,
				-1, 0, "");

		DlgAddCtrl( dlg, DLG_CheckBox, "Do not ask me again" ,
				Dlg_PosOffset + 2,  Dlg_PosOffset + 2, 0, 0,
				1011, 0, "");

		DlgAddCtrl( dlg, DLG_PushButton, "&Ok",
				50 - ((Dlg_StanBtnWidth + 1) * 2),  Dlg_PosOffset + 2, Dlg_StanBtnWidth, 0,
				1001, DLGF_DefButton, "/R=1");

		DlgAddCtrl( dlg, DLG_PushButton, "&Cancel",
				50 - (Dlg_StanBtnWidth + 1),  Dlg_PosOffset, Dlg_StanBtnWidth, 0,
				1000, 0, "/R=0");

		if ( DlgExecute ( dlg, 1001, "Weblair Setup", "", "", 0))
		{
			int key_handle;
			int reg_type;
			struct _reg_temp rt;

			// Check for Netscape
			if ( RegOpenKeyEx ( HKEY_LOCAL_MACHINE,
													"Software\\Microsoft\\Windows\\CurrentVersion\\App Paths\\Netscape.exe",
													0,
													KEY_QUERY_VALUE,
													key_handle
													) == 0 ) {
				rt.i1 = 260;
				RegQueryValueEx ( key_handle, "", 0, &reg_type, &rt.t1, &rt.i1);
    		Set_Global_Str(BROWSE_PATH    + str (1), "\"" + rt.t1 + "\"");
    		Set_Global_Str(BROWSE_NAME    + str (1), "NETSCAPE");
    		Set_Global_Int(BROWSE_ACTIVE  + str (1), 0);
				RegCloseKey ( key_handle);
			}
			// Check for Internet Explorer
			if ( RegOpenKeyEx ( HKEY_LOCAL_MACHINE,
													"Software\\Microsoft\\Windows\\CurrentVersion\\App Paths\\IExplore.exe",
													0,
													KEY_QUERY_VALUE,
													key_handle
													) == 0 )
			{
				rt.i1 = 260;
				RegQueryValueEx ( key_handle, "", 0, &reg_type, &rt.t1, &rt.i1);
    		Set_Global_Str(BROWSE_PATH    + str (2), "\"" + rt.t1 + "\"");
    		Set_Global_Str(BROWSE_NAME    + str (2), "IEXPLORE");
    		Set_Global_Int(BROWSE_ACTIVE  + str (2), 0);
				RegCloseKey ( key_handle);
			}
			WL_BrowserManager ();
		}
		if ( DlgGetInt ( dlg, 1011))     // Get the don't ask check box
		{
			g_BrowseSetup = 1;
			Set_Global_Int ( "SETUP_CHANGED", 1);
		}
	}
	switch_win_id (orgwinid);
	refresh = tRefresh;
}  // Wl_SetupBrowser