// $HEADER: $
MACRO_FILE WEBrowse;

#include win32.sh
#include messages.sh
#include mewlib32.sh
#include ddeml.sh
#include ddemew.sh
#include webrowse.sh
#include winexec.sh
#include stddlgs.sh


HCONV _DDE_Topic_Connect (int browse_index, int connect, int inst, str topic, int &started)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 9:36AM

  Function: Establishes a conversation with the browsers DDE server
            if Service not available then will start the browser

  Entry   : int browse_index  Index of browser to use. This is uses to build
                              Global variable names that contain the DDE
                              ServiceName and the full pathname of the browser
                              executable.

            int connect       Start service it not running?

            int inst          DDE instance handle (usually retrieved
                              with GetDDEInstance

            str topic         Topic Name to establish conversation with.

  Exit    : HCONV             handle of conversation if connected, otherwise will
                              be zero if could not connect..

                Copyright 1996 by American Cybernetics, Inc.
***********************************************************************/
{
	started = false;
	return (
						DDEMewConnect ( Global_Str (BROWSE_NAME + str (browse_index)),
														topic,
														Global_Str (BROWSE_PATH + str (browse_index)) + " \"file:///"  + me_path + "Defaults\\Dummy.Htm\"",
														_EP_FLAGS_NOBYPASS | _EP_FLAGS_DONTWAIT | _EP_FLAGS_NORMAL | _EP_FLAGS_EXEWIN,
														started
												 )
				 );
}

int Webrowse_NS_DDEVersion (int browse_index, int connect)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:00AM

  Function: Get the current DDE API version number, Netscape only

  Entry   : int browse_index  Index of browser to use. See _DDE_Topic_Connect

            int connect       Start service it not running?

  Exit    : int               Version number, high word major low word minor

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int idinst = GetDDEInstance();
  int www_version = 0;
  int started;

  HCONV conv = _DDE_Topic_Connect (browse_index, connect, idinst, "WWW_Version", started);
  if (Conv != 0)
  {
    HSZ   Item    = DdeCreateStringHandle ( idInst, "WWW",  CP_WINANSI );

    HDDEDATA data = DdeClientTransaction ( 0, 0, Conv, Item,
        CF_TEXT, XTYP_REQUEST, 0x7fffffff, 0);

    if ( data != 0)
    {
      DdeGetDataDWord ( data, www_version, 4, 0 );
      DDEFreeDataHandle (data);
    }
    DDEMewDisconnect    (Conv);
    DdeFreeStringHandle(idInst, Item);
  }

  return ( www_version);
}

str Webrowse_Version (int browse_index, int connect)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:00AM

  Function: Get the current API version number

  Entry   : int browse_index  Index of browser to use. See _DDE_Topic_Connect

            int connect       Start service it not running?

  Exit    : int               Version number, high word major low word minor

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int idinst = GetDDEInstance();
  str www_version = "0.00";
  int started;

  HCONV conv = _DDE_Topic_Connect (browse_index, connect, idinst, "WWW_QueryVersion", started);
  if (Conv != 0)
  {
    HSZ   Item    = DdeCreateStringHandle ( idInst, "1,0,\"\"",  CP_WINANSI );

    HDDEDATA data = DdeClientTransaction ( 0, 0, Conv, Item,
        CF_TEXT, XTYP_REQUEST, 0x7fffffff, 0);
    if ( data != 0)
    {
      str tstr;
      int t1, t2;

      DdeGetDataZ ( data, tstr, 255, 0 );
      www_version = tstr;
      DDEFreeDataHandle (data);
    }
    else
    {
      make_message ("DDE Error= " + hex_str(DDEGetlastError (idinst)));
    }
    DDEMewDisconnect    (Conv);
    DdeFreeStringHandle(idInst, Item);
  }

  return ( www_version);
}


int Webrowse_OpenURL ( int browse_index, int connect, int nw_id, str url)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:06AM

  Function: Opens a specified url into the specified window in specified browser.

  Entry   : int borwse_index  Index of browser to use. See _DDE_Topic_Connect

            int connect       Start service it not running?

            int nw_id         A browser specific window id. -1 = current window.
                              allows use of more than one browser window.

            str url           a complete URL specification

  Exit    : int               if successful return non-zero value, which is id
                              of browser window used.  Always same as nw_id.
                              if failure returns 0.

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int idinst  = GetDDEInstance();
  int id      = 0;
  int started;


  HCONV conv = _DDE_Topic_Connect (browse_index, connect, idinst, "WWW_OpenURL", started);
  if (Conv != 0)
  {
    HSZ   Item  = DdeCreateStringHandle ( idInst,
       "\"" + url + "\"" + ",\"\",0x" + hex_str (nw_id) + ",0x03,\"\",\"\",\"\",\"\"",  CP_WINANSI );


    int t = 0;
    HDDEDATA data = DdeClientTransaction ( 0, 0, Conv, Item,
        CF_TEXT, XTYP_REQUEST, 0x7fffffff, t);

    if ( data != 0)
    {
      DdeGetDataDWord ( data, id, 4, 0 );
      DDEFreeDataHandle (data);
    }
    else
    {
      make_message ("DDE Error= " + hex_str(DDEGetLastError (idinst)));
    }
    DDEMewDisconnect    (Conv);
    DdeFreeStringHandle(idInst, Item);
  }


  return ( id);
}

int Webrowse_ShowFile ( int browse_index, int connect, int nw_id, str name)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:11AM

  Function: `description`

  Entry   : int borwse_index  Index of browser to use. See _DDE_Topic_Connect

            int connect       Start service it not running?

            int nw_id         A browser specific window id. -1 = current window.
                              allows use of more than one browser window.

            str name          name of file to load into browser

  Exit    : int               returns window id if successful, otherwise 0

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int idinst  = GetDDEInstance();
  int id      = 0;
  int started;


  HCONV conv = _DDE_Topic_Connect (browse_index, connect, idinst, "WWW_ShowFile", started);
  if (Conv != 0)
  {
    HSZ hItem  = DdeCreateStringHandle ( idInst,
      "\"" + name + "\"" + ",\"\",0x" + hex_str (nw_id) + ",\"\",\"\"", CP_WINANSI );

    HDDEDATA data = DdeClientTransaction ( 0, 0, Conv, hItem,
      CF_TEXT, XTYP_REQUEST, 0x7fffffff, 0);

    if ( data != 0)
    {
      DdeGetDataDWord ( data, id, 4, 0 );
      DDEFreeDataHandle (data);
    }
    DDEMewDisconnect    (Conv);
    DdeFreeStringHandle(idInst, hItem);
  }
  return ( id);
}

int Webrowse_GetWindows ( int browse_index, int connect, struct NW_LISTS nw_ids)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:49AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int result  = False;
  int idinst  = GetDDEInstance();
  int id      = 0;
  int started;

  nw_ids.w_id[0] = 0;

  HCONV conv = _DDE_Topic_Connect (browse_index, connect, idinst, "WWW_ListWindows", started);
  if (Conv != 0)
  {
    HSZ   hItem   = DdeCreateStringHandle ( idInst, "WWW_ListWindows", CP_WINANSI );

    HDDEDATA data = DdeClientTransaction ( 0, 0, Conv, hItem,
        CF_TEXT, XTYP_REQUEST, 0x7fffffff, 0);

    if ( data != 0)
    {
      DdeGetData ( data, &nw_ids, 512, 0 );
      DDEFreeDataHandle (data);
      result = True;
    }
    DDEMewDisconnect    (Conv);
    DdeFreeStringHandle(idInst, hItem);
  }
  return ( result);
}

int Webrowse_Activate ( int browse_index, int connect, int nw_id)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:48AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int idinst  = GetDDEInstance();
  int id      = 0;
  int started;


  HCONV conv = _DDE_Topic_Connect (browse_index, connect, idinst, "WWW_Activate", started);
  if (Conv != 0)
  {
    if ( !started)
    {
      HSZ   hItem   = DdeCreateStringHandle ( idInst,
          "0x" + hex_str (nw_id) + ",0",  CP_WINANSI );

      HDDEDATA data = DdeClientTransaction ( 0, 0, Conv, hItem,
          CF_TEXT, XTYP_REQUEST, 0x7fffffff, 0);

      if ( data != 0)
      {
        DdeGetDataDWord ( data, id, 4, 0 );
        DDEFreeDataHandle (data);
      }
      DdeFreeStringHandle(idInst, hItem);
    }
    DDEMewDisconnect    (Conv);
  }
  return ( id);
}

int Webrowse_GetURL (int browse_index, int connect, int nw_id, str &url[1024], str &title)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:48AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int result = 0;
  int jx;
  int idinst = GetDDEInstance();
  int started;
  str tstr;

  HCONV conv = _DDE_Topic_Connect (browse_index, connect, idinst, "WWW_GetWindowInfo", started);
  if (Conv != 0)
  {
    if ( !started)
    {
      if ( caps( Global_Str (BROWSE_NAME + str (browse_index))) == INTERNET_EXPLORER)
      {
        tstr = "DoGetWindowInfo";
      }
      else
      {
        tstr = "0x" + hex_str (nw_id);
      }
      HSZ   hItem   = DdeCreateStringHandle ( idInst, tstr, CP_WINANSI );

      HDDEDATA data = DdeClientTransaction ( 0, 0, Conv, hItem,
        CF_TEXT, XTYP_REQUEST, 0x7fffffff, 0);


      result = True;
      if ( data != 0)
      {

        str rz [2048];
        rz = "";
        DdeGetDataZ ( data, rz, 2048, 0 );
        DDEFreeDataHandle (data);

        jx  = XPos( "\"", rz, 2 );
        url     = Copy ( rz, 2, jx - 2);
        jx  = XPos( "\"", rz, jx + 1 );
        title   = Copy ( rz, jx + 1, svl (rz) - (jx + 1));
      }
      else
      {
        make_message ("DDE Error= " + hex_str(DDEGetlastError (idinst)));
      }
      DdeFreeStringHandle(idInst, hItem);
    }
    else
    {
      result = True;
      url    = "";
      title  = "";
    }
    DDEMewDisconnect    (Conv);
  }
  return ( result);
}

int Webrowse_ReloadURL (int browse_index, int connect, int nw_id)
{
  str tstr;
  int result = False;
  str url [1024];
  str title = "";

  if (Webrowse_GetURL (browse_index, connect, nw_id, url, title))
  {
    int wnd;
    if ( caps( Global_Str (BROWSE_NAME + str (browse_index))) == INTERNET_EXPLORER)
    {
        wnd = FindWindowN ("IEFrame", 0);
    }
    else
    {
      int jx = XPos( "\",\"", title, 1 );
      if ( jx )
      {
        title = str_del (title, jx, 3);
        title = title + " - Netscape";
      }
      wnd = FindWindowC (0, title);
    }
    if ( wnd)
    {
      switch ( caps (Global_Str (BROWSE_NAME + str (browse_index))))
      {
        case  INTERNET_EXPLORER :
          tstr = "View|Refresh";
          break;
        case  NETSCAPE_NAVIGATOR :
          tstr = "View|Reload";
          break;
        case  MOSAIC :
          tstr = "Navigate|Reload";
      }

      ActivateWinMenu32 (wnd, tstr, 2);
      result = True;
    }
  }
  return ( result);
}

int Webrowse_UpdateURL (int browse_index, int connect, int nw_id, str url[1024], int flag)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:48AM

  Function: Update a URL for the browser. If URL already loaded then does a reload
            if the flag is set.

  Entry   : int browse_index  Index of browser to use. See _DDE_Topic_Connect

            int connect       Start service it not running?

            int nw_id         A browser specific window id. -1 = current window.
                              allows use of more than one browser window.

            str url           a complete URL specification

            int flag          if not set and url already loaded reload

  Exit    : int               non-zero equal succesful.

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int result = False;
  str cur_url[1024];
  str title;


  if (Webrowse_GetURL (browse_index, connect, nw_id, cur_url, title))
  {
    if ( (cur_url == url) && (caps(Global_Str (BROWSE_NAME + str(browse_index))) != INTERNET_EXPLORER))
    {
      if ( !flag)
      {

        if ( Webrowse_ReloadURL (browse_index, connect, nw_id))
        {
          result = True;
        }
      }
      else
      {
        Result = True;
      }
    }
    else
    {
      if ( Webrowse_OpenURL (browse_index, connect, nw_id, url))
      {
        result = True;
      }
    }
  }
  return ( result);
}

void Webrowse_Exit (int browse_index)
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:47AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int jx;
  int idinst  = GetDDEInstance();
  int id      = 0;
  int started;


  HCONV conv = _DDE_Topic_Connect (browse_index, 0, idinst, "WWW_Exit", started);
  if (Conv != 0)
  {
    HSZ   hItem   = DdeCreateStringHandle ( idInst, "WWW_Exit",  CP_WINANSI );

    HDDEDATA data = DdeClientTransaction ( 0, 0, Conv, hItem,
      CF_TEXT, XTYP_REQUEST, 0x7fffffff, 0);

    DDEMewDisconnect    (Conv);
    DdeFreeStringHandle(idInst, hItem);
  }
}

int Webrowse_ToTop( int browse_index, int connect, int nw_id )
/********************************************************************
                              Multi-Edit Macro
                               3/20/96 10:52AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int Result = False;
  str Cur_Url[1024];
  str Title;


  if (Webrowse_GetURL (browse_index, connect, nw_id, Cur_Url, Title))
  {
    int wnd = 0;
    if ( caps( Global_Str (BROWSE_NAME + str (browse_index))) == INTERNET_EXPLORER)
    {
      wnd = FindWindowN ("IEFrame", 0);
    }
    else
    {
      // A fix for Netscape 4.0
      int jx = XPos( "\",\"", title, 1 );
      if ( jx )
      {
        title = str_del (title, jx, 3);
        title = title + " - Netscape";
      }
      wnd = FindWindowC (0, title);
    }
    if ( wnd )
    {
      SetForegroundWindow (wnd);
      if ( IsIconic(wnd))
      {
        ShowWindow (wnd, SW_RESTORE);
      }
      BringWindowToTop (wnd);
      result = True;
    }
  }

  return ( Result );

}  // Webrowse_ToTop