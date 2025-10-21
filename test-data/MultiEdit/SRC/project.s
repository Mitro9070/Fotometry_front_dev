macro_file Project;

#include win32.sh
#include messages.sh
#include mewlib32.sh
#include comctlx.sh
#include mew.sh
#include metools.sh
#include dbtools.sh
#include db.sh
#include meutil.sh
#include dialog.sh
#include reswin.sh
#include mewlist2.sh
#include mewtree.sh
#include stddlgs.sh
#include language.sh
#include compile.sh
#include fprompt.sh
#include weblair.sh
#include sessmgr.sh
#include ftp.sh
#include project.sh
#include metags.sh

#include msglog.sh

//
// Project Manager Control ID's
//
#define ID_PROJECT_SET          1007
#define ID_PROJECT_CURRENT      1010
#define ID_PROJECT_LIST         1020
#define ID_PROJECT_INSERT       1025
#define ID_PROJECT_DELETE       1030
#define ID_PROJECT_RENAME       1031
#define ID_PROJECT_PATHS        1040
#define ID_PROJECT_OPATHS       1041
#define ID_PROJECT_OK           1050
#define ID_PROJECT_CLOSE        1051
#define ID_PROJECT_HELP         1052

#define ID_PROJECT_CCDIR        2010
#define ID_PROJECT_CCBROWSE     2012
#define ID_PROJECT_ROOTDIR      2013
#define ID_PROJECT_ROOTBROWSE   2014
#define ID_PROJECT_OPATH_OK     2015
#define ID_PROJECT_OPATH_CLOSE  2016
#define ID_PROJECT_OPATH_HELP   2017
#define ID_PROJECT_SROOTDIR     2018
#define ID_PROJECT_SROOTBROWSE  2019
#define ID_PROJECT_SUSER        2020
#define ID_PROJECT_SPASSWORD    2021
#define ID_PROJECT_SHOST        2022

#define ID_PROJECT_NAME_FRAME   1098
#define ID_PROJECT_NAME_LEAD		1099
#define ID_PROJECT_NAME         2000
#define ID_PROJECT_SETUP        2001
#define ID_PROJECT_ROOT         2002
#define ID_PROJECT_PROPS        2003
#define ID_PROJECT_FILES        2020
#define ID_PROJECT_FILE_SORT    2021
#define ID_PROJECT_FILE_INSERT  2025
#define ID_PROJECT_FILE_OPEN    2026
#define ID_PROJECT_FILE_DELETE  2027
#define ID_PROJECT_FILE_RENAME  2028
#define ID_PROJECT_FILE_TX      2029
#define ID_PROJECT_FILE_RX      2030
#define ID_PROJECT_FILE_ALL     2033
#define ID_PROJECT_FILE_NONE    2034
#define ID_PROJECT_FILE_CLDLG   2035
#define ID_PROJECT_FILE_EDIT    2036
#define ID_PROJECT_FILE_DUMMY   2037

#define ID_PROJECT_URL          2040
#define ID_PROJECT_CC           2042
#define ID_PROJECT_FILE_CLOSE   2050
#define ID_PROJECT_FILE_HELP    2051
#define ID_SORT_NAME            2080
#define ID_SORT_EXT             2081
#define ID_SORT_ASCEND          2082
#define ID_DEBUGBUILD_TEXT			2100
#define	ID_DEBUGBUILD_LIST     	2101
#define ID_RELEASEBUILD_TEXT 		2102
#define	ID_RELEASEBUILD_LIST 		2103
#define ID_DEBUG_TEXT						2104
#define	ID_DEBUG_LIST 					2105
#define ID_RELEASEMAKE_TEXT			2106
#define	ID_RELEASEMAKE_LIST 		2107
#define ID_DEBUGMAKE_TEXT				2108
#define	ID_DEBUGMAKE_LIST 			2109
#define ID_PROJECT_SEARCHDIR		2110
#define ID_PROJECT_SEARCHBROWSE 2111
#define ID_PROJECT_TAGDIR       2112
#define ID_PROJECT_TAGBROWSE    2113

//
// Project List Fields
//
#define FLD_CURRENT_PROJECT   "CUR="
#define FLD_PROJECT           "PRJ="
#define FLD_LEVEL             "LV="

//
// File List fields
#define FLD_FILENAME          "FN="
#define FLD_TIMESTAMP         "TS="

//
// Project Manager Help Links
//

#define h_prjmgr        "Project Manager"
#define h_PrjConfig			"Customize, projects"
#define h_PrjSet				"Project, set"
#define h_PrjOpts				"Project, options"
#define h_PrjFtpOpts		"Project, FTP"
#define h_PrjDirOpts		"Project, directories"
#define h_PrjToolOpts		"Project, tools"
#define h_PrjWebOpts		"Options, WebLair"


// Project Files Version Number
#define PROJECT_VERSION		12


#define _ToolGlobal		"!PrjTool"
prototype Project
{
  int   _ProjectGetFileName       ( str project, str &filename);
	void 	_ProjectGetProps					(  );
	void  _ProjectSaveProps					(  );
	void	_ProjectClearProps				(  );
	void 	_ProjectFix 							(  );
  void  _ProjectCompressFileName  ( str &filename, str path);
  void  _ProjectExpandFileName    ( str &filename, str path);
  int   _ProjectFirstFile         ( str project, int &PrjFileIndex, str &filename, int flag);
  int   _ProjectNextFile          ( str project, int &PrjFileIndex, str &filename, int flag);

}

global
{
  int g_SortAscend        'PrjSortAscend';

  int g_PrjListWindow     '~PrjListWindow';
  int g_PrjDataWindow     '~PrjDataWindow';
  int g_PrjCurPrjLine     '~PrjCurPrjLine';

  str g_PrjCurPrj         '~PrjCurPrj';
  str g_PrjCurPrjName     '~PrjCurPrjName';


  str g_LastOpenPath      '!LastOpenPath';
  str g_LastPrjPath       '!LastPrjPath';
}

struct TAscii
{
  ASCIIZ s [512];
}

void DBFTPDir ( int Dlg       = Parse_Int( "/DLGHANDLE=", mparm_str ),
                int Menu      = Parse_Int( "/DATAHANDLE=", mparm_str ),
                int DataId    = Parse_Int( "/DATAID=", mparm_str ),
                int File      = Parse_Int( "/FILE=", mparm_str ),
                str HelpTopic = Parse_Str( "/HELP=", mparm_str )
                )
/********************************************************************
                              Multi-Edit Macro
                                9/9/96 2:24PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

	int FieldId;
	int CtrlId;

  str MStr [ 2000] = Menu_Item_Str( Menu, DataId, 3 );
  str TStr [ 270];

	FieldId = Parse_Int( "/SID=", MStr );			// String position # id
  if ( FieldId == 0 ) {
		FieldId = DataId - 1;
	}
  CtrlId  = Menu_Item_Int( Menu, FieldId, 3 );
  GetDlgItemText( Dlg, CtrlId, TStr, 260 );

  if (FTPPrompt (g_FTPHost, g_FTPUser, g_FTPPass, Tstr, File, HelpTopic))
  {
    SetDlgItemText( Dlg, CtrlId, TStr );
    Menu_Set_Str( Menu, FieldId, 2, TStr );
  }

}  // GetRemoteDir

int ProjectInUse(  )
/********************************************************************
															Multi-Edit Macro
															 12/16/97 0:41AM

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

								Copyright 1997 by American Cybernetics, Inc.
***********************************************************************/
{

	int Result = False;

	if ( g_CurPrjName == "") {
		Result = True;
	}
	return ( Result );

}  // ProjectInUse

void SetProject( str prjname)
/********************************************************************
                              Multi-Edit Macro
                                8/7/96 6:28PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
	str projectname [512] = "";

  g_CurPrj  = prjname;
	if ( _ProjectGetFileName ( g_CurPrj, projectname) )
	{
  	g_CurPrjName  = projectname;
		_ProjectFix ( );
		_ProjectGetProps ( );
		if ( g_RootPath != "") {
			Change_Dir ( g_RootPath);
		}
	}
	else {
		g_CurPrjName = "";
	}

}  // SetProject

int GetProjectListFile (int flag = Parse_Int( "/ALL=", mparm_str )  )
/********************************************************************
                              Multi-Edit Macro
                               9/9/97 2:26PM

  Function: Gets a list of all files in a project
  Entry   : int flag = get all files including non editable.  This is defined by
              Filename extensions.

  Exit    : window_id of list.  It is calling programs responsibility to delete the
              window.  Will be 0 if error.

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int Result = 0;
  int tRefresh = refresh;
  int tID = window_id;


  refresh = False;
  int index = 0;
  str fname[512];
  create_window;
  window_attr = $8081;

  Result = window_id;
  if ( FirstProjectFile (index, fname, !flag))
  {
    goto Loop;
    while ( NextProjectFile (index, fname, !flag))
    {
Loop:
      ExpandProjectFileName (fname);
      put_line (fname);
      down;
    }
  }
  switch_win_id (tID);
  refresh = tRefresh;

  return_int = Result;
  return ( Result );

}  // GetProjectListFile


void ExpandProjectFileName( str &filename )
/********************************************************************
                              Multi-Edit Macro
                               7/16/96 11:17AM

  Function:   Expands a project filename with the root directory if there is no
            root path already assigned.

  Entry   : filename = filename to expand
  Exit    :
************************************************************( jkp)***/

{
  _ProjectExpandFileName (filename, g_RootPath);
}  // ExpandProjectFileName

int FirstProjectFile( int &PrjFileIndex, str &filename [512], int flag )
/********************************************************************
                              Multi-Edit Macro
                               7/16/96 4:29PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  return (_ProjectFirstFile (g_CurPrj, PrjFileIndex, filename, flag));
}  // FirstProjectFile

int NextProjectFile( int &PrjFileIndex, str &filename [512], int flag )
/********************************************************************
                              Multi-Edit Macro
                               7/16/96 4:29PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  return (_ProjectNextFile (g_CurPrj, PrjFileIndex, filename, flag));
}  // NextProjectFile

int IsProjectFile( str fn = Parse_Str( "/FN=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                                1/2/97 1:31PM

  Function: Check if file is in Project list
  Entry   : str fn = Project file name to check
  Exit    : int     = True if found in list

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int Result = False;
  str prj_fn [260];

  int index;
  if (FirstProjectFile (index, prj_fn, 0))
  {
    goto Loop;

    while ( NextProjectFile (index, prj_fn, 0))
    {
Loop:
      ExpandProjectFileName (prj_fn);
      if (Caps(prj_fn) == Caps(fn) )
      {
        Result = True;
        break;
      }
    }
  }
  return ( Result );
}  // IsProjectFile

int AddProjectFile (str fn = Parse_Str( "/FN=", mparm_str ),
                    int line = Parse_Int( "/LN=", mparm_str ))
{
  int Result    = False;
  int t_id      = window_id;
  int tInsert   = insert_mode;
  int tRefresh  = refresh;

  refresh = False;
 // mark_pos;

  int t_line = c_line;

  _ProjectCompressFilename (fn, g_RootPath);

  insert_mode = True;
  int start_line  = 1;
  int rec_count   = 0;
  DBGetPage (g_CurPrjName, _PRJ_FILESPAGE, start_line, rec_count);
  if ( rec_count > 0)
  {
    if ( line == 0)
    {
      t_line = start_line + rec_count - 1;
    }
    down;
    goto_col(1);
    if (find_text (make_literal_x(FLD_FILENAME + fn), rec_count, _RegExp ))
    {
      Result = True;
      goto ExitAdd;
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
  put_line (FLD_FILENAME + fn);

ExitAdd:
  switch_win_id (t_id);
  //goto_mark;
  insert_mode = tInsert;
  Refresh = tRefresh;

  return (Result);
}

void AddCurrentToProject (  )
/********************************************************************
															Multi-Edit Macro
															 1/26/98 1:05PM

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

								Copyright 1997 by American Cybernetics, Inc.
***********************************************************************/
{


	If ( AddProjectFile ( file_name, 0))
	{
		make_message ( "File already exists in project!");
	}
	else {
		if ( g_ProjectDlg) {
  		int tree_handle = GetDlgItem ( DlgGetWhandle ( g_ProjectDlg), ID_PROJECT_FILES);

    	int start_line    = 0;
    	int rec_count     = 0;
    	DBGetPage (g_CurPrjName, _PRJ_FILESPAGE, start_line, rec_count);


    	Tree_Initialize (tree_handle, rec_count);
		}
		make_message ( "File added to project!");
	}
}  // AddCurrentFile

int ProjectStartTool ( str tool_name = Parse_Str( "/NAME=", mparm_str ))
/********************************************************************
															Multi-Edit Macro
															 12/17/97 2:55PM

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`

								Copyright 1997 by American Cybernetics, Inc.
***********************************************************************/
{

	int Result = False;

	int recnum = 0;
	int flags  = _dbf_NoDelWin | _sf_ErrorNoRec | _sf_FirstField;
	str dbrec [2048] = Global_Str (tool_name);

	if ( DbGetRecord( _ConfigFile, "PRJTOOLS.DB", "PN", dbrec, recnum, flags, "" ) == _NoError)
	{
		CompileEx ( dbrec, 0, 0);
	}
	else {
  	MsgDlg ( "Unable to find tools entry!\\nCheck your tools options.", "Project Error", "", 1);
		Result = False;
	}
	return ( Result );

}  // _ProjectStartTool

void _ProjectFix (   )
/********************************************************************
                              Multi-Edit Macro
                               9/14/96 0:39AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int trefresh = Refresh;
  int org_id  = window_id;
  str dbdata  = "";
  int numrecs = 1;
  int flags   = _dbf_NoDelWin | _dbf_NoSwitchWin | _sf_ErrorNoRec;
  str tstr [1024];

  int oVersion = 9;
  refresh = False;


  switch (DBGetRecord (g_CurPrjName, 'VERSION.DB', "", dbdata, numrecs, flags, ""))
  {
  case _ErrorNoFile :
    break;
  case _ErrorNoDBPage :
    call FixProject;
    break;
  case _ErrorNoDbRecord :
    call FixProject;
    break;
  default:
    oversion = Parse_Int( "NUM=", dbdata );
    call FixProject;
  }
  switch_win_id (org_id);
  refresh = tRefresh;
  return ();

FixProject:
  int start_line = 0, numrecs = 0;
  mark_pos;
  if ( oVersion < 10)
  {
    if ( DBGetPage (g_CurPrjName, "FILES.DB", start_line, numrecs) == _NoError)
    {
      for ( int jx = 0; jx < numrecs; jx++ )
      {
        down;
        put_line ("FN=" + get_line);
      }
      save_file;
    }
  }
  if ( oVersion < 11)
  {
    if ( DBGetPage (g_CurPrjName, "URL.DB", start_line, numrecs) == _NoError)
    {
      for ( int jx = 0; jx < numrecs; jx++ )
      {
        down;
        str tstr [1024] = get_line;
        if ( Parse_Str( "OURL=", tstr) == "")
        {
          tstr = "BMP=BT_HTML_107_S" + tstr;
        }
        else
        {
          tstr = "BMP=BT_HTML_139_S" + tstr;
        }
        put_line (tstr);
        save_file;
      }
    }
  }
  if ( oVersion < 12)
  {
		start_line = 0;
  	numrecs    = 0;
  	if ( DbGetPage ( g_CurPrjName, 'PATHS.DB', start_line, numrecs) == _NoError)
  	{
			goto_line ( start_line);
			dbdata = get_line;
			// Delete Old Info
			del_line;
			up;
			del_line;

    	g_WLCCPath = Parse_Str ( 'CCPATH=', dbdata);
    	g_RootPath = Parse_Str ( 'ROOTPATH=', dbdata);
    	g_FTPHost  = Parse_Str ( 'FTPHOST=', dbdata);
    	g_FTPUser  = Parse_Str ( 'FTPUSER=', dbdata);
    	g_FTPPass  = Parse_Str ( 'FTPPASS=', dbdata);
    	g_FTPRoot  = Parse_Str ( 'FTPROOT=', dbdata);



			_ProjectSaveProps ();
    }
  }
  oVersion    = PROJECT_VERSION;
  start_line  = 1;
  numrecs     = 0;

  DBGetPage (g_CurPrjName, "VERSION.DB", start_line, numrecs);
  down;
  tstr = get_line;
  if ( (XPos( "\f", tstr, 1 ) == 1))
  {
    int tinsert = insert_mode;
    insert_mode = true;
    goto_col(1);
    cr;
    up;
    insert_mode = tinsert;
  }
  put_line ("NUM=" + str(oVersion));
  save_file;
  goto_mark;
  ret;
}

int _ProjectGetFileName( str project, str &filename [512] )
/********************************************************************
                              Multi-Edit Macro
                               7/16/96 6:09PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int Result = False;

  int jx      = 0;
  str dbdata  = project;
  int flags   = _dbf_NoDelWin | _sf_ErrorNoRec;
  if (DbGetRecord(_ConfigFile, 'PROJECTS.DB', 'PRJ', dbdata, jx, flags, '') == _NoError)
  {
    filename = Parse_Str( 'NAME=', dbdata );
    Result = True;
  }
	else
	{
		filename = "";
	}
  return ( Result );
}  // _GetProjectFileName

void _ProjectCompressFileName (str &filename, str path)
{
  AddTrailingSlash (path);
  int tlength = length (path);

  if (Caps (path) == Caps (Copy (filename, 1, tlength)))
  {
    filename = str_del (filename, 1, tlength);
  }
}

void _ProjectExpandFileName( str &filename[260], str path [512] )
/********************************************************************
                              Multi-Edit Macro
                               7/16/96 11:17AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  str cpath = get_path (filename);

  AddTrailingSlash (path);

  if ( XPos( "\\\\", cpath, 1 ) == 0)  // we don't start with UNC name
  {
    if ( Copy(cpath, 2, 2) != ":\\" )  // start with a drive letter?
    {
      if ( Copy (cpath, 1, 1) != "\\")
      {
        filename = str_ins (path, filename, 1);
      }
    }
  }
}  // ExpandProjectFileName

int _ProjectFirstFile( str project, int &PrjFileIndex, str &filename [512], int flag )
/********************************************************************
                              Multi-Edit Macro
                               7/16/96 4:00PM

  Function: Gets First Project File for Current WL Project
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int Result = False;
  str prjfile [512];
  int id = window_id;
  int Lang_Flag;
  str language = "";
  str record [1024];
  int dbID;


  _ProjectGetFileName (project, prjfile);
  int   jx      = 1;
  int   numrec  = 0;
  PrjFileIndex  = 1;
  if (DbGetPage( prjfile, _PRJ_FILESPAGE, jx, numrec) == _NoError)
  {
    dbID = window_id;
    while ( numrec >= PrjFileIndex)
    {
      down;
      filename = Parse_Str( FLD_FILENAME, get_line );
      if ( flag)
      {
        Lang_Flag = 0;
Lang_Test:
        language = "";
        record   = filename;
        if (LangGetRecord (language, record) == _NoError) {
          if (language == "HTML" )        // Not HTML so skip
          {
            Result = True;
            break;
          }
        }
        else                              // No Language so skip
        {
          if ( !Lang_Flag)
          {
            Lang_Flag = 1;
            create_window;
            file_name = filename;
            RM("EXTSETUP");
            delete_window;
            switch_win_id (dbID);
            goto Lang_Test;
          }
          Lang_Flag = 0;
        }
      }
      else
      {
        Result = True;
        break;
      }
    }
  }
  switch_win_id (id);
  return ( Result );
}  // _FirstProjectFile

int _ProjectNextFile( str project, int &PrjFileIndex, str &filename[512], int flag )
/********************************************************************
                              Multi-Edit Macro
                               7/16/96 4:16PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int Result = False;
  str prjfile [512];
  str dbdata  [1024];
  int id = window_id;
  int Lang_Flag;
  str language = "";
  str record [1024];
  int dbID;

  _ProjectGetFileName (project, prjfile);
  int   jx      = 1;
  int   numrec  = 0;
  if (DbGetPage( prjfile, _PRJ_FILESPAGE, jx, numrec) == _NoError)
  {
    dbID = window_id;
    while ( numrec >= PrjFileIndex)
    {
      goto_line (jx + PrjFileIndex);
      filename = Parse_Str( "FN=", get_line );
      PrjFileIndex++;
      if ( flag)
      {
        Lang_Flag = 0;
Lang_Test:
        language = "";
        record   = filename;
        if (LangGetRecord (language, record) == _NoError) {
          if (language == "HTML" )        // Not HTML so skip
          {
            Result = True;
            break;
          }
        }
        else                              // No Language so skip
        {
          if ( !Lang_Flag)
          {
            Lang_Flag = 1;
            create_window;
            file_name = filename;
            RM("EXTSETUP");
            delete_window;
            switch_win_id (dbID);
            goto Lang_Test;
          }
          Lang_Flag = 0;
        }
      }
      else
      {
        Result = True;
        break;
      }
    }
  }
  switch_win_id (id);
  return ( Result );
}  // _NextProjectFile

void _ProjectClearProps(   )
/********************************************************************
															Multi-Edit Macro
															 12/9/97 2:45PM

	Function: Clear the Globals for Project Configuration
	Entry   : None
	Exit    : None

								copyright 1997 by American Cybernetics, Inc.
***********************************************************************/
{
  int infostart = 0,
      records = 0 ,
      tint,
      globtype;
  str tstr;

  int twinid = window_id;

	int tRefresh = refresh;
  refresh = False;

  if ( DBGetPage( _Headers, 'PRJCONFIG.HDR', infostart, records) == _NoError)
  {
    goto_line ( infostart);
    do
    {
      goto_col(1);
      tstr = get_word('=');
      if ( tstr == '/GS' )
        globtype = 1;
      else
        globtype = 0;
      right;
      tstr = get_word('=');
      right;
      if ( globtype )
      {
        Set_Global_Str(tstr, "");
      }
      else
      {
        Set_Global_Int ( tstr, 0);
      }
      down;
    } while ( --records > 0 );
  }
  Switch_Win_Id ( twinid);
	refresh = tRefresh;


}  // _ProjectClearProps

void _ProjectSaveProps ( )
/********************************************************************

	Function: Save the current projects props
	Entry   : none
	Exit    : none

 JKP -

  Copyright © 1997 American Cybernetics, Inc
***********************************************************************/
{
  int infostart,
      numrecs,
      oldrecs,
      tInt,
      hdrwin,
      tWinid = window_id;
  str tstr, gn[32];

	int tRefresh = refresh;
	Refresh = False;

	int tInsert = insert_mode;
  insert_mode = True;

  infostart = 0;
  numrecs   = 0;
  DBGetPage ( _Headers, 'PRJCONFIG.HDR', infostart, numrecs);
  goto_line (infostart);
  block_begin;
  goto_line (infostart + numrecs - 1);
  block_end;
  hdrwin  = cur_window;

  infostart = 1;
  oldrecs   = 0;
  DBGetPage ( g_CurPrjName, 'PROJECT.CFG', infostart, oldrecs);
	if ( oldrecs > 0) {
  	goto_line ( infostart + oldrecs - 1);
  	block_begin;
  	goto_line ( infostart);
  	block_end;
  	delete_block;
	}
	else {
		goto_line ( infostart);
	}
  window_copy (hdrwin);

  goto_line(infostart);
  do
  {
    goto_col(1);
    tstr = get_word('=');
    if ( tstr == '/GS' )
    {
      gn = Parse_Str( '/GS=', get_line);
      put_line('/GS=' + gn + '=' + Global_Str ( gn));
    }
    else
    {
      gn = parse_str('/GI=', get_line);
      put_line('/GI=' + gn + '=' + str ( Global_Int ( gn)));
    }
    down;
  } while ( --numrecs > 0 );
  save_file;

	Insert_Mode  = tInsert;
  Switch_Win_Id ( tWinid);
	Refresh = tRefresh;
}

void _ProjectGetProps ( )
/********************************************************************
                              Multi-Edit Macro
                               8/26/96 2:01PM

  Function: Get the configuration data for the project.
  Entry   : project file name
  Exit    : none

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int infostart= 0,
      records = 0 ,
      tint,
      globtype;
  str tstr;

  int twinid = window_id;

	int tRefresh = refresh;
  refresh = False;

  if ( DBGetPage( g_CurPrjName, 'PROJECT.CFG', infostart, records) == _NoError)
  {
    goto_line ( infostart);
    do
    {
      goto_col(1);
      tstr = get_word('=');
      if ( tstr == '/GS' )
        globtype = 1;
      else
        globtype = 0;
      right;
      tstr = get_word('=');
      right;
      if ( globtype )
      {
        Set_Global_Str(tstr, get_word('|13|10'));
      }
      else
      {
        Val( tint, get_word('|13|10'));
        Set_Global_Int ( tstr, tint);
      }
      down;
    } while ( --records > 0 );
  }
	else {
		_ProjectClearProps ( );
	}
  Switch_Win_Id ( twinid);
	refresh = tRefresh;
}  // _ProjectGetProps


void _ProjectSetCurrent( str project )
/********************************************************************
                              Multi-Edit Macro
                               8/29/96 11:58AM

  Function: Clear the current flag in all project records and set the current
  Entry   : `entry`
  Exit    : db has checkmark set to project given

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int orgWin_id = window_id;
  int start_line = 1, rec_count = 0;
  if ( DBGetPage (_ConfigFile, "PROJECTS.DB", start_line, rec_count) == _NoError)
  {
    for ( int jx = 0; jx < rec_count; jx++ )
    {
      down;
      str tstr [MAX_LINE_LENGTH] = get_line;
      Var_Remove_Str ("CUR=", tstr);
      if ( Parse_Str( "PRJ=", tstr ) == project)
      {
        tstr = tstr + "CUR=1";
      } else
      {
        tstr = tstr + "CUR=0";
      }
      put_line(tstr);
    }
  }
  switch_win_id (orgWin_id);
}  // _SetCurrent

void _ProjectSwitch (int window = Parse_Int( "/DLGHANDLE=", mparm_str ))
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/31/96 2:30PM

  Function: Switches weblair projects
  Entry   : none
  Exit    : none

  by John Perona copyright © 1997 American Cybernetics, Inc
***********************************************************************/
{
  int tempint,
      flags,
      orgwinid  = window_id,
      numrecs   = 0;

  str dbdata,
      tempstr;

  if ( g_ProjectSynch)                // if synching lets change sessions
  {
    SessMgr(g_PrjCurPrj, "", "", 0);
  }

  g_CurPrj      = g_PrjCurPrj;
  g_CurPrjName  = g_PrjCurPrjName;
  _ProjectFix ();

  _ProjectGetProps ();
	Change_Dir ( g_RootPath);

  switch_win_id (orgwinid);

  if (g_ProjectDlg != 0 )
  {
    SendMessage (DlgGetWhandle (g_ProjectDlg), WM_COMMAND, WM_NEWPROJECT, 0);
  }
  SendMessage(window, WM_SYSCOMMAND, SC_CLOSE, 0);
}


str _ProjectRemoteDir ( int Dlg       = Parse_Int( "/DLGHANDLE=", mparm_str ),
                        int DataId    = Parse_Int( "/SID=", mparm_str )
                      )
/********************************************************************
                              Multi-Edit Macro
                                9/9/96 2:29PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{


  if ( dataid)
  {
    str Host, User, PassWd;
    str Tstr [270];

    GetDlgItemText (dlg, ID_PROJECT_SHOST, Host, 254);
    GetDlgItemText (dlg, ID_PROJECT_SUSER, User, 254);
    GetDlgItemText (dlg, ID_PROJECT_SPASSWORD, PassWd, 254);
    GetDlgItemText( Dlg, DataId, TStr, 260 );

    if (FTPPrompt (Host, User, PassWd, Tstr, 0, ""))
    {
      SetDlgItemText( Dlg, DataId, TStr );
    }
  }
}  // _ProjectRemoteDir

int _ProjectChoose ( str &fn, int &fpflags )
{
  int result;
  str tpath[1000] = fprompt_last_path;

  if(g_LastPrjPath == "")
  {
    g_LastPrjPath = AddTrailingSlash(g_RootPath) + "*.prj";
  }

  if(fn == "")
  {
    fn = g_LastPrjPath;
  }

  fprompt_last_path = g_LastPrjPath;
  fpFlags = 0;
  result  = FileNamePrompt( fn,             // The variable to store the filename
                      "Select Project File",   // [80] the title of the dialog
                      "PRJFILEHISTORY",     // [20] the name of the history list
                      "",                   // [80] help index
                      fpFlags               // Misc flags(see defines)
											);
  g_LastPrjPath = fprompt_last_path;
  fprompt_last_path = tpath;

  return (result);

}

void _ProjectGet ( str project )
/********************************************************************
                              Multi-Edit Macro
                               8/26/96 2:03PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  str project_file [512];

  if ( project != '')
  {
    g_PrjCurPrj = Project;
    _ProjectGetFileName (g_PrjCurPrj, project_file);
    g_PrjCurPrjName = project_file;

  }
}  // _GetProject

void _ProjectAdd (int window = Parse_Int( "/DLGHANDLE=", mparm_str ))
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/29/96 8:16AM

  Function: Adds a project to the WebLair db file.
  Entry   : none
  Exit    : none

***********************************************************************/
{
  int orgwinid = window_id,
      start_line = 0,
      rec_count = 0,
      fpflags = 0,
      dlg,
      result,
			recnum = 0,
			flags,
      tempint;

  str newprj = '',
			dbdata = '',
      fname  = '*.prj',
			newdbentry;

  int list_handle = GetDlgItem (window, ID_PROJECT_LIST);

LoopAgain:
  switch_win_id(g_PrjListWindow);

  int result = _ProjectChoose (fname, fpflags);
  if ( result)
  {
    //fname = fexpand(fname);
    if(Get_Extension(fname) == "")      // TMJ - 8/8/96 10:26PM
      fname = truncate_extension(fname) + ".PRJ";

    newprj = truncate_extension (truncate_path(fname));

		switch_win_id(g_PrjListWindow);
    LBGetStartCount ( list_handle, start_line, rec_count);
    goto_line (start_line);
    flags = find_text(make_literal_x(FLD_PROJECT + newprj) + "$", rec_count, _RegExp);

    if ( flags)
    {
      MsgDlg ("Already contains the file for a project " + newprj,
        "Add Project Error!", "", 1);
      goto LoopAgain;
    }
    int tinsert = insert_mode;
    insert_mode = True;
    int index = SendMessage ( list_handle, LB_GETCURSEL, 0, 0);
    goto_line  (start_line + index + 1);

    eol;
    cr;
    insert_mode = tinsert;

    put_line ('PRJ=' + newprj + 'NAME=' + fname + 'CUR=0');


    g_PrjCurPrj     = newprj;
    g_PrjCurPrjName = fname;
    if ( !file_exists (fname))
    {
      create_window;
      file_name = fname;
      put_line ("\f" + 'FILES.DB');
      down;
      put_line ("\f" + 'ASSOCIATE.DB');
      down;
      put_line ("\f" + 'URL.DB');
			down;
			// Insert Version Number
			put_line ("\f" + "VERSION.DB");
			down;
  		put_line ("NUM=" + str ( PROJECT_VERSION));

      save_file;
      delete_window;

//      g_RootPath   = AddTrailingSlash (get_path (fname));
//      g_WLCCPath   = AddTrailingSlash (get_path (fname)) + "Common\\";
//      _ProjectSaveProps ();
    }
    else
    {
//      _ProjectGetProps (fname);
    }
    ListSetCount( list_handle, rec_count + 1);
    SendDlgItemMessage( window, ID_PROJECT_LIST, WM_ML2_SETCARET, 0, c_line - start_line);
  }

//  _ValidateDir (g_RootPath);

  SetFocus(GetDlgItem(window, ID_PROJECT_LIST));
  switch_win_id(orgwinid);
}

void _ProjectRemove (int window = Parse_Int( "/DLGHANDLE=", mparm_str ))
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/31/96 11:48AM

  Function: Removes the current project from the weblair db and removes
          all related project data db pages
  Entry   : none
  Exit    : none

  copyright © 1997 American Cybernetics, Inc
***********************************************************************/
{
  int orgwinid = window_id,
      recnum = 0,
      switch_flag = False,
      flags = _dbf_NoDelWin,
      start_line = 0,
      rec_count = 0,
      dlg,
      result;
  str delprj = g_PrjCurPrj,
      dbdata = delprj;

  int list_handle = GetDlgItem (window, ID_PROJECT_LIST);
  if ( g_PrjCurPrj != '')
  {
    if ( VerifyDlg ( "Remove Project " + g_PrjCurPrj + " ?",
      "Remove Project", "", 0, 0) == id_Std_Yes)
    {
      switch_win_id(g_PrjListWindow);
      if ( g_PrjCurPrj == g_CurPrj)
      {
        if ( VerifyDlg ( "Remove Current Project " + g_PrjCurPrj + " ?",
          "Remove Project", "", 0, 0) == id_Std_No)
        {
          return ( );
        }
        else
        {
          g_CurPrj      = "";
          g_CurPrjName  = "";
          g_RootPath    = "";
          g_WLCCPath      = "";
          switch_flag     = True;
        }
      }
      LBGetStartCount ( list_handle, start_line, rec_count);
      int index = SendMessage (list_handle, LB_GETCURSEL, 0, 0);
      goto_line (start_line + index + 1);
      Del_Line;
      up;
      goto_col (1);

      g_PrjCurPrj = Parse_Str( FLD_PROJECT, get_line);
      _ProjectGet (g_PrjCurPrj);
      if ( switch_flag)
      {
        _ProjectSwitch (window);
      }

      ListSetCount( list_handle, rec_count -1);
      SetFocus ( list_handle);
      switch_win_id (orgwinid);
    }
  }
}

int _PrjMgmtProc(int &retval, int window, message, wparam, lparam, str parms)
{
  int orgwinid = window_id;

  switch ( message )
  {
    case WM_DESTROY :
      int orm = refresh;

      refresh = FALSE;

      g_PrjListWindow = 0;

      switch_win_id(orgwinid);
      refresh = orm;
      break;

    case WM_COMMAND :
      struct WM_Command_Struct WMS;
      ParseWmCommand( &WMS, WParam, LParam );
      switch ( WMS.CtrlId )
      {
        case ID_PROJECT_LIST:                       // Project list box
          switch ( WMS.notifycode)
          {
            case LBN_SETFOCUS :
              SetDefaultButton (window, ID_PROJECT_SET);
              break;

            case LBN_SELCHANGE :                    // Movement in the Project list box
              str tempstr;
              switch_win_id (g_PrjListWindow);
              _ProjectGet ( Parse_Str( FLD_PROJECT, get_line ));
              switch_win_id(orgwinid);
              break;
          }
          break;
      }
      break;
  }
  return( DlgMessageProc(retval, window, message, wparam, lparam, parms));
}

void _ProjectSetDlg ( int dlghandle = Parse_Int( "/DLGHANDLE=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               7/23/96 3:44PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  int old_id = window_id;
  int start_line = 1;                   // Make sure page gets created if not there
  int rec_count  = 0;


  if (DBGetPage (_ConfigFile, 'PROJECTS.DB', start_line, rec_count) != _NoError)
  {
    switch_win_id (old_id);
    return ( );
  }
  g_PrjListWindow = window_id;

  if ( g_CurPrj != '')
  {
    _ProjectSetCurrent (g_CurPrj);
    _ProjectGet (g_CurPrj);
  }
  else
  {
    goto_line (start_line);
    str tstr = Parse_Str( 'PRJ=', get_line );
    _ProjectSetCurrent (tstr);
    _ProjectGet (tstr);

  }

  int dlg;
  DlgCreate (dlg);

  DlgAddCtrl(dlg, Dlg_GroupBox,   'Projects',
     1, 1, 50, Dlg_Units | 105, -1, 0, "");
  DlgAddCtrl(dlg, Dlg_ListBox,    "CUR=/T=4/W=15PRJ=/T=0",
    DLG_Units | 3, Dlg_PosOffset + (Dlg_Units | 8), 38, 8,
    ID_PROJECT_LIST, DLGF_LBINCSEARCH,
    "/INSWCMD=" + str (ID_PROJECT_INSERT) +
    "/DELWCMD=" + str (ID_PROJECT_DELETE) +
    "/WIN=" + str( cur_window) +
    "/SLINE=" + str (start_line) +
    "/RECS=" + str (rec_count));

  DlgAddCtrl(dlg, Dlg_PushButton, '&Set',
    40,  2, Dlg_StanBtnWidth, 0,
    ID_PROJECT_SET, DLGF_DefButton, "/M=_ProjectSwitch");
  DlgAddCtrl(dlg, Dlg_PushButton, '&Add',
    40,  Dlg_PosOffset + (Dlg_Units | 15), Dlg_StanBtnWidth, 0,
    ID_PROJECT_INSERT, 0, "/M=_ProjectAdd");
  DlgAddCtrl(dlg, Dlg_PushButton, '&Remove',
    40,  Dlg_PosOffset + (Dlg_Units | 15), Dlg_StanBtnWidth, 0,
    ID_PROJECT_DELETE, 0, "/M=_ProjectRemove");

  DlgAddCtrl(dlg, Dlg_PushButton, 'Close',
    40 - Dlg_StanBtnWidth - 1, 11, Dlg_StanBtnWidth, 0,
    ID_PROJECT_CLOSE, 0, "/R=1");
  DlgAddCtrl(dlg, Dlg_PushButton, '&Help',
    40, Dlg_PosOffset, Dlg_StanBtnWidth, 0, ID_PROJECT_HELP, 0, "/R=2");

  DlgExecute(dlg, ID_PROJECT_LIST, 'Projects',
    h_PrjSet, '/HOOK=_PrjMgmtProc', 0);

  g_PrjCurPrj     = '';
  g_PrjCurPrjName = '';
  DlgKill (dlg);
  switch_win_id (old_id);

}  // _PrjSetupDlg

int _Project_ChooseFile ( str &fn, int &fpflags )
{
  int result;
  str tpath[1000] = fprompt_last_path;

  if(g_LastPrjPath == "")
  {
    g_LastPrjPath = AddTrailingSlash(g_RootPath) + "*.htm *.html";
  }

  if(fn == "")
  {
    fn = g_LastPrjPath;
  }

  fprompt_last_path = g_LastPrjPath;
  fpFlags = _FP_FLAG_TAG_FILES | _FP_FLAG_TAG_FILES;
  result  = FileNamePrompt( fn,             // The variable to store the filename
                      "Select File(s)",     // [80] the title of the dialog
                      "PRJFILEHISTORY",     // [20] the name of the history list
                      "",                   // [80] help index
                      fpFlags               // Misc flags(see defines)
											);
  g_LastPrjPath = fprompt_last_path;
  fprompt_last_path = tpath;
  return (result);

}


void __Project_OpenFile( int tree_handle = Parse_Int( "/TREE=", mparm_str ),
                        int item_handle = Parse_Int( "/ITEM=", mparm_str ),
                        str first_id    = Parse_Str( "/FIRST=", mparm_str )
                      )
/********************************************************************
                              Multi-Edit Macro
                               10/1/97 11:24AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{
  str fn[512];
  if ( Tree_IsItemSelected ( tree_handle, item_handle) ) {
    switch_win_id (g_PrjDataWindow);
    int index = Tree_GetItemLine (tree_handle, item_handle);
    goto_line (index);
    fn = Parse_Str( FLD_FILENAME, get_line );

    ExpandProjectFileName (fn);

    // Let First try and launch file
    if ( !Launch_HelperApp (fn, False, False) )
    {
      RM( 'LDFILES /LC=1/NHA=1/NRL=1/FN=' + fn);
      if ( !global_int (first_id) )
      {
        set_global_int (first_id, window_id);
      }
    }
  }
}  // __Project_OpenFile

void _Project_OpenFilesDlg (int window = Parse_Int( "/DLGHANDLE=", mparm_str ))
{
  int old_id    = window_id;
  int tree_handle = GetDlgItem (window, ID_PROJECT_FILES);

  int tRefresh = refresh;
  Refresh = False;

  Tree_Traverse ( tree_handle, Tree_GetRoot (tree_handle), "__Project_OpenFile /FIRST=!PrjOpenId")
  switch_win_id (global_int ("!PrjOpenId"));
	Rm ( "Select_Window");
  Set_Global_Int ("!PrjOpenId", 0);
  refresh = tRefresh;
  return ();
}

void _Project_AddFilesDlg (int window = Parse_Int( "/DLGHANDLE=", mparm_str ))
/********************************************************************
																											 Multi-Edit Macro
																												1/31/96 10:35AM

	Function: Prompts for and adds files to the weblair db.
	Entry   : none
	Exit    : none

  by John Perona copyright © 1997 American Cybernetics, Inc
***********************************************************************/
{
  int orgwinid = window_id,
      result = 0,
      start_line, rec_count,
      fpFlags = 0,
      tinsert = insert_mode,
      taglstwin,
      s_line = 0,
      t_line = 0;

	str addfile,
      curfile,
      htmfile = '';

  int tree_handle = GetDlgItem (window, ID_PROJECT_FILES);
  insert_mode = True;

  if ( g_CurPrj != '')
  {
    switch_win_id(g_PrjDataWindow);
  LoopAgain:

    htmfile = "*.*";
    result  = _Project_ChooseFile (htmfile, fpFlags);
    if ( result)
    {
      switch_win_id (g_PrjDataWindow);

      int item_handle = Tree_GetItemSelected ( tree_handle);
      if ( item_handle) {
        s_line = Tree_GetItemLine (tree_handle, item_handle);
      }
      else {
        s_line    = 1;
        rec_count = 0;
        DBGetPage (g_CurPrjName, _PRJ_FILESPAGE, s_line, rec_count);
      }

      goto_line (s_line);
      if ( fpFlags & _FP_FLAG_TAGS)
      {
        taglstwin = result;

        switch_win_id (taglstwin);
        tof;
        while ( !at_eof )
        {
          addfile = get_line;
          _ProjectCompressFileName (addfile, g_RootPath);
          switch_win_id (g_PrjDataWindow);
          result = AddProjectFile (addfile, c_line);
          switch_win_id(taglstwin);
          down;
          goto_col(1);
        }
        delete_window;
      }
      else
      {
        addfile = htmfile;
        _ProjectCompressFileName (addfile, g_RootPath);
        result = AddProjectFile (addfile, c_line);
        if ( result == True)
        {
          goto LoopAgain;
        }
      }
      // Reset List and set the Caret
      switch_win_id (g_PrjDataWindow);
      Save_File;

      int e_line    = c_line;
      start_line    = 1;
      rec_count     = 0;
      DBGetPage (g_CurPrjName, _PRJ_FILESPAGE, start_line, rec_count);

      Tree_Initialize (tree_handle, rec_count);

//      Tree_SelectRange ( tree_handle, );

      int item_handle = Tree_GetItemHandle (tree_handle, s_line);
      Tree_SelectItem (tree_handle, item_handle);
    }

    switch_win_id(orgwinid);
  }
  insert_mode = tinsert;
  SetFocus (tree_handle);
  return ( );
}



void __Project_DeleteFile(  int tree_handle = Parse_Int( "/TREE=", mparm_str ),
                            int item_handle = Parse_Int( "/ITEM=", mparm_str )
                        )
{
  if ( Tree_IsItemSelected ( tree_handle, item_handle) ) {
    if ( item_handle == Tree_GetItemSelected ( tree_handle) )
    {
      Tree_SelectItem ( tree_handle, 0);
    }
    Tree_DeleteItem (tree_handle, item_handle);
  }
}

void _Project_DeleteFilesDlg (int window = Parse_Int( "/DLGHANDLE=", mparm_str ))
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/31/96 12:49PM

  Function: Prompts for and removes the current file from the current
 project's file listing
  Entry   : none
  Exit    : none

  by copyright © 1997 American Cybernetics, Inc
***********************************************************************/
{
  int tRefresh  = refresh;
  int orgwinid  = window_id;
  int tree_handle = GetDlgItem( window, ID_PROJECT_FILES);

  refresh = False;
  int numsel = Tree_NumItemsSelected ( tree_handle);
  if ( numsel > 0)
  {
    if ( VerifyDlg ( "Remove " + str (numsel) + " file(s) from Project " + g_CurPrj + " ?",
                      "Remove Files", "",
                      0,
                      0
                   ) == id_Std_Yes
       )
    {
      Tree_Traverse ( tree_handle, Tree_GetRoot ( tree_handle), "__Project_DeleteFile /COUNT=!PrjDelCnt")
      switch_win_id (g_PrjDataWindow);
      Save_File;
      switch_win_id(orgwinid);
      Set_Global_Int ("!PrjDelCnt", 0);
    }
    SetFocus(tree_handle);
  }
  Refresh = tRefresh;
}

void _Project_SortFiles ( int dlg = Parse_Int( "/DLGHANDLE=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               12/5/96 3:34PM

  Function: Sort Project Files
  Entry   : dlg = windows handle of dialog
  Exit    : project list is sorted and saved.

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  struct TRect tr;

  // Get the position of the Sort button so we can put the menu close by
  GetWindowRect ( GetDlgItem(dlg, ID_PROJECT_FILE_SORT), &tr );
  int x = tr.right;
  int y = tr.top;

  int flag = MF_UNCHECKED;

  if ( g_SortAscend)
  {
    flag = MF_CHECKED;
  }

	int menu = CreatePopupMenu;
  if (menu)
	{
    AppendMenu( menu, MF_STRING, ID_SORT_NAME    , "&Name");
    AppendMenu( menu, MF_STRING, ID_SORT_EXT     , "&Extension");
		AppendMenu( menu, MF_SEPARATOR , -1 , "");
    AppendMenu( menu, MF_STRING | flag, ID_SORT_ASCEND, "&Ascending");

    TrackPopupMenu( menu, TPM_LEFTALIGN | TPM_RIGHTBUTTON, x, y, 0, dlg, 0 );
    DestroyMenu( menu );
	}
}

void _Project_SortbyName (int dlg = Parse_Int( "/DLGHANDLE=", mparm_str) )
{
  int tRefresh  = refresh;
  int tId       = window_id;
  int start_line = 1, rec_count = 0;
  tRefresh = False;

  DBSortPage (g_CurPrjName, _PRJ_FILESPAGE, start_line, rec_count, FLD_FILENAME, g_SortAscend, 1);

  Tree_Initialize (GetDlgItem(dlg, ID_PROJECT_FILES), rec_count);

  switch_win_id (tId);
  refresh = tRefresh;
}


void _Project_SortbyExt (int dlg = Parse_Int( "/DLGHANDLE=", mparm_str) )
{
  int tRefresh  = refresh;
  int tId       = window_id;
  int FirstRec  = 1, NumRec = 0;
  tRefresh = False;

  int Result = _ErrorNoDBPage;
  str Line [MAX_LINE_LENGTH];

  Result = DBGetPage (g_CurPrjName, _PRJ_FILESPAGE, FirstRec, NumRec);
  if ( Result == _NoError)
  {
    if ( NumRec ) {
      int CfgWin = Cur_Window;
      str Fdata [512];
      int jx = NumRec;
      int jy = FirstRec;

      // Sort by Extension
      //
      while ( jx-- ) {
        Line  = Get_Line_From_Win( jy, CfgWin );
        Fdata = Parse_Str( FLD_FILENAME, Line );
        Fdata = Get_Extension (FData);

        Pad_Str (Fdata, 256, " ");
      //  Line = Str_Del (Line, 1, 512);
        Line = Str_Ins (Fdata, Line, 1);
        Put_Line_To_Win (Line, jy++, CfgWin, 0);
      }
      qsort_lines (FirstRec, FirstRec + NumRec - 1, g_SortAscend, 1, 256, 1);

      jx = NumRec;
      jy = FirstRec;

      while ( jx-- ) {
        Line  = Str_Del (Get_Line_From_Win( jy, CfgWin ), 1, 256);
        Put_Line_To_Win(Line, jy, CfgWin, 0);
        jy++;
      }
      Save_File;
    }
  }

  Tree_Initialize ( GetDlgItem(dlg, ID_PROJECT_FILES), NumRec);

  switch_win_id (tId);
  refresh = tRefresh;
}

void _Project_SortbyAscend (int dlg = Parse_Int( "/DLGHANDLE=", mparm_str) )
{
  g_SortAscend = g_SortAscend == 0;

}

void __Project_RxTxFiles ( int tree_handle = Parse_Int( "/TREE=", mparm_str ),
                           int item_handle = Parse_Int( "/ITEM=", mparm_str ),
                           str ftp_id      = Parse_Str( "/ID=", mparm_str ),
                           str op          = Parse_Str( "/OP=", mparm_str )
                         )
/********************************************************************
                              Multi-Edit Macro
                               10/1/97 11:24AM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{
  str fn [512], fnx[260];
  str tstr [1024];
  int tm;

  if ( Tree_IsItemSelected ( tree_handle, item_handle) ) {
    switch_win_id (g_PrjDataWindow);
    int index = Tree_GetItemLine (tree_handle, item_handle);
    goto_line (index);
    fn = Parse_Str( FLD_FILENAME, get_line );
    tm = Parse_Int( FLD_TIMESTAMP, get_line);

    ExpandProjectFileName (fn);

    if ( switch_file (fn))
    {
      if ( file_changed)              // if file changed save it
      {
        save_file;
      }
      if ( Global_Int ( op ) == 1)    // if receiving read file into memory
      {
        mark_pos;
        eof;
        goto_mark;
      }
    }
    switch_win_id ( Global_Int ( ftp_id));

    fnx  = Wl_XlateUrl (fn, 0, "");
    if ( fn == fnx)                   // There appears to  be no associate assigned
    {
      fnx = truncate_path (fnx);
    }
    if ( XPos( "/", fnx, 1 ) != 1)    // If relative path then add root FTP path
    {
      fnx = g_FTPRoot + fnx;
    }
    tstr = "OP=" + str ( Global_Int ( op) ) + "FNI=" + fn + "FNO=" + fnx;
//      if (dlgf == id_Std_Yes )
//      {
//        tstr += FLD_TIMESTAMP + str(tm);
//      }
//  MessageBox (frame_handle, file_name, "FTP2", MB_OK);

    put_line (tstr);
    down;
  }
}  // __Project_OpenFile

void _Project_RxTxFiles ( int dlg = Parse_Int( "/DLGHANDLE=", mparm_str ),
                         int direction = Parse_Int( "/DR=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                                9/4/96 3:49PM

  Function: Transfer selected files to the remote server
  Entry   : int dlg : dialog windows handle
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

   ;
  int old_id    = window_id;
  int tRefresh  = Refresh;
  int flag      = False;

  int tree_handle = GetDlgItem (dlg, ID_PROJECT_FILES);


//  int dlgf = VerifyDlg( "Update Files by TimeStamp?", "FTP Transfer Files", "", id_Std_Yes, _vdsb_CancelBtn);
//  if ( dlgf == id_Std_Cancel)
//  {
//    return ( );
//  }

  if ( direction)
  {
    Set_Global_Int ( "!PrjRxTx_Op", 1);
  }
  else
  {
    Set_Global_Int ( "!PrjRxTx_Op", 2);
  }

  Refresh = False;
  create_window;

  Set_Global_Int ("!PrjRxTX_ID", window_id);

  file_name = TempFileName (str (window_id) + ".FTP");
  put_line ("OP=3SITE=" + g_FtpHost + "USER=" + g_FtpUser + "PASS=" + g_FtpPass);
  down;

  Tree_Traverse ( tree_handle, Tree_GetRoot (tree_handle), "__Project_RxTXFiles /ID=!PrjRxTX_ID/OP=!PrjRxTx_Op")

  switch_win_id ( Global_Int ( "!PrjRxTX_ID"));

  if ( c_line > 2)
  {
    save_file;

    FTPTransfer (file_name);
  }
  delete_window;

  switch_win_id (old_id);
  Set_Global_Int ( "!PrjRxTX_ID", 0);
  Set_Global_Int ( "!PrjRxTx_Op", 0);

  Refresh = tRefresh;
  return ();
}  // _TxFiles

void _ProjectAssociateDlg( int window = Parse_Int( "/DLGHANDLE=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               7/16/96 1:31PM

  Function: Let user edit the Associate Directories for the HTML files
  Entry   : window handle to the main dialog
  Exit    :

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  if ( g_CurPrj != '')
  {
    int orm = refresh;
    refresh = 0;

    RM('DB /F=' + g_CurPrjName + '/LT="' + g_CurPrj +
      '" URL Association/HF=' + _Headers + '/HPT=ASSOCIATE.HDR/DPT=' + _PRJ_ASSOCIATEPAGE +
      '/H=' + h_AssociateUrl);

    refresh = orm;
  }
}  // Associate_Dlg

void _ProjectToolsDb ( int window = Parse_Int( "/DLGHANDLE=", mparm_str ),
											 int sid    = Parse_Int( "/SID=", mparm_str )
										 )
/********************************************************************
															Multi-Edit Macro
															 12/5/97 11:31AM

	Function: Brings up a DB of Tools to pick from for use in building program
	Entry   : `entry`
	Exit    : `exit`


********************************************************************/
{
	str tstr [1024];

	int recnum = 0;
	int dbflags = _dbf_NoDelWin | _sf_ErrorNoRec;


	GetDlgItemText ( window, sid, tstr, 255);
	DbGetRecord( _ConfigFile, "PRJTOOLS.DB", "PN", tstr, recnum, dbflags, "");
	if (
				Db( _ConfigFile, "PRJTOOLS.DB",
						_Headers, "PROGRAMS.HDR",
						"Project Tools Setup",
						"Project Tools Setup",
						_ToolGlobal,
						2,
      			"/S=" + str (recnum) + "/PRE=PGM/NDF=1/NDH=1/NOALPHA=1/MOVE=1/BMP=BT_GN_104/BM=BT_GN_104/H="
					)
			)
	{
		SetDlgItemText ( window, sid, Parse_Str( "PN=", Global_Str (_ToolGlobal) ));
	}

	Set_Global_Str ( _ToolGlobal, "");
}  // _ProjectToolsDb

void _ProjectWebDlg(  )
/********************************************************************
                              Multi-Edit Macro
                                9/8/97 5:33PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  int dlg = parse_int("/DLG=", mparm_str);
  int m   = parse_int("/M=", mparm_str);
  int res = parse_int("/RES=", mparm_str);

  switch ( m ) {
    case 0 :
      call _BuildCtrls;
      call _EndDlg;
      DlgKill( dlg );
      return_int = 0;
      break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }

  return();
_BuildCtrls:

  DlgAddCtrl( dlg, DLG_Static, "Common Code Directory:",
    2,  1, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Text, g_WLCCPath,
    Dlg_PosOffset, DLG_PosOffset + 1, 65, 0,
    ID_PROJECT_CCDIR, 0, "/ML=260");
  DlgAddCtrl( dlg, Dlg_DirButton, '...',
    68, Dlg_PosOffset, 4, 1,
    ID_PROJECT_CCBROWSE, 0, "/SID=" + str (ID_PROJECT_CCDIR));

	return_str = "/H=" + h_PrjWebOpts;
  ret;

_EndDlg:
  if ( res) {
    if ( ValidatePath ( DlgGetStr ( dlg, ID_PROJECT_CCDIR), "Common Code Directory", _Vp_Create) != 0)
		{
    	g_WLCCPath = DlgGetStr ( dlg, ID_PROJECT_CCDIR);
		}
  }

}  // ProjectWebDlg

void _ProjectDirDlg(  )
/********************************************************************
                              Multi-Edit Macro
                                9/8/97 5:30PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{

  int dlg = parse_int("/DLG=", mparm_str);
  int m   = parse_int("/M=", mparm_str);
  int res = parse_int("/RES=", mparm_str);

  switch ( m ) {
    case 0 :
      call _BuildCtrls;
      call _EndDlg;
      DlgKill( dlg );
      return_int = 0;
      break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }

  return();

_BuildCtrls:
    DlgAddCtrl( dlg, DLG_Static, "Root Directory:",
      1, 1, 0, 0,
      -1, 0, "");
    DlgAddCtrl( dlg, DLG_Text, g_RootPath,
      Dlg_PosOffset, DLG_PosOffset + 1, 68, 0,
      ID_PROJECT_ROOTDIR, 0, "/ML=260");
    DlgAddCtrl( dlg, Dlg_DirButton, '...',
      70, Dlg_PosOffset, 4, 1,
      ID_PROJECT_ROOTBROWSE, 0, "/SID=" + str (ID_PROJECT_ROOTDIR));

    DlgAddCtrl( dlg, DLG_Static, "Tags Directory:",
      1, Dlg_PosOffset + 1, 0, 0,
      -1, 0, "");
    DlgAddCtrl( dlg, DLG_Text, g_TagPath,
      Dlg_PosOffset, DLG_PosOffset + 1, 68, 0,
      ID_PROJECT_TAGDIR, 0, "/ML=260");
	  DlgAddCtrl( dlg, Dlg_DirButton, '...',
      70, Dlg_PosOffset, 4, 1,
      ID_PROJECT_TAGBROWSE, 0, "/SID=" + str (ID_PROJECT_TAGDIR));

    DlgAddCtrl( dlg, DLG_Static, "Search Directories:",
      1, Dlg_PosOffset + 1, 0, 0,
      -1, 0, "");
    DlgAddCtrl( dlg, DLG_Text, g_SearchPath,
      Dlg_PosOffset, DLG_PosOffset + 1, 68, 0,
      ID_PROJECT_SEARCHDIR, 0, "/ML=260");
    DlgAddCtrl( dlg, Dlg_DirButton, '...',
      70, Dlg_PosOffset, 4, 1,
      ID_PROJECT_SEARCHBROWSE, 0, "/SID=" + str (ID_PROJECT_SEARCHDIR));

		return_str = "/H=" + h_PrjDirOpts;
		ret;

_EndDlg:
    if ( res)
		{
			if ( ValidatePath ( DlgGetStr ( dlg, ID_PROJECT_ROOTDIR), "Root Path", _Vp_Create))
			{
				g_RootPath 	= AddTrailingSlash ( DlgGetStr ( dlg, ID_PROJECT_ROOTDIR));
			}
			g_TagPath  		= DlgGetStr ( dlg, ID_PROJECT_TAGDIR);
			g_SearchPath	= DlgGetStr ( dlg, ID_PROJECT_SEARCHDIR);
    }

}  // ProjectDirDlg

void _ProjectFTPDlg(  )
/********************************************************************
                              Multi-Edit Macro
                                9/8/97 4:47PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  int flags;

  int dlg = parse_int("/DLG=", mparm_str);
  int m   = parse_int("/M=", mparm_str);
  int res = parse_int("/RES=", mparm_str);

  switch ( m ) {
    case 0 :
      call _BuildCtrls;
      call _EndDlg;
      DlgKill( dlg );
      return_int = 0;
      break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }

  return();

_BuildCtrls:
  if(!dlg)
    DlgCreate( dlg );

  DlgAddCtrl( dlg, DLG_Static, "&Host Name:",
    1, 1, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Text, g_FTPHost,
    Dlg_PosOffset, DLG_PosOffset + 1, 68, 0,
    ID_PROJECT_SHOST, 0, "/ML=260");

  DlgAddCtrl( dlg, DLG_Static, "&User Name:",
    1, Dlg_PosOffset + 1, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Text, g_FTPUser,
    Dlg_PosOffset, DLG_PosOffset + 1, 68, 0,
    ID_PROJECT_SUSER, 0, "/ML=260");

  DlgAddCtrl( dlg, DLG_Static, "&Password:",
    1, Dlg_PosOffset + 1, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Text, g_FTPPass,
    Dlg_PosOffset, DLG_PosOffset + 1, 68, 0,
    ID_PROJECT_SPASSWORD, DLGF_es_Password, "/ML=80");

  DlgAddCtrl( dlg, DLG_Static, "&Remote Root Directory:",
    1, Dlg_PosOffset + 1, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Text, g_FTPRoot,
    Dlg_PosOffset, DLG_PosOffset + 1, 65, 0,
    ID_PROJECT_SROOTDIR, 0, "/ML=260");
  DlgAddCtrl( dlg, Dlg_PushButton, '...',
    68, Dlg_PosOffset, 4, 1,
    ID_PROJECT_SROOTBROWSE, 0, "/M=_ProjectRemoteDir /SID=" + str(ID_PROJECT_SROOTDIR));

  DlgAddCtrl(dlg, Dlg_PushButton, '&Associate Urls...',
    1, Dlg_PosOffset + 1, 20, 0,
    ID_PROJECT_PATHS, 0, "/M=_ProjectAssociateDlg");

	return_str = "/H=" + h_PrjFtpOpts;
  ret;

_EndDlg:
  if(res)
	{
    g_FtpHost = DlgGetStr (dlg, ID_PROJECT_SHOST);
    g_FtpUser = DlgGetStr (dlg, ID_PROJECT_SUSER);
    g_FtpPass = DlgGetStr (dlg, ID_PROJECT_SPASSWORD);
    g_FtpRoot = DlgGetStr (dlg, ID_PROJECT_SROOTDIR);

    str tstr [260] = g_FTPRoot;
    tstr = Translate ( tstr, "/", "\\");
    if ( str_char (tstr, length (tstr)) != "/")
    {
      tstr += "/";
    }
    g_FTPRoot = tstr;

		if ( g_ProjectDlg) {
			EnableWindow ( GetDlgItem ( DlgGetWhandle(g_ProjectDlg), ID_PROJECT_FILE_TX), !FtpInUse ());
			EnableWindow ( GetDlgItem ( DlgGetWhandle(g_ProjectDlg), ID_PROJECT_FILE_RX), !FtpInUse ());
		}
	}
  ret;

}  // ProjectFTPDlg

void _ProjectToolsDlg(  )
/********************************************************************
                              Multi-Edit Macro
                                9/8/97 4:47PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  int flags;

  int dlg = parse_int("/DLG=", mparm_str);
  int m   = parse_int("/M=", mparm_str);
  int res = parse_int("/RES=", mparm_str);

  switch ( m ) {
    case 0 :
      call _BuildCtrls;
      call _EndDlg;
      DlgKill( dlg );
      return_int = 0;
      break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }

  return();

_BuildCtrls:
  if(!dlg)
    DlgCreate( dlg );

	DlgAddCtrl( dlg, DLG_Static, "Release Make",
			1,  1, 0, 0,
			-1, 0, "");

	DlgAddCtrl( dlg, DLG_Text, Global_Str ( "!PrjReleaseMake"),
			Dlg_PosOffset,  Dlg_PosOffset + 1, 65, 0,
			ID_RELEASEMAKE_TEXT, 0, "/ML=1024");

  DlgAddCtrl( dlg, Dlg_PushButton, '...',
    	68, Dlg_PosOffset, 4, 1,
    	ID_RELEASEMAKE_LIST, 0, "/M=_ProjectToolsDb /SID=" + str(ID_RELEASEMAKE_TEXT));

	DlgAddCtrl( dlg, DLG_Static, "Debug Make",
			1, Dlg_PosOffset + 1, 0, 0,
			-1, 0, "");

	DlgAddCtrl( dlg, DLG_Text, Global_Str ( "!PrjDebugMake"),
			Dlg_PosOffset,  Dlg_PosOffset + 1, 65, 0,
			ID_DEBUGMAKE_TEXT, 0, "/ML=1024");

  DlgAddCtrl( dlg, Dlg_PushButton, '...',
    	68, Dlg_PosOffset, 4, 1,
    	ID_DEBUGMAKE_LIST, 0, "/M=_ProjectToolsDb /SID=" + str(ID_DEBUGMAKE_TEXT));

	DlgAddCtrl( dlg, DLG_Static, "Release Build",
			1,  Dlg_PosOffset + 1, 0, 0,
			-1, 0, "");

	DlgAddCtrl( dlg, DLG_Text, Global_Str ( "!PrjReleaseBuild"),
			Dlg_PosOffset,  Dlg_PosOffset + 1, 65, 0,
			ID_RELEASEBUILD_TEXT, 0, "/ML=1024");

  DlgAddCtrl( dlg, Dlg_PushButton, '...',
    	68, Dlg_PosOffset, 4, 1,
    	ID_RELEASEBUILD_LIST, 0, "/M=_ProjectToolsDb /SID=" + str(ID_RELEASEBUILD_TEXT));

	DlgAddCtrl( dlg, DLG_Static, "Debug Build",
			1, Dlg_PosOffset + 1, 0, 0,
			-1, 0, "");

	DlgAddCtrl( dlg, DLG_Text, Global_Str ( "!PrjDebugBuild"),
			Dlg_PosOffset,  Dlg_PosOffset + 1, 65, 0,
			ID_DEBUGBUILD_TEXT, 0, "/ML=1024");

  DlgAddCtrl( dlg, Dlg_PushButton, '...',
    	68, Dlg_PosOffset, 4, 1,
    	ID_DEBUGBUILD_LIST, 0, "/M=_ProjectToolsDb /SID=" + str(ID_DEBUGBUILD_TEXT));

	DlgAddCtrl( dlg, DLG_Static, "Debug",
			1, Dlg_PosOffset + 1, 0, 0,
			-1, 0, "");

	DlgAddCtrl( dlg, DLG_Text, Global_Str ( "!PrjDebug"),
			Dlg_PosOffset,  Dlg_PosOffset + 1, 65, 0,
			ID_DEBUG_TEXT, 0, "/ML=1024");

  DlgAddCtrl( dlg, Dlg_PushButton, '...',
    	68, Dlg_PosOffset, 4, 1,
    	ID_DEBUG_LIST, 0, "/M=_ProjectToolsDb /SID=" + str(ID_DEBUG_TEXT));

	return_str = "/H=" + h_PrjToolOpts;
  ret;

_EndDlg:
  if(res)
	{
		Set_Global_Str ( "!PrjReleaseMake", 	DlgGetStr ( dlg, ID_RELEASEMAKE_TEXT));
		Set_Global_Str ( "!PrjDebugMake",   	DlgGetStr ( dlg, ID_DEBUGMAKE_TEXT));
		Set_Global_Str ( "!PrjReleaseBuild", 	DlgGetStr ( dlg, ID_RELEASEBUILD_TEXT));
		Set_Global_Str ( "!PrjDebugBuild", 		DlgGetStr ( dlg, ID_DEBUGBUILD_TEXT));
		Set_Global_Str ( "!PrjDebug", 				DlgGetStr ( dlg, ID_DEBUG_TEXT));

	}
  ret;

}  // ProjectToolsDlg

void _ProjectEnvDlg(  )
/********************************************************************
                              Multi-Edit Macro
                                9/8/97 4:47PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  int flags;

  int dlg = parse_int("/DLG=", mparm_str);
  int m   = parse_int("/M=", mparm_str);
  int res = parse_int("/RES=", mparm_str);

  switch ( m ) {
    case 0 :
      call _BuildCtrls;
      call _EndDlg;
      DlgKill( dlg );
      return_int = 0;
      break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }

  return();

_BuildCtrls:
  if(!dlg)
    DlgCreate( dlg );


  ret;

_EndDlg:
  if(res)
	{

	}
  ret;

}  // ProjectEnvDlg

#define _PrjDlgWidth  80
#define _PrjTabSize   15
void _ProjectOptionsDlg (  )
/********************************************************************
                              Multi-Edit Macro
                                6/9/96 9:49PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
//  if ( g_PrjCurPrj != '')
//  {
  _ProjectGet (g_CurPrj);

  int dlg;
  DlgCreate (dlg);

  DlgAddCtrl( dlg, DLG_TabBar, '',
      0,  DLG_PosOffset, _PrjDlgWidth, _PrjTabSize,
      88, DLGF_TABBAROWNERDRAW, "/IL=1");
  DlgAddCtrl( dlg, DLG_SubDlg, 'Directories',
      Dlg_PosOffset,  Dlg_PosOffset, 0, 0,
      -1, 0, "/IM=BT_PRJ_104_S/TC=88/BM=_ProjectDirDlg");
//  DlgAddCtrl( dlg, DLG_SubDlg, 'Environment',
//      Dlg_PosOffset,  Dlg_PosOffset, 0, 0,
//      -1, 0, "/IM=BT_SETUP_112_S/TC=88/BM=_ProjectEnvDlg");
  DlgAddCtrl( dlg, DLG_SubDlg, 'Tools',
      Dlg_PosOffset,  Dlg_PosOffset, 0, 0,
      -1, 0, "/IM=BT_PRJ_103_S/TC=88/BM=_ProjectToolsDlg");
  DlgAddCtrl( dlg, DLG_SubDlg, 'FTP',
      Dlg_PosOffset,  Dlg_PosOffset, 0, 0,
      -1, 0, "/IM=BT_PRJ_102_S/TC=88/BM=_ProjectFTPDlg");
  DlgAddCtrl( dlg, DLG_SubDlg, 'WebLair',
      Dlg_PosOffset,  Dlg_PosOffset, 0, 0,
      -1, 0, "/IM=BT_WL_100_S/TC=88/BM=_ProjectWebDlg");

  DlgSetInt ( dlg, 88, Global_Int("!PrjOptions_Tab"));


  DlgAddCtrl( dlg, DLG_PushButton, "&Help",
        _PrjDlgWidth - 34, Dlg_Units | ((_PrjTabSize * 12) + 6), DLG_StanBtnWidth, 0,
        2103, 0, "/R=2");

  DlgAddCtrl( dlg, DLG_PushButton, "OK",
        DLG_PosOffset | (DLG_StanBtnWidth + 2), DLG_PosOffset, DLG_StanBtnWidth, 0,
        2101, 0, "/R=1");

  DlgAddCtrl( dlg, DLG_PushButton, "Cancel",
        DLG_PosOffset | (DLG_StanBtnWidth + 1), DLG_PosOffset, DLG_StanBtnWidth, 0,
        2102, 0, "/R=0");

  if ( DlgExecute( dlg, 2101, "Project Options", h_PrjOpts, "" , 0 ))
  {
    _ProjectSaveProps ();
  }

  Set_Global_Int ("!PrjOptions_Tab", DlgGetInt( dlg, 88 ));

  DlgKill(dlg);
  SetWindowText (GetDlgItem (dlg, ID_PROJECT_ROOT), g_RootPath);
//  }
  return ( );
}

int _Project_RenameFile ( int window, struct TTVItem tree_item)
/********************************************************************
                              Multi-Edit Macro
                               7/18/96 4:31PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  int tWindow     = window_id;
  int tRefresh    = refresh;
  int tree_handle = GetDlgItem ( window, ID_PROJECT_FILES);
  str dbline [max_line_length];

  int result = 0;

  refresh = False;

  if ( tree_item.pszText != 0) {
    switch_win_id ( g_PrjDataWindow);
    int item_line = Tree_GetItemLine ( tree_handle, tree_item.hItem);
    goto_line ( item_line);
    dbline = get_line;

    str old_fn    = Parse_Str( FLD_FILENAME, dbline );

    str old_path  = get_path (old_fn);
    old_fn    = truncate_path (old_fn);

    if ( old_path == '')
    {
      old_path = g_RootPath;
    }

    struct TAscii zstr;

    CopyMem ( tree_item.pszText, &zstr.s, tree_item.cchTextMax + 1);
    if ( XPos( "\\", zstr.s, 1 )) {
      MsgDlg ( "No pathnames allowed!", "Error Rename Project File", "", 1);
      Result = 0;
    }
    else
    {
      zstr.s = AddTrailingSlash(old_path) + zstr.s;
      old_fn = AddTrailingSlash(old_path) + old_fn;

      if ( file_exists ( zstr.s) )
      {
        MsgDlg (zstr.s + " already exists!", "Error Rename Project File", "", 1);
        Result = 0;
      }
      else
      {
        if(Switch_File(old_fn))
        {
          file_name = zstr.s;
          save_file;
          del_file ( old_fn);
        }
        else
        {
          rename_file( old_fn, zstr.s);
        }
        switch_win_id ( g_PrjDataWindow);

        if ( old_path == g_RootPath )
        {
          zstr.s = truncate_path ( zstr.s);
        }

        Tree_SetItemLabel ( tree_handle, tree_item.hItem, zstr.s );

        var_remove_str ( FLD_FILENAME, dbline);

        put_line ( FLD_FILENAME + zstr.s + dbline);


        Result = 1;
      }
    }

    switch_win_id( tWindow );
  }
  refresh = TRefresh;

  return ( 0);
}  // _RenameProjectFile


int _Project_ContextMenu( int window, int item_handle )
/********************************************************************
                              Multi-Edit Macro
                               9/29/97 2:25PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

copyright 1997 by American Cybernetics, Inc.
                                 John Perona
*****************************************************************JKP***/
{
  int Result      = False;
  int tree_handle = GetDlgItem ( window, ID_PROJECT_FILES);

  struct TMenuItemInfo menu_info;
  struct TAscii menu_string;
  struct TRect  item_rect;
  struct TPoint item_pt;

  int menu_handle = CreatePopupMenu ();

  AppendMenu ( menu_handle, MF_STRING, ID_PROJECT_FILE_OPEN, "&Open");
  AppendMenu ( menu_handle, MF_STRING, ID_PROJECT_FILE_INSERT, "&Add");
  AppendMenu ( menu_handle, MF_STRING, ID_PROJECT_FILE_DELETE, "&Remove");
  AppendMenu ( menu_handle, MF_STRING, ID_PROJECT_FILE_EDIT, "Re&name");

  Tree_GetItemRect ( tree_handle, item_handle, item_rect);
  item_pt.x = item_rect.right;
  item_pt.y = item_rect.top;
  ClientToScreen ( tree_handle, &item_pt);

  TrackPopupMenu (
      menu_handle,
      TPM_LEFTALIGN | TPM_BOTTOMALIGN | TPM_RIGHTBUTTON,
      item_pt.x, item_pt.y, 0,
      window,
      0);
  return ( Result );

}  // ProjectContextMenu

int _Project_MsgProc (int &retval, int window, message, wparam, lparam, str parms)
{
  //MsgLog ( 1, "Prj_Proc", window,  message, wparam, lparam);
  int orgwinid = window_id;

  retval = 0;
  switch ( message )
  {
    case WM_DESTROY :
      int orm = refresh;

      refresh = FALSE;

      g_ProjectDlg   = 0;
      g_PrjDataWindow = 0;

      switch_win_id(orgwinid);
      refresh = orm;
      break;

    case WM_SIZE :
    {
      struct TRect tr;

      GetWindowRect( GetDlgItem(window, ID_PROJECT_PROPS), &tr);
      int bw = tr.right - tr.left;
      int bh = tr.bottom - tr.top;
			int tbw = (3 * bw) + 10;

      int w = (lparam & 0xffff);
      int h = (lparam >> 16 );
      int w2_3 = (w / 3) * 2;
			// Check to make sure buttons will fit
			if ( (w - w2_3) < tbw) {
				w2_3 = w - tbw;
			}
      int bx   = w2_3 + 4;

			GetWindowRect ( GetDlgItem ( window, ID_PROJECT_NAME_LEAD), &tr);
			int nh   = tr.bottom - tr.top;
			int nw   = tr.right - tr.left;
			int by   = nh + 8;

      SetWindowPos( GetDlgItem(window, ID_PROJECT_FILES),
          0, 1, 1, w2_3, h - 2,
          SWP_NOACTIVATE | SWP_NOZORDER);

      ShowWindow  ( GetDlgItem ( window, ID_PROJECT_FILE_OPEN), SW_HIDE);

//      SetWindowPos( GetDlgItem(window, ID_PROJECT_SET),
//          0, bx, 1, 0, 0,
//          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );


      SetWindowPos( GetDlgItem(window, ID_PROJECT_NAME_LEAD),
          0, bx + 1, 4, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );

      SetWindowPos( GetDlgItem(window, ID_PROJECT_NAME),
          0, bx + nw + 2, 4, tbw - nw - 10, nh,
          SWP_NOACTIVATE | SWP_NOZORDER);

      SetWindowPos( GetDlgItem(window, ID_PROJECT_NAME_FRAME),
          0, bx, 2, tbw - 6, nh + 3,
          SWP_NOACTIVATE | SWP_NOZORDER);

      SetWindowPos( GetDlgItem(window, ID_PROJECT_FILE_INSERT),
          0, bx, by, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );
      SetWindowPos( GetDlgItem(window, ID_PROJECT_FILE_DELETE),
          0, bx, by + bh, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );
      SetWindowPos( GetDlgItem(window, ID_PROJECT_FILE_TX),
          0, bx + bw + 2, by, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );
      SetWindowPos( GetDlgItem(window, ID_PROJECT_FILE_RX),
          0, bx + bw + 2, by + bh, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );
      SetWindowPos( GetDlgItem(window, ID_PROJECT_PROPS),
          0, bx + (bw * 2) + 4, by, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );

      SetWindowPos( GetDlgItem(window, ID_PROJECT_FILE_SORT),
          0, bx + (bw * 2) + 4, by + bh, 0, 0,
          SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOSIZE );

			EnableWindow ( GetDlgItem ( window, ID_PROJECT_FILE_TX), !FtpInUse ());
			EnableWindow ( GetDlgItem ( window, ID_PROJECT_FILE_RX), !FtpInUse ());

      break;

    }
    case WM_COMMAND :
      struct WM_Command_Struct WMS;
      ParseWmCommand( &WMS, WParam, LParam );
			switch ( WMS.CtrlId ) {

        case WM_NEWPROJECT :
          int start_line = 1, rec_count = 0;


          int data_id = g_PrjDataWindow;

          DBGetPage (g_CurPrjName, _PRJ_FILESPAGE, start_line, rec_count);
          g_PrjDataWindow = window_id;

          Tree_SetBuf (GetDlgItem(window, ID_PROJECT_FILES), cur_window, start_line - 1);
          Tree_Initialize (GetDlgItem(window, ID_PROJECT_FILES), rec_count);
          SetFocus(GetDlgItem(window, ID_PROJECT_FILES));

          SetWindowText (GetDlgItem (window, ID_PROJECT_NAME), g_CurPrj);
//          SetWindowText (GetDlgItem (window, ID_PROJECT_ROOT), DlgFitFileName (g_RootPath, 35));

          switch_win_id (data_id);
          DBToolsExit (0, 0, g_PrjDataWindow);

          switch_win_id (orgwinid);
          return ( 1);

        case ID_SORT_NAME :
          _Project_SortbyName (window);
          break;

        case ID_SORT_EXT :
          _Project_SortbyExt (window);
          break;

        case ID_SORT_ASCEND :
          _Project_SortbyAscend (window);
          break;


        case 990 :
          _Project_ContextMenu (window, lparam);
          return ( 1);

        case 998 :
					_Project_OpenFilesDlg (window);
					SetFocus ( window_handle);
					return ( 0);

        case ID_PROJECT_FILE_OPEN :
          _Project_OpenFilesDlg (window);
          return ( 0);

        case ID_PROJECT_FILE_INSERT :
          _Project_AddFilesDlg (window);
          return ( 1);

        case ID_PROJECT_FILE_DELETE :
          _Project_DeleteFilesDlg (window);
          return ( 1);

        case ID_PROJECT_FILE_RENAME :
          struct TTVItem tree_item;
          CopyMem ( lparam, &tree_item, sizeof (tree_item));
          retval = _Project_RenameFile ( window, tree_item) ;
          return ( 1);

        case ID_PROJECT_FILE_EDIT :
          Tree_EditItem (
              GetDlgItem ( window, ID_PROJECT_FILES),
              Tree_GetItemSelected ( GetDlgItem ( window, ID_PROJECT_FILES))
          );
          return ( 1);

      }
      break;
  }
  return( DlgMessageProc(retval, window, message, wparam, lparam, parms));
}

void Project_Manager( )
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/26/96 8:15AM

  Function: Project management dialog
  Entry   : none
  Exit    : none

***********************************************************************/
{
  int M        = Parse_Int( "/M=", MParm_Str );
  int Dlg      = Parse_Int( "/DLG=", MParm_Str );
  int TWindow  = Window_Id;
  int TRefresh = Refresh;

  Refresh = false;
  switch ( M ) {

    case 0 :
      if ( !g_RwProjectTab ) {
        g_RwProjectTab = RwAddDlg( "Project", 0,
                         "/CM=1/RESTR=Project^Project_Manager //NS=1" +
                         "/IM=BT_PRJ_101_S/BM=Project_Manager" );
  		}
  		if ( Parse_Int( "/NS=", MParm_Str ) ) {
        Switch_Win_Id( TWindow );
			}
      else if ( g_RwProjectTab ) {
        RwShow( _rws_Activate, g_RwProjectTab );
        PostMessage( g_RwProjectTab, wm_ShowWindow, 1, sw_OtherUnzoom );
			}
      break;

    case 1 :

      int start_line = 1;                   // Create Page if does not exist
      int rec_count  = 0;

      int eFlag = True;
      if (Length (g_CurPrjName) != 0)
      {
        if (DBGetPage (g_CurPrjName, _PRJ_FILESPAGE, start_line, rec_count) == _NoError)
        {
          eFlag = False;
        }
      }
      // do we need to create an empty tree?
      if ( eFlag)
      {
        create_window;
        window_attr     = $8081;

        start_line      = 1;
        rec_count       = 0;

        g_CurPrj      = "";
        g_CurPrjName  = "";
        g_RootPath    = "";
      }
      g_PrjDataWindow = Window_Id;

      g_ProjectDlg = Dlg;


      DlgAddCtrl(dlg, Dlg_TreeList, "/T=" + FLD_FILENAME + "/I=" + FLD_LEVEL,
        0, 0, 0, 0,
        ID_PROJECT_FILES, TVS_EDITLABELS,
        "/INSWCMD=" + str (ID_PROJECT_FILE_INSERT) +
        "/DELWCMD=" + str (ID_PROJECT_FILE_DELETE) +
        "/EDWCMD=" + str (ID_PROJECT_FILE_RENAME) +
        "/HSCROLL=255/WIN=" + str( cur_window) +
        "/SLINE=" + str (start_line) +
        "/RECS=" + str (rec_count) +
        "/NIMG=" + "SYSTEM" +
        "/SIMG=" + "!PrjRootPath"
        );



//      DlgAddCtrl(dlg, DLG_PushButton, '&Set...',
//        0, 0, Dlg_StanBtnWidth, Dlg_Units | 10,
//        ID_PROJECT_SET, 0, "/M=_ProjectSetDlg");

			DlgAddCtrl( dlg, DLG_WhiteFrame, "",
				0, 0, 0, 0,
				ID_PROJECT_NAME_FRAME, 0, "");

			DlgAddCtrl( dlg, DLG_Static, "Project:",
				0, 0, 8, 1,
				ID_PROJECT_NAME_LEAD, 0, "");

			DlgAddCtrl( dlg, DLG_Static, g_CurPrj,
				0, Dlg_PosOffset + 1, 40, 0,
				ID_PROJECT_NAME, 0, "");


      DlgAddCtrl(dlg, Dlg_PushButton, 'Open',
        0, 0, Dlg_StanBtnWidth, DLG_Units | 10,
        ID_PROJECT_FILE_OPEN, DLGF_DefButton | DLGF_Disable, "/M=_Project_OpenFilesDlg");


      DlgAddCtrl(dlg, Dlg_PushButton, '&Add',
        0, 0, Dlg_StanBtnWidth, DLG_Units | 10,
        ID_PROJECT_FILE_INSERT, 0, "/M=_Project_AddFilesDlg");

      DlgAddCtrl(dlg, Dlg_PushButton, '&Remove',
        0, 0, Dlg_StanBtnWidth, DLG_Units | 10,
        ID_PROJECT_FILE_DELETE, 0, "/M=_Project_DeleteFilesDlg");


      DlgAddCtrl(dlg, Dlg_PushButton, '&>Server',
        0, 0, Dlg_StanBtnWidth, DLG_Units | 10,
        ID_PROJECT_FILE_TX, 0, "/M=_Project_RxTxFiles /DR=0");
      DlgAddCtrl(dlg, Dlg_PushButton, '&<Server',
        0, 0, Dlg_StanBtnWidth, DLG_Units | 10,
        ID_PROJECT_FILE_RX, 0, "/M=_Project_RxTxFiles /DR=1");

      DlgAddCtrl(dlg, Dlg_PushButton, '&Options...',
        0, Dlg_PosOffset, DLG_StanBtnWidth, Dlg_Units | 10,
        ID_PROJECT_PROPS, 0, "/M=_ProjectOptionsDlg");

      DlgAddCtrl(dlg, Dlg_PushButton, 'Sor&t',
        0, 0, Dlg_StanBtnWidth, Dlg_Units | 10,
        ID_PROJECT_FILE_SORT, 0, "/M=_Project_SortFiles");


      // Find the current file
      switch_win_id (tWindow);
      mark_pos;
      str fname [260] = file_name;
      _ProjectCompressFileName (fname, g_RootPath);

      switch_win_id (g_PrjDataWindow);
      goto_line(start_line);
      goto_col(1);
      find_text (make_literal_x(FLD_FILENAME + fname), rec_count, _RegExp );
      Tree_SelectItem (GetDlgItem (DlgGetWHandle (dlg), ID_Project_Files), c_line - start_line);


      // Restore ourselves
      switch_win_id (tWindow);
      goto_mark;

      Return_Str = "/HOOK=_Project_MsgProc " + "//TC=" + parse_str("/TC=", mparm_str);
      break;

    case 2 :
      if ( Switch_Win_Id( g_PrjDataWindow ) ) {
        Delete_Window;
        g_PrjDataWindow = 0;
        Switch_Win_Id( TWindow );
      }
      g_ProjectDlg = 0;
      break;

    case 3 :
      g_RWProjectTab  = 0;
      break;

  }
  Refresh = TRefresh;

}  // Project_Manager

void Project_Configure (  )
/***************************************************e*****************
                              Multi-Edit Macro
                               9/24/97 2:47PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  int dlg = parse_int("/DLG=", mparm_str);
  int m   = parse_int("/M=", mparm_str);
  int res = parse_int("/RES=", mparm_str);

  switch ( m ) {
    case 0 :
      call _buildCtrls;
      call _EndDlg;
      DlgKill( dlg );
      return_int = 0;
      break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }

  return();

_BuildCtrls:
  if(!dlg)
    DlgCreate( dlg );

  DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_PRJ_101",
      DLG_Units | 1, DLG_Units | 1, 0, 0,
      -1, 0, "" );

  DlgAddCtrl( dlg, DLG_GroupBox, "Options",
      10, 1, 45, 4,
      -1, 0, "" );

  DlgAddCtrl( dlg, DLG_CheckBox, "&Synchronize Projects to Sessions",
      Dlg_PosOffset + 1,  Dlg_PosOffset + 1, 0, 0,
      1001, 0, "");
  DlgSetInt ( dlg, 1001, g_ProjectSynch );


	return_str = "/H=" + h_PrjConfig;
  if(m == 0)
  {
    DlgAddCtrl( dlg, DLG_PushButton, "OK",
        1, DLG_PosOffset + 2, DLG_StanBtnWidth, 0,
        2001, DLGF_DefButton, "/R=1");
    DlgAddCtrl( dlg, DLG_PushButton, "Cancel",
        DLG_PosOffset + DLG_StanBtnWidth + 2, DLG_PosOffset, DLG_StanBtnWidth,
        0, 2000, 0, "/R=0");
    DlgAddCtrl( dlg, DLG_PushButton, "&Help",
        38, DLG_PosOffset, DLG_StanBtnWidth, 0,
        2002, 0, "/R=2");

    res = DlgExecute( dlg, 1001, "Project Configure", "",
      "/PARENT=" + parse_str("/DLGHANDLE=", mparm_str), 0 );
  }
  ret;

_EndDlg:
  if ( res )
  {
		Set_Global_Int( "Setup_Changed", Global_Int( "Setup_Changed" ) | 0x01 );

    g_ProjectSynch  = DlgGetInt( dlg, 1001 );
  }
  ret;

}  // Project_Configure