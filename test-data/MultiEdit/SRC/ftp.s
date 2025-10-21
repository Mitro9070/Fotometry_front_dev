macro_file Ftp;

#include win32.sh
#include messages.sh
#include wininet.sh
#include mewlib32.sh
#include metools.sh
#include dialog.sh
#include mewlist2.sh
#include stddlgs.sh
#include reswin.sh
#include winexec.sh
#include ftp.sh
#include project.sh

#include weblair.sh
//#include wlprjmgr.sh


#define ID_FTP_FILES  1001
#define ID_FTP_CURDIR 1005
#define ID_FTP_STATUS 1010
#define ID_FTP_SELECT 1050
#define ID_FTP_CLOSE  1051
#define ID_FTP_HELP   1052

#define hFtpProject		"FTP within Multi-Edit"

global
{
	int g_FtpWinId     	"~FtpWinId";
  int g_RWFtpTab  		"~Ftp_Tab";
	int g_FtpDlg				"~Ftp_Handle";
}

int FtpInUse(  )
/********************************************************************
															Multi-Edit Macro
																3/6/98 1:25PM

	Function: Give flag if FTP is setup
	Entry   :
	Exit    : true if FTP setup

Copyright 1998 by American Cybernetics, Inc.
***********************************************************************/

{
	int Result = ProjectInUse ();

	if ( !Result) {
		Result = shorten_str (g_FtpHost) == "";
	}
	return ( Result );

}  // FtpInUse

int GetFtpListWin( int dlg_window )
/********************************************************************
                              Multi-Edit Macro
                               8/30/96 11:03AM

  Function: Helper routine to get the list window for files
  Entry   : Windows window handle of dialog
  Exit    : Returns MEW window number for file list

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  if ( dlg_window)
  {
    return ( SendDlgItemMessage (dlg_window, ID_FTP_FILES, WM_ML2_GETLISTBUF, 0, 0) );
  }
  else
  {
    return ( 0);
  }

}  // GetFtpListWin

void GetFtpStruct( str global_name, struct FTPInfo ftp_st )
/********************************************************************
                              Multi-Edit Macro
                               8/30/96 11:09AM

  Function: Gets the structure stored in the global string variable into the
            passed int structure
  Entry   : str global_name : name of global that holds structure
            struct ftp_s    : structure to move data into
  Exit    : structure is filled with global string data.

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  str tstr [2048] = Global_Str (global_name);
  str_to_struct (ftp_st, tstr);
}  // GetFtpStruct

void SaveFTPStruct( str global_name, struct FTPInfo ftp_st )
/********************************************************************
                              Multi-Edit Macro
                               8/30/96 3:51PM

  Function: Sets the structure in ftp_st into the global string named by global_name
  Entry   : str global_name : name of global that holds structure
            struct ftp_s    : structure to move data into
  Exit    : stringis filled with structure data.

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  str tstr [2048];
  struct_to_str (tstr, ftp_st);
  Set_Global_Str (global_name, tstr);

}  // SaveFTPStruct

str GetFTPPath( str &fname[260] )
/********************************************************************
                              Multi-Edit Macro
                               9/10/96 9:47AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  str Result;

  int jx = 0;

  int lenstr = length (fname);
  do
  {
    jx = xpos("/", fname, jx);
  } while ( xpos("/", fname, ++jx) );
  fname = str_del( fname, jx, (lenstr - jx + 1));

  return ( fname );
}  // GetFTPPath

void FTPMessage( struct FTPInfo ftp, int type )
/********************************************************************
                              Multi-Edit Macro
                                9/9/96 3:19PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  str tstr;

  switch ( type)
  {
    case ISTATUS_CONNECTED_TO_SERVER :
      tstr = "Connected to " + ftp.hostname;
      break;
    case ISTATUS_CONNECTING_TO_SERVER :
      tstr = "Attempting Connect to " + ftp.hostname;
      break;

  }

  if ( ftp.dialog)
  {
    SetDlgItemText (ftp.dialog, ID_FTP_STATUS, tstr);
  }
}  // FTPMessage


void FTPErrorMessage ( int errornum, str &xmsg)
{
	switch ( errorNum) {
		case ERRORI_TIMEOUT :
			xmsg = ": Connection timeout";
			break;

		case ERRORI_INVALID_URL :
			xmsg = ": Invalid url";
			break;

		case ERRORI_NAME_NOT_RESOLVED :
			xmsg = ": Could not resolve host name";
			break;

		case ERRORI_INCORRECT_USER_NAME:
			xmsg = ": Invalid user name";
			break;

		case ERRORI_INCORRECT_PASSWORD :
			xmsg = ": Invalid user password";
			break;

		case ERRORI_LOGIN_FAILURE :
			xmsg = ": Login failure";
			break;

		case ERRORI_CONNECTION_ABORTED :
			xmsg = ": Connection aborted";
			break;

		case ERRORI_CONNECTION_RESET :
			xmsg = ": Connection reset";
			break;

		case ERRORI_INVALID_PROXY_REQUEST :
			xmsg = ": Invalid proxy request";
			break;

		default:
	 //		message = str (errorNum);
	}
}

void FTPError( int window, int ErrorNum, str function )
/********************************************************************
                              Multi-Edit Macro
                               8/30/96 4:02PM

  Function: Put out an error message
  Entry   : int errornum  : error number
            str function  : function name
  Exit    : none

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  str tstr[512];
  str xstr[512];
  int intError, intLength = 512;

  tstr = function + " Error " + str (errorNum);

  if (errorNum == ERRORI_EXTENDED_ERROR)
	{    if (!InternetGetLastResponseInfoA (intError, xstr, intLength))
    {
      return ();
    }
    tstr = xstr;
	}
	else
	{
		FtpErrorMessage ( errorNum, xstr);
		tstr = tstr + xstr;
	}
  if ( window )
  {
    SetDlgItemText (window, ID_FTP_STATUS, tstr);
  }
  else
  {
    MsgDlg (tstr, "FTP Error", "", 1);
  }
}  // FTPError

int FtpConnect( struct FTPInfo ftp )
/********************************************************************
                              Multi-Edit Macro
                               8/30/96 11:15AM

  Function: Trys to connect to the host
  Entry   : struct FTPInfo ftp  : contains host etc, to connect.
  Exit    : handle of connection

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/

{
  int Result = True;
  if ( ftp.hConnect == 0)
  {
    int hCursor = SetCursor(LoadCursorSystem (0, IDC_WAIT));
    ftp.hOpen = InternetOpenA ( "Multi-Edit for Windows (C)",  INTERNET_OPEN_TYPE_PRECONFIG , 0, 0, 0);
    if ( !ftp.hOpen)
    {
      FtpError (ftp.dialog, GetLastError(), "InternetOpen");
      Result = False;
    }
    else
    {
      ftp.hConnect = InternetConnectA ( ftp.hOpen, ftp.hostname , INTERNET_INVALID_PORT_NUMBER,
              ftp.username, ftp.password, INTERNET_SERVICE_FTP, IFLAG_PASSIVE , 0);

      if ( !ftp.hConnect )
      {
        FTPError (ftp.dialog, GetLastError(), "InternetConnect");
        Result = False;
      }
    }
    SetCursor (hCursor);
  }
  return ( Result );
}  // FtpConnect

int FTPDisconnect( struct FTPInfo ftp )
/********************************************************************
                              Multi-Edit Macro
                                9/3/96 5:13PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int Result = 0;

  if ( ftp.hConnect)
  {
    int hCursor = SetCursor(LoadCursorSystem (0, IDC_WAIT));
    Result = InternetCloseHandle (ftp.hConnect);
    SetCursor (hCursor);
  }
  return ( Result );
}  // FTPDisconnect

int FTPEnumDir( struct FTPInfo ftp)
/********************************************************************
                              Multi-Edit Macro
                               8/30/96 11:57AM

  Function: Enumerates the remote directory and puts the list of files
            into the window list.
  Entry   : FTPInfo ftp   : Info about server
            window_num    : MEW Window number for list box
  Exit    : flag if all was OK

                Copyright 1998 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int tRefresh 	= Refresh;
  int orgId   	= window_id;
  int Result  = 0;
  int hFind;
  int dError;

  int window_num  = GetFTPListWin (ftp.dialog);

  struct WIN32_FIND_DATAA fileData;

  Refresh = False;
	// Start enumeration and get file handle
  switch_window (window_num);
  erase_window;
  tof;

  str fpath [260];
  int fsize = 260;

  int hCursor = SetCursor(LoadCursorSystem (0, IDC_WAIT));
  if (FtpGetCurrentDirectoryA (ftp.hConnect, fpath, fsize))
  {
    if ( (fpath != "") && (fpath != "/") && (fpath != "\\"))
    {
      put_line ("DIR=FTP_FolderNAME=..");
      down;
    }
  }

  if ( !(hFind = FtpFindFirstFileA (ftp.hConnect, "*.*", &filedata, 0, 0) ))
  {
		if (GetLastError()  == ERROR_NO_MORE_FILES)
		{
      goto Exit;
		}
		else
		{
      FTPError (ftp.dialog, GetLastError (), "FindFirst");
      goto Exit2;
		}
  }

  if (fileData.dwFileAttributes == FILE_ATTRIBUTE_DIRECTORY)
  {
    // Entry is a directory, mark it as such
    put_line ("DIR=FTP_FolderNAME=" + fileData.cFileName);
    down;
  }
  else
  {
    if ( ftp.flags)
    {
      put_line ("DIR=FTP_FileNAME=" + fileData.cFileName
      + "SIZE=" + str(filedata.nfileSizeLow));
      down;
    }
  }

	dError = NO_ERROR;
	do
	{
    if (!InternetFindNextFileA (hFind, &fileData))
    {
      dError = GetLastError();
      if ( dError == ERROR_NO_MORE_FILES )
      {
        break;
      }
      else
      {
        FTPError (ftp.dialog, dError, "InternetFindNextFile");
        Result = False;
        break;
      }
    }
    else
    {
      if (fileData.dwFileAttributes == FILE_ATTRIBUTE_DIRECTORY)
      {
        // Entry is a directory, mark it as such
        put_line ("DIR=FTP_FolderNAME=" + fileData.cFileName);
        down;
      }
      else
      {
        if ( ftp.flags)
        {
          put_line ("DIR=FTP_FileNAME=" + fileData.cFileName
              + "SIZE=" + str(filedata.nfileSizeLow));
          down;
        }
      }
    }
  } while ( True);

Exit:
	if (!InternetCloseHandle (hFind) )
	{
    FTPError (ftp.dialog, GetLastError(), "InternetCloseHandle");
    Result = False;
	}
  Result = c_line - 1;
Exit2:
  SetCursor (hCursor);
  tof;
  switch_win_id (orgid);
  refresh = tRefresh;
  return ( Result);

}  // FTPEnumDir

void FTPChangeDir( struct FTPInfo ftp, str dirname )
/********************************************************************
                              Multi-Edit Macro
                               9/3/96 10:24AM

  Function: Changes to the directory path given
  Entry   : str dirname : pathname to change to
  Exit    :

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  str fpath [260];
  int fsize = 260;

  if ( str_char (dirname, 1) == "/")
  {
    fpath = dirname;
  }
  else
  {
    if (FtpGetCurrentDirectoryA (ftp.hConnect, fpath, fsize))
    {
      fpath = fpath + "/" + dirname;
    }
    else
    {
      FTPError (ftp.dialog, GetLastError(), "GetCurrentDirectory - On Change");
      return ( );
    }
  }
  if (!FtpSetCurrentDirectoryA (ftp.hConnect, fpath))
  {
    FTPError (ftp.dialog, GetLastError(), "FtpSetCurrentDirectory");
  }
}  // FTPChangeDir

void UpdateCurrentDirectory(struct FTPInfo ftp)
/********************************************************************
                              Multi-Edit Macro
                                9/3/96 2:38PM

  Function: Update the current directory in the dialog box
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  str fpath [260];
  int fsize = 260;

  if (FtpGetCurrentDirectoryA (ftp.hConnect, fpath, fsize))
  {
    if ( fpath == "")
    {
      fpath = "/";
    }
    if ( ftp.dialog)
    {
      SetWindowText (GetDlgItem (ftp.dialog, ID_FTP_CURDIR), fpath);
      SendDlgItemMessageStr( ftp.dialog, ID_FTP_CURDIR, CB_ADDSTRING, 0, fpath);
      str tstr[MAX_LINE_LENGTH] = return_str;
      return_str = fpath;
      RM("HistoryList /M=1/HISTORY=FTP_DIR_HISTORY");
      return_str = tstr;
    }
  }
  else
  {
    FTPError (ftp.dialog, GetLastError(), "GetCurrentDirectory");
  }
}  // UpdateCurrentDirectory

void _FTP_DoAction (str structname = Parse_Str( "/FTP=", mparm_str ))
/********************************************************************
                              Multi-Edit Macro
                                9/9/96 3:11PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  struct FTPInfo ftp;
  GetFTPStruct (structname, ftp);

  int result    = False;
  int orgid     = window_id;
  int tRefresh  = refresh;
  int winnum    = GetFTPListWin (ftp.dialog);
  int start_line, rec_count;
  str tstr [260], tstr2[260];

  refresh = False;
  return_str = "";

  if (GetFocus() == SendDlgItemMessage (ftp.dialog, ID_FTP_FILES, WM_ML2_GETLISTWIN, 0, 0))
  {
    switch_window (winnum);
    str tstr [1024] = get_line;
    if ( Parse_Str( "DIR=", tstr ) == "FTP_Folder")
    {
      FTPChangeDir ( ftp, Parse_Str( "NAME=", tstr ));
      int numfiles  = FTPEnumDir (ftp);
      ListSetCount (GetDlgItem (ftp.dialog, ID_FTP_FILES), numfiles);
      SendDlgItemMessage( ftp.dialog, ID_FTP_FILES, WM_ML2_SETCARET, 0, 0);
      UpdateCurrentDirectory (ftp);
    }
    else
    {
      // This depends on function it could be to transfer file or just pick file
    }
  }
  else
  {
    LBGetStartCount (GetDlgItem (ftp.dialog, ID_FTP_FILES), start_line, rec_count);
    for ( int j = 0; j < rec_count; ++j ) {
      if ( LBIsItemSelected (GetDlgItem( ftp.dialog, ID_FTP_FILES), j) ) {
        GetDlgItemText (ftp.dialog, ID_FTP_CURDIR, Tstr, 260);
        switch_win_id (GetFTPListWin (ftp.dialog));
        goto_line (start_line + j + 1);

        tstr2 = Parse_Str( "NAME=", get_line);
        if ( tstr2 != "..")
        {
          tstr += "/" + tstr2 + "/";
          ftp.fname = tstr;
          PostMessage( GetWindow(ftp.dialog, GW_OWNER) , WM_MEW_DLGRETURN, 1, 0);
          break;
        }
        break;
      }
    }
  }
  switch_win_id (orgid);
  SaveFTPStruct (structname, ftp);
  Refresh = tRefresh;
}  // _FTP_DoAction

int _FTP_ListProc(int &retval, int window, message, wparam, lparam, str parms)
{
  int orgwinid  = window_id;
	int numfiles;
  struct FTPInfo  ftp;                  // Holds host info

  switch ( message )
  {
    case WM_DESTROY :
      GetFTPStruct ( Parse_Str( "/FTP=", parms ), ftp);
      FTPDisconnect (ftp);
      int winNum = GetFtpListWin(window);
      int tRefresh = refresh;
      refresh = False;
      switch_window (winNum);         // Kill list window
      delete_window;
      switch_win_id(orgwinid);
      refresh = tRefresh;
      break;

    case WM_COMMAND :
      struct WM_Command_Struct WMS;
      ParseWmCommand( &WMS, WParam, LParam );
			switch ( WMS.CtrlId )
      {
        case DLG_WCMD_INIT:
          PostMessage (window, 500, 0, 0);
          break;

        case ID_FTP_FILES :
          switch ( WMS.NotifyCode)
          {
            case LBN_SETFOCUS :
              SetDefaultButton (window, ID_FTP_SELECT);
              break;
          }
          break;
      }
      break;

    case 500 :
      RedrawWindow ( window, 0, 0, RDW_UPDATENOW | RDW_ALLCHILDREN);

      GetFTPStruct ( Parse_Str( "/FTP=", parms ), ftp);
      ftp.dialog = window;
      FTPMessage (ftp, ISTATUS_CONNECTING_TO_SERVER);
      if (FTPConnect (ftp))
      {
        FTPMessage (ftp, ISTATUS_CONNECTED_TO_SERVER);
        FTPChangeDir (ftp, GetFTPPath (ftp.fname));
	      UpdateCurrentDirectory (ftp);
        numfiles  = FTPEnumDir (ftp);
     		ListSetCount (GetDlgItem (window, ID_FTP_FILES), numfiles);
      }
      SaveFTPStruct ( Parse_Str( "/FTP=", parms ), ftp);
      break;

  }
  return( DlgMessageProc(retval, window, message, wparam, lparam, parms));
}

int FTPPrompt ( str hostname,
                str username,
                str password,
                str &fstr[260],
                int file,
                str HelpTopic
              )
{


  int orgid = window_id;

  struct FTPInfo ftp;
  ftp.hOpen     = 0;
  ftp.hConnect  = 0;
  ftp.dialog    = 0;
  ftp.flags     = file;
  ftp.fname     = fstr;
  ftp.hostname  = hostname;
  ftp.username  = username;
  ftp.password  = password;

  int dlg;
  DlgCreate (dlg);

  // Window for file list
  create_window;
  window_attr = 0x81;

  str FTP_gname = "~FTP_" + str (window_id);

  // Initialize FTP structure

  SaveFTPStruct (ftp_gname, ftp);

  DlgAddCtrl( dlg, DLG_Text, "",
    1, 1, 50, 0, ID_FTP_CURDIR, 0, "/ML=260/HISTORY=FTP_DIR_HISTORY");

  DlgAddCtrl(dlg, Dlg_ListBox,    'DIR=/T=3/W=16NAME=/T=0/W=35SIZE=/T=0/W=12',
    DLG_Units, Dlg_PosOffset + 1, Dlg_Units + 202, 8,
    ID_FTP_FILES, DLGF_LBINCSEARCH | DLGF_LB_HSCROLL | DLGF_LB_EXTENDEDSEL,
//    "/INSWCMD=" + str (ID_PROJECT_FILE_INSERT) +
//    "/DELWCMD=" + str (ID_PROJECT_FILE_DELETE) +
    "/HSCROLL=255/WIN=" + str( cur_window)
    );
  DlgAddCtrl(dlg, Dlg_PushButton, 'Select',
    52, 1, Dlg_StanBtnWidth, 0,
    ID_FTP_SELECT, 0, "/R=1/M=_FTP_DoAction /FTP=" + FTP_gname);

  DlgAddCtrl(dlg, Dlg_PushButton, 'Cancel',
    52, Dlg_PosOffset + (Dlg_Units | 15), Dlg_StanBtnWidth, 0,
    ID_FTP_CLOSE, 0, "/R=0");

  DlgAddCtrl(dlg, Dlg_PushButton, '&Help',
    52, Dlg_PosOffset + (Dlg_Units | 15), Dlg_StanBtnWidth, 0,
    ID_FTP_HELP, 0, "/R=2");

  DlgAddCtrl( dlg, DLG_BlackRect, "",
    1, 11, 60, 1,
    -1, 0, "");

  DlgAddCtrl( dlg, DLG_STATIC, "",
    Dlg_PosOffset + 1,  Dlg_PosOffset, 58, 1,
    ID_FTP_STATUS, 0, "");

  int result = DlgExecute(dlg, ID_FTP_FILES, 'FTP to ' + ftp.hostname,
    HelpTopic, "/RPOS=FTPFilePos/HOOK=_FTP_ListProc //FTP=" + ftp_gname,
    0);

  if ( result)
  {
    GetFTPStruct (FTP_gname, ftp);
    fstr = ftp.fname;
  }
  DlgKill (dlg);
  switch_win_id (orgid);
  return (result);
}

int _FtpResultsProc ( int &retval, int window, message, wparam, lparam, str parms ) no_break
{
  int result = 0;

  switch ( message ) {
		case WM_SIZE :
    {
      struct TRect tr;

      int w = (lparam & 0xffff);
      int h = (lparam >> 16 );
      int bw, bh;

      GetWindowRect( GetDlgItem(window, 2001), &tr);
      bw = tr.right - tr.left;
      bh = tr.bottom - tr.top;

      SetWindowPos( GetDlgItem (window, 1000), 0,
					1 ,1 ,w - bw - 4, h - 2, SWP_NOACTIVATE | SWP_NOZORDER);
      SetWindowPos( GetDlgItem (window, 2001), 0,
					w - bw, 1, 0, 0, SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );
      break;
    }

  }
	return ( DlgMessageProc( retval, window, message, wparam, lparam, parms ) );

}

void _FtpResultsClear(  )
/********************************************************************
															Multi-Edit Macro
															 1/27/98 9:02AM

	Function: Clear the Ftp Results
	Entry   : None
	Exit    : None

								Copyright 1998 by American Cybernetics, Inc.
***********************************************************************/
{
	int tRefresh = refresh;
	int tWindow  = cur_window;

	str fn [512] = TempFileName ( "MEFTP.TMP");
	if ( switch_file ( fn)) {
		tof;
		block_begin;
		eof;
		block_end;
		delete_block;
	}
	switch_window ( tWindow);
	refresh = tRefresh;
}  // _FtpResultsClear

void FtpResults( )
{
  int M        = Parse_Int( "/M=", MParm_Str );
  int Dlg      = Parse_Int( "/DLG=", MParm_Str );
  int TWindow  = Window_Id;
  int TRefresh = Refresh;

  Refresh = false;
  switch ( M ) {

    case 0 :
      if ( !g_RwFtpTab ) {
        g_RwFtpTab = RwAddDlg( "Ftp results", 0,
                     "/CM=1/RESTR= Ftp^FtpResults //NS=1" +
                     "/IM=BT_FTP_101_S/BM=FtpResults" );
  		}
  		if ( Parse_Int( "/NS=", MParm_Str ) ) {
        Switch_Win_Id( TWindow );
			}
      else if ( g_RwFtpTab ) {
        RwShow( _rws_Activate, g_RwFtpTab );
        PostMessage( g_RwFtpTab, wm_ShowWindow, 1, sw_OtherUnzoom );
			}
      break;

    case 1 :
      g_FtpDlg = Dlg;
      // do we need to create an empty tree?
      Create_Window;
      Window_Attr     = 0x80;
      g_FtpWinId      = Window_Id;

			file_name = TempFileName ( "MEFTP.TMP");
			if ( file_exists ( file_name)) {
				load_file ( file_name);
			}
      DlgAddCtrl( dlg, DLG_ViewTextBox, '',
					1, 1, 1, 1,
					1000, 0, "/WIN=" + str(cur_window));
      DlgAddCtrl( dlg, DLG_PushButton, '&Clear',
					4, 1, 6, DLG_Units | 10, 2001, 0, "/M=_FtpResultsClear");

      Return_Str = "/H=FTP/HOOK=_FtpResultsProc //TC=" + parse_str("/TC=", mparm_str);
      break;

    case 2 :
      g_FtpDlg = 0;
      if ( Switch_Win_Id( g_FtpWinId ) ) {
        if ( File_Changed ) {
          Save_File;
        }
        Delete_Window;
        g_FtpWinId = 0;
        Switch_Win_Id( TWindow );
      }
      break;

    case 3 :
      g_RwFtpTab = 0;
      break;
  }
  Refresh = TRefresh;

}  // _FtpResultsDlg

void FTPDone (str bfile = Parse_Str( '/F=', mparm_str ))
{
  str tline [MAX_LINE_LENGTH];
  str eline;
  str f_name [512];
	str tstr;

 	int errornum;
	int error_flag = 0;
  int o_id  = window_id;
  int o_refresh = refresh;
  refresh = False;

  working;

	FtpResults ();
	int list_id = g_FtpWinId;
	switch_win_id (list_id);

	eof;
	down;
	put_line ( "-- " + date + " " + time + " --");
	down;

  create_window;
  load_file (bFile);

  tof;
  int l_id = window_id;
  while ( !at_eof)
  {
    tline = get_line;
    down;

    eline = Parse_Str( "ERROR=", tline ) ;
		errornum = Parse_Int( "Error ", eline );
		FtpErrorMessage ( errornum, tstr);
		eline = eline + tstr;

    switch ( Parse_Int( "OP=", tline ))  // If we received a file
    {
      case 1 :
      {
        f_name = Parse_Str( "FNI=", tline );
        if ( switch_file ( f_name))  // if file is loaded
        {
          RM ('LDFILES /NC=1/NWS=1/FN=' + f_name);
        }
        switch_win_id (list_id);
        if ( eline != "")
        {
          put_line (eline + " Recv: " + f_name);
					error_flag = True;
        }
        else
        {
          put_line ("Recv: " + f_name);
        }
        down;
        switch_win_id (l_id);
        break;
      }
      case 2 :
        f_name = Parse_Str( "FNI=", tline );
        switch_win_id (list_id);
        if ( eline != "")
        {
          put_line (eline + " Send: " + f_name);
					error_flag = True;
        }
        else
        {
          put_line ("Send: " + f_name);
        }
        down;
        switch_win_id (l_id);

        break;
      case 3 :
        f_name = Parse_Str( "SITE=", tline );
        switch_win_id (list_id);
        if ( eline != "")
        {
          put_line (eline + " " + f_name);
					error_flag = True;
        }
        else
        {
          put_line ("Conx: " + f_name);
        }
        down;
        switch_win_id (l_id);
        break;
    }
  }
  delete_window;
  del_file (bFile);

  switch_win_id (list_id);
	if ( error_flag) {
		put_line ( "Errors exist!");
		down;
	}
  switch_win_id (o_id);
  refresh = o_refresh;
  redraw;
}

void FTPTransfer( str batch_name [260])
/********************************************************************
                              Multi-Edit Macro
                                9/4/96 4:33PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1998 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  BkgTaskMac = "FtpDone /F=" + batch_name;
  ExecProg( "\"" + me_path + "mewftp.exe\"" +  " \"" + batch_name + "\"",
            TempFileName (""), "", "",
            _EP_FLAGS_AUTORUN | _EP_FLAGS_RUNBKG | _EP_FLAGS_EXEWIN);
}


void FTPTransferCurrent( int op = Parse_Int( "/OP=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               12/31/96 3:10PM

  Function: Transfer the current file to/from the FTP site
  Entry   : int op  = 1 if read file
                    = 2 if send file
  Exit    : none

                Copyright 1998 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  str fn[512], fnx[260];
  str tstr [1024];
  int old_id    = window_id;
  int tRefresh  = Refresh;

  refresh = False;
  if ( !IsProjectFile (file_name))
  {
    if ( VerifyDlg (file_name + " is not part of current Project, Add?",
                    "Project Error",
                    hFtpProject, 0, 0) == Id_Std_Yes
       )
    {
      AddProjectFile (file_name, 0);
      if (  g_ProjectDlg != 0 )
      {
        SendMessage (DlgGetWhandle (g_ProjectDlg), WM_COMMAND, WM_NEWPROJECT, 0);
      }
    }
  }
  if ( op == 1)
  {
    if ( g_FTP_RxDontAsk ==  0)
    {
      int Dlg;
      int CtrlId      = 100;
      int Width       = 46;
      int Jx          = 0;

      Str Tstr = "Overwrite current file?";
      DlgCreate( Dlg );
      DlgAddCtrl( Dlg, dlg_Icon, "IC_QUESTION",
          1, dlg_Units | dlg_Units_HLine, 0, 0,
          100, 0, "" );

      DlgAddCtrl( Dlg, dlg_Static, tStr,
          9, dlg_Units | dlg_Units_HLine, 0, 0,
          101, 0 , "" );

      Jx = Svl( TStr );
      if ( Jx > ( Width - 4 ) ) {
        Width = Jx + ( Jx / 4 );
      }
      DlgAddCtrl( Dlg, dlg_BlackFrame, "",
          8, dlg_Units | dlg_Units_HLine, Width, 1,
          102, 0, "" );

      DlgAddCtrl( Dlg, dlg_PushButton, "&Yes",
          8, 3, dlg_stanBtnWidth, 0,
          id_std_Yes, 0, "" );

      DlgAddCtrl( Dlg, dlg_PushButton, "&No",
          dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
          dlg_StanBtnWidth, 0,
          id_std_No, 0, "" );

      DlgAddCtrl( dlg, DLG_CheckBox, "Stop asking me!",
        Dlg_PosOffset + Dlg_StanBtnWidth + 2,  Dlg_PosOffset, 0, 0, 103, 0, "");
      DlgSetInt ( dlg, 103, g_Ftp_RxDontAsk);

      int rvalue = DlgExecute( Dlg, Id_Std_Yes, "Confirm", "", "", 0 );
      g_FTP_RxDontAsk = DlgGetInt (dlg, 103);
      DlgKill( Dlg );

      if ( Rvalue == Id_Std_No)
      {
        goto Exit;
      }
    }
  }
  create_window;
  int ftpid = window_id;
  file_name = TempFileName (str (window_id) + ".FTP");
  put_line ("OP=3SITE=" + g_FtpHost + "USER=" + g_FtpUser + "PASS=" + g_FtpPass);
  down;

  switch_win_id (old_id);
  fn = file_name;
                                    // if file loaded
  if ( file_changed)                // if file changed save it
  {
    save_file;
  }
  if ( op == 1)                     // if receiving read file into memory
  {
    mark_pos;
    eof;
    goto_mark;
  }

  switch_win_id (ftpid);
  fnx = wl_XlateUrl (fn, 0, "");
  if ( fn == fnx)                   // There appears to  be no associate assigned
  {
    fnx = truncate_path (fnx);
  }
  if ( XPos( "/", fnx, 1 ) != 1)    // If relative path then add root FTP path
  {
    fnx = g_FTPRoot + fnx;
  }

  tstr = "OP=" + str (op) + "FNI=" + fn + "FNO=" + fnx;
  put_line (tstr);
  down;

  if ( c_line > 2)
  {
    save_file;
    FTPTransfer (file_name);
  }
  delete_window;
  switch_win_id (old_id);
Exit:
  Refresh = tRefresh;
  return ();
}  // FTPSendCurrent