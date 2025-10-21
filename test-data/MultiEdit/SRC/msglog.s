macro_file MsgLog;
/***************************************************************************

  Routines for logging of debug messages.

  $Header: /MeWin32/Src/msglog.s 2     2/18/98 4:18p Dan $

***************************************************************************/

#include Win32.sh
#include Messages.sh
#include SPrintF.sh
#include MsgLog.sh

void DebugSendEx(
  str Msg   = Parse_Str( "/M=", MParm_Str ),
  int MType = Parse_Int( "/T=", MParm_Str )
  )
/******************************************************************************
                               Multi-Edit Macro
                               17-Feb-98  22:29

  Function: Send debugging messages to the GExperts Debug Window application.
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int DebugWin;

  str TStr;

  struct TCopyDataStruct  Cds;

  DebugWin = FindWindowN( "TfmDebug", 0 );
  if ( DebugWin ) {
    TStr       = "\x1" + Char( MType + 1 ) + Msg;
    Cds.cbData = Svl( TStr );
    Cds.lpData = &TStr + 4;
    SendMessage( DebugWin, wm_CopyData, 0, &Cds );
  }
}  // DebugSendEx

void DebugLog(
  int LogNum,     // The log buffer #.  Log buffers are named
                  // "~MSGLOG-#" where # is the specifiec lognum

  str Id[ 32 ],   // This str is usually used to identify the
                  //   calling routine

                  // The following parameters are the standard
                  //   Windows message parameters

  str Msg,        // The specified message.  Fully supports
                  //   sprintf formatting

  ...             // Additional parms
  )
/******************************************************************************
                               Multi-Edit Macro
                               18-Feb-98  11:44

  Function: Logs debugging messages to a specified log buffer.
  Entry   : `entry`
  Exit    : `exit`
  Author  : Todd Johnson

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( tmj )***/
{
  int Tr = Refresh;
  int Tw = Cur_Window;

  str MStr;

  SPrintF( MStr, Msg, Optional_Params );
  MStr = Id + ": " + MStr;

  if ( LogNum > 0 ) {
    Refresh = false;
    if ( !Switch_Win_Id( Global_Int( "~MSGLOG-" + Str( LogNum ) ) ) ) {
      Rm( "CreateWindow" );
      Set_Global_Int( "~MSGLOG-" + Str( LogNum ), Window_Id );
      File_Name = "MSG-" + Str( LogNum ) + ".LOG";
    }
    Refresh = true;
    Eof;
    if ( C_Col > 1 ) {
      Down;
    }
    Put_Line( MStr );
    Refresh = false;
    Switch_Window( Tw );
    Refresh = Tr;
  }
  else {
    DebugSendEx( MStr, mtInformation );
  }
} // DebugLog

void MsgLog(
  int LogNum,    // The log buffer #.  Log buffers are named
                 // "~MSGLOG-#" where # is the specifiec lognum

  str Id[ 32 ],  // This str is usually used to identify the
                 //   calling routine

                 // The following parameters are the standard
                 //   Windows message parameters

  int Window,    // The Windows' HWND
  int Message,   // The message
  int WParam,    // The wparam
  int LParam     // The lparam
  )
/******************************************************************************
                               Multi-Edit Macro
                               18-Feb-98  11:42

  Function: Logs window messages to a specified log buffer.
  Entry   : `entry`
  Exit    : `exit`
  Author  : Todd Johnson

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( tmj )***/
{
  str MStr;

  switch ( Message ) {
    case 0x0000 : MStr = "wm_Null"; break;
    case 0x0001 : MStr = "wm_Create"; break;
    case 0x0002 : MStr = "wm_Destroy"; break;
    case 0x0003 : MStr = "wm_Move"; break;
    case 0x0005 : MStr = "wm_Size"; break;
    case 0x0006 : MStr = "wm_Activate"; break;
    case 0x0007 : MStr = "wm_SetFocus"; break;
    case 0x0008 : MStr = "wm_KillFocus"; break;
    case 0x000A : MStr = "wm_Enable"; break;
    case 0x000B : MStr = "wm_SetRedraw"; break;
    case 0x000C : MStr = "wm_SetText"; break;
    case 0x000D : MStr = "wm_GetText"; break;
    case 0x000E : MStr = "wm_GetTextLength"; break;
    case 0x000F : MStr = "wm_Paint"; break;
    case 0x0010 : MStr = "wm_Close"; break;
    case 0x0011 : MStr = "wm_QueryEndSession"; break;
    case 0x0012 : MStr = "wm_Quit"; break;
    case 0x0013 : MStr = "wm_QueryOpen"; break;
    case 0x0014 : MStr = "wm_EraseBkGnd"; break;
    case 0x0015 : MStr = "wm_SysColorChange"; break;
    case 0x0016 : MStr = "wm_EndSession"; break;
    case 0x0018 : MStr = "wm_ShowWindow"; break;
    case 0x0019 : MStr = "wm_CtlColor"; break;
    case 0x001A : MStr = "wm_WinIniChange"; break;
    case 0x001B : MStr = "wm_DevModeChange"; break;
    case 0x001C : MStr = "wm_ActivateApp"; break;
    case 0x001D : MStr = "wm_FontChange"; break;
    case 0x001E : MStr = "wm_TimeChange"; break;
    case 0x001F : MStr = "wm_CancelMode"; break;
    case 0x0020 : MStr = "wm_SetCursor"; break;
    case 0x0021 : MStr = "wm_MouseActivate"; break;
    case 0x0022 : MStr = "wm_ChildActivate"; break;
    case 0x0023 : MStr = "wm_QueueSync"; break;
    case 0x0024 : MStr = "wm_GetMinMaxInfo"; break;
    case 0x0026 : MStr = "wm_PaintIcon"; break;
    case 0x0027 : MStr = "wm_IconEraseBkGnd"; break;
    case 0x0028 : MStr = "wm_NextDlgCtl"; break;
    case 0x002A : MStr = "wm_SpoolerStatus"; break;
    case 0x002B : MStr = "wm_DrawItem"; break;
    case 0x002C : MStr = "wm_MeasureItem"; break;
    case 0x002D : MStr = "wm_DeleteItem"; break;
    case 0x002E : MStr = "wm_VKeyToItem"; break;
    case 0x002F : MStr = "wm_CharToItem"; break;
    case 0x0030 : MStr = "wm_SetFont"; break;
    case 0x0031 : MStr = "wm_GetFont"; break;
    case 0x0037 : MStr = "wm_QueryDragIcon"; break;
    case 0x0039 : MStr = "wm_CompareItem"; break;
    case 0x0041 : MStr = "wm_Compacting"; break;

    case 0x0081 : MStr = "wm_NCCreate"; break;
    case 0x0082 : MStr = "wm_NCDestroy"; break;
    case 0x0083 : MStr = "wm_NCCalcSize"; break;
    case 0x0084 : MStr = "wm_NCHitTest"; break;
    case 0x0085 : MStr = "wm_NCPaint"; break;
    case 0x0086 : MStr = "wm_NCActivate"; break;
    case 0x0087 : MStr = "wm_GetDlgCode"; break;
    case 0x00A0 : MStr = "wm_NCMouseMove"; break;
    case 0x00A1 : MStr = "wm_NCLButtonDown"; break;
    case 0x00A2 : MStr = "wm_NCLButtonUp"; break;
    case 0x00A3 : MStr = "wm_NCLButtonDblClk"; break;
    case 0x00A4 : MStr = "wm_NCRButtonDown"; break;
    case 0x00A5 : MStr = "wm_NCRButtonUp"; break;
    case 0x00A6 : MStr = "wm_NCRButtonDblClk"; break;
    case 0x00A7 : MStr = "wm_NCMButtonDown"; break;
    case 0x00A8 : MStr = "wm_NCMButtonUp"; break;
    case 0x00A9 : MStr = "wm_NCMButtonDblClk"; break;

    case 0x0100 : MStr = "wm_KeyFirst"; break;
    case 0x0100 : MStr = "wm_KeyDown"; break;
    case 0x0101 : MStr = "wm_KeyUp"; break;
    case 0x0102 : MStr = "wm_Char"; break;
    case 0x0103 : MStr = "wm_DeadChar"; break;
    case 0x0104 : MStr = "wm_SysKeyDown"; break;
    case 0x0105 : MStr = "wm_SysKeyUp"; break;
    case 0x0106 : MStr = "wm_SysChar"; break;
    case 0x0107 : MStr = "wm_SysDeadChar"; break;
    case 0x0108 : MStr = "wm_KeyLast"; break;

    case 0x0110 : MStr = "wm_InitDialog"; break;
    case 0x0111 : MStr = "wm_Command"; break;
    case 0x0112 : MStr = "wm_SysCommand"; break;
    case 0x0113 : MStr = "wm_Timer"; break;
    case 0x0114 : MStr = "wm_HScroll"; break;
    case 0x0115 : MStr = "wm_VScroll"; break;
    case 0x0116 : MStr = "wm_InitMenu"; break;
    case 0x0117 : MStr = "wm_InitMenuPopup"; break;
    case 0x011F : MStr = "wm_MenuSelect"; break;
    case 0x0120 : MStr = "wm_MenuChar"; break;
    case 0x0121 : MStr = "wm_EnterIdle"; break;


    case 0x0200 : MStr = "wm_MouseFirst"; break;
    case 0x0200 : MStr = "wm_MouseMove"; break;
    case 0x0201 : MStr = "wm_LButtonDown"; break;
    case 0x0202 : MStr = "wm_LButtonUp"; break;
    case 0x0203 : MStr = "wm_LButtonDblClk"; break;
    case 0x0204 : MStr = "wm_RButtonDown"; break;
    case 0x0205 : MStr = "wm_RButtonUp"; break;
    case 0x0206 : MStr = "wm_RButtonDblClk"; break;
    case 0x0207 : MStr = "wm_MButtonDown"; break;
    case 0x0208 : MStr = "wm_MButtonUp"; break;
    case 0x0209 : MStr = "wm_MButtonDblClk"; break;
    case 0x0209 : MStr = "wm_MouseLast"; break;

    case 0x0210 : MStr = "wm_ParentNotify"; break;
    case 0x0220 : MStr = "wm_MDICreate"; break;
    case 0x0221 : MStr = "wm_MDIDestroy"; break;
    case 0x0222 : MStr = "wm_MDIActivate"; break;
    case 0x0223 : MStr = "wm_MDIRestore"; break;
    case 0x0224 : MStr = "wm_MDINext"; break;
    case 0x0225 : MStr = "wm_MDIMaximize"; break;
    case 0x0226 : MStr = "wm_MDITile"; break;
    case 0x0227 : MStr = "wm_MDICascade"; break;
    case 0x0228 : MStr = "wm_MDIIconArrange"; break;
    case 0x0229 : MStr = "wm_MDIGetActive"; break;
    case 0x0230 : MStr = "wm_MDISetMenu"; break;

    case 0x0300 : MStr = "wm_Cut"; break;
    case 0x0301 : MStr = "wm_Copy"; break;
    case 0x0302 : MStr = "wm_Paste"; break;
    case 0x0303 : MStr = "wm_Clear"; break;
    case 0x0304 : MStr = "wm_Undo"; break;
    case 0x0305 : MStr = "wm_RenderFormat"; break;
    case 0x0306 : MStr = "wm_RenderAllFormats"; break;
    case 0x0307 : MStr = "wm_DestroyClipboard"; break;
    case 0x0308 : MStr = "wm_DrawClipboard"; break;
    case 0x0309 : MStr = "wm_PaintClipboard"; break;
    case 0x030A : MStr = "wm_VScrollClipboard"; break;
    case 0x030B : MStr = "wm_SizeClipboard"; break;
    case 0x030C : MStr = "wm_AskCBFormatName"; break;
    case 0x030D : MStr = "wm_ChangeCBChain"; break;
    case 0x030E : MStr = "wm_HScrollClipboard"; break;
    case 0x030F : MStr = "wm_QueryNewPalette"; break;
    case 0x0310 : MStr = "wm_PaletteIsChanging"; break;
    case 0x0311 : MStr = "wm_PaletteChanged"; break;
    case 0x0048 : MStr = "wm_Power"; break;
    case 0x0017 : MStr = "wm_SystemError"; break;
    case 0x0044 : MStr = "wm_CommNotify"; break;

    case 0x0046 : MStr = "wm_WindowPosChanging"; break;
    case 0x0047 : MStr = "wm_WindowPosChanged"; break;
    case 0x0233 : MStr = "wm_DropFiles"; break;

    case 0x0380 : MStr = "wm_PenWinFirst"; break;
    case 0x038F : MStr = "wm_PenWinLast"; break;

    case 0x0390 : MStr = "wm_Coalesce_First"; break;
    case 0x039F : MStr = "wm_Coalesce_Last"; break;

    default:
      if ( Message >= 0x400 ) {
        MStr = "wm_User + 0x" + Hex_Str( Message - 0x400 );
      }
      else {
        MStr = "unknown 0x" + Hex_Str( Message );
      }
  }
  Pad_Str( MStr, 22, " " );

  str Wp[ 10 ] = Hex_Str( WParam );
  str Lp[ 10 ] = Hex_Str( LParam );

  Wp = Copy( "00000000", 1, 8 - Svl( Wp ) ) + Wp;
  Lp = Copy( "00000000", 1, 8 - Svl( Lp ) ) + Lp;

  DebugLog( LogNum, Id, Caps( MStr ) + "WP: 0x" + Wp + "  LP: 0x" + Lp );

} // MsgLog

void MsgLogMsg( int LogId, str Id[ 32 ], struct TMsg Msg )
/******************************************************************************
															 Multi-Edit Macro
															 15-Jul-97  16:43

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  MsgLog( LogId, Id, Msg.HWnd, Msg.Message, Msg.WParam, Msg.LParam );

}  // MsgLogMsg

void DebugClear( )
/******************************************************************************
                               Multi-Edit Macro
                               17-Feb-98  23:16

  Function: Clear all Debug Window messages.
  Entry   : `entry`
  Exit    : `exit`
  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int DebugWin;

  str TStr;

  struct TCopyDataStruct  Cds;

  DebugWin = FindWindowN( "TfmDebug", 0 );
  if ( DebugWin ) {
    TStr       = "\x3" + " Clear";
    Cds.cbData = Svl( TStr );
    Cds.lpData = &TStr + 4;
    SendMessage( DebugWin, wm_CopyData, 0, &Cds );
  }
}  // DebugClear
