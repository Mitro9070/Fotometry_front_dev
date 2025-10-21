#include win32.sh
#include messages.sh
#include mew.sh
#include metools.sh
#include mewlib32.sh
#include weblair.sh
#include dbtools.sh
#include dialog.sh
#include wlparse.sh
#include mewlist2.sh
#include project.sh
#include stddlgs.sh
#include reswin.sh
#include wlcommon.sh


#define _wl_cc_help "weblair^Common Code Manager"
macro_file wlcommon;


#define _ID_CC_LIST     1000
#define _ID_CC_EDIT     500
#define _ID_CC_RENAME   501
#define _ID_CC_ADD      510
#define _ID_CC_DELETE   511
#define _ID_CC_UPDATE   2000
#define _ID_CC_FILE     520
#define _ID_CC_PROJECT  521
#define _ID_CC_INSERT   110
#define _ID_CC_HELP     111



void wl_SetCommonCode (str ccid=parse_str('/CCID=', mparm_str),
                      int ccwinid=parse_int('/CWIN=', mparm_str))
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/8/96 11:50AM

 Function : Loads up the common code HTML file specified in ccid or
 prompts for and loads that file to allow edits and/or updating of
 HTML files that use that common code.
  Entry   : ccid = the identifier of the common code section
            ccwinid = the window id of the already loaded common code
  Exit    : none

***********************************************************************/
{
  int orm = refresh, dlg;
  refresh = TRUE;
  if ( (ccid != '') )
  {
    return_str = AddTrailingSlash(g_WLCCPath) + ccid + "." + _wl_CommonCodeExt;
    rm("LDFILES /NRL=1/LC=1/DE=1");
  }
  else if ( (ccid == '') && (ccwinid == 0) )
  {
    rm("wl_CommonCodeMgr");
  }
  else
  {
    switch_win_id(ccwinid);
    redraw;
  }
}





int wl_SelectCommonCode( struct _wl_HtmlContext ctx, int m )
{
  struct _wl_HtmlContext ctx2;
  str tstr;
  str fn;
  int tpb = persistent_blocks;
  int result = false;

  persistent_blocks = true;
  mark_pos;

  wl_GetHtmlContextValue(ctx,"CCID",fn);
  fn = caps(fn);

  switch ( ctx.tag_name )
  {
    case '!--BEGIN' :
          while(find_text("<!--END",0,0))
          {
            if( wl_GetHtmlContext(ctx2,0) )
            {
              if(wl_GetHtmlContextValue(ctx2, "CCID", tstr ))
              {
                if(caps(tstr) == fn)
                {
                  block_stat = 3;
                  block_line1 = ctx.start_line;
                  block_col1 = ctx.start_col;
                  block_line2 = ctx2.end_line;
                  block_col2 = ctx2.end_col;
                  marking = false;
                  result=true;
                  break;
                }
              }
              wl_ReleaseHtmlContext(ctx2);
            }
            right;
          }

          break;

    case '!--END' :
          while(find_text("<!--BEGIN",0,_Backward ))
          {
            mark_pos;
            if( wl_GetHtmlContext(ctx2,0) )
            {
              if(wl_GetHtmlContextValue(ctx2, "CCID", tstr ))
              {
                if(caps(tstr) == fn)
                {
                  block_stat = 3;
                  block_line1 = ctx2.start_line;
                  block_col1 = ctx2.start_col;
                  block_line2 = ctx.end_line;
                  block_col2 = ctx.end_col;
                  marking = false;
                  result=true;
                  pop_mark;
                  break;
                }
              }
              wl_ReleaseHtmlContext(ctx2);
            }
            goto_mark;
            left;
            if((c_line == 1) && (c_col == 1))
            {
              break;
            }
          }
          break;

  }
  goto_mark;
  if((result) && (m == 1))
  {
    delete_block;
    goto_line(block_line1);
    goto_col(block_col1);
  }
  redraw;
  persistent_blocks = tpb;
  return(result);
}


void wl_InsertCommonCodeLo ( str fn, int overwriteblock )
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/11/96 3:31PM

  Function: Inserts a common code block at the current cursor position.
***********************************************************************/
{
  int orgwin = window_id,
      ccwinnum,
      ccnumlines,
      jx,
      ct,
      tc,
      orm = refresh,
      oim = insert_mode;

  {
    push_undo;
    refresh = 0;
    insert_mode = 1;

    if(!switch_file( fn ))
    {
      return_str = fn;
      rm("LDFiles /LC=1/NRL=1");
      refresh = 0;
      make_window_visible(false);
    }

    ccwinnum = cur_window;


    ct = cur_file_time;

    fn = truncate_path(truncate_extension(fn));
    eof;
    ccnumlines = c_line;
    tof;
    switch_win_id(orgwin);

    if(overwriteblock || ((block_stat) && (!persistent_blocks) && Typing_Overwrites_Block))
    {
      if(block_stat == 3)
      {
        delete_block;
      }
      if(block_stat == 1)
      {
        delete_block;
        goto_col(1);
      }
    }

    if( shorten_str(get_line) != "")
    {
      cr;
      cr;
      up;
    }

    goto_col(1);

    mark_pos;
    text('<!--Begin CCID="'+ fn + '" CCTD=#' + hex_str(ct) + ' -->');
    cr;
    goto_col(1);
    tab_right;
    tc = c_col;

    for ( jx = 1; jx <= ccnumlines; jx++ )
    {
      goto_col(tc);
      text(get_line_from_win(jx, ccwinnum));
      eol;
      cr;
    }
    goto_col(1);
    text('<!--End CCID="'+ fn + '" -->');
    goto_mark;
  //  switch_window(ccwinnum);
  //  delete_window;
    switch_win_id(orgwin);

    insert_mode = oim;
    refresh = orm;
    pop_undo;
  }
}

void wl_InsertCommonCode( str fn )
{
  int tr = refresh;
  struct _wl_HtmlContext ctx;
  str curstring;

  refresh = false;
  push_undo;
  mark_pos;
  if(GetStatusAtCursor & 0x11)
  {
    if( wl_GetHtmlContext(ctx,0) )
    {
      switch ( caps(ctx.tag_name) )
      {
        case '!--BEGIN' :
        case '!--END' :
            wl_SelectCommonCode(ctx,1);
            break;

        default:
            wl_ReleaseHtmlContext(ctx);
            Beep;
            make_message("Can't insert common code into a tag.");
            goto_mark;
            goto done;
      }
      wl_ReleaseHtmlContext(ctx);
    }
  }

  wl_InsertCommonCodeLo( AddTrailingSlash(g_WLCCPath) + fn, false );
  pop_mark;


done:
  pop_undo;
  refresh = tr;

}

global {
  int g_files_processed;
}

void wl_CCSaveAll ( )
{
  int tr = refresh;
  int tw = cur_window;
  int jx;
  refresh = false;


  for(jx = 1; jx <= window_count; jx++)
  {
    switch_window(jx);
    if(caps(Get_Extension(file_name)) == caps( _wl_CommonCodeExt ))
    {
      if(file_changed)
      {
        if(file_exists(file_name))
        {
          rm("SAVEFILE /NP=1/NM=1/NCO=1");
        }
      }
    }
  }
  switch_window( tw );
  refresh = tr;
}

void wl_CCUpdateCurrent( )
{
  int tr = refresh;
  struct _wl_HtmlContext ctx;
  str fn,tstr;
  int ct;

	struct WIN32_FIND_DATA 	New_Fd;
  struct DOS_FIND_DATA 		Old_Fd;

  int Find_Handle;


  refresh = false;
  push_undo;
  mark_pos;
  if( wl_GetHtmlContext(ctx,0) )
  {
    switch ( caps(ctx.tag_name) )
    {
      case '!--BEGIN' :
          wl_GetHtmlContextValue( ctx, "CCID", fn );
          wl_GetHtmlContextValue( ctx, "CCTD", tstr );
          ct = wl_ParseIntValue(tstr);

          fn = AddTrailingSlash(g_WLCCPath) + fn + "." + _wl_CommonCodeExt;

          Find_Handle = FindFirstFile( fn, &New_Fd, &Old_Fd );
          if ( Find_Handle ) {
            FindClose(find_handle);
            if(ct < old_fd.time)
            {
              ++g_files_processed;
              wl_SelectCommonCode(ctx,1);
              wl_InsertCommonCodeLo( fn, false );
            }
          }
          break;

      default:
    }
    wl_ReleaseHtmlContext(ctx);
  }



done:
  goto_mark;
  pop_undo;
  refresh = tr;

}


void wl_CCUpdateFile( int wid = parse_int("/WID=",mparm_str))
{
  int tr = refresh;
  int tw = window_id;
  refresh = false;

  make_message("Processing: " + truncate_path(file_name) + "...");

  switch_win_id(wid);
  working;

  push_undo;
  mark_pos;
  tof;
  while( find_text("<!--BEGIN",0,0))
  {
    working;
    wl_CCUpdateCurrent();
    right;
  }
  goto_mark;
  pop_undo;

  make_message(truncate_path(file_name) + " processed.");
  switch_win_id(tw);
  refresh = tr;

}

void wl_CCUpdateProject()
{
  int tw = window_id;
  int tr = refresh;
  int count = 0;

  int prjfileindex;
  str fn;

  int loadres;

  working;
  refresh = false;

  wl_CCSaveAll();

  int loopres = FirstProjectFile( prjfileindex, fn, 1 );

  g_files_processed = 0;

  while ( loopres )
  {
    ++count;
    working;
    error_level = 0;
    ExpandProjectFileName( fn );
    loadres = 0;
    if(!switch_file(fn))
    {
      return_str = fn;
      refresh = false;
      //rm("LDFILES /CW=1/NHA=1/NSW=1/NWS=1");
      create_window;
      Rm( "ExtSetup /PRE=1/EXT=" + Get_Extension( fn ) );
      load_file(fn);
      refresh = false;
      if(!error_level)
      {
        rm("EXTSETUP");
        loadres = 1;
      }
      else
      {
        delete_window;
        rm("MEERROR");
        error_level = 0;
        continue;
      }
    }
    wl_CCUpdateFile(0);
    if(loadres)
    {
      if(file_changed)
      {
        rm("SAVEFILE /NP=1/NM=1/NCO=1");
      }
      delete_window;
    }
    loopres = NextProjectFile( prjfileindex, fn, 1 );
  }

  switch_win_id(tw);
  refresh = tr;
  redraw;
  make_message(str(count) + " file(s) processed, " + str( g_files_processed ) + " file(s) changed.");

}



int wl_CCValidateDir() trans2
{
  int result = 1;
  if(file_exists( RemoveTrailingSlash(g_WLCCPath)) != 2)
  {
    result = 0;
    if( VerifyDlg( "Create " + RemoveTrailingSlash(g_WLCCPath) + "?",
          "Common Code Directory Does Not Exist", "", 0, 0 ) == id_std_Yes)
    {
      error_level = 0;
      MkDir(RemoveTrailingSlash(g_WLCCPath));
      if(error_level)
      {
        rm("MEERROR");
        error_level = 0;
      }
      else
      {
        result = 1;
      }
    }

  }
  return(result);
}


str wl_CreateCommonCode () trans2
/********************************************************************
                                                     Multi-Edit Macro
                                                       1/11/96 3:33PM

  Function: Creates a common code section from a marked block or from
            scratch

*********************************************************************/
{
  str fname,
      ext = '.' + _wl_CommonCodeExt;

  int dlg,
      orgwin,
      blockcreate = block_stat,
      oim = insert_mode,
      opb = persistent_blocks,
      tr = refresh,
      ccwinid = window_id,
      result;

  refresh = FALSE;

LoopAgain:
  DlgCreate(dlg);
  DlgAddCtrl( dlg, DLG_Static, 'Name:', 2,  1, 0, 0, 1005, 0, "");
  DlgAddCtrl( dlg, Dlg_Text, 'FOOTER', 10, Dlg_PosOffset, 40, 1, 1015, 0, "/ML=260");
  DlgAddCtrl( dlg, Dlg_PushButton, 'OK', 1, Dlg_Units | 30, Dlg_StanBtnWidth, 1, 2000, 0, "/R=1");
  DlgAddCtrl( dlg, Dlg_PushButton, 'Cancel', 15, Dlg_PosOffset, Dlg_StanBtnWidth, 1, 2005, 0, "/R=0");
  DlgAddCtrl( dlg, Dlg_PushButton, 'Help', 35, Dlg_PosOffset, Dlg_StanBtnWidth, 1, 2010, 0, "/R=2");
  if (DlgExecute(dlg, 1015, 'Common Code ID Setup', _wl_cc_help, '', 0) == 1)
  {
    fname = DlgGetStr(dlg, 1015);
    DlgKill(dlg);
    if ( get_extension(fname) == '' )
    {
      fname += ext;
    }
    fname = AddTrailingSlash(g_WLCCPath) + fname;
    if ( file_exists(fname) )
    {
      DlgCreate(dlg);
      DlgAddCtrl( dlg, DLG_Icon, "IC_QUESTION", 1, 1, 0,0,100,0, "" );
      DlgAddCtrl( dlg, DLG_Static, "The file "+fname+" already exists.  Okay to overwrite?", 8, 2, 0, 2,101,0, "" );
      DlgAddCtrl( dlg, DLG_PushButton, "&Yes", 8, 4, DLG_StanBtnWidth,0,110,0, "/R=1" );
      DlgAddCtrl( dlg, DLG_PushButton, "&No", 20, DLG_PosOffset, DLG_StanBtnWidth,0,111,0, "/R=0" );
      DlgAddCtrl( dlg, DLG_PushButton, "&Help", 35, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=2" );
      result = DlgExecute( dlg, 110,"Overwrite File?", _wl_cc_help,"", 0 );
      DlgKill(dlg);
      if ( result = 0 )
      {
        goto LoopAgain;
      }
    }
    orgwin = cur_window;
    int orig_block_stat = block_stat;

    create_window;
    file_name = fname;
    //rm("EXTSETUP");

    int ccdid = window_id;
    if ( orig_block_stat )
    {
      window_copy( orgwin );
    }

    save_file;
    delete_window;
    switch_win_id(ccwinid);
    wl_InsertCommonCodeLo( fname, true );
  }
  else
  {
    DlgKill(dlg);
  }
  refresh = tr;
  redraw;
  return(fname);
}



#define _wl_CCBtnWidth 12

void wl_CCMgrReload( int wid = parse_int("/WID=", mparm_str), str loc, int resetlist, int dlghandle ) trans2
{
	struct WIN32_FIND_DATA 	New_Fd;
  struct DOS_FIND_DATA 		Old_Fd;

  int Find_Handle;
  int tw = window_id;
  int count;
  int hw;

  switch_win_id( wid );

  str old_fn = get_line;

  if(loc != "")
    old_fn = loc;


  erase_window;

  Find_Handle = FindFirstFile( AddTrailingSlash(g_WLCCPath) + "*." + _wl_CommonCodeExt, &New_Fd, &Old_Fd );
  if ( Find_Handle ) {
    do {
      Put_Line(truncate_extension(New_Fd.cFileName));
      down;
    } while ( FindNextFile( Find_Handle, &New_Fd, &Old_Fd ) );
    FindClose( Find_Handle );
  }
  up;
  count = c_line;

  qsort_Lines(1, c_line, true,0,0,true);
  tof;
  find_text( "^" + make_literal_x( old_fn) + "$", 0, _RegExp );

  if(resetlist)
  {
    hw = GetDlgItem( dlghandle,  _ID_CC_LIST);
    ListSetCount( hw, count );
    SendMessage(hw, LB_SETCURSEL, c_line - 1, 0 );
    RedrawWindow( hw, 0, 0, RDW_INVALIDATE | RDW_ALLCHILDREN);
  }

  switch_win_id(tw);
}

prototype fprompt
{
  int FileOpDlg( int parent, int op, str fstr);
}

#DEFINE _FO_COPY   1
#DEFINE _FO_DELETE 2
#DEFINE _FO_MOVE   3
#DEFINE _FO_RENAME 4
#DEFINE _FO_SEND 5
#DEFINE _FO_CREATE_DIR 6
#DEFINE _FO_ATTRIBUTE 7

void wl_CCMgrRename( int dlghandle = parse_int("/DLGHANDLE=", mparm_str),
                     int wid = parse_int("/WID=", mparm_str)
                     ) trans2
{
  int tw = window_id;
  int tr = refresh;
  refresh = false;
  switch_win_id(wid);

  str old_fn = get_line;
  str new_fn;

  int dlg,result;

  SetFocus(GetDlgItem(dlghandle, _ID_CC_LIST));
  SetDefaultButton(dlghandle, _ID_CC_EDIT );

  DlgCreate(dlg);

  DlgAddCtrl( dlg, DLG_Static, "Rename:", 1, 1, 0, 0,-1,0, "" );
  DlgAddCtrl( dlg, DLG_Static, old_fn, Dlg_PosOffset | 10,  Dlg_PosOffset, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_BlackFrame, "", DLG_PosOffset,Dlg_PosOffset | Dlg_Units | 1, 40, DLG_Units | 9, -1, 0, "");

  DlgAddCtrl( dlg, DLG_Static, "&To:", 1,DLG_PosOffset | DLG_Units | 18, 0, 0,-1,0, "" );
  DlgAddCtrl( dlg, DLG_Text, old_fn, Dlg_PosOffset | 10,  Dlg_PosOffset, 40, 0, 1000, 0, "260");

  DlgAddCtrl( dlg, DLG_PushButton, "Ok", 1, Dlg_PosOffset | 2, DLG_StanBtnWidth,0,110,DLGF_DefButton, "/R=1" );
  DlgAddCtrl( dlg, DLG_PushButton, "Cancel", Dlg_PosOffset | (Dlg_StanbtnWidth + 1), DLG_PosOffset, DLG_StanBtnWidth,0,111,0, "/R=0" );
  DlgAddCtrl( dlg, DLG_PushButton, "&Help", 41, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=2" );

  result = DlgExecute( dlg, 1000,"Rename Common Code File", _wl_cc_help,"", 0 );
  if(result)
  {
    new_fn = AddTrailingSlash(g_WLCCPath) + Truncate_Extension(DlgGetStr(dlg, 1000 )) + "." + _wl_CommonCodeExt;
    old_fn = AddTrailingSlash(g_WLCCPath) + old_fn + "." + _wl_CommonCodeExt;

    if(file_exists(new_fn))
    {
      beep;
      messagebox(0, new_fn + " already exists!", "Unable To Rename File", mb_ok | mb_iconexclamation);
    }
    else
    {
      if(Switch_File(old_fn))
      {
        file_name = new_fn;
        save_file;
        del_file(old_fn);
      }
      else
      {
        rename_file( old_fn,
                    new_fn);
      }
      switch_win_id( tw );

      wl_CCMgrReload( wid, truncate_path(truncate_extension(new_fn)), true, dlghandle );
    }
  }

  DlgKill(dlg);

  switch_win_id(tw);
  refresh = tr;
  return_int = 1;
}



void wl_CCMgrOp( int m = parse_int("/M=", mparm_str), int wid = parse_int("/WID=", mparm_str),
                int dlghandle = parse_int("/DLGHANDLE=", mparm_str)) trans2
{
  int tr = refresh;
  int tw = window_id;
  str result;

  refresh = false;

  if(parse_int("/EXITDLG=",mparm_str))
  {
    if(switch_win_id(wid))
    {
      delete_window;
    }
    switch_win_id(tw);
    g_wl_CCMgrDlg = 0;
  }
  else
  {
    switch ( m )
    {
      // Insert cc
      case 1 :
        SetFocus(GetDlgItem(dlghandle, _ID_CC_LIST));
        SetDefaultButton(dlghandle, _ID_CC_EDIT);
        call get_list_line;
        wl_InsertCommonCode( result + "." + _wl_CommonCodeExt );
        return_int = 0;
        //PostMessage( dlghandle, WM_SYSCOMMAND, SC_CLOSE, 0 );
        break;

        // Edit cc
      case 2 :
        call get_list_line;
        return_str = AddTrailingSlash(g_WLCCPath) + result + "." + _wl_CommonCodeExt;
        error_level = 0;
        rm("LDFiles /LC=1/NRL=1");
        return_int = 0;
        //PostMessage( dlghandle, WM_SYSCOMMAND, SC_CLOSE, 0 );
        break;

        // Update file
      case 3 :
        SetFocus(GetDlgItem(dlghandle, _ID_CC_LIST));
        SetDefaultButton(dlghandle, _ID_CC_EDIT );
        wl_CCSaveAll();
        wl_CCUpdateFile( 0 );
        redraw;
        break;

        // Update project
      case 4 :
        SetFocus(GetDlgItem(dlghandle,  _ID_CC_LIST));
        SetDefaultButton(dlghandle, _ID_CC_EDIT );
        wl_CCUpdateProject();
        break;

        // Add new common code
      case 10 :
        SetFocus(GetDlgItem(dlghandle,  _ID_CC_LIST));
        SetDefaultButton(dlghandle, _ID_CC_EDIT );
        result = wl_CreateCommonCode();
        wl_CCMgrReload( wid, truncate_path(truncate_extension(result)), true, dlghandle );

        break;

        // Delete common code
      case 11 :
        call get_list_line;
        if( result == "")
        {
          beep;
          break;
        }
        SetFocus(GetDlgItem(dlghandle,  _ID_CC_LIST));
        SetDefaultButton(dlghandle, _ID_CC_EDIT );

        if( VerifyDlg( result,
              "Delete this file?", "", 0, 0 ) == id_std_Yes)
        {
          result = AddTrailingSlash(g_WLCCPath) + result + "." + _wl_CommonCodeExt;
          if(switch_file(result))
          {
            file_changed = false;
            rm("DELWIN");
            switch_win_id(tw);
            tw = window_id;
          }
          del_file( result );
          switch_win_id( wid );
          int t = c_line;
          del_line;
          if(at_eof)
            up;
          int t2=c_line;

          switch_win_id( tw );
          SendMessage( GetDlgItem(dlghandle,  _ID_CC_LIST), LB_DELETESTRING, t - 1, 0 );
          SendMessage( GetDlgItem(dlghandle,  _ID_CC_LIST), LB_SETCURSEL, t2 - 1, 0 );
          //wl_CCMgrReload( wid, get_line, false, dlghandle );
        }
        //SetFocus( GetDlgItem(dlghandle, 1000));
        //PostMessage(dlghandle, WM_COMMAND, 9999, 111 );

        break;


    }
  }

  refresh = tr;
  return();

get_list_line:
  {
    switch_win_id(wid);
    result = get_line;
    switch_win_id(tw);
    ret;
  }
}
int Wl_CCMgrProc(int &retval, int dlghandle, message, wparam, lparam, str parms)
{
  switch ( message )
  {
    case WM_COMMAND :
      switch ( wparam )
      {
        case WL_WM_NEWPROJECT :
          int wid = parse_int("/WID=", parms);
          wl_CCMgrReload( wid, "", true, dlghandle );
          //SetWindowText( GetDlgItem(dlghandle,1010),g_CurPrj);
          return(0);
      }
      break;

    case WM_SIZE :
    {
      struct TRect tr, tr2;
      int window = dlghandle;

      GetWindowRect( GetDlgItem(window, _ID_CC_EDIT), &tr);
      int bw = tr.right - tr.left;
      int bh = tr.bottom - tr.top;
      int tbw = (3 * bw) + 11;

      int w = (lparam & 0xffff);
      int h = (lparam >> 16 );

      int listwidth = w - tbw - 15;

      if(listwidth < 40)
          listwidth = 40;

      int btncol = listwidth + 6;
      int btnrow = 5;


      SetWindowPos( GetDlgItem(window, _ID_CC_LIST),
          0, 1, 1, listwidth, h - 5,
          SWP_NOACTIVATE | SWP_NOZORDER);

      SetWindowPos( GetDlgItem(window, _ID_CC_EDIT),
          0, btncol, btnrow, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);

      SetWindowPos( GetDlgItem(window, _ID_CC_RENAME),
          0, btncol, btnrow + bh + 1, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);

      SetWindowPos( GetDlgItem(window, _ID_CC_INSERT),
          0, btncol, btnrow + bh + bh + 2, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);

      btncol += bw+2;

      SetWindowPos( GetDlgItem(window, _ID_CC_ADD),
          0, btncol, btnrow, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);

      SetWindowPos( GetDlgItem(window, _ID_CC_DELETE),
          0, btncol, btnrow + bh + 1, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);

      SetWindowPos( GetDlgItem(window, _ID_CC_HELP),
          0, btncol, btnrow + bh + bh + 2, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);

      btncol += bw+4;

      GetWindowRect( GetDlgItem(window, _ID_CC_UPDATE), &tr);
      GetWindowRect( GetDlgItem(window, _ID_CC_FILE), &tr2);

      SetWindowPos( GetDlgItem(window, _ID_CC_UPDATE),
          0, btncol, btnrow, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);

      btncol = btncol + (tr2.left - tr.left);
      btnrow = btnrow + (tr2.top - tr.top );

      SetWindowPos( GetDlgItem(window, _ID_CC_FILE),
          0, btncol, btnrow, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);

      SetWindowPos( GetDlgItem(window, _ID_CC_PROJECT),
          0, btncol, btnrow + bh + 1, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE);



      break;

    }

  }
  return( DlgMessageProc(retval, dlghandle, message, wparam, lparam, parms));
}


global
{
  int g_RwCommonCodeTab "~CommonCodeTab";
}

void wl_CommonCodeMgr( ) trans2
{

  int M        = Parse_Int( "/M=", MParm_Str );
  int Dlg      = Parse_Int( "/DLG=", MParm_Str );
  int TWindow  = Window_Id;
  int TRefresh = Refresh;

  int tw = window_id;
  int ww;
  int tr = refresh;


  Refresh = false;
  switch ( M ) {

    case 0 :
      if ( !g_RwCommonCodeTab ) {
        g_RwCommonCodeTab = RwAddDlg( "Common Code", 0,
                         "/CM=1/RESTR=WebLair^wl_CommonCodeMgr //NS=1" +
                         "/IM=BT_HTML_149_S/BM=WebLair^wl_CommonCodeMgr" );
  		}
  		if ( Parse_Int( "/NS=", MParm_Str ) ) {
        Switch_Win_Id( TWindow );
			}
      else if ( g_RwCommonCodeTab ) {
        RwShow( _rws_Activate, g_RwCommonCodeTab );
        PostMessage( g_RwCommonCodeTab, wm_ShowWindow, 1, sw_OtherUnzoom );
			}
      break;

    case 1 :

      if(!wl_CCValidateDir())
        return ( );

      refresh = false;

      Create_Window;
      ww = window_Id;

      wl_CCMgrReload( ww, g_wl_CCLastFile, 0, 0 );

//      DlgAddCtrl( dlg, DLG_BlackFrame, "", 2,  DLG_Units | 4, 57, DLG_Units | 10, -1, 0, "");
//      DlgAddCtrl( dlg, DLG_Static, g_CurPrj, 2,DLG_Units | 4,55,0, 1010, 0, "");

      DlgAddCtrl( dlg, DLG_ListBox, "", 1, DLG_PosOffset | Dlg_Units | 18, 42,DLG_Units | ((13 * 12) + 6),_ID_CC_LIST,dlgf_LBIncSearch, "/INSWCMD=510/DELWCMD=511/WIN=" + str(cur_window));

      DlgAddCtrl( dlg, DLG_PushButton, "&Edit", 45, DLG_PosOffset, _wl_CCBtnWidth,DLG_Units | 10,_ID_CC_EDIT,dlgf_DefButton, "/R=500/M=wl_CCMgrOp /M=2/WID=" + str(ww)  );
      DlgAddCtrl( dlg, DLG_PushButton, "&Rename", DLG_PosOffset, DLG_PosOffset | Dlg_Units | 14, _wl_CCBtnWidth,DLG_Units | 10,_ID_CC_RENAME,0, "/M=wl_CCMgrRename /WID=" + str(ww) );


      DlgAddCtrl( dlg, DLG_PushButton, "&Add", DLG_PosOffset, DLG_PosOffset | Dlg_Units | 18, _wl_CCBtnWidth,DLG_Units | 10,_ID_CC_ADD,0, "/R=510/M=wl_CCMgrOp /M=10/WID=" + str(ww) );
      DlgAddCtrl( dlg, DLG_PushButton, "&Delete", DLG_PosOffset, DLG_PosOffset | Dlg_Units | 14, _wl_CCBtnWidth,DLG_Units | 10,_ID_CC_DELETE,0, "/R=511/M=wl_CCMgrOp /M=11/WID=" + str(ww));

      DlgAddCtrl( dlg, DLG_GroupBox, 'Update', 44,  Dlg_PosOffset | Dlg_Units | 18, _wl_CCBtnWidth + 2, DLG_Units | 32, _ID_CC_UPDATE, 0, "");
      DlgAddCtrl( dlg, DLG_PushButton, "&File", 45, DLG_PosOffset | Dlg_Units | 10, _wl_CCBtnWidth,DLG_Units | 10,_ID_CC_FILE,0,"/R=520/M=wl_CCMgrOp /M=3/WID=" + str(ww)   );
      DlgAddCtrl( dlg, DLG_PushButton, "&Project", 45, DLG_PosOffset | Dlg_Units | 14, _wl_CCBtnWidth,DLG_Units | 10,_ID_CC_PROJECT,0, "/R=521/M=wl_CCMgrOp /M=4/WID=" + str(ww));


      DlgAddCtrl( dlg, DLG_PushButton, "&Insert", 1, 17, _wl_CCBtnWidth,DLG_Units | 10,_ID_CC_INSERT,0, "/R=1/M=wl_CCMgrOp /M=1/WID=" + str(ww) );
      //DlgAddCtrl( dlg, DLG_PushButton, "Close", DLG_PosOffset | (_wl_CCBtnWidth + 1) , DLG_PosOffset, _wl_CCBtnWidth,0,111,DLGF_DefButton, "/R=0" );
      DlgAddCtrl( dlg, DLG_PushButton, "&Help", 45, DLG_PosOffset, _wl_CCBtnWidth,DLG_Units | 10,_ID_CC_HELP,0, "/R=2" );

      switch_win_id(tw);

      g_wl_CCMgrDlg = dlg;

//      DlgExecute( dlg, 1000,"WebLair Common Code", _wl_cc_help,"/RPOS=WLCCMGRPOS/EXITMAC=wl_CCMgrOp //WID=" + str(ww) + "/HOOK=wl_CCMgrProc //WID=" + str(ww), DLG_MODELESS | DLG_NOPARDISABLE );

      Return_Str = "/H=" + _wl_cc_help + "/RPOS=WLCCMGRPOS/EXITMAC=wl_CCMgrOp //WID=" + str(ww) + "/HOOK=wl_CCMgrProc //WID=" + str(ww);
      break;

    case 2 :
      break;

    case 3 :
      g_RWCommonCodeTab  = 0;
      break;

  }
  Refresh = TRefresh;


}
