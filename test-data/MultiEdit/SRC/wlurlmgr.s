macro_file wlurlmgr;

#include mew.sh
#include weblair.sh
#include project.sh
//#include wltblwiz.sh
#include wlcommon.sh
#include wlurlmgr.sh
#include dbtools.sh
#include mewhelp.sh
#include dialog.sh
#include win32.sh
#include messages.sh
#include mewlib32.sh
#include mewlist2.sh
#include metools.sh
#include stddlgs.sh
#include language.sh

// Url Manager Help Links
#define h_urlmgr      "WebLair^URL Manager"
#define h_urlmgrins   "WebLair^URL Manager, Insert Dialog"
#define h_urlmgredit  "WebLair^URL Manager, Edit Dialog"
#define h_editanchor  "WebLair^Edit Anchor"

// URL list fields
#define FLD_URL   "URL="
#define FLD_OURL  "OURL="
#define FLD_BMP   "BMP="

// bmp field ids
#define FLDBMP_NORM   "BT_HTML_107_S"
#define FLDBMP_EDIT   "BT_HTML_139_S"

#define ID_URL_LIST       1000
#define ID_URL_PRJNAME    1001
#define ID_URL_GLOBAL     1002
#define ID_URL_PROJECT    1003
#define ID_URL_ADD        1006
#define ID_URL_REMOVE     1010
#define ID_URL_EDIT       1015
#define ID_URL_INSERT     1015          // This needs to be same as default button
#define ID_URL_SCAN       1020
#define ID_URL_REPLACE    1025
#define ID_URL_REPLACEALL 1030
#define ID_URL_SORT       1035
#define ID_URL_CLOSE      1040
#define ID_URL_HELP       1045
#define ID_URL_PRJ        1050
#define ID_URL_CC         1051


Prototype WLUrlMgr
{
  void _WL_AddUrl         (int window);
  void _WL_RemoveUrl      (int window);
  void _WL_ModifyUrl      (int window);
  void _WL_MultUrlReplace (int window);
  void _WL_ScanPrjUrl     (int window);
}

global
{
  int g_URL_GListWindow    '~URL_GListWindow'; // URL list window id Global (URL DB manager)
  int g_URL_PListWindow    '~URL_PListWindow'; // URL list window id Project(URL DB manager)
  int g_URL_Mode           '~URL_Mode';        // Project or Global Mode

}

void WL_EditAnchor( str srchanchor  = parse_str('/SURL=', mparm_str),
                    str newanchor   = parse_str('/RURL=', mparm_str))
/********************************************************************
                                                       Multi-Edit Macro
                                                         2/5/96 9:57AM

  Function: Allows you to edit an href anchor and replace all occurrences
 of that anchor in a single HTML file or all the files in the current project
  Entry   : srchurl = if entered, it is the URL you want to search for
            repurl = if entered, it is the URL you want to replace with
  Exit    : none

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int dlg,
      result,
      scope,
      orgwinid = window_id,
      orm = refresh,
      jx,
      oim = insert_mode,
      numrecs,
      firstrec,
      dbwinid,
      loadedfile;
  str curanchor,
      srchfile;

  refresh     = 0;
  insert_mode = 1;
  mark_pos;

  if ( srchanchor == '' )
  {
    srchanchor = Get_Context("[A-Za-z0-9@.:_/#@~@@]");

    DlgCreate(dlg);
    DlgAddCtrl(dlg, Dlg_BitmapStatic, 'BT_HTML_107',
       1, 1, 0, 0, 1000, 0, '');
    DlgAddCtrl(dlg, Dlg_BlackFrame, '',
       7, 1, 60, 2, 1003, 0, '');
    DlgAddCtrl(dlg, Dlg_Static, 'Current anchor:',
       8, 1, 0, 0, -1, 0, '');
    DlgAddCtrl(dlg, Dlg_Static, srchanchor,
       8, 1, 45, 0, 1005, 0, '');
    DlgAddCtrl(dlg, Dlg_Static, 'New anchor: ',
       8, Dlg_PosOffset | 1, 0, 0, 1010, 0, '');
    DlgAddCtrl(dlg, Dlg_Text, srchanchor,
      21, Dlg_PosOffset, 45, 1, 1015, 0, '/ML=260');
    DlgAddCtrl(dlg, Dlg_GroupBox, 'Replace URL in',
       7, Dlg_PosOffset + (Dlg_Units | 15), 30, 3, 1018, 0, '');
    DlgAddCtrl(dlg, Dlg_RadioButton, 'This file only',
       9, Dlg_PosOffset | 1, 0, 0, 1020, 0, '');
    DlgAddCtrl(dlg, Dlg_RadioButton, 'All of project ' + g_CurPrj,
       9, Dlg_PosOffset | 1, 0, 0, 1025, 0, '');
    DlgSetInt(dlg, 1025, 1);

    DlgAddCtrl(dlg, Dlg_PushButton, 'OK',
       1, Dlg_PosOffset + (Dlg_Units | 15), Dlg_StanBtnWidth, 0, 1500, 0, '/R=1');
    DlgAddCtrl(dlg, Dlg_PushButton, '&Cancel',
      Dlg_PosOffset + Dlg_StanBtnWidth + 1, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 1505, 0, '/R=0');
    DlgAddCtrl(dlg, Dlg_PushButton, '&Help',
      55, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 1510, 0, '/R=2');

    result = DlgExecute(dlg, 1500, 'WebLair Edit Anchor', h_editanchor, '', 0);
    newanchor = DlgGetStr(dlg, 1015);
    scope     = DlgGetInt(dlg, 1025);
    DlgKill(dlg);
  }
  else                                  // We called macro from another macro... just replace them
  {
    scope   = 1;
    result  = 1;
  }

  if ( result == 1 )
  {
    if ( !scope )
    {
      make_message('Replacing URLs in '+ truncate_path(file_name));
      tof;
      while ( find_text('<A.@($^)@.@HREF.@($^)@.@=.@($^)@.@"', 0, _RegExp)  )
      {
        goto_line(search_end_line);
        goto_col(search_end_col);
        mark_pos;
        curanchor = Get_Context("[A-Za-z0-9@.:_/#@~@@]");
        goto_mark;
        if ( curanchor == srchanchor )
        {
          str_block_begin;
          for ( jx = 1; jx <= length(curanchor); jx++ )
          {
            right;
          }
          block_end;
          delete_block;
          text(newanchor);
        }
      }
    }
    else
    {
      int index = 0;
      if ( FirstProjectFile (index, srchfile, True))
      {
        goto Loop;

        while ( NextProjectFile (index, srchfile, True))
        {
Loop:
          ExpandProjectFileName (srchfile);
          if ( !switch_file(srchfile) )
          {
            create_window;
            load_file (srchfile);
            loadedfile = 1;
          }
          else
          {
            mark_pos;
            tof;
            loadedfile = 0;
          }
          make_message('Replacing URLs in '+ truncate_path (file_name));
          while ( find_text('<A.@($^)@.@HREF.@($^)@.@=.@($^)@.@"', 0, _RegExp)  )
          {
            goto_line (search_end_line);
            goto_col  (search_end_col);
            mark_pos;
            curanchor = Get_Context("[A-Za-z0-9@.:_/#@~@@]");
            goto_mark;
            if ( curanchor == srchanchor )
            {
              str_block_begin;
              for ( jx = 1; jx <= length(curanchor); jx++ ) {
                right;
              }
              block_end;
              delete_block;
              text(newanchor);
            }
          }
          if ( loadedfile )
          {
            save_file;
            delete_window;
          }
          else
          {
            save_file;
            goto_mark;
          }
        }
      }
    }
  }

  switch_win_id(orgwinid);
  insert_mode = oim;
  goto_mark;
  refresh = orm;
  make_message('URL replace done.');
}

void _WL_AddURL (int window = Parse_Int( "/DLGHANDLE=", mparm_str ))
/********************************************************************
                                                       Multi-Edit Macro
                                                        2/20/96 12:57PM

  Function: Add a new URL to the Global List of URLS. This list is used for
            all projects. It is assumed that the list is displayed in the dialog
            list.

  Entry   : window = Windows window handle of Dialog
  Exit    : None

  by copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int orgwinid = window_id,
      tRefresh = refresh,
      dlg,
      result;

  str newurl,
      cururl;

    refresh = False;
LoopAgain:
  DlgCreate(dlg);
  DlgAddCtrl( dlg, DLG_Static, "New URL:",
     1, 1, 0, 0,
    1000, 0, "");
  DlgAddCtrl( dlg, DLG_Text, newurl,
    15,  Dlg_PosOffset, 50, 1,
    1005, 0, "/ML=260");
  DlgAddCtrl( dlg, DLG_PushButton, "OK",
     1,  Dlg_PosOffset | 2, Dlg_StanBtnWidth, 0,
    2000, 0, "/R=1");
  DlgAddCtrl( dlg, DLG_PushButton, "&Cancel",
    Dlg_PosOffset + Dlg_StanBtnWidth + 1,  Dlg_PosOffset, Dlg_StanBtnWidth, 0,
    2005, 0, "/R=0");
  DlgAddCtrl( dlg, DLG_PushButton, "&Help",
    45,  Dlg_PosOffset, Dlg_StanBtnWidth, 0,
    2010, 0, "/R=2");

  result = DlgExecute (dlg, 1005, "Add URL to Manager", h_urlmgrins, "", 0);


  if ( result )
  {
    switch_win_id(g_URL_GListWindow);
    int t_line = c_line;

    newurl = DlgGetStr (dlg, 1005);
    int start_line  = 1;
    int rec_count   = 0;
    DBGetPage (_ConfigFile, WL_URLPAGE, start_line, rec_count);
    if ( rec_count > 0)
    {
      down;
      goto_col(1);
      if (find_text (make_literal_x(FLD_URL + newurl), rec_count, _RegExp ))
      {
        goto LoopAgain;
      }
      goto_line (t_line);
      eol;
      cr;
    }
    else
    {
      eol;
      cr;
    }
    put_line (FLD_BMP + FLDBMP_NORM + FLD_URL + newurl);
    Save_File;

    SendDlgItemMessageStr (window, ID_URL_LIST, LB_INSERTSTRING,
      c_line - start_line, newurl);

    SendDlgItemMessage (window, ID_URL_LIST, LB_SETSEL,
      1, c_line - start_line);

    SendDlgItemMessage( window, ID_URL_LIST, LB_SETCARETINDEX,
      c_line - start_line, 0);
  }
Exit:
  DlgKill(dlg);
  switch_win_id(orgwinid);
  refresh = tRefresh;
  SetFocus (GetDlgItem (window, ID_URL_LIST));
}

void _WL_RemoveURL( int window = Parse_Int( "/DLGHANDLE=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               9/26/96 12:38PM

  Function: Remove a Url from the Global List.  It is assumed that the Global List
            is current list displayed in dialog list.
  Entry   : window = Windows window handle of the Dialogs
  Exit    : none

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int tRefresh = Refresh;
  int orgwinid  = window_id;
  int start_line = 0, rec_count = 0;

  refresh = False;
  int numsel = LBGetSelectCount (GetDlgItem( window, ID_URL_LIST));
  if ( numsel > 0)
  {
    if ( VerifyDlg ( "Remove " + str (numsel) + " Url(s) from Project " + g_CurPrj + " ?",
      "Remove Urls", "", 0, 0) == id_Std_Yes)
    {
      switch_win_id (g_Url_GListWindow);
      LBGetStartCount (GetDlgItem (window, ID_URL_LIST), start_line, rec_count);
      for ( int j = rec_count - 1; j >= 0; j-- ) {
        if ( LBIsItemSelected (GetDlgItem( window, ID_URL_LIST), j) > 0 ) {
          goto_line (start_line + j + 1);
          del_line;
          SendDlgItemMessage (window, ID_URL_LIST, LB_DELETESTRING, j, 0);
        }
      }
      Save_File;
      switch_win_id(orgwinid);
    }
    SetFocus(GetDlgItem(window, ID_URL_LIST));
  }
  Refresh = tRefresh;
}

void _WL_InsertURL( int window = Parse_Int( "/DLGHANDLE=", mparm_str ),
                    int parent = Parse_Int( "/PARENT=", mparm_str ),
                    int id = Parse_Int( "/ID=", mparm_str ))
/********************************************************************
                              Multi-Edit Macro
                               12/4/96 4:37PM

  Function: Button macro that returns the selected Url
  Entry   : window = windows handle of dialog
  Exit    :

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{


  if (SendDlgItemMessage (window, ID_URL_LIST, LB_GETCURSEL, 0, 0) != LB_ERR)
  {
    int tId       = window_id;
    int tRefresh  = refresh;
    refresh = False;
    if ( g_Url_Mode)
    {
      switch_win_id (g_URL_GListWindow);
    }
    else
    {
      switch_win_id (g_URL_PListWindow);
    }

    SetWindowText (GetDlgItem (parent, id) ,parse_str(FLD_URL,  get_line));
    PostMessage( GetWindow(window, GW_OWNER), WM_MEW_DLGRETURN, 1, 0);

    switch_win_id (tID);
    refresh = tRefresh;

  }
}  // _WL_InsertURL

void _WL_ModifyUrl( int window = Parse_Int( "/DLGHANDLE=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               9/26/96 1:05PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int result,
      trefresh = Refresh,
      orgwinid = window_id,
      flags,
      recnum;

  str cururl,
      newurl,
      oldurl,
      tstr;

  if (LBGetSelectCount (GetDlgItem( window, ID_URL_LIST)) == 1)
  {
LoopAgain:
    refresh = False;
    if ( g_Url_Mode)
    {
      switch_win_id (g_URL_GListWindow);
    }
    else
    {
      switch_win_id (g_URL_PListWindow);
    }

    cururl = parse_str(FLD_URL,  get_line);
    oldurl = parse_str(FLD_OURL, get_line);
    newurl = "";

    if ( oldurl == '' )
    {
      oldurl = cururl;
    }

    int dlg;
    DlgCreate(dlg);
    DlgAddCtrl( dlg, DLG_Static, "Current URL:",
      1,  1, 0, 0,
      -1, 0, "");
    DlgAddCtrl( dlg, DLG_Static, cururl,
      15, Dlg_PosOffset, 50, 0,
      1000, 0, "");
    DlgAddCtrl( dlg, DLG_Static, "New URL:",
      1, Dlg_PosOffset | 1, 0, 0,
      1010, 0, "");
    DlgAddCtrl( dlg, DLG_Text, newurl,
      15,  Dlg_PosOffset, 50, 1,
      1015, 0, "/ML=260");

    DlgAddCtrl( dlg, DLG_PushButton, "OK",
      1,  Dlg_PosOffset | 2, Dlg_StanBtnWidth, 0,
      2000, 0, "/R=1");
    DlgAddCtrl( dlg, DLG_PushButton, "&Cancel",
      Dlg_PosOffset + Dlg_StanBtnWidth + 1,  Dlg_PosOffset, Dlg_StanBtnWidth, 0,
      2005, 0, "/R=0");
    DlgAddCtrl( dlg, DLG_PushButton, "&Help",
      50,  Dlg_PosOffset, Dlg_StanBtnWidth, 0,
      2010, 0, "/R=2");

    result = DlgExecute(dlg, 1015, "Modify URL", h_urlmgredit, "", 0);

    if ( result )
    {
      newurl  = DlgGetStr(dlg, 1015);
      int t_line = c_line;
      int start_line  = 1;
      int rec_count   = 0;
      if ( g_Url_Mode)
      {
        DBGetPage (_ConfigFile, WL_URLPAGE, start_line, rec_count);
      }
      else
      {
        DBGetPage (g_CurPrjName, WL_URLPAGE, start_line, rec_count);
      }
      if ( rec_count > 0)
      {
        down;
        goto_col(1);
        if (find_text (make_literal_x(FLD_URL + newurl), rec_count, _RegExp ))
        {
          // New Url Exists
          newurl = "";
          goto LoopAgain;
        }
        goto_line (t_line);
        put_line  (FLD_BMP + FLDBMP_EDIT + FLD_URL + newurl + FLD_OURL + oldurl);
        SendDlgItemMessage (window, ID_URL_LIST, LB_DELETESTRING,
          c_line - start_line, 0);
        SendDlgItemMessageStr (window, ID_URL_LIST, LB_INSERTSTRING,
          c_line - start_line, newurl);
        SendDlgItemMessage (window, ID_URL_LIST, LB_SETSEL,
          1, c_line - start_line);
        SendDlgItemMessage( window, ID_URL_LIST, LB_SETCARETINDEX,
          c_line - start_line, 0);
      }
    }
    DlgKill(dlg);
    switch_win_id(orgwinid);
    refresh = tRefresh;
  }
  SetFocus(GetDlgItem(window, ID_URL_LIST));
}

void _WL_UrlReplace( int window = Parse_Int( "/DLGHANDLE=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               9/26/96 4:21PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int orgwinid = window_id;
  int tRefresh = Refresh;
  int start_line = 1;
  int rec_count  = 0;

  int numsel = LBGetSelectCount (GetDlgItem( window, ID_URL_LIST));
  if ( numsel > 0)
  {
    if ( VerifyDlg ( "Replace " + str (numsel) + " Url(s) in current file",
      "Replace Urls", "", 0, 0) == id_Std_Yes)
    {
      if ( g_Url_Mode)
      {
        switch_win_id (g_Url_GListWindow);
      }
      else
      {
        switch_win_id (g_Url_PListWindow);
      }

      LBGetStartCount (GetDlgItem (window, ID_URL_LIST), start_line, rec_count);
      for ( int j = rec_count - 1; j >= 0; j-- ) {
        if ( LBIsItemSelected (GetDlgItem( window, ID_URL_LIST), j) > 0 ) {
          goto_line (start_line + j + 1);

          str curline [1024] = get_line;
          str newurl  = parse_str('URL=', curline);

          WL_EditAnchor (parse_str('OURL=', curline), newurl);

          if ( g_Url_Mode)
          {
            switch_win_id (g_Url_GListWindow);
          }
          else
          {
            switch_win_id (g_Url_PListWindow);
          }
          goto_line (start_line + j + 1);
          put_line (FLD_BMP + FLDBMP_NORM + FLD_URL + newurl);
        }
      }
      Save_File;
      SendDlgItemMessage (window, ID_URL_LIST, WM_ML2_REDRAW, 0, 0);
      switch_win_id(orgwinid);

    }
  }
  refresh = tRefresh;
  SetFocus(GetDlgItem(window, ID_URL_LIST));
}  // _WL_UrlReplace

void _WL_MultUrlReplace( int window = Parse_Int( "/DLGHANDLE=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               9/26/96 2:30PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int loadedfile,
      found,
      orgwinid  = window_id,
      orm       = refresh,
      oim       = insert_mode;

  str tstr [1024];

  refresh     = False;
  insert_mode = True;

  if ( g_Url_Mode)
  {
    switch_win_id (g_Url_GListWindow);
  }
  else
  {
    switch_win_id (g_Url_PListWindow);
  }
  mark_pos;

  int start_line = 1;
  int rec_count  = 0;
  if ( g_Url_Mode)
  {
    DBGetPage (_ConfigFile, WL_URLPAGE, start_line, rec_count);
  }
  else
  {
    DBGetPage (g_CurPrjName, WL_URLPAGE, start_line, rec_count);
  }
  if ( rec_count > 0)
  {
    goto_line (start_line);
    goto_col  (1);

    int jx = 0;
    int jy = rec_count;
    while ( find_text(FLDBMP_EDIT, jy, 0) )
    {
      tstr = get_line;
      set_global_str('!WLOURL' + str (++jx), parse_str('OURL=', tstr));
      set_global_str('!WLNURL' + str (jx), parse_str('URL=', tstr));
      down;
      goto_col(1);
      jy = ((start_line + rec_count) - c_line) - 1;
    }
    goto_mark;
    int numchanges = jx;

    str srchfile [260] = "";
    int index = 0;
    // Loop through all project files
    if ( FirstProjectFile (index, srchfile, True))
    {
      goto Loop;

      while ( NextProjectFile (index, srchfile, True))
      {
  Loop:
        ExpandProjectFileName (srchfile);
        // See if file is loaded, if it is not then load it
        if ( !switch_file(srchfile) )
        {
          create_window;
          load_file(srchfile);
          if ( error_level != 0)
          {
            // Invalid file name Put a message up ?
            delete_window;
            continue;
          }
          loadedfile = 1;
        }
        else
        {
          mark_pos;
          tof;
          loadedfile = 0;
        }
        make_message('Replacing URLs in ' + truncate_path(file_name));

        while ( find_text('<A.@($^)@.@HREF.@($^)@.@=.@($^)@.@"', 0, _RegExp)  )
        {
          goto_line (search_end_line);
          goto_col  (search_end_col);
          mark_pos;
          tstr = Get_Context("[A-Za-z0-9@.:_/#@~@@]");
          goto_mark;
          jx    = 1;
          found = 0;
          while ( (jx <= numchanges) && (!found) )
          {
            if ( tstr == global_str('!WLOURL' + str(jx)) )
            {
              str_block_begin;
              goto_col (c_col + length(tstr));
              block_end;
              delete_block;
              text (global_str('!WLNURL' + str(jx)));
              found = 1;
            }
            else
            {
              jx++;
            }
          }
        }
        save_file;
        // If file was loaded the save it and delete window
        if ( loadedfile )
        {
          delete_window;
        }
        else
        {
          goto_mark;
        }
      }
    }

    if ( g_Url_Mode)
    {
      switch_win_id (g_Url_GListWindow);
    }
    else
    {
      switch_win_id (g_Url_PListWindow);
    }
    for ( jx = 1; jx <= numchanges; jx++ )
    {
      goto_line (start_line);
      goto_col  (1);
      if (find_text (FLD_URL + global_str('!WLNURL' + str (jx)), rec_count, 0))
      {
        put_line  (FLD_BMP + FLDBMP_NORM + FLD_URL + global_str('!WLNURL' + str (jx)));
      }
      set_global_str('!WLOURL' + str(jx), '');
      set_global_str('!WLNURL' + str(jx), '');
    }
    save_file;
    ListSetCount(GetDlgItem(window, ID_URL_LIST), rec_count);
  }
  switch_win_id(orgwinid);
  insert_mode = oim;
  refresh     = orm;
  SetFocus(GetDlgItem(window, ID_URL_LIST));
  make_message('URL replace done.');
}


void _WL_ScanPrjUrl( int window = Parse_Int( "/DLGHANDLE=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               9/26/96 3:38PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int tId = window_id,
      loadedfile,
      tRefresh = refresh,
      tInsert  = insert_mode;
  str srchfile,
      tempstr;


  refresh     = False;
  insert_mode = True;

  int lang_flag = 0;

  working;

  int start_line = 1;
  int rec_count  = 0;
  DBGetPage (g_CurPrjName, WL_URLPAGE, start_line, rec_count);
  if ( rec_count)
  {
    down;
    goto_col (1);
    if ( find_text (FLDBMP_EDIT + FLD_URL, rec_count, 0) )
    {
      int retval = VerifyDlg( "You have made edit changes and this will destroy all changes. Do you wish to continue?", "Url Scan", "", 0, 0 );
      // Got an error we should put up a dialog.
      if ( retval == id_std_no)
        goto abort;
    }

    goto_line (start_line);
    block_begin;
    goto_line (start_line + rec_count - 1);
    block_end;
    delete_block;
  }
  rec_count = 0;

  int index = 0;
  if ( FirstProjectFile (index, srchfile, True))
  {
    goto Loop;

    while ( NextProjectFile (index, srchfile, True))
    {
Loop:
      ExpandProjectFileName (srchfile);


      if ( !switch_file(srchfile) )
      {
        create_window;
        load_file (srchfile);
        if ( error_level != 0)
        {
          delete_window;
          int retval = VerifyDlg( "Continue?", "Project File " + srchfile + " not Found!", "", 0, 0 );
          // Got an error we should put up a dialog.
          if ( retval == id_std_yes)
          {
            continue;
          }
          else
          {
            goto Abort;
          }

        }
        loadedfile = 1;
      }
      else
      {
        mark_pos;
        tof;
        loadedfile = 0;
      }
      int search_id = window_id;

      make_message('Searching for URLs in '+ truncate_path(file_name));

      while ( find_text('HREF.@($^)@.@=', 0, _RegExp)  )
      {
        goto_line (search_end_line);
        goto_col (search_end_col);
        mark_pos;
        while (!at_eof)
        {
          forward_till_not (" \t\xff");
          if ( !at_eol)
          {
            break;
          }
          down;
          goto_col (1);
        }
        if ( at_eof)
        {
          goto_mark;
          continue;
        }
        int tline;
        int tcol;
        if ( cur_char == "\"")
        {
          right;
          tcol = c_col;
          tline = c_line;
          while (!at_eof )
          {

            forward_till ("\"");
            if ( !at_eol)
            {
              break;
            }
            down;
            goto_col (1);
          }
        }
        else
        {
          tcol = c_col;
          tline = c_line;
          forward_till("> \t\xff");
        }
        if ( at_eof)
        {
          pop_mark;
          continue;
        }
        left;
        tempstr = StrGet (tCol, tLine, c_Col, c_line);
        pop_mark;
        switch_win_id (g_URL_PListWindow);
        goto_line (start_line);
        goto_col  (1);
        if ( find_text (FLD_URL + tempstr, rec_count, 0) == 0)
        {
          goto_line (start_line);
          cr;
          up;
          put_line (FLD_BMP + FLDBMP_NORM + FLD_URL + tempstr);
          rec_count++;

        }
        switch_win_id (search_id);
      }
      if ( loadedfile )
      {
        delete_window;
      }
      else
      {
        goto_mark;
      }
    }
  }
  switch_win_id (g_URL_PListWindow);
  save_file;
  DBSortPage (g_CurPrjName, WL_URLPAGE, start_line, rec_count, FLD_URL, 1, 0);

  ListSetCount(GetDlgItem(window, ID_URL_LIST), rec_count);
  SetFocus(GetDlgItem(window, ID_URL_LIST));

Abort:
  switch_win_id(tId);
  refresh = tRefresh;
  SetFocus (GetDlgItem(window, ID_URL_LIST));
  make_message('URL Project Scan Done.');
}

void ChangeToGlobal( int window )
/********************************************************************
                              Multi-Edit Macro
                               11/22/96 0:29AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  ShowWindow (GetDlgItem (window, ID_URL_SCAN), SW_HIDE);
  EnableWindow (GetDlgItem (window, ID_URL_SCAN), 0);
  ShowWindow (GetDlgItem (window, ID_URL_ADD),  SW_SHOW);
  EnableWindow (GetDlgItem (window, ID_URL_ADD), 1);
  ShowWindow (GetDlgItem (window, ID_URL_REMOVE),  SW_SHOW);
  EnableWindow (GetDlgItem (window, ID_URL_REMOVE), 1);

  int tRefresh = refresh;
  refresh = False;
  int o_id = window_id;
  int start_line = 1;
  int rec_count  = 0;
  DBGetPage (_ConfigFile, WL_URLPAGE, start_line, rec_count);
  g_URL_GListWindow = window_id;

  SendMessage (GetDlgItem(window, ID_URL_LIST), WM_ML2_SETLISTBUF, cur_window, start_line - 1);
  ListSetCount(GetDlgItem(window, ID_URL_LIST), rec_count);
  SetFocus(GetDlgItem(window, ID_URL_LIST));

  g_Url_Mode = 1;
  switch_win_id (o_id);
  refresh = True;

}  // ChangeToGlobal

void ChangeToProject( int window )
/********************************************************************
                              Multi-Edit Macro
                               11/22/96 0:30AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  ShowWindow (GetDlgItem (window, ID_URL_SCAN), SW_SHOW);
  EnableWindow (GetDlgItem (window, ID_URL_SCAN), 1);
  ShowWindow (GetDlgItem (window, ID_URL_ADD),  SW_HIDE);
  EnableWindow (GetDlgItem (window, ID_URL_ADD), 0);
  ShowWindow (GetDlgItem (window, ID_URL_REMOVE),  SW_HIDE);
  EnableWindow (GetDlgItem (window, ID_URL_REMOVE), 0);

  int tRefresh = refresh;
  refresh = False;
  int o_id = window_id;
  int start_line = 1;
  int rec_count  = 0;
  DBGetPage (g_CurPrjName, WL_URLPAGE, start_line, rec_count);
  g_URL_PListWindow = window_id;

  SendMessage (GetDlgItem(window, ID_URL_LIST), WM_ML2_SETLISTBUF, cur_window, start_line - 1);
  ListSetCount(GetDlgItem(window, ID_URL_LIST), rec_count);
  SetFocus(GetDlgItem(window, ID_URL_LIST));

  g_Url_Mode = 0;
  switch_win_id (o_id);
  refresh = True;
}  // ChangeToProject

int _WL_URL_MgmtProc(int &retval, int window, message, wparam, lparam, str parms)
{
  int orgwinid = window_id;
  switch ( message )
  {
    case WM_DESTROY :
      g_hURLMgmtDlg = 0;
      g_URL_PListWindow = 0;
      g_URL_PListWindow = 0;
      break;

    case WM_COMMAND :
      switch ( wparam )
      {
      case DLG_WCMD_INIT :
        if ( g_Url_Mode)
        {
          ChangeToGlobal (window);
        }
        else
        {
          ChangeToProject (window);
        }
        break;
      case ID_URL_GLOBAL :
        ChangeToGlobal(window);
        break;

      case ID_URL_PROJECT :
        ChangeToProject (window);
        break;

      case ID_URL_LIST:                     // Files list box
        switch ( lparam >> 16 )
        {
          case LBN_SETFOCUS :
            SetDefaultButton (window, ID_URL_EDIT);
            break;
        }
        break;

      case ID_URL_PRJ :
        Project_Manager ();
        break;

      case ID_URL_CC :
        WL_CommonCodeMgr ();
        break;

      case WL_WM_NEWPROJECT :
        if ( g_Url_Mode == 0)
        {
          ChangeToProject (window);
        }

        SetWindowText (GetDlgItem (window, ID_URL_PRJNAME), g_CurPrj);
        break;
      }
      break;
  }
  return(DlgMessageProc(retval, window, message, wparam, lparam, parms));
}


void WL_URLDatabase(  int url_insert = Parse_Int( "/UI=", mparm_str ),
                      int parentdlg  = Parse_Int( "/DLGHANDLE=", mparm_str ),
                      int id = Parse_Int( "/ID=", mparm_str ))
/********************************************************************
                              Multi-Edit Macro
                               9/25/96 11:15AM

  Function: Allows modification of project files and urls for project
  Entry   : none
  Exit    : none

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  if ( g_hURLMgmtDlg != 0 ) {
    DlgSetActiveWindow( g_hURLMgmtDlg );
		return ( );
	}
  int start_line = 1;                   // Create Page if does not exist
  int rec_count  = 0;
  int old_win = window_id;
  int tRefresh = refresh;

  refresh = False;
  start_line = 1;

  if (DBGetPage (_ConfigFile, WL_URLPAGE, start_line, rec_count) != _NoError)
  {
    MsgDlg ("DB not Found", "URL Manager Error", "", 1);
    goto url_exit;
  }
  g_URL_GListWindow = window_id;


  start_line = 1;
  if (g_CurPrjName != "")
  {
    if (DBGetPage (g_CurPrjName, WL_URLPAGE, start_line, rec_count) == _NoError)
    {
      FixProject ();
    }
    else
    {
      goto create_empty;
    }
  }
  else
  {
create_empty:
    create_window;
    window_attr = $81;

    start_line      = 1;
    rec_count       = 0;

    g_CurPrj      = "";
    g_CurPrjName  = "";
    g_RootPath    = "";
    g_WLCCPath      = "";
  }
  g_URL_PListWindow = window_id;

  g_Url_Mode = 0;

  int dlg;
  DlgCreate(dlg);

  g_hURLMgmtDlg = dlg;

  DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_HTML_142",
    1, 1, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Global List",
    Dlg_PosOffset + 7, Dlg_PosOffset + Dlg_Units + 2, 0, 0,
    ID_URL_GLOBAL, 0, "");
  DlgSetInt (dlg, ID_URL_GLOBAL, g_URL_Mode != 0);

  DlgAddCtrl( dlg, DLG_RadioButton, "&Project List",
    Dlg_PosOffset + 15, Dlg_PosOffset, 0, 0,
    ID_URL_PROJECT, 0, "");
  DlgSetInt (dlg, ID_URL_PROJECT, g_URL_Mode == 0);

  DlgAddCtrl( dlg, DLG_GreyFrame, "",
    Dlg_Units | 2, 3, 43, DLG_Units | 10,
    -1, 0, "");

  DlgAddCtrl( dlg, DLG_Static, g_CurPrj,
    2, Dlg_PosOffset | DLG_Units | 2, 0, 0,
    ID_URL_PRJNAME, 0, "");

  if ( url_insert)
  {
    DlgAddCtrl( dlg, DLG_ListBox, "BMP=/H=15/W=15/T=3URL=/W=15/T=0",
      Dlg_Units, DLG_PosOffset | Dlg_Units | 10, 44, DLG_Units | ((13 * 11)),
      ID_URL_LIST, DLGF_LBINCSEARCH | DLGF_LB_HSCROLL,
      "/HSCROLL=255" +
      "/WIN=" + str(cur_window) +
      "/SLINE=" + str (start_line) +
      "/RECS=" + str (rec_count));

    DlgAddCtrl( dlg, DLG_PushButton, "&Insert",
      1, 17, Dlg_StanBtnWidth, 0,
      ID_URL_INSERT, DLGF_DefButton,
      "/M=_WL_InsertUrl /PARENT=" + str(parentdlg) + "/ID=" + str (id));

    DlgAddCtrl( dlg, DLG_PushButton, "&Close",
      Dlg_PosOffset + Dlg_StanBtnWidth + 1, 17, Dlg_StanBtnWidth, 0,
      ID_URL_CLOSE, 0, "/R=0");


    DlgAddCtrl( dlg, DLG_PushButton, "&Help",
      35, 17, DLG_StanBtnWidth, 0,
      ID_URL_HELP, 0, "/R=2");

    DlgExecute( dlg, ID_URL_LIST, "WebLair URL Manager", h_urlmgr,
      "/RPOS=WLURLPOS/HOOK=_WL_URL_MgmtProc", 0);
    DlgKill (dlg);
  }
  else
  {
    DlgAddCtrl( dlg, DLG_ListBox, "BMP=/H=15/W=15/T=3URL=/W=15/T=0",
      Dlg_Units, DLG_PosOffset | Dlg_Units | 10, 44, DLG_Units | ((13 * 11)),
      ID_URL_LIST, DLGF_LB_EXTENDEDSEL | DLGF_LBINCSEARCH | DLGF_LB_HSCROLL,
      "/HSCROLL=255" +
      "/INSWCMD=" + str(ID_URL_ADD) +
      "/DELWCMD=" + str(ID_URL_REMOVE) +
      "/WIN=" + str(cur_window) +
      "/SLINE=" + str (start_line) +
      "/RECS=" + str (rec_count));

    DlgAddCtrl( dlg, DLG_PushButton, "&Edit",
      46, Dlg_PosOffset, Dlg_StanBtnWidth, 0,
      ID_URL_EDIT, 0, "/M=_WL_ModifyUrl");
    DlgAddCtrl( dlg, DLG_PushButton, "&Add",
      DLG_PosOffset,  Dlg_PosOffset + (Dlg_Units | 16), Dlg_StanBtnWidth, 0,
      ID_URL_ADD, 0, "/M=_WL_AddUrl");

    DlgAddCtrl( dlg, DLG_PushButton, "&Scan",
      DLG_PosOffset,  Dlg_PosOffset, Dlg_StanBtnWidth, 0,
      ID_URL_SCAN, 0, "/M=_WL_ScanPrjUrl");

    DlgAddCtrl( dlg, DLG_PushButton, "&Remove",
      DLG_PosOffset,  Dlg_PosOffset + (Dlg_Units | 16), Dlg_StanBtnWidth, 0,
      ID_URL_REMOVE, 0, "/M=_WL_RemoveUrl");

    DlgAddCtrl( dlg, DLG_GroupBox, "Replace",
      Dlg_NegOffset + 1,  Dlg_PosOffset + (Dlg_Units | 16), Dlg_StanBtnWidth + 2, Dlg_Units + 40,
      -1, 0, "");

    DlgAddCtrl( dlg, DLG_PushButton, "&File",
      DLG_PosOffset + 1,  Dlg_PosOffset + (Dlg_Units | 10), Dlg_StanBtnWidth, 0,
      ID_URL_REPLACE, 0, "/M=_WL_UrlReplace");

    DlgAddCtrl( dlg, DLG_PushButton, "Pro&ject",
      DLG_PosOffset,  Dlg_PosOffset + (Dlg_Units | 16), Dlg_StanBtnWidth, 0,
      ID_URL_REPLACEALL, 0, "/M=_WL_MultUrlReplace");
    DlgAddCtrl( dlg, DLG_PushButton, "&Close",
      1, 17, Dlg_StanBtnWidth, 0,
      ID_URL_CLOSE, 0, "/R=0");

    DlgAddCtrl(dlg, Dlg_BitmapBtn, 'BT_HTML_156',
      Dlg_PosOffset + 15, DLg_NegOffset | (Dlg_Units | 5), 0, 0,
      ID_URL_PRJ, 0, "");
    DlgAddCtrl(dlg, Dlg_BitmapBtn, 'BT_HTML_149',
      Dlg_PosOffset + 7, Dlg_PosOffset, 0, 0,
      ID_URL_CC, 0, "");

    DlgAddCtrl( dlg, DLG_PushButton, "&Help",
      45, 17, DLG_StanBtnWidth, 0,
      ID_URL_HELP, 0, "/R=2");

    DlgExecute( dlg, ID_URL_LIST, "WebLair URL Manager", h_urlmgr,
      "/RPOS=WLURLPOS/HOOK=_WL_URL_MgmtProc", Dlg_Modeless | Dlg_NoParDisable);
  }

url_exit:
  switch_win_id(old_win);
  refresh = tRefresh;
}
