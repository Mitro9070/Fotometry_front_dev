// $Header: /MeWin32/Src/TMPADDON.S 1     7/23/97 2:43p Dan $

macro_file TmpAddon;

#include TEMPLATE.SH
//#include REGEXP.SH

#ifdef _Debug_
  #include MSGLOG.SH
#endif

#define _tei_RegExp         0x0001
#define _tei_ExpandNoFnd    0x0002
#define _tei_CaseSensitive  0x0004
#define _tei_Forward        0x0008


void TmpOutdent( str String = MParm_Str )
/******************************************************************************
                               Multi-Edit Macro
                               10-Feb-96  12:44

  Function: Outdent one tab stop and write the passed String.
  Entry   : str String    - The string to write.
	Author  : Dan Hughes

               Copyright (C) 1996 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  Tab_Left;
  TmpPutText( String );

}  // TmpOutdent

void TmpExpandIf(
      str Set     = Parse_Str( "/S=", MParm_Str ),
      str Name    = Parse_Str( "/N=", MParm_Str ),
      str FndText = Parse_Str( "/T=", MParm_Str ),
      int Flags   = Parse_Int( "/F=", MParm_Str )
			)
/******************************************************************************
                               Multi-Edit Macro
                               10-Feb-96  13:00

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
	Author  : Dan Hughes

               Copyright (C) 1996 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  int ExpandNoFnd = ( Flags & _tei_ExpandNoFnd ) != 0;
  int FndFlags    = Flags & ( _tei_RegExp | _tei_CaseSensitive );
  int SavRefresh  = Refresh;
  int Result;

  if ( ( Flags & _tei_Forward ) == 0 ) {
    FndFlags |= _Backward;
  }
//  if ( Flags & _tei_RegExp ) {
//    // Expand using UNIX style regular expressions
//    FndText = ReTranslate( FndText, 1 );
//  }
  Refresh = False;
  Mark_Pos;
  Result = Find_Text( FndText, 1, FndFlags );
  Goto_Mark;
  if ( ExpandNoFnd == ( Result == 0 ) ) {
    TmpExpand( Set, Name );
  }
  Refresh = SavRefresh;

}  // TmpExpandIf

void TmpGotoCol(
			int Col 	 = Parse_Int( "/C=", MParm_Str ),
			str String = Parse_Str( "/S=", MParm_Str ),
			int SetInd = Parse_Int( "/I=", MParm_Str )
			)
/******************************************************************************
															 Multi-Edit Macro
															 13-Sep-96  12:19

	Function: Insert String into current line starting at column Col.
	Entry   : int Col     	- Column number    													( /C= )
						str String		- String to insert 													( /S= )
						int SetInd		- Sets indent level to Col when True 				( /I= )
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	Goto_Col( Col );
	if ( SetInd ) {
		g_Original_Col = C_Col;
	}
	TmpPutText( String );

}  // TmpGotoCol
