macro_file KeyTest;

#ifdef _Mew32_
  #include Win32.sh
  #include Messages.sh
  #include MewLib32.sh
#else
  #include Windows.sh
  #include MewLib.sh
#endif

#include Dialog.sh
#include DbTools.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif

void Find_Assign( ) trans2
/******************************************************************************
                               Multi-Edit Macro
                               06-Mar-98  16:34

  Function: Show the macro assigned to specified key.
  Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str TStr;
	str Name;
	str Cmdline;
	str MsgStr = "No Key Assignment";

	int TKey;
	int	K1;
	int	K2;
	int WCmd;
	int Flags;
  int ModeFlag;

	struct TMsg Msg;

	// Clear out return in queue
	while ( PeekMessage( &Msg, 0, wm_Mew_DlgReturn, wm_Mew_DlgReturn, pm_Remove ) );

//  do {
    ModeFlag = false;
    TStr = Set_KeyCode( TStr, Frame_Handle, "Check Key Assignment",
        sk_NoCurrentAssign | sk_NoDelete );
    if ( Svl( TStr )  != 0 ) {
      K1    = Parse_Int( "/K1=", TStr );
      K2    = Parse_Int( "/K2=", TStr );
      TKey  = K1 | ( K2 << 8 );

      Inq_Key( K1, K2, 0, Name );         // Check for recorded macros etc.

      if ( Svl( Name ) == 0 ) {
        WCmd = WCmd_Key( Cur_Window, TKey );  // Check window list
        if ( WCmd ) {
          Beep;
          if ( WCmd_Find( Cur_Window, WCmd, Flags, K1, K2, Cmdline, TStr ) ) {
            MsgStr = Cmdline;
          }
        }
        else {
          WCmd = WCmd_Key( 0, TKey );     // Check main cmd list
          if ( WCmd ) {
            if ( WCmd_Find( 0, WCmd, Flags, K1, K2, Cmdline, TStr ) ) {
              switch ( Parse_Int( "\x7F" + "TYPE=", TStr ) ) {

                case _db_ct_Macro :
                  MsgStr = "Macro: " + CmdLine;
                  break;

                case _db_ct_Program :
                  MsgStr = "Program: " + CmdLine;
                  break;

                case _db_ct_Command :
                  MsgStr = "Commandd: " + Hex_Str( Ascii( Cmdline ) );
                  break;

                case _db_ct_Mode :
                  MsgStr = "Mode: " + Parse_Str( "\x7F" + "NAME=", TStr );
                  ModeFlag = true;
                  break;

                default:
                  MsgStr = CmdLine;
              }
            }
          }
        }
      }
      else {
        MsgStr = Name;
      }
      Make_Message( MsgStr );
    }
//  } while ( ModeFlag );

}  // Find_Assign
