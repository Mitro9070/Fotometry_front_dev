macro_file CmdTools;
/******************************************************************************
                             Multi-Edit Macro File
                               02-Mar-98  17:08

  Function: `description`
  Author  : Dan Hughes

  $Header: /MeWin32/Src/CmdTools.s 2     3/11/98 2:23p Dan $

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
#include Win32.sh
#include Messages.sh
#include MewLib32.sh

#include DbTools.sh
#include Dialog.sh
#include MeTools.sh
#include StdDlgs.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

#define _col_Name     7
#define _col_Type     47
#define _col_Key      50
#define _col_Key2     73
#define _col_Cmd      96

void MakeCmdMapReport( str DbFile = Parse_Str( "/F=", MParm_Str ) )
/******************************************************************************
															 Multi-Edit Macro
                               02-Mar-98  17:08

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SRefresh = Refresh;
  int OrgWin   = Window_Id;
  int RmDbFile = false;
	int FirstRec = 0;
	int NumRec;
	int CfgWin;
  int UpdWin;
  int LineNo;
  int SNumRec;
  int SFirstRec;
  int Flags;
  int Jx;
  int Rc;
  int Offset;
  int Dlg;

  str Line[ max_Line_Length];
  str TStr[ 1024 ];
  str Modes[ 1024 ];
  str ModeStr;

  struct TCmdMap CmdMap;

  Refresh  = false;
  RmDbFile = DbGetFile( DbFile );
  if ( RmDbFile ) {
    RmDbFile = Window_Id;
  }
  DbGetPage( DbFile, _db_cmd_CMPage, FirstRec, NumRec );
	if ( NumRec ) {
    // Create Output dialog
    Dlg = OutputDlgCreate( "MakeCmdMapReport", "", "", 80, 2, 0 );

    CfgWin    = Cur_Window;
    SNumRec   = NumRec;
    SFirstRec = FirstRec;
    while ( NumRec-- ) {
			Line = Get_Line_From_Win( FirstRec++, CfgWin );
      if ( Parse_Int( _db_Delimit + _db_cmd_Type + "=", Line ) == _db_ct_Mode ) {
        Jx = Parse_Int( _db_Delimit + _db_cmd_Cmd + "=", Line );
        TStr = Parse_Str( _db_Delimit + _db_cmd_Key, Line );
        Modes += "/" + Str( Jx ) + "=" + Parse_Str( "/KL=", TStr );
      }
    }
    NumRec   = SNumRec;
    FirstRec = SFirstRec;
    Rm( "CreateWindow" );;
    File_Name = Truncate_Extension( DbFile ) + ".txt";
    UpdWin = Cur_Window;
    OrgWin = Window_Id;
    LineNo = 1;

    // Write message to output dialog
    OutputDlgMessage( Dlg, "Writing Cmd List..." );
    call _PutCmdHeader;
		while ( NumRec-- ) {
      Line = Get_Line_From_Win( FirstRec++, CfgWin );
      TStr = "";
      call _PutCmdLine;
		}
    // Generate Menu List
    SFirstRec = 0;
    DbGetPage( DbFile, _db_mnu_MBPage, SFirstRec, SNumRec );
    if ( SNumRec ) {
      while ( SNumRec-- ) {
        Line = Get_Line_From_Win( SFirstRec++, CfgWin );
        TStr = Parse_Str( _db_Delimit + _db_mnu_MenuId + "=", Line );
        // Write message to output dialog
        OutputDlgMessage( Dlg, "Writing " + TStr + " Menu List..." );
        if ( Svl( TStr ) ) {
          FirstRec = 0;
          DbGetPage( DbFile, TStr + _db_mnu_PageExt, FirstRec, NumRec );
          call _PutMnuHeader;
          if ( NumRec ) {
            while ( NumRec-- ) {
              Line = Get_Line_From_Win( FirstRec++, CfgWin );
              call _PutMnuLine;
            }
          }
        }
      }
    }
    // Generate Toolbar List
    SFirstRec = 0;
    DbGetPage( DbFile, _db_tbx_TBPage, SFirstRec, SNumRec );
    if ( SNumRec ) {
      while ( SNumRec-- ) {
        Line = Get_Line_From_Win( SFirstRec++, CfgWin );
        TStr = Parse_Str( _db_Delimit + _db_tbx_BoxId + "=", Line );
        if ( Svl( TStr ) ) {
          // Write message to output dialog
          OutputDlgMessage( Dlg, "Writing " + TStr + " Toolbar List..." );
          FirstRec = 0;
          DbGetPage( DbFile, TStr + _db_tbx_PageExt, FirstRec, NumRec );
          call _PutTbxHeader;
          if ( NumRec ) {
            while ( NumRec-- ) {
              Line = Get_Line_From_Win( FirstRec++, CfgWin );
              call _PutTbxLine;
            }
          }
        }
      }
    }
    Switch_Win_Id( OrgWin );
    Rm( "ExtSetup" );
    // Kill output message dialog
    OutputDlgKill( Dlg );
	}
  if ( RmDbFile ) {
    // Remove loaded db file
    if ( Switch_Win_Id( RmDbFile ) ) {
      Delete_Window;
    }
  }
  Switch_Win_Id( OrgWin );
  Rm( "Select_Window" );
  Refresh = SRefresh;
  return ( );

//  **** Internal Routines ****


_PutCmdHeader:
  TStr = "\"" + DbFile + "\" Command Map List";
  Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
  ++LineNo;

  Offset = 0;
  TStr = "";

_PutCmdSections:
  TStr += "WCmd";
  Pad_Str( TStr, Offset + _col_Name, " " );
  TStr += "Name";
  Pad_Str( TStr, Offset + _col_Type, " " );
  TStr += "T";
  Pad_Str( TStr, Offset + _col_Key, " " );
  TStr += "Key1";
  Pad_Str( TStr, Offset + _col_Key2, " " );
  TStr += "Key2";
  Pad_Str( TStr, Offset + _col_Cmd, " " );
  TStr += "Cmd";
  Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
  ret;


_PutCmdLine:
  if ( XPos( _db_cmd_Section, Line, 1 ) ) {
    ++LineNo;
    TStr = ";--- " + Parse_Str( _db_Delimit + _db_Cmd_Section + "=", Line );
    // Write message to output dialog
    OutputDlgMessage( Dlg, "Writing Section " + TStr + "..." );
    Put_Line_To_Win( TStr + " ---", LineNo++, UpdWin, false );
    ++LineNo;
  }
  else {

_PutCmdInfo:
    DbRec2CmdMap( CmdMap, Line );
    if ( CmdMap.Mode ) {
      ModeStr = Parse_Str( "/" + Str( CmdMap.Mode ) + "=", Modes ) + " ";
    }
    else {
      ModeStr = "";
    }
    Line = TStr + Str( CmdMap.WCmd );
    Pad_Str( Line, Offset + _col_Name, " " );
    Line += CmdMap.Name;
    // Write message to output dialog
    OutputDlgMessage( Dlg, "Writing Cmd \"" + CmdMap.Name + "\"..." );
    Pad_Str( Line, Offset + _col_Type, " " );
    Line += Str( CmdMap.Type );
    TStr = Parse_Str( "/KL=", CmdMap.KeyStr );
    if ( Svl( TStr ) ) {
      Pad_Str( Line, Offset + _col_Key, " " );
      Line += ModeStr + TStr;
    }
    TStr = Parse_Str( "/KL=", CmdMap.Key2Str );
    if ( Svl( TStr ) ) {
      Pad_Str( Line, Offset + _col_Key2, " " );
      Line += ModeStr + TStr;
    }
    Pad_Str( Line, Offset + _col_Cmd, " " );
    Line += CmdMap.Cmd;
    Put_Line_To_Win( Line, LineNo++, UpdWin, false );
  }
  ret;


_PutMnuHeader:
  Put_Line_To_Win( "\x0C", LineNo++, UpdWin, false );
  Put_Line_To_Win( "\"" + TStr + "\" Menu List", LineNo++, UpdWin, false );
  ++LineNo;

  Offset = 40;
  TStr = "Menu";
  Pad_Str( TStr, Offset, " " );

  call _PutCmdSections;
  ++LineNo;
  ret;


_PutMnuLine:
  TStr = Parse_Str( _db_Delimit + _db_mnu_Menu + "=", Line );

  Jx   = Parse_Int( _db_mnu_Level, TStr );
  Rc   = Parse_Int( _db_mnu_Sep, TStr );
  TStr = Parse_Str( _db_mnu_Text, TStr );
  if ( Rc ) {
    TStr = Copy( "        ", 1, ( Jx - 1 ) * 2 ) + "-";
    Pad_Str( TStr, Offset - 2, "-" );
    TStr += "  ";
  }
  else {
    TStr = Copy( "        ", 1, ( Jx - 1 ) * 2 ) + TStr;
    Pad_Str( TStr, Offset, " " );
  }
  Jx = Parse_Int( _db_Delimit + _db_mnu_WCmd + "=", Line );
  if ( Jx == 0 ) {
    Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
  }
  else {
    Line  = Str( Jx );
    Jx    = 0;
    Flags = _sf_ErrorNoRec | _dbf_NoDelWin | _dbf_NoSwitchWin;
    Rc = DbGetRecord( DbFile, _db_cmd_CMPage, _db_cmd_WCmd, Line, Jx, Flags, "" );
    if ( Rc == _NoError ) {
      call _PutCmdInfo;
    }
  }
  ret;


_PutTbxHeader:
  Put_Line_To_Win( "\x0C", LineNo++, UpdWin, false );
  Put_Line_To_Win( "\"" + TStr + "\" Toolbar List", LineNo++, UpdWin, false );
  ++LineNo;

  Offset = 0;
  TStr = "";
  call _PutCmdSections;
  ++LineNo;
  ret;


_PutTbxLine:
  Line  = Parse_Str( _db_Delimit + _db_tbb_WCmd + "=", Line );
  Jx    = 0;
  Flags = _sf_ErrorNoRec | _dbf_NoDelWin | _dbf_NoSwitchWin;
  Rc = DbGetRecord( DbFile, _db_cmd_CMPage, _db_cmd_WCmd, Line, Jx, Flags, "" );
  if ( Rc == _NoError ) {
    TStr = "";
    call _PutCmdInfo;
  }
  ret;

}  // MakeCmdMapReport

void MakeUpdateScript( str DbFile = Parse_Str( "/F=", MParm_Str ) )
/******************************************************************************
															 Multi-Edit Macro
                               02-Mar-98  17:20

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SRefresh = Refresh;
  int OrgWin   = Window_Id;
	int FirstRec = 0;
	int NumRec;
	int CfgWin;
  int UpdWin = 0;
  int LineNo;
	int Jx;

  str Line[ max_Line_Length];
  str TStr[ 1024 ];
  str Fields = "Set Fields I " + _db_Delimit + _db_cmd_Key + "= " +
               _db_Delimit + _db_cmd_Key2 + "= " +
               _db_Delimit + _db_cmd_Mode + "= " +
               _db_Delimit + _db_cmd_ModeRst + "=";

  struct TCmdMap CmdMap;
  struct TCmdMap NewMap;

  Refresh = false;
  DbGetPage( DbFile, _db_cmd_CMPage, FirstRec, NumRec );
	if ( NumRec ) {
		CfgWin = Cur_Window;
    Rm( "CreateWindow" );;
    File_Name = Truncate_Extension( DbFile ) + ".upd";
    UpdWin = Cur_Window;
    LineNo = 1;

    call _PutHeader;

    TStr = "; Add key assignments only";
    Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
    Put_Line_To_Win( Fields, LineNo++, UpdWin, false );
    ++LineNo;

    while ( NumRec-- ) {
			Line = Get_Line_From_Win( FirstRec++, CfgWin );
      if ( XPos( _db_cmd_Section, Line, 1 ) ) {
        ++LineNo;
        TStr = ";--- " + Parse_Str( _db_Delimit + _db_Cmd_Section + "=", Line );
        Put_Line_To_Win( TStr + " ---", LineNo++, UpdWin, false );
        ++LineNo;
      }
      else {
        DbRec2CmdMap( CmdMap, Line );
        TStr = "; " + CmdMap.Name + " -> " + Str( CmdMap.WCmd );
        if ( CmdMap.WCmd < 10001 ) {
          Put_Line_To_Win( TStr, LineNo++, UpdWin, false );

          if ( ( CmdMap.KeyStr != "" ) || ( CmdMap.Key2Str != "" ) ) {
            TStr = "Set Replace Cmd " + _db_Delimit + _db_cmd_WCmd + "=" +
                    Str( CmdMap.WCmd );
            Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
            DbRec2CmdMap( NewMap, "" );
            NewMap.Name    = CmdMap.Name;
            NewMap.KeyStr  = CmdMap.KeyStr;
            NewMap.Key2Str = CmdMap.Key2Str;
            NewMap.Mode    = CmdMap.Mode;
            NewMap.Flags   = CmdMap.Flags & _db_cf_ModeRst;
            NewMap.WCmd    = CmdMap.WCmd;

            TStr = "Cmd " + DbCmdMap2Rec( NewMap );
            Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
            ++LineNo;
          }
        }
        else {
          Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
          TStr = "Set Fields";
          Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
          Put_Line_To_Win( "Cmd " + Line, LineNo++, UpdWin, false );
          Put_Line_To_Win( Fields, LineNo++, UpdWin, false );
          ++LineNo;
        }
      }
		}
    Rm( "ExtSetup" );
	}
  else {
    Switch_Win_Id( OrgWin );
  }
  Refresh = SRefresh;
  return ( );

// **** Internal Routines ****

_PutHeader:
  Put_Line_To_Win( ";", LineNo++, UpdWin, false );
  Put_Line_To_Win( "; \x24Header: $", LineNo++, UpdWin, false );
  Put_Line_To_Win( ";", LineNo++, UpdWin, false );
  TStr = "; Update the BaseCmd.db file to become the " +
         Truncate_Extension( DbFile ) + ".db command map file";
  Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
  Put_Line_To_Win( ";", LineNo++, UpdWin, false );
  Put_Line_To_Win( "; Turn on Logging", LineNo++, UpdWin, false );
  Put_Line_To_Win( ";", LineNo++, UpdWin, false );
  Put_Line_To_Win( "Set Log On", LineNo++, UpdWin, false );
  Put_Line_To_Win( ";", LineNo++, UpdWin, false );
  Put_Line_To_Win( "; Open the command map file", LineNo++, UpdWin, false );
  Put_Line_To_Win( ";", LineNo++, UpdWin, false );
  TStr = "Set File " + Truncate_Path( Truncate_Extension( DbFile ) );
  Put_Line_To_Win( TStr, LineNo++, UpdWin, false );
  Put_Line_To_Win( "IfRc != 0", LineNo++, UpdWin, false );
  Put_Line_To_Win( "  Quit", LineNo++, UpdWin, false );
  Put_Line_To_Win( "Endif", LineNo++, UpdWin, false );
  Put_Line_To_Win( ";", LineNo++, UpdWin, false );
  Put_Line_To_Win( ";-------------------------------------", LineNo++, UpdWin,
      false );
  Put_Line_To_Win( "; Changes to the command map", LineNo++, UpdWin, false );
  Put_Line_To_Win( ";-------------------------------------", LineNo++, UpdWin,
      false );
  ++LineNo;
  ret;

}  // MakeUpdateScript

str GetKeyStr( int RetMode = Parse_Int( "/M=", MParm_Str ) )
/******************************************************************************
                               Multi-Edit Macro
                               03-Mar-98  14:29

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	struct TMsg Msg;

	// Clear out return in queue
	while ( PeekMessage( &Msg, 0, wm_Mew_DlgReturn, wm_Mew_DlgReturn, pm_Remove ) );

  Return_Str = Set_KeyCode( Return_Str, Frame_Handle, "Get Key Assignment",
			sk_NoCurrentAssign | sk_NoDelete );

  switch ( RetMode ) {
    case 0 :
      Make_Message( Return_Str );
      break;

    case 1 :

      int SRefresh = Refresh;

      Refresh = false;
      Push_Undo;
      if ( CursorInBlock( true ) ) {
        // Remove block
        Delete_Block;
      }
      Text( Return_Str );
      Pop_Undo;
      Refresh = SRefresh;
      break;
  }
  return ( Return_Str );

}  // GetKeyStr
