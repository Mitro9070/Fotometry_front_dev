macro_file Modula_2;
/******************************************************************************
														 Multi-Edit Macro File
                               03-Jul-97  16:35

	Function: Language support macros for the Modula-2 language.

    M2SetProperties - Dialog to set language specific properties
    M2GetProperties  - Get the language specific properties
		M2InitMatch			- Sets the language specifc construct matching globals
		M2Init 					- Initializes language specific support
    M2Indent        - Performs language specifec smart indent
		M2IndentTmp			- Insert a language specific indent style template
    _M2GetMatchPat  - Locate a language specific match pattern
		M2Match					- Performs language specific construct matching
		M2FindTag				- Generate language specific tags

    M2CloseBrace    -

	Author  : Dan Hughes

  $Header: /MeWin32/Src/MODULA_2.S 2     4/09/98 3:22p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Dialog.sh
#include DbTools.sh
#include Language.sh
#include Template.sh
#include MeTags.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

// Modula-2 style language properties structure
structure TM2Properties {
  str Language;
  int Options;
  int IndStyle;
  int ProcInd;
}

// Modula-2 style properties field constants
#define _m2_prop_Options        "/O="
#define _m2_prop_IndentStyle    "/IS="
#define _m2_prop_ProcIndent     "/PI="

// Properties options flag constants
#define _m2_opt_MatchHi         0x0001
#define _m2_opt_ParenHi         0x0002
#define _m2_opt_AutoEndAdj      0x0004


// Properties dialog field constants
#define id_StyleFrame           500
#define id_StyleTxt1            501
#define id_StyleTxt2            502
#define id_StyleTxt3            503
#define id_StyleTxt4            504
#define id_StyleTxt5            505

#define id_IndentStyle          1002
#define id_ProcIndent           1003

#define id_MatchHiCB            1100
#define id_ParenHiCB            1101
#define id_AutoEndAdjCB         1102

void _M2ShowIndStyle(
    int Dlg    = Parse_Int( "/DATAHANDLE=", MParm_Str ),
    int Change = Parse_Int( "/CH=", MParm_Str ),
    int Focus  = Parse_Int( "/FOCUS=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  14:02

	Function: Show the a sample of the indent selected indent style.  Only to be
						called by the PasSetProperties macro. ( Internal Function )

  Entry   : int Dlg     - The data handle for the Properties dialog
            int Change  - Set true when called when entry changed
            int Focus   - Set true when called and the field just got the Focus

							Copyright (C) 1995-97 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  if ( Dlg && ( Focus || Change ) ) {

    str TStr1[ 18 ];
    str TStr2[ 18 ];
    str TStr3[ 18 ];
    str TStr4[ 18 ];
    str TStr5[ 18 ];

    int Style;

    DlgSetFields( Dlg );
    if ( Parse_Int( "/PI=", MParm_Str ) ) {
      Style = DlgGetInt( Dlg, id_ProcIndent );
      switch ( Style ) {
				case 1 :
          TStr1 = "PROCEDURE Name;";
          TStr2 = "BEGIN";
          TStr3 = "  Code;";
          TStr4 = "END;";
					break;

				case 2 :
          TStr1 = "PROCEDURE Name;";
          TStr2 = "  BEGIN";
          TStr3 = "    Code;";
          TStr4 = "  END;";
					break;

				case 3 :
          TStr1 = "PROCEDURE Name;";
          TStr2 = "  BEGIN";
          TStr3 = "  Code;";
          TStr4 = "  END;";
					break;
			}
		}
		else {
      Style = DlgGetInt( Dlg, id_IndentStyle );
      switch ( Style ) {
				case 1 :
          TStr1 = "IF condition THEN";
          TStr2 = "  Code;";
          TStr3 = "ELSE";
          TStr4 = "  Code;";
          TStr5 = "END;";
					break;

				case 2 :
          TStr1 = "IF condition THEN";
          TStr2 = "  Code;";
          TStr3 = "ELSE";
          TStr4 = "  Code;";
          TStr5 = "  END;";
					break;
			}
		}
    DlgSetStr( Dlg, id_StyleTxt1, TStr1 );
    DlgUpdateCtrl( Dlg, id_StyleTxt1, 0 );

    DlgSetStr( Dlg, id_StyleTxt2, TStr2 );
    DlgUpdateCtrl( Dlg, id_StyleTxt2, 0 );

    DlgSetStr( Dlg, id_StyleTxt3, TStr3 );
    DlgUpdateCtrl( Dlg, id_StyleTxt3, 0 );

    DlgSetStr( Dlg, id_StyleTxt4, TStr4 );
    DlgUpdateCtrl( Dlg, id_StyleTxt4, 0 );

    DlgSetStr( Dlg, id_StyleTxt5, TStr5 );
    DlgUpdateCtrl( Dlg, id_StyleTxt5, 0 );
	}
	return_int = 0;

}  // _M2ShowIndStyle

void M2SetProperties(
    str GStr    = Parse_Str( "/GSTR=", MParm_Str ),
    str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:10

	Function: Set Modula-2 specific properties.  Should only be run by the
						LangSetProperties macro.

  Entry   : str GStr      - Name of global string containing properties (/GSTR=)
            str ParmStr   - Misc parameters
							/L=str				- Language name to show on title bar

               Copyright (C) 1998 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str Properties = Global_Str( GStr );
  str Language   = Parse_Str( "/L=", ParmStr );

  int Options    = Parse_Int( _m2_prop_Options, Properties );
  int IndStyle   = Parse_Int( _m2_prop_IndentStyle, Properties );
  int ProcIndent = Parse_Int( _m2_prop_ProcIndent, Properties );
  int Dlg;
  int X;
  int Y;

  if ( Svl( Language ) == 0 ) {
    Language = "Modula-2";
	}
  DlgCreate( Dlg );

  DlgAddCtrl( Dlg, dlg_Static, "&Indent Style:",
			1, 1,
			0, 0,
			-1, 0, "" );
  DlgAddCtrl( Dlg, dlg_Choice, "0()1()",
      dlg_PosOffset + 26, dlg_PosOffset + 0,
			9, 0,
      id_IndentStyle, 0,
			"/CHANGEMAC=_M2ShowIndStyle //CH=1" +
			"/FOCUSMAC=_M2ShowIndStyle" );
  DlgSetInt( Dlg, id_IndentStyle, IndStyle + 1 );

  DlgAddCtrl( Dlg, dlg_BlackFrame, "",
      dlg_PosOffset + 12, dlg_PosOffset + 0,
      20, dlg_Units | ( dlg_Units_HLine * 7 ),
      id_StyleFrame, 0, "" );

  DlgAddCtrl( Dlg, dlg_Static, "P&rocedure indent Style:",
      1, dlg_PosOffset + 1,
			0, 0,
			-1, 0, "" );
  DlgAddCtrl( Dlg, dlg_Choice, "0()1()2()",
      dlg_PosOffset + 26, dlg_PosOffset + 0,
			9, 0,
      id_ProcIndent, 0,
			"/CHANGEMAC=_M2ShowIndStyle //CH=1//PI=1" +
			"/FOCUSMAC=_M2ShowIndStyle //PI=1" );
  DlgSetInt( Dlg, id_ProcIndent, ProcIndent + 1 );

  DlgAddCtrl( Dlg, dlg_GroupBox, "Options",
      1, dlg_PosOffset | dlg_Units | ( dlg_Units_HLine * 5 ),
			58, 4,
			-1, 0, "" );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Match Language structure highlight",
      dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
      id_MatchHiCB, 0, "" );
  DlgSetInt( Dlg, id_MatchHiCB, ( Options & _m2_opt_MatchHi ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Parenthesis closure highlight",
      dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_ParenHiCB, 0, "" );
  DlgSetInt( Dlg, id_ParenHiCB, ( Options & _m2_opt_ParenHi ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Auto adjust \"END\" and \"UNTIL\"",
      dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_AutoEndAdjCB, 0, "" );
  DlgSetInt( Dlg, id_AutoEndAdjCB, ( Options & _m2_opt_AutoEndAdj ) != 0 );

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

  DlgGetXY( Dlg, id_StyleFrame, X, Y );
  DlgAddCtrl( Dlg, dlg_Static, "",
      dlg_Units | X + 1, dlg_Units | Y,
			18, 0,
      id_StyleTxt1, 0, "" );
  DlgAddCtrl( Dlg, dlg_Static, "",
      dlg_PosOffset + 0, dlg_PosOffset | dlg_Units | 8,
			18, 0,
      id_StyleTxt2, 0, "" );
  DlgAddCtrl( Dlg, dlg_Static, "",
      dlg_PosOffset + 0, dlg_PosOffset | dlg_Units | 8,
			18, 0,
      id_StyleTxt3, 0, "" );
  DlgAddCtrl( Dlg, dlg_Static, "",
      dlg_PosOffset + 0, dlg_PosOffset | dlg_Units | 8,
			18, 0,
      id_StyleTxt4, 0, "" );
  DlgAddCtrl( Dlg, dlg_Static, "",
      dlg_PosOffset + 0, dlg_PosOffset | dlg_Units | 8,
			18, 0,
      id_StyleTxt5, 0, "" );

  int result = DlgExecute( Dlg, id_IndentStyle, Language + " Properties Setup",
               hc_Properties + Language, "/INITMAC=_M2ShowIndStyle", 0 );
  Return_Int = 0;
  if ( Result ) {
    Options = 0;
    if ( DlgGetInt( Dlg, id_MatchHiCB ) != 0 ) {
      Options |= _m2_opt_MatchHi;
		}
    if ( DlgGetInt( Dlg, id_ParenHiCB ) != 0 ) {
      Options |= _m2_opt_ParenHi;
		}
    if ( DlgGetInt( Dlg, id_AutoEndAdjCB ) != 0 ) {
      Options |= _m2_opt_AutoEndAdj;
		}
    IndStyle = DlgGetInt( Dlg, id_IndentStyle ) - 1;
    ProcIndent = DlgGetInt( Dlg, id_ProcIndent ) - 1;
    Properties = _m2_prop_Options + Str( Options ) +
        _m2_prop_IndentStyle + Str( IndStyle ) +
        _m2_prop_ProcIndent + Str( ProcIndent );
    set_global_Str( GStr, Properties );
	}
  DlgKill( Dlg );

}  // M2SetProperties

int M2GetProperties( struct TM2Properties RM2P ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 17-Jan-97  14:45

  Function: Get the specific Language Properties for the current file.
  Entry   : struct RM2P   - A structure to fill with the Properties.
	Exit    : int
              True    - Properties filled from Db
              False   - Properties set to internal defaults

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
  RM2P.Language = Language;
  if ( Svl( Properties ) != 0 ) {
    RM2P.Options  = Parse_Int( _m2_prop_Options, Properties );
    RM2P.IndStyle = Parse_Int( _m2_prop_IndentStyle, Properties );
    RM2P.procInd   = Parse_Int( _m2_prop_ProcIndent, Properties );
    Result = true;
	}
	else {
    RM2P.Options = _m2_opt_ParenHi | _m2_opt_AutoEndAdj;
    RM2P.IndStyle = 0;
    RM2P.ProcInd   = 0;
	}
  return ( Result );

}  // M2GetProperties

void M2InitMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the Modula-2 Language construct matching globals.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  if ( Length( Global_Str( "!M2MatchExtra" ) ) == 0 ) {
		// Set word begin/end characters
    Set_Global_Str( "!M2MatchExtra",
      	"B=\t\xFF ;)" +
      	"E=\t\xFF ;.(" +
				"D= " );
		// Set begin construct patterns
    Set_Global_Str( "!M2MatchBegPat",
      	"(" +                          // ( matching
						"F=1" +
          	"B= ( " +
          	"M=" +
          	"E= ) " +
          	"X=[()]" +
      	"[" +                          // [ matching
						"F=1" +
          	"B= [ " +
          	"M=" +
          	"E= ] " +
          	"X=[\\[\\]]" +
      	"(*" +                         // (* matching
						"F=1" +
          	"B= (* " +
          	"M=" +
          	"E= *) " +
          	"X=(\\(\\*)|(\\*\\))" +
      	"IFWHILEFORCASELOOPWITHBEGINRECORDELSEELSIF" +
            "F=0" +
          	"B= IF WHILE FOR CASE LOOP WITH BEGIN RECORD " +
          	"M= ELSE ELSIF " +
          	"E= END " +
          	"X=(END)|(IF)|(WHILE)|(FOR)|(CASE)|(LOOP)|(WITH)|(BEGIN)|(RECORD)|(ELSE)|(ELSIF)" +
      	"REPEAT" +
            "F=0" +
          	"B= REPEAT " +
          	"M=" +
          	"E= UNTIL " +
          	"X=(UNTIL)|(REPEAT)" +
      	"" );
		// Set end construct patterns
    Set_Global_Str( "!M2MatchEndPat",
      	")" +
						"F=1" +
          	"B= ) " +
          	"E= ( " +
          	"X=[()]" +
      	"]" +
						"F=1" +
          	"B= ] " +
          	"E= [ " +
          	"X=[\\[\\]]" +
      	"*)" +
						"F=1" +
          	"B= *) " +
          	"E= (* " +
          	"X=(\\(\\*)|(\\*\\))" +
      	"END" +
            "F=0" +
          	"B= END " +
          	"E= IF WHILE FOR CASE LOOP WITH BEGIN RECORD " +
          	"X=(IF)|(WHILE)|(FOR)|(CASE)|(LOOP)|(WITH)|(BEGIN)|(RECORD)|(END)" +
      	"UNTIL" +
            "F=0" +
          	"B= UNTIL " +
          	"E= REPEAT " +
          	"X=(REPEAT)|(UNTIL)" +
				"" );
	}
}  // M2InitMatch

void M2Init( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the Modula-2 Language specific settings.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  struct TM2Properties RM2P;

  M2GetProperties( RM2P );
	// Setup auto parentheses highlighting
  if ( RM2P.Options & _m2_opt_ParenHi ) {
    Key_To_Window( Ascii( ")" ), "M2CloseParen" );   // ")" key
	}
	else {
    Key_To_Window( Ascii( ")" ), "" );
	}
	// Initialize construct matching patterns
	M2InitMatch( );

}  // M2Init

void M2Indent( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 06-Dec-96  23:01

	Function: This macro will perform a smart indent when the <ENTER> key is
						pressed.  This macro is called by the macro CR.

	Author  : Dan Hughes

						Copyright (C) 1991-1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
				//              1         2         3         4         5         6         7         8
				//     123456789012345678901234567890123456789012345678901234567890123456789012345678901234
#define _key  " VAR TYPE CONST BEGIN PROCEDURE IF WHILE REPEAT LOOP WITH FOR UNTIL END ELSE ELSIF "
				//		 !   !    !     !     !         !  !     !      !    !    !   !     !   !    !
#define _var        1
#define _type       5
#define _const      10
#define _begin      16
#define _procedure  22
#define _if         32
#define _while      35
#define _repeat     41
#define _loop       48
#define _with       53
#define _for        58
#define _until      62
#define _end        68
#define _else       72
#define _elsif      77

  int SavRefresh    = Refresh;
  int SavInsertMode = Insert_Mode;
  int OrgCol        = C_Col;
  int SigCharFound;
  int Jx;
  int InEolCmt;
  int Key;

  str C_Str;          /* Word to check for indent */
  str TStr[ max_Line_Length ];

  char Found_Char;

  struct TM2Properties RM2P;
  struct TCommentChars RCC;

  Refresh = false;
  if ( Insert_Mode == false ) {
		// Not inserting a line, go to the first word on the next line
    Cr;
    First_Word;
    goto Exit;
	}
  GetCommentChars( RCC );               // Get comment characters
  if ( Jx = ( GetStatusAtCursor( ) & _gsac_BlkComments ) ) {
		// In a block comment
    switch ( Jx ) {
      case _gsac_BlkCmt1 :
        TStr = RCC.szCloseComment1;
				break;

      case _gsac_BlkCmt2 :
        TStr = RCC.szCloseComment2;
				break;
		}
    Mark_Pos;
    if ( LangDoMatch( "M2", TStr, "/NM=1/IC=0" ) == 0 ) {
      Right;
      Set_Indent_Level;
      Goto_Mark;
      Cr;
      goto Exit;
		}
    Goto_Mark;
	}
  M2GetProperties( RM2P );              // Get Properties
  Mark_Pos;
  call SkipNoise;
  if ( !SigCharFound ) {
		// At top of file, set indent level to column 1
    Goto_Col( 1 );
    Set_Indent_Level;
    Goto_Mark;
    Cr;
    goto Exit;
	}
  Found_Char = Cur_Char;
  First_Word;                           // Go to the first word on the line
  Set_Indent_Level;                     // Set the indent level

  Goto_Mark;
  First_Word;                           // Go to the first word on the line
	// Get the current word, removing any extra space
  C_Str = Remove_Space( Caps( Get_Word( "; (,{" ) ) );

  Goto_Col( OrgCol );                   // Put cursor on original position
  Cr;
  if ( Key = XPos( " " + C_Str + " ", _key, 1 ) ) {
    switch ( Key ) {

      case _var :
      case _type :
      case _const :
        if ( Found_Char != ";" ) {
          Indent;
				}
				break;

      case _begin :
        if ( RM2P.ProcInd != 2 ) {
          Indent;
				}
				break;

      case _procedure :
        if ( RM2P.ProcInd ) {
          Indent;
				}
				break;

      case _if :
      case _while :
      case _repeat :
      case _loop :
      case _with :
      case _for :
        Indent;
				break;

      case _until :
				// Auto adjust until statments
        if ( RM2P.Options & _m2_opt_AutoEndAdj ) {
          Mark_Pos;
          call SetIndent;
          if ( RM2P.IndStyle ) {
            Tab_Right;
					}
          call AdjustStr;
          Goto_Mark;
          Goto_Col( Indent_Level );
				}
				break;

      case _end :
				// Auto adjust end statements
        if ( RM2P.Options & _m2_opt_AutoEndAdj ) {
          Mark_Pos;
          call SetIndent;
          call AdjustStr;
          if ( ( C_Str != "BEGIN" ) && RM2P.IndStyle ) {
            Tab_Right;
					}
          Goto_Mark;
          Goto_Col( Indent_Level );
          if ( ( C_Str == "BEGIN" ) && RM2P.ProcInd ) {
            Undent;
					}
				}
				break;

      case _else :
      case _elsif :
				// Auto adjust else/elsif statements
        if ( RM2P.Options & _m2_opt_AutoEndAdj ) {
          C_Str = "END";
          Mark_Pos;
          call SetIndent;
          call AdjustStr;
          Goto_Mark;
          Goto_Col( Indent_Level );
          Indent;
				}
				break;
		}
	}

Exit:
  Refresh = SavRefresh;
	return ( );

// **** Internal routines ****

SkipNoise:
	/* Here we look for the nearest preceding nonblank character.  If it is a
	 * closing comment then we find the nearest opening comment and continue.
	 */
  SigCharFound = false;
  while ( Find_Text( "[^ \t\xFF]", 0, _regExp | _backward ) ) {
    if ( ( C_Line == 1 ) && ( C_Col == 1 ) ) {
			// At top of file so get out
			break;
		}
    if ( Jx = ( GetStatusAtCursor( ) & _gsac_Comments ) ) {
			// In a comment
      switch ( Jx ) {
        case _gsac_BlkCmt1 :
          TStr = RCC.szCloseComment1;
          InEolCmt = false;
					break;

        case _gsac_BlkCmt2 :
          TStr = RCC.szCloseComment2;
          InEolCmt = false;
					break;

        case _gsac_EolCmt1 :
          TStr = RCC.szEolComment1;
          InEolCmt = true;
					break;

        case _gsac_EolCmt2 :
          TStr = RCC.szEolComment2;
          InEolCmt = true;
					break;

        case _gsac_EolCmt3 :
          TStr = RCC.szEolComment3;
          InEolCmt = true;
					break;

        case _gsac_EolCmt4 :
          TStr = RCC.szEolComment4;
          InEolCmt = true;
					break;
			}
      if ( InEolCmt ) {
				// Find the Eol comment characters
        Jx = Find_Text( TStr, 1, _backward );
			}
			else {
				// Find the opening block comment chars
        Jx = ( LangDoMatch( "M2", TStr, "/NM=1/IC=0" ) == 0 );
			}
      if ( Jx ) {
        Left;
				continue;
			}
		}
    SigCharFound = true;
		break;
	}
	ret;


SetIndent:
  // Search backward for opening construct and set Indent level
  //  C_Str - ending construct used to find matching opening construct
  Up;
  First_Word;
  Mark_Pos;
  LangDoMatch( "M2", C_Str, "/NM=1" );
  // Set Indent level to first word on opening construct line
  First_Word;
  Set_Indent_Level;
	// Save word
  C_Str = Get_Word( " ;(,{" );
  Goto_Mark;
	ret;


AdjustStr:
  // Adjust the current line to start at the current Indent level
  // Need to move line to start in Indent column
  if ( Indent_Level > C_Col ) {
    TStr = Get_Word( "" );        // Get rest of the line
    Put_Line( "" );               // Blank the line
    Goto_Col( Indent_Level );
    Text( TStr );                 // Insert saved line at Indent level
	}
  else if ( Indent_Level < C_Col ) {
		// Remove leading blanks
    Jx = C_Col - Indent_Level;
    Goto_Col( Indent_Level );
    Del_Chars( Jx );
	}
	ret;

}  // M2Indent

void _M2GetMatchPat( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  10:48

  Function: Called by LangDoMatch to locate and return a special pattern to
            match for Modula-2 Style languages.

  Exit    : Return_Str  - Pattern to match or "" if a special pattern not found
            g_LangInCmt - true when pattern starts in a comment

	Author	: Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str Special = "()[]*";
  str TStr;

  int StartInCmt;

  StartInCmt = GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String );
  if ( XPos( Cur_Char, Special, 1 ) ) {
    Mark_Pos;
    TStr = Cur_Char;
    switch ( Cur_Char ) {
			case "(" :
        Right;
        if ( Cur_Char == "*" ) {
          StartInCmt = 1;
          TStr += Cur_Char;
				}
				else {
          Left;
				}
				break;

			case ")" :
        if ( C_Col != 1 ) {
          Left;
				}
        if ( Cur_Char == "*" ) {
          StartInCmt = 1;
          TStr = Cur_Char + TStr;
				}
				else {
          Right;
				}
				break;

			case "*" :
        Right;
        if ( Cur_Char == ")" ) {
          StartInCmt = 1;
          TStr += Cur_Char;
          Pop_Mark;
          Mark_Pos;
          Left;
				}
				else {
          Left;
          Left;
          if ( Cur_Char == "(" ) {
            StartInCmt = 1;
            TStr = Cur_Char + TStr ;
            Pop_Mark;
            Mark_Pos;
					}
					else {
            TStr = "";
					}
				}
				break;
		}
    TStr = "\x7F" + TStr + "\x7F";
	}
  g_LangInCmt = StartInCmt;
  Return_Str = TStr;

}  // _M2GetMatchPat

void M2IndentTmp( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 25-Oct-95  12:45

  Function: Insert the Indent Style template Name from the template set Set.
	Entry   : str Set     - The template set
						str Name		- The template name
            int ProcInd - Set true to specify procedure Indent Style else
                          use normal Indent Style

							 Copyright (C) 1995 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str Set  = Parse_Str( "/S=", MParm_Str );
  str Name = Parse_Str( "/N=", MParm_Str );
  str Glob = Parse_Str( "/G=", MParm_Str );

  int ProcInd = Parse_Int( "/PI=", MParm_Str );

  struct TM2Properties RM2P;

  int Style;

  Set_Global_Str( "!TmpM2Glob", Glob );
  M2GetProperties( RM2P );
  if ( ProcInd ) {
    Style = RM2P.ProcInd;
	}
	else {
    Style = RM2P.IndStyle;
	}
  TmpExpand( Set, Name + Str( Style ) );

}  // M2IndentTmp

void M2Match( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Apr-96  09:55

  Function: Find matching Language constructs for Modula-2 Style languages.

	Entry   : /HI=1    		- Highlight block
						/RC=1    		-	Restore cursor to original position
            /LS=x       - Limit scope of search to X number of lines
						/NM=1				- Display no messages
						/NA=1				- No check for abort

  Exit    : Return_Int
						 -1					- Search aborted
							0         - Match found
							1         - No match found

	Author	: Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str TStr = MParm_Str;

  struct TM2Properties RM2P;

  M2GetProperties( RM2P );
  if ( RM2P.Options & _m2_opt_MatchHi ) {
    TStr += "/HI=1";
	}
  Return_Int = LangDoMatch( "M2", "", TStr );

}  // M2Match

str M2FindTag(
    int Tag     = Parse_Int( "/TAG=", MParm_Str ),
    int SrchFwd = Parse_Int( "/F=", MParm_Str ),
    str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Jan-97  21:33

	Function: Build tags for Modula-2 files. Called by Tag_Build.
  Entry   : int Tag       - When true will scan and Tag functions, else
														will return the next/previous function.     (/TAG=)
            int SrchFwd   - true to search for next function else search for
														previous function														(/F=)
            str ParmStr   - Additional parameters

  Exit    : str ( Return_Str )  The found function Name
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh = Refresh;
  int SrchDir    = _backward;
  int Found;

  str FindStr;
  str TStr;
  str Object_Str[ 30 ];
  str Tag_Id[ 100 ];
  str Current_Parm[ 128 ];
  str Separaters[ 40 ] = " \t\xFF~!@#$%^{}()&*()+=|\"':;<>?,./~`[]";

  Refresh = false;
  FindStr = "(RECORD)|(PROCEDURE)";
  if ( Tag ) {
    Tof;
    SrchDir = 0;
    while ( true ) {
      call Do_Search;
      if ( Found ) {
        switch ( Object_Str = Found_Str ) {
					case "RECORD" :
            Mark_Pos;
            First_Word;
            call Get_Next_Object;
            Tag_Id = Current_Parm;
            call Process_Tag;
            Goto_Mark;
            Forward_Till( Separaters );
						break;

					case "PROCEDURE" :
            call Get_Next_Object;
            if ( Current_Parm != ";" ) {
							// Adjust for object extension
              if ( Current_Parm == "(" ) {
								LangDoMatch( "M2", "(", "/NM=1/IC=0" );
                Right;
                call Get_Next_Object;
							}
              Tag_Id = Current_Parm;
              call Process_Tag;
						}
						break;
				}
				continue;
			}
			break;
		}
	}
	else {
		// Do function find
    if ( SrchFwd ) {
      SrchDir = 0;
		}
    while ( true ) {
      call Do_Search;
      if ( Found ) {
        Mark_Pos;
        call Get_Next_Object;
        if ( Current_Parm == ";" ) {
          if ( SrchDir ) {
            Goto_Mark;
            Left;
					}
					else {
            Pop_Mark;
            Right;
					}
					continue;
				}
        else if ( Current_Parm == "(" ) {
					// Adjust for object extension
					LangDoMatch( "M2", "(", "/NM=1/IC=0" );
          Right;
          call Get_Next_Object;
				}
        Pop_Mark;
        Tag_Id = Current_Parm;
			}
			break;
		}
	}
  Refresh = SavRefresh;
  return ( Return_Str = Tag_Id );


// **** Internal routines ****

Process_Tag:
  Mark_Pos;
  First_Word;
  TStr = Get_Word( "" );
  Goto_Mark;
  TagAddTag( Tag_Id, Object_Str, TStr );
	ret;


Do_Search:
  while ( Found = Find_Text( FindStr, 0, SrchDir | _regExp | _caseSensitive ) ) {
    Mark_Pos;
    if ( ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) == 0 ) {
			// Not in comment or quote
      if ( C_Col > 1 ) {
        Left;
        if ( !XPos( Cur_Char, Separaters, 1 ) ) {
          Right;
          goto Again;
				}
        Right;
			}
      Goto_Col( C_Col + Length( Found_Str ) );
      if ( XPos( Cur_Char, Separaters, 1 ) ) {
//        Found_Str = Caps( Found_Str );
        Pop_Mark;
				break;
			}
		}

  Again:
    if ( SrchDir ) {
      Goto_Mark;
      Left;
		}
		else {
      Pop_Mark;
      Right;
		}
	}
  if ( Tag ) {
    TagShowProgress( C_Line );
	}
	ret;


Get_Next_Object:
	do {
    while ( At_Eol && !At_Eof ) {
      Down;
      First_Word;
		}
    Forward_Till_Not( " \t\xFF" );
    if ( At_Eol ) {
			continue;
		}
    if ( Cur_Char == "{" ) {
      Find_Text( "}", 0, 0 );
			continue;
		}
    if ( Cur_Char == "(" ) {
      Right;
      if ( Cur_Char == "*" ) {
        Find_Text( "*)", 0, 0 );
				continue;
			}
			else {
        Left;
        Current_Parm = Cur_Char;
        Right;
				break;
			}
		}
    if ( XPos( Cur_Char, "+=-);*^[]$%@~!&<>.,?/", 1 ) ) {
      Current_Parm = Cur_Char;
      Right;
			break;
		}
    Current_Parm = Get_Word( Separaters );
		break;
  } while ( !At_Eof );
	ret;

}  // M2FindTag

void M2CloseParen( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 09-Apr-96  15:24

  Function: Auto match the opening paren for Modula-2 Style languages.
  Entry   : MParm_Str     - Additional parameters ( See LangDoMatch )
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh = Refresh;
  int SavSearch_Highlight = 0;

  Push_Undo;
  Refresh = false;
  Text( ")" );
  if ( ( GetStatusAtCursor( ) & _gsac_Comments ) == 0 ) {
    Left;
    if ( C_Col > 1 ) {
      Left;
      if ( Cur_Char == "*" ) {
        Right;
        goto Done;
			}
      Right;
		}
    LangDoMatch( "M2", "", MParm_Str + "/RC=1/HI=1/LS=20" );
    SavSearch_Highlight = Search_Highlight;

  Done:
    Right;
    Search_Highlight = SavSearch_Highlight;
	}
  Refresh = SavRefresh;
  Pop_Undo;

}  // M2CloseParen
