macro_file VBasic;
/******************************************************************************
														 Multi-Edit Macro File
                               22-Dec-97  12:24

  Function: Language support macros for Visual Basic languages.

		VBasSetProperties	- Dialog to set language specific properties
		VBasGetProperties - Get the language specific properties
		VBasInitMatch			- Sets the language specifc construct matching globals
		VBasInit 					- Initializes language specific support
		VBasIndent				- Performs language specifec smart indent
		_VBasGetMatchPat	- Locate a language specific match pattern
		VBasMatch					- Performs language specific construct matching
		VBasFindTag				- Generate language specific tags

	Author  : Dan Hughes

  $Header: /MeWin32/Src/VBasic.s 3     4/09/98 3:25p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
#include Dialog.sh
#include DbTools.sh
#include Language.sh
#include MeTags.sh
#include RegExp.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

// VBasic language properties structure
structure TVBasProperties {
  str Language;
  int Options;
}

#define _vbas_prop_Options       "/O="

// Options flag constants
#define _vbas_opt_MatchHi        0x0001
#define _vbas_opt_ParenHi        0x0002

// Dialog field constants
#define id_MatchHiCB            1100
#define id_ParenHiCB            1101

void VBasSetProperties(
    str GStr    = Parse_Str( "/GSTR=", MParm_Str ),
    str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:07

	Function: Set VBasic specific properties.  Should only be run by the
						LangSetProperties macro.

	Entry   : str gstr			- Name of global string containing properties (/GSTR=)
						str parmStr		- Misc parameters
							/L=str				- Language name to show on title bar

	Exit    : None
	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str Properties = Global_Str( GStr );
  str Language   = Parse_Str( "/L=", ParmStr );

  int Options = Parse_Int( _vbas_prop_Options, Properties );
  int Dlg;
  int X;
  int Y;

  if ( Svl( Language ) == 0 ) {
    Language = "VBasic";
	}

  DlgCreate( Dlg );

  DlgAddCtrl( Dlg, dlg_GroupBox, "Options",
			1, 1,
			58, 3,
			-1, 0, "" );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Match language structure highlight",
      dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
      id_MatchHiCB, 0, "" );
  DlgSetInt( Dlg, id_MatchHiCB, ( Options & _vbas_opt_MatchHi ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Parenthesis closure highlight",
      dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_ParenHiCB, 0, "" );
  DlgSetInt( Dlg, id_ParenHiCB, ( Options & _vbas_opt_ParenHi ) != 0 );

  DlgAddCtrl( Dlg, dlg_PushButton, "OK",
      1, dlg_PosOffset | dlg_Units | ( dlg_Units_HLine * 3 ),
      dlg_StanBtnWidth, 0,
      2001, dlgf_DefButton, "/R=1" );

  DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
      dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
      dlg_StanBtnWidth, 0,
			2000, 0, "/R=0" );

  DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
      dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
      dlg_StanBtnWidth, 0,
			2002, 0, "/R=2" );

  int Result = DlgExecute( Dlg, id_MatchHiCB, Language + " Properties Setup",
               hc_Properties + Language, "", 0 );
  Return_Int = 0;
  if ( Result ) {
    Options = 0;
    if ( DlgGetInt( Dlg, id_MatchHiCB ) != 0 ) {
      Options |= _vbas_opt_MatchHi;
		}
    if ( DlgGetInt( Dlg, id_ParenHiCB ) != 0 ) {
      Options |= _vbas_opt_ParenHi;
		}
    Properties = _vbas_prop_Options + str( Options );
    Set_Global_Str( GStr, Properties );
	}
  DlgKill( Dlg );

}  // VBasSetProperties

int VBasGetProperties( struct TVBasProperties RVBasP ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Dec-97  12:24

	Function: Get the specific language properties for the current file.
  Entry   : struct RVBasP    - A structure to fill with the properties.
	Exit    : int
							True		- Properties filled from Db
							False		- Properties set to internal defaults
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  int Result = false;

  str Language;
  str Properties;
  str LanguageRec[ max_Line_Length ];

  if ( LangGetRecord( Language, LanguageRec ) == _noError ) {
    Properties = Parse_Str( "\x7F" + _db_lang_Properties + "=", LanguageRec );
	}

  if ( Svl( Properties ) != 0 ) {
    RVBasP.Language = Language;
    RVBasP.Options  = Parse_Int( _vbas_prop_Options, Properties );
    Result = true;
	}
	else {
    RVBasP.Options = _vbas_opt_MatchHi | _vbas_opt_ParenHi;
	}
  return ( Result );

}  // VBasGetProperties

void VBasInitMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:08

  Function: Sets the VBasic language construct matching globals.
	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  if ( Length( Global_Str( "!VBasMatchExtra" ) ) == 0 ) {
		// Set word begin/end characters
    Set_Global_Str( "!VBasMatchExtra",
      	"B=" + "\xFF\t " +
      	"E=" + "\xFF\t " +
				"D=" + "|" );
		// Set begin construct patterns
    Set_Global_Str( "!VBasMatchBegPat",
				"(" +                          // ( matching
						"F=1" +
						"B=|(|" +
						"M=" +
						"E=|)|" +
						"X=[()]" +
				"IFELSEELSEIF" +             // if, elseif, else matching
						"F=0" +
						"B=|IF|" +
						"M=|ELSE|ELSEIF|" +
						"E=|END IF|" +
						"X=((END )@IF)|(ELSE)|(ELSEIF)" +
						"C=THEN[ \t\xFF]@(')|$" +
				"DO" +     // do case, case, otherwise matching
						"F=0" +
						"B=|DO|" +                 // do matching
						"M=" +
						"E=|LOOP|" +
            "X=(LOOP)|((EXIT )@DO)" +
            "I=|EXIT DO|" +
				"FOR" +                        // for matching
            "F=0" +
						"B=|FOR|" +
            "M=" +
						"E=|NEXT|" +
            "X=(NEXT)|((EXIT )@FOR)" +
            "I=|EXIT FOR|" +
				"FUNCTION" +                	 	// function matching
            "F=0" +
						"B=|FUNCTION|" +
            "M=" +
						"E=|END FUNCTION|" +
						"X=((END )|(EXIT ))@FUNCTION" +
            "I=|EXIT FUNCTION|" +
				"SELECT CASECASE" +           // select case matching
						"F=0" +
						"B=|SELECT CASE|" +
						"M=|CASE|" +
						"E=|END SELECT|" +
						"X=(END SELECT)|(SELECT CASE)|(CASE)" +
				"SUB" +                				// sub matching
            "F=0" +
						"B=|SUB|" +
            "M=" +
						"E=|END SUB|" +
						"X=((END )|(EXIT))@SUB" +
            "I=|EXIT SUB|" +
				"WHILE" +          						// while matching
						"F=0" +
						"B=|WHILE|" +
						"M=" +
						"E=|WEND|" +
						"X=(WEND)|(WHILE)" +
				"" );
		// Set end construct patterns
    Set_Global_Str( "!VBasMatchEndPat",
				")" +                          // ) matching
						"F=1" +
						"B=|)|" +
						"E=|(|" +
						"X=[()]" +
				"END IF" +		 									// endif matching
						"F=0" +
						"B=|END IF|" +
						"E=|IF|" +
						"X=(IF)|(END IF)" +
						"C=THEN[ \t\xFF]@(')|$" +
				"LOOP" +								 				// loop matching
            "F=0" +
						"B=|LOOP|" +
						"E=|DO|" +
						"X=((EXIT )@DO)|(LOOP)" +
            "I=|EXIT DO|" +
				"NEXT" +                       // next matching
            "F=0" +
						"B=|NEXT|" +
						"E=|FOR|" +
						"X=((EXIT )@FOR)|(NEXT)" +
            "I=|EXIT FOR|" +
        "END FUNCTION" +               // end function matching
            "F=0" +
            "B=|END FUNCTION|" +
            "E=|FUNCTION|" +
            "X=((EXIT )|(END ))@FUNCTION" +
            "I=|EXIT FUNCTION|" +
				"END SELECT" +                 // end select matching
						"F=0" +
						"B=|END SELECT|" +
						"E=|SELECT CASE|" +
						"X=(SELECT CASE)|(END SELECT)" +
				"END SUB" +                    // end sub matching
            "F=0" +
						"B=|END SUB|" +
						"E=|SUB|" +
						"X=((EXIT )|(END ))@SUB" +
            "I=|EXIT SUB|" +
				"WEND" +              					// wend matching
						"F=0" +
						"B=|WEND|" +
						"E=|WHILE|" +
						"X=(WHILE)|(WEND)" +
				"" );
	}
}  // VBasInitMatch

void VBasInit( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Dec-97  12:25

  Function: Sets the VBasic language construct matching globals.
  Entry   : None
  Exit    : None
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  struct TVBasProperties RVBasP;

  VBasGetProperties( RVBasP );
	// Setup auto parentheses highlighting
  if ( RVBasP.Options & _vbas_opt_ParenHi ) {
    Key_To_Window( Ascii( ")" ), "LangCloseParen /LP=VBas" );   // ")" key
	}
	else {
    Key_To_Window( Ascii( ")" ), "" );
	}
	// Initialize construct matching patterns
	VBasInitMatch( );

}  // VBasInit

void VBasIndent( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Dec-97  12:26

	Function: Perform smart indent for VBasic when <ENTER> key is pressed.  Called
						by the Cr macro.

	Entry   : None
	Exit    : None
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh    = Refresh;
  int SavInsertMode = Insert_Mode;
  int OrgCol        = C_Col;
  int TCol;
  int Jx;

  str CStr;
	str SStr;
  str TStr;

  Refresh = false;
  if ( Insert_Mode == false ) {
		// Not inserting a line, go to the first word on the next line
    Cr;
    First_Word;
    goto _Exit;
	}
  Mark_Pos;
  First_Word;                           // Go to the first word on the line
	while ( At_Eol && ( C_Line != 1 ) ) {
		Up;
		First_Word;
	}
	if ( C_Line == 1 ) {
		// At top of file, set indent level to column 1
    Goto_Col( 1 );
    Set_Indent_Level;
		Goto_Mark;
    Cr;
    goto _Exit;
	}
  Set_Indent_Level;                   // Set the indent level

//  Goto_Mark;
//  First_Word;                           // Go to the first word on the line
	// Get the current word, removing any extra space
  CStr = " " + Remove_Space( Caps( Get_Word( " " ) ) ) + " ";
	Right;
  SStr = Remove_Space( Caps( Get_Word( " " ) ) );
//  Goto_Col( OrgCol );                   // Put cursor on original position
  Goto_Mark;
  Cr;

  if ( Svl( CStr ) ) {
		if ( CStr == " IF " ) {
			// Indent only when "Then" is not followed by another statement
			Jx = false;
			Mark_Pos;
			Up;
			Goto_Col( 1 );
			if ( Find_Text( "THEN[ \t\xFF]@(')|$", 1, _regExp ) ) {
				Jx = true;
			}
			Goto_Mark;
			if ( Jx ) {
				Indent;
			}
		}
		else {
			// Check for statements to outdent
    	Jx = 0;
    	Jx |= XPos( CStr, " CASE NEXT LOOP WEND ", 1 );
    	Jx |= ( XPos( " END", CStr, 1 ) != 0 ) * 0x100;
    	Jx |= ( XPos( " ELSE", CStr, 1 ) != 0 ) * 0x200;  // else elseif
    	if ( Jx ) {
				// Do outdent processing
      	if ( Jx & 0x200 ) {
        	TStr = "END IF";
				}
				else if ( Jx & 0x100 ) {
					TStr = "END " + SStr;
				}
				else if ( ( Jx & 0xFF ) == 2 ) {
					TStr = "END SELECT";
				}
				else {
        	TStr = "";
				}
      	Mark_Pos;
      	Up;
      	First_Word;
      	Mark_Pos;
      	LangDoMatch( "VBas", TStr, "/NM=1" );
      	Set_Indent_Level;
      	Goto_Mark;
      	// Need to move line to start in Indent column
      	if ( Indent_Level > C_Col ) {
        	TStr = Get_Word( "" );        // Get rest of the line
        	Put_Line( "" );               // Blank the line
        	Goto_Col( Indent_Level );
        	Text( TStr );                 // Insert saved line at Indent level
				}
				else {
        	if ( Indent_Level < C_Col ) {
          	TCol = C_Col - Indent_Level;
          	Goto_Col( Indent_Level );
          	Del_Chars( TCol );
					}
				}
      	Goto_Mark;
      	Goto_Col( Indent_Level );
			}
    	// If the word is in this list then indent
    	if ( ( C_Col != OrgCol ) &&
        	( XPos( CStr, " FUNCTION SUB CASE DO FOR SELECT WHILE ", 1 ) ||
        	XPos( " ELSE", CStr, 1 ) ) ) {
      	Indent;
			}
		}
	}

_Exit:
  Refresh = SavRefresh;

}  // VBasIndent

void _VBasGetMatchPat( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Dec-97  12:26

  Function: Locate and return a special pattern to match for DBase languages.

  Entry   : Begin and end char strings as stored in the !DbaMatchExtra global

  Exit    : Return_Str  - Pattern to match or "" if a special pattern not found
            g_LangInCmt - true when pattern starts in a comment

	Author	: Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	str Special = "()";
  str BChars = Parse_Str( _mtchBChars, MParm_Str );
  str EChars = Parse_Str( _mtchEChars, MParm_Str );
  str TStr;

  int StartInCmt;

  if ( !XPos( Cur_Char, Special, 1 ) ) {
		// Not a special character
		if ( At_Eol ) {
			// Move back to end of word
      while ( XPos( Cur_Char, EChars, 1 ) && ( C_Col != 1 ) ) {
        Left;
			}
		}
    if ( !XPos( Cur_Char, BChars + Special, 1 ) ) {
			// Move back to beginning of word
      while ( !XPos( Cur_Char, BChars, 1 ) && ( C_Col != 1 ) ) {
        Left;
			}
      if ( XPos( Cur_Char, BChars, 1 ) ) {
        Right;
			}
		}
		else {
			// Move forward to beginning of word
			Forward_Till_Not( BChars );
		}
	}
  StartInCmt = GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String );
  if ( XPos( Cur_Char, Special, 1 ) ) {
    Mark_Pos;
    TStr = Cur_Char;
    TStr = "\x7F" + TStr + "\x7F";
	}
  g_LangInCmt = StartInCmt;
  Return_Str = TStr;

}  // _VBasGetMatchPat

void VBasMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Dec-97  12:26

  Function: Find matching Language constructs for VBasic languages.

	Entry   : /HI=1    		- Highlight block
						/RC=1    		-	Restore cursor to original position
						/LS=x    		-	Limit scope of search to x number of lines
						/NM=1				- Display no messages
						/NA=1				- No check for abort

  Exit    : Return_Int
						 -1					- Search aborted
							0         - Match found
							1         - No match found

	Author	: Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str TStr = MParm_Str;

  struct TVBasProperties RVBasP;

  VBasGetProperties( RVBasP );
  if ( RVBasP.Options & _vbas_opt_MatchHi ) {
    TStr += "/HI=1";
	}
  Return_Int = LangDoMatch( "VBas", "", TStr );

}  // VBasMatch

str VBasFindTag(
		int Tag			= Parse_Int( "/TAG=", MParm_Str ),
		int SrchFwd	= Parse_Int( "/F=", MParm_Str ),
		str ParmStr	= MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 22-Dec-97  12:27

	Function: Scans for VBasic funtions.
	Entry   : int Tag       - When TRUE will scan and tag functions, else
														will return the next/previous function.     (/TAG=)
						int SrchFwd   - TRUE to search for next function else search for
														previous function														(/F=)
						str ParmStr   - Additional parameters

	Exit    : str ( return_str )  The found function name
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int SavRefresh = Refresh;
	int SrchDir 	 = _backward;
	int Found;

	str	TStr;
	str	Object[ 40 ];
	str	TagId[ 100 ];
	str FindStr;

	FindStr = "^<b0>(sub)|(function)<b1><a>";

	Refresh = false;
	FindStr = ReTranslate( FindStr, 1 );
	if ( Tag ) {
		Tof;
		SrchDir = 0;
		while ( true ) {
			call Do_Search;
			if ( Found ) {
				TagShowProgress( C_Line );
				TagAddTag( TagId, Object, TStr );
				Eol;
			}
			else {
				break;
			}
		}
	}
	else {
		if ( SrchFwd ) {
			SrchDir = 0;
		}
		call Do_Search;
	}
	Refresh = SavRefresh;
	return ( Return_Str = TagId );


	// **** Internal routines ****

Do_Search:
	if ( Found = Find_Text( FindStr, 0, SrchDir | _regExp ) ) {
		First_Word;
		TStr = Copy( Get_Line( ), C_Col, 255 );
		Object = Get_Word( " \t\xFF" );
		Forward_Till( " \t\xFF" );
		Forward_Till_Not( " \t\xFF" );
		TagId = Get_Word( " \t\xFF{(" );
	}
	ret;

}  // VBasFindTag
