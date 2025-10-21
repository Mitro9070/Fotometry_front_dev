macro_file ResWin;
/******************************************************************************
														 Multi-Edit Macro File
															 16-Sep-97  23:20

	Function: `description`
	Author  : Todd Johnson

	$Header: /MeWin32/Src/ResWin.s 40    3/06/98 1:02p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( tmj )***/

#include Win32.sh
#include Messages.sh
#include MewLib32.sh

#include Dialog.sh
#include ComCtlX.sh
#include ResWin.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif

prototype COMPILE {
	str  GetErrFileName( str FName );
}

global {
  int g_RwFirstShow     "~RWFirstShow";
  int g_RwHeight;
  int g_RwCurrentShow   "~RWCurrentShow";
  int g_RwStatusCount   "RwStatusCount";
  str g_RwStatusStr     "RwStatusStr";
}

#define _rw_TabId 88

int RwCreate( )
{
  if ( !IsWindow( GetResHWnd( ) ) ) {

    int dlg,dlg2;
    int twid = window_id;

    int tr = refresh;
    int tf = GetFocus( );

    int tn = g_RwCurrentTab;
    int ts = g_RwShow;

    refresh = false;

    g_RwTabIdCount  = 400;
    g_RwFirstShow   = true;
    g_RwCurrentShow = -1;

    DlgCreate(dlg);
    DlgAddCtrl( dlg, DLG_TabBar, '', 0,  0, 10, 8, _rw_TabId, dlgf_TabbarOwnerDraw, "/IL=1");
    DlgAddCtrl( dlg, Dlg_BitmapBtn, 'RW_MINIMIZE', 0,  0, 0, 0, 201, 0, "/R=3");
    DlgAddCtrl( dlg, Dlg_BitmapBtn, 'RW_MAXIMIZE', 0,  0, 0, 0, 202, 0, "/R=4");
    DlgAddCtrl( dlg, Dlg_BitmapBtn, 'RW_RESTORE', 0,  0, 0, 0, 203, 0, "/R=5");

    SetResHWnd(DlgExecute( dlg, _rw_tabid, "RES_DIALOG", "", "/PARENT=" + str(frame_handle) + "/HOOK=RWMessageProc" , Dlg_Modeless | Dlg_NoParDisable | DLG_Template | dlg_NoShow));

    g_RwDlg = Dlg;

//    g_SearchLstTab  = RwAddDlg( "Search list", 0, "/IM=BT_SR_115_S/BM=Search^SearchLstDlg" );
//    g_FsLstTab      = RwAddDlg( "FS list", 0, "/IM=BT_SR_105_S/BM=Search^FsLstDlg" );
    //g_RWCollapseTab = RWAddDlg('Collapse', 0, '/CM=1/MENU=Cool(1000)Cool2(2000)Cool3(3000)/IM=BT_GN_129_S/BM=Collapse^CollapseDlg');

  //  RWShow( ts,tn );

    //SetStatWinRW( 1 );
    SetFocus(tf);
    switch_window(twid);
    refresh = tr;
  }
  return ( true );

}  // RwCreate

void RwStatus( int Remove = Parse_Int( "/RM=", MParm_Str ) )
/******************************************************************************
                               Multi-Edit Macro
                               29-Jan-98  14:12

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Win = GetResHWnd( );

  if ( Win ) {

    int Show = g_RwShow;

    g_RwCurrentTab = DlgGetCurrentTabId( GetDlgItem( Win, _rw_TabId ) );
//      g_RwCurrentTab = SendDlgItemMessage( Win, _rw_TabId, tcm_GetCurSel, 0, 0 );
    if ( Remove ) {
      DestroyWindow( Win );
      g_RwShow = Show;
    }
  }
}  // RwStatus

void RwRestore( )
{
  str StatusStr[ max_Line_Length ] = g_RwStatusStr;
  str TStr;

  int StatusCount = g_RwStatusCount;
  int Jx          = 0;

  int Tn = g_RwCurrentTab;
  int Ts = g_RwShow;

  if ( GetResHWnd( ) ) {
    DestroyWindow( GetResHWnd( ) );
  }

  int TFocus = GetFocus( );

  RwCreate( );

  g_RwStatusStr = "";
  g_RwStatusCount = 0;

  while ( Jx < StatusCount ) {
    ++Jx;
    TStr = Parse_Str( "/R" + str( Jx ) + "=", StatusStr );
    if ( Svl( TStr ) ) {
       Rm( TStr );
//       ++g_RWStatusCount;
//       tstr = double_slashes(tstr);
//       if(!xpos(tstr, g_RWStatusStr,1))
//       {
//        g_RWStatusStr += "/I" + str(g_RWStatusCount) + "=" + parse_str("/I" + str(jx) + "=", statusstr) +
//                  "/R" + str(g_RWStatusCount) + "=" + tstr;
//       }
    }
  }
//  RwShow( Ts, -1 );
  RwShow( Ts, Tn );

  if ( IsWindow( TFocus ) ) {
    SetFocus( TFocus );
  }
}  // RwRestore

void RwRemoveDlg( int Id )
{
  DlgRemoveTab( g_RwDlg, _rw_TabId, Id );

}  // RwRemoveDlg

int RwAddDlg( str Name, int Flags, str Parms )
{
  int Result;

  if ( !IsWindow( GetResHWnd( ) ) ) {
    RwCreate( );
  }
  Result = DlgAddSubDlg( g_RwDlg, Name, ++g_RwTabIdCount, dlgf_UseOldCtrl,
           "/TC=" + Str( _rw_TabId ) + Parms );

  // DlgGetSubDlgInfo( g_RWDlg, 0, _rw_tabid, result );

  ++g_RwStatusCount;
  g_RwStatusStr += "/I" + Str( g_RwStatusCount ) + "=" + Str( Result ) +
                   "/R" + Str( g_RwStatusCount ) + "=" +
                   Double_Slashes( Parse_Str( "/RESTR=", Parms ) );
  if ( SendDlgItemMessage( GetResHWnd( ), _rw_TabId, tcm_GetItemCount, 0, 0 ) ) {
    SetStatWinRW( g_RwSHow );
  }
  else {
    SetStatWinRW( -1 );
  }
  return ( Result );

}  // RwAddDlg

void RwShow(
    int Sm     = Parse_Int( "/SM=", MParm_Str ),
    int TabNum = Parse_Int( "/T#=", MParm_Str )
		)
/******************************************************************************
															 Multi-Edit Macro
															 29-Aug-97  15:37

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Todd Johnson

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( tmj )***/
{
  int IsVis     = 0;
  int ShowFlags = 0;

  if ( !IsWindow( GetResHWnd( ) ) ) {
    RwCreate( );
  }
  IsVis = IsWindowVisible( GetResHWnd( ) );
  if ( Sm == _rws_Activate ) {
    Sm = _rws_Show;
    ShowFlags = 0x00010000;
  }

  if ( Sm == _rws_Toggle ) {
    Sm = !IsVis;
		TabNum = -1;
  }

  if ( !SendDlgItemMessage( GetResHWnd( ), _rw_TabId, tcm_GetItemCount, 0, 0 ) ) {
    Sm = _rws_Hide;
    TabNum = -1;
  }

  if ( Sm != g_RwCurrentShow ) {
    switch ( Sm ) {

      case _rws_Hide :
        g_RwShow = 0;
        SetFocus( SendMessage( Client_Handle, wm_MdiGetActive, 0, 0 ) );
        SendMessage( Frame_Handle, wm_ParentSize, 0, 0 );
        break;

      case _rws_Show :
        g_RwShow = 1;
        SendMessage( Frame_Handle, wm_ParentSize, 0, 0 );
        break;
    }
  }
  if ( TabNum != -1 ) {
    DlgActivateTab( g_RwDlg, _rw_TabId, TabNum | ShowFlags );
  }
}  // RwShow

void RWToggle()
{
  if(!IsWindow(GetResHWnd()))
  {
    RWShow( _RWS_SHOW, -1 );
  }
  else
  {

    if(GetFocus() != SendMessage( client_handle, WM_MDIGETACTIVE, 0, 0 ))
    {
      SetFocus( SendMessage( client_handle, WM_MDIGETACTIVE, 0, 0 ) );
    }
    else
    {
      RWShow( _RWS_SHOW, -1 );
      SetActiveWIndow( GetResHWnd );
    }
  }

}

void RWSetDlgSize( int window, struct trect &tr, struct trect &tr2, int show, str parms )
{
  int TCurWin = Cur_Window;
  int TRef    = Refresh;
  int oldShow = g_RWCurrentShow;

  int th = g_RWHeight;

  Refresh = false;

  struct trect oldtr;
//  if(IsWindowVisible(window)/* || g_RWFirstShow*/)
//  {
    int showcmd = 0;
    switch ( show ) {
      case 0 :
        showcmd = SWP_HIDEWINDOW;
        break;
      case 1 :
        showcmd = SWP_SHOWWINDOW;
        break;
    }

    g_RWCurrentShow = show;
    g_InChildsize = TRUE;

    int wy;


    GetWindowRect( window, &tr2 );
    GetWindowRect( window, &oldtr );


//    wy = tr2.bottom - tr2.top + 1;
    wy = tr2.bottom - tr2.top;

    if( g_RWMaximized )
    {
      th = (tr.bottom - tr.top) / 2;
      wy = th;
    }

    if(g_RwFirstShow)
    {
      wy = th;
      if(!wy)
      {
        wy = 100;
      }
    }

    if(wy < 70)
    {
      wy = 70;
    }

    if( (tr.bottom - wy) <= tr.top)
    {
      wy = (tr.bottom - tr.top) / 2;
    }


    tr2.top = tr2.bottom - wy;
    tr.bottom -= wy;

    oldtr.right = oldtr.right - oldtr.left;

    if((oldShow != show) || (g_RWFirstShow) || (tr2.left != oldtr.left) || (g_RWHeight != wy) || (wy != (oldtr.bottom - oldtr.top)) ||
        (oldtr.right != (tr.right - tr.left + 1)))
    {

      SetWindowPos(window, HWND_TOP, tr.left, tr.bottom, tr.right - tr.left + 1, wy, /*SWP_NOZORDER |*/ SWP_NOACTIVATE | showcmd);

      int tw = GetDlgItem( window, _rw_tabid );
      struct trect tr3;
      GetClientRect( window, &tr3 );

      ++tr3.left;
      ++tr3.top;
      tr3.bottom = tr3.bottom - tr3.top - 1;
      tr3.right = tr3.right - tr3.left - 1;
      SetWindowPos( tw, 0, tr3.left, tr3.top, tr3.right, tr3.bottom, SWP_NOZORDER );
      DlgShowTabPanel( window, tw, SendMessage(tw, TCM_GETCURSEL,0,0), 0, parms )


      int tf = 0;

      tw = GetDlgItem( window, 201 );
      SetWindowPos( tw, HWND_TOP, tr3.right - 13, tr3.top, 0, 0, SWP_NOSIZE /*| SWP_NOZORDER*/ | SWP_NOACTIVATE);


      if( g_RWMaximized )
          tf = swp_hidewindow;
      else
          tf = swp_showwindow;

      tw = GetDlgItem( window, 202 );
      SetWindowPos( tw, HWND_TOP, tr3.right - 27, tr3.top, 0, 0, SWP_NOSIZE /*| SWP_NOZORDER*/ | SWP_NOACTIVATE | TF);

      if( !g_RWMaximized )
          tf = swp_hidewindow;
      else
          tf = swp_showwindow;

      tw = GetDlgItem( window, 203 );
      SetWindowPos( tw, HWND_TOP, tr3.right - 27, tr3.top, 0, 0, SWP_NOSIZE /*| SWP_NOZORDER*/ | SWP_NOACTIVATE | TF);


      RedrawWindow( window, 0, 0, RDW_INVALIDATE | RDW_ALLCHILDREN );
      //SetWIndowPos(GetDlgItem( window, 202), 0,tr3.right + 2, tr3.top + 15, 0, 0,  SWP_NOSIZE | SWP_NOZORDER );
    }
  if( !g_RWMaximized )
    g_RWHeight = wy;

  g_RwFirstShow = 0;
  g_InChildsize = false;
//  }
  Switch_Window( TCurWin );
  Refresh = TRef;

}  // RWSetDlgSize

int RWMessageProc( int &retval, int window, message, wparam, lparam, str parms ) no_break
{
  int result = 0;

  switch ( message ) {
    case wm_childsize :
      struct trect tr;
      struct trect tr2;

      CopyMem( lparam, &tr, sizeof(tr));
      RWSetDlgSize(window, tr, tr2, g_RWShow, parms);
      if(g_RWSHow == 1)
      {
        CopyMem( &tr, lparam, sizeof(tr));
      }
      if(SendDlgItemMessage( window, _rw_tabid, TCM_GETITEMCOUNT,0,0))
      {
        SetStatWinRW( g_RWSHow );
      }
      else
      {
        SetStatWinRW( -1 );
      }
      return(1);

    case wm_TabRemoved :
      if(wparam == _rw_TabId )
      {
        str tstr[max_line_length] = g_RWStatusStr;
        int jx = 0;
        while( jx < g_RWStatusCount )
        {
          ++jx;
          if(parse_int("/I" + str(jx) + "=", tstr) == lparam )
          {
            var_remove_str("/I" + str(jx) + "=",  tstr );
            var_remove_str("/R" + str(jx) + "=",  tstr );
            g_RWStatusStr = tstr;
            break;
          }
        }
        if ( !SendDlgItemMessage( Window, _rw_TabId, tcm_GetItemCount, 0, 0 ) ) {
          RWShow( _RWS_HIDE, -1 );
        }
        else {
          RwShow( _rws_Show, g_RwCurrentTab );
        }
      }
      break;

    case wm_showwindow :
      g_RWShow = wparam;
      if(!g_InChildSize)
        PostMessage( frame_handle, wm_needparentsize,0,0);
      g_RWCurrentShow = wparam;
      break;

    case wm_command :
    {
      switch ( wparam ) {
        case 201 :
//          postmessage( window, WM_SYSCOMMAND, SC_CLOSE, 0 );
          RWShow( _RWS_HIDE, -1 );
          break;

        case 202 :
          g_RwFirstShow = true;
          g_RWMaximized = true;
          PostMessage( frame_handle, wm_needparentsize, 0, 0 );
          break;

        case 203 :
          g_RwFirstShow = true;
          g_RWMaximized = false;
          PostMessage( frame_handle, wm_needparentsize, 0, 0 );
          break;
      }
      break;
    }
//    case wm_exitsizemove :
//      PostMessage( frame_handle, wm_needparentsize,0,0);
//      break;

    case wm_sizing :
      if(g_RWMaximized )
      {
        g_RWMaximized = false;
      }
      break;

    case wm_size :
      if(!g_InChildsize)
      {
        PostMessage( frame_handle, wm_needparentsize,0,0);
      }
      break;

    case wm_destroy :
    {
//      g_RwCurrentTab = SendMessage( GetDlgItem( Window, _rw_TabId ), tcm_GetCurSel, 0, 0 );
      SetResHWnd( 0 );
      PostMessage( Frame_Handle, wm_NeedParentSize, 0, 0 );
      g_RwShow = 0;
      g_RwCurrentShow = 0;
      SetStatWinRW( g_RwShow );
      break;
    }

    case WM_NCHITTEST :
    {
      struct trect tr;
      GetWindowREct(window, &tr );
      int y = lparam >> 16;
      if(( y >= tr.top) && (y <= (tr.top + 5)))
      {
        retval = httop;
      }
      else
      {
        retval = htclient;
      }
      return(1);
      break;
    }

//    case WM_NCMOUSEMOVE :
//        result=1;
//        retval=0;
//        return(1);
//      if(wparam != HTTOP )
//      {
//        make_message(str(lparam));
//        result=1;
//        retval=1;
//        return(1);
//      }
//      break;

//    case WM_NCLBUTTONDOWN:
//    {
//      SendMessage( window, WM_SYSCOMMAND, SC_SIZE, lparam );
//      break;
//    }
  }
	return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

}
