macro_file Hex;

#ifdef _Mew32_
	#include Win32.sh
	#include Messages.sh
	#include MewLib32.sh
#else
	#include Windows.sh
	#include MewLib.sh
#endif

#include MeTools.sh
#include Mew.sh
#include Hex.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif


void HexSetEvent( int Set, int Wid2, int WinZoomed )
/******************************************************************************
															 Multi-Edit Macro
															 15-Nov-95  15:23

	Function: Set and clear the event macro for hex mode
	Entry   : int Set					- True to set event, False to clear event macro
						int Wid2				- The window id of the other hex window
						int WinZoomed		- True to specify window is maximized

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	str GStr 	= _hexEventSav + Str( Window_Id );
	str GMStr = _hexEventMod + Str( Window_Id );

	if ( Set ) {
		// Save current event macro and mode
		Set_Global_Str( GStr, Event_Macro );
		Set_Global_Int( GMStr, Event_Mode );

		SetCursorLock( Cur_Window, Wid2 );
		Window_Attr |= _wa_AlwaysCursor;

		// Set new event macro and mode
		Event_Macro = _hexEventMac + " /W1=" + Str( Window_Id ) +
				"/W2=" + Str( Wid2 ) + "/WZ=" + Str( WinZoomed );
		Event_Mode = event_Mode_Enhanced | event_Delete_Win;
	}
	else {
		// Restore previous Event_Macro and Event_Mode
		Event_Macro = Global_Str( GStr );
		Event_Mode = Global_Int( GStr );
		Set_Global_Str( GStr, "" );
		Set_Global_Int( GMStr, 0 );

		Window_Attr &= 0xFFFF ^ ( _wa_AlwaysCursor | _wa_HexMode );
	}
}  // HexSetEvent

int _HexEvent( int Event ) {
/******************************************************************************
															 Multi-Edit Macro
															 15-Nov-95  15:52

	Function: Hex mode event to unsplit the windows upon window delete
	Entry   : int Event   - Event message
	Exit    : int					- True

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/

	int Wid1 	   	 = Parse_Int( "/W1=", MParm_Str );
	int Wid2 	 	   = Parse_Int( "/W2=", MParm_Str );
	int WinZoomed  = Parse_Int( "/WZ=", MParm_Str );
	int OrgWin 		 = Window_Id;
	int SavRefresh = Refresh;

	switch ( Event & 0xFFFF ) {
		case event_Delete_Win :
			Refresh = false;
			if ( OrgWin == Wid1 ) {
				if ( Switch_Win_Id( Wid2 ) ) {
					Rm( "UnSplitWin /ID=" + Str( Wid1 ) );
					if ( WinZoomed ) {
						SendMessage( Client_Handle, wm_MdiMaximize, Window_Handle, 0 );
					}
				}
			}
			HexSetEvent( false, 0, 0 );
			Refresh = SavRefresh;
			break;
	}
	return ( true );

}  // _HexEvent

int HexEnabled( )
/******************************************************************************
															 Multi-Edit Macro
																01/03/96 14:14

	Function: Return TRUE when hex mode is enabled for the current window.
	Exit    : int
 							True 		- Hex mode enabled
							False		- Hex mode not enabled

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	return ( Copy( Event_Macro, 1, Length( _hexEventMac ) ) == _hexEventMac );

}  // HexEnabled

void Hex( )
/******************************************************************************
															 Multi-Edit Macro
															 15-Nov-95  16:37

	Function: Toggles hex mode for the current window.

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	int SavRefresh = Refresh;
  int OrgWin;
	int OrgWinAttr = Window_Attr;
	int Width;
	int WinZoomed;
	int WinId2;
  int Lock;
//  int WinRedrawOff = g_WinRedrawOff;

  Refresh = false;
	// Turn windows redraw off
//  SetWinRedraw( false );
  Lock = LockWindowUpdate( Frame_Handle );

	if ( HexEnabled( ) ) {
		Delete_Window;
//    if ( BriefMode ) {
//      Rm( "BRIEF^BrDelSpecialWin" );
//    }
	}
	else {
//    if ( BriefMode ) {
//      Rm( "BRIEF^BrMakeSpecialWin" );
//    }
		OrgWin = Window_Id;
		Width = ( Win_X2 - Win_X1 ) / 4;
		WinZoomed = IsZoomed( Window_Handle );

		Rm( "SplitWin /WL=0/DIR=Left/LN#=" + str( Width * 3 ) );
		WinId2 = Window_Id;
		Window_Attr |= _wa_HexMode;
		if ( OrgWinAttr & ( _wa_LineNumbers | _wa_HexLineNumbers ) ) {
			Window_Attr |= ( OrgWinAttr & ( _wa_LineNumbers | _wa_HexLineNumbers ) );
		}
		HexSetEvent( True, OrgWin, WinZoomed );

		Switch_Win_Id( OrgWin );
		HexSetEvent( True, WinId2, WinZoomed );

		Switch_Win_Id( WinId2 );
	}
	Rm( "WINDOW^SetWindowNames" );
	Redraw;
	New_Screen;
	// Restore windows redraw
//  SetWinRedraw( !WinRedrawOff );
  if ( Lock ) {
    LockWindowUpdate( 0 );
  }
  Refresh = SavRefresh;

}  // Hex
