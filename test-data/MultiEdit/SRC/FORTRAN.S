macro_file Fortran;
/******************************************************************************
														 Multi-Edit Macro File
                               03-Jul-97  16:16

  Function: Language support macros for FORTRAN 66/77 and (90 not done yet).

    ForSetProperties  - Dialog to set language specific properties
    ForGetProperties  - Get the language specific properties
    F77InitMatch      - Sets the FORTRAN-77 specifc construct matching globals
    F77Init           - Initializes FORTRAN-77 specific support
    F77Indent         - Performs FORTRAN-77 specifec smart indent
    _F77GetMatchPat   - Locate a FORTRAN-77 specific match pattern
    F77Match          - Performs FORTRAN-77 specific construct matching
    F77FindTag        - Generate FORTRAN-77 specific tags

    F77Cmt            - Auto adjust end of line comments
    F77LabelAdj       - Auto adjust labels

	Author  : Dan Hughes

  $Header: /MeWin32/Src/FORTRAN.S 3     4/09/98 3:20p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Dialog.sh
#include DbTools.sh
#include Language.sh
#include MeTags.sh
#include RegExp.sh
#include MeTools.sh

#ifdef _Debug_
  #include Win32.sh
  #include MsgLog.sh
#endif

#define _for_prop_Options       "/O="
#define _for_prop_EolCol        "/EC="

#define _for_opt_ParenHi        0x0001
#define _for_opt_EolCmtAdj      0x0002
#define _for_opt_LabelAdj       0x0004

// FORTRAN language properties structure
structure TForProperties {
  str Language;
  int Options;
  int EolCol;
}

#define _for_sig_Chars        ",=+-*"
#define _for_word_Delim       " \t\xFF(123456789"
#define _for_whitespace       " \t\xFF"
#define _for_cont_Char        "+"


#define id_StyleFrame         500

#define id_EolCol             1000

#define id_ParenHiCB          1100
#define id_EolCmtAdjCB        1101
#define id_LabelAdjCB         1102


void ForSetProperties(
    str GStr    = Parse_Str( "/GSTR=", MParm_Str ),
    str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:09

	Function: Set FORTRAN specific properties.  Should only be run by the
						LangSetProperties macro.

  Entry   : str GStr      - Name of global string containing properties (/GSTR=)
            str ParmStr   - Misc parameters
              /L=str        - Language name to show on title bar

	Exit    : None

               Copyright (C) 1998 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str Properties = Global_Str( GStr );
  str Language   = Parse_Str( "/L=", ParmStr );

  int Options  = Parse_Int( _for_prop_Options, Properties );
  int EolCol   = Parse_Int( _for_prop_EolCol, Properties );
  int Dlg;
  int X;
  int Y;

  if ( Svl( Language ) == 0 ) {
    Language = "FORTRAN";
	}

  DlgCreate( Dlg );

  DlgAddCtrl( Dlg, dlg_Static, "&Eol Cmt Col:",
			1, 1,
			0, 0,
			-1, 0, "" );
  DlgAddCtrl( Dlg, dlg_Integer, "",
      dlg_PosOffset + 14, dlg_PosOffset + 0,
			6, 0,
      id_EolCol, 0, "/MIN=0/MAX=" + str( MAX_LINE_LENGTH ) );
  DlgSetInt( Dlg, id_EolCol, EolCol );

  DlgAddCtrl( Dlg, dlg_GroupBox, "Options",
      1, dlg_PosOffset + 1,
			40, 4,
			-1, 0, "" );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Paren closure highlight",
      dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
      id_ParenHiCB, 0, "" );
  DlgSetInt( Dlg, id_ParenHiCB, ( Options & _for_opt_ParenHi ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "A&uto eol comment adjust",
      dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_EolCmtAdjCB, 0, "" );
  DlgSetInt( Dlg, id_EolCmtAdjCB, ( Options & _for_opt_EolCmtAdj ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "Auto &label adjust",
      dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_LabelAdjCB, 0, "" );
  DlgSetInt( Dlg, id_LabelAdjCB, ( Options & _for_opt_LabelAdj ) != 0 );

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

  int Result = DlgExecute( Dlg, id_EolCol, Language + " Properties Setup",
               hc_Properties + Language, "", 0 );
  Return_Int = 0;
  if ( Result ) {
    Options = 0;
    if ( DlgGetInt( Dlg, id_ParenHiCB ) != 0 ) {
      Options |= _for_opt_ParenHi;
		}
    if ( DlgGetInt( Dlg, id_EolCmtAdjCB ) != 0 ) {
      Options |= _for_opt_EolCmtAdj;
		}
    if ( DlgGetInt( Dlg, id_LabelAdjCB ) != 0 ) {
      Options |= _for_opt_LabelAdj;
		}
    Properties = _for_prop_EolCol + str( DlgGetInt( Dlg, id_EolCol ) ) +
        _for_prop_Options + str( Options );
    Set_Global_Str( GStr, Properties );
	}
  DlgKill( Dlg );

}  // ForSetProperties

int ForGetProperties( struct TForProperties RForP ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 17-Jan-97  14:45

  Function: Get the specific Language Properties for the current file.
  Entry   : struct rCP    - A structure to fill with the Properties.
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

  if ( Svl( Properties ) != 0 ) {
    RForP.Language = Language;
    RForP.Options  = Parse_Int( _for_prop_Options, Properties );
    RForP.EolCol   = Parse_Int( _for_prop_EolCol, Properties );
    Result = true;
	}
	else {
    RForP.EolCol   = 41;
    RForP.Options  = _for_opt_ParenHi | _for_opt_EolCmtAdj;
	}
  return ( Result );

}  // ForGetProperties

void F77InitMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Jan-97  16:14

  Function: Sets the FORTRAN-77 Language construct matching globals.
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( Length( Global_Str( "!F77MatchExtra" ) ) == 0 ) {
		// Set word begin/end characters
    Set_Global_Str( "!F77MatchExtra",
        "B=+&*)" + _for_whitespace +
        "E=(" + _for_whitespace +
				"D=|" );
		// Set begin construct patterns
    Set_Global_Str( "!F77MatchBegPat",
      	"(" +                          // ( matching
            "F=1" +
          	"B=|(|" +
          	"M=" +
          	"E=|)|" +
          	"X=[()]" +
      	"THENELSE" +
            "F=0" +
          	"B=|THEN|" +
          	"M=|ELSE|" +
          	"E=|ELSEIF|ELSE IF|ENDIF|END IF|" +
          	"X=(THEN)|(ELSEIF)|(ELSE IF)|(ELSE)|(ENDIF)|(END IF)" +
				"" );
		// Set end construct patterns
    Set_Global_Str( "!F77MatchEndPat",
      	")" +                          // ) matching
            "F=1" +
          	"B=|)|" +
          	"E=|(|" +
          	"X=[()]" +
      	"ENDIFEND IF" +
            "F=0" +
          	"B=|ENDIF|END IF|ELSEIF|ELSE IF|" +
          	"E=|THEN|" +
          	"X=(THEN)|(ELSEIF)|(ELSE IF)|(ENDIF)|(END IF)" +
				"" );
	}
}  // F77InitMatch

void F77Init( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Jan-97  16:13

  Function: Sets the FORTRAN-70 Language construct matching globals.
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  struct TForProperties RForP;
  struct TCommentChars RCC;

  str EolComment;

  ForGetProperties( RForP );            // Get Properties
  GetCommentChars( RCC );               // Get comment characters
	// Setup auto parentheses highlighting
  if ( RForP.Options & _for_opt_ParenHi ) {
    Key_To_Window( Ascii( ")" ), "LangCloseParen /LP=F77" );   // ")" key
	}
	else {
    Key_To_Window( Ascii( ")" ), "" );
	}
	// Setup eol comment support
  Key_To_Window( Ascii( RCC.szEolComment1 ), "" );
  Key_To_Window( Ascii( RCC.szEolComment2 ), "" );
  Key_To_Window( Ascii( RCC.szEolComment3 ), "" );
  Key_To_Window( Ascii( RCC.szEolComment4 ), "" );
  if ( RForP.Options & _for_opt_EolCmtAdj ) {
    if ( RCC.nEolColumn1 == 0 ) {
      Key_To_Window( Ascii( RCC.szEolComment1 ), "F77Cmt /C=" +
          RCC.szEolComment1 );
		}
    if ( RCC.nEOLColumn2 == 0 ) {
      Key_To_Window( Ascii( RCC.szEolComment2 ), "F77Cmt /C=" +
          RCC.szEolComment2 );
		}
    if ( RCC.nEOLColumn3 == 0 ) {
      Key_To_Window( Ascii( RCC.szEolComment3 ), "F77Cmt /C=" +
          RCC.szEolComment3 );
		}
    if ( RCC.nEOLColumn4 == 0 ) {
      Key_To_Window( Ascii( RCC.szEolComment4 ), "F77Cmt /C=" +
          RCC.szEolComment4 );
		}
	}
	// Setup auto label adjust support
  if ( RForP.Options & _for_opt_LabelAdj ) {
    Key_To_Window( Ascii( "0" ), "F77LabelAdj /C=0" );
    Key_To_Window( Ascii( "1" ), "F77LabelAdj /C=1" );
    Key_To_Window( Ascii( "2" ), "F77LabelAdj /C=2" );
    Key_To_Window( Ascii( "3" ), "F77LabelAdj /C=3" );
    Key_To_Window( Ascii( "4" ), "F77LabelAdj /C=4" );
    Key_To_Window( Ascii( "5" ), "F77LabelAdj /C=5" );
    Key_To_Window( Ascii( "6" ), "F77LabelAdj /C=6" );
    Key_To_Window( Ascii( "7" ), "F77LabelAdj /C=7" );
    Key_To_Window( Ascii( "8" ), "F77LabelAdj /C=8" );
    Key_To_Window( Ascii( "9" ), "F77LabelAdj /C=9" );
	}
	else {
    Key_To_Window( Ascii( "0" ), "" );
    Key_To_Window( Ascii( "1" ), "" );
    Key_To_Window( Ascii( "2" ), "" );
    Key_To_Window( Ascii( "3" ), "" );
    Key_To_Window( Ascii( "4" ), "" );
    Key_To_Window( Ascii( "5" ), "" );
    Key_To_Window( Ascii( "6" ), "" );
    Key_To_Window( Ascii( "7" ), "" );
    Key_To_Window( Ascii( "8" ), "" );
    Key_To_Window( Ascii( "9" ), "" );
	}
	// Initialize construct matching patterns
	F77InitMatch( );

}  // F77Init

void F77Indent( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Jan-97  16:15

	Function: This macro will perform a smart indent when the <ENTER> key is
						pressed.  This macro is called by the macro CR.
						It checks for the keywords:
								IF DO & ELSE

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh    = Refresh;
  int OrgCol        = C_Col;
  int OrgLine       = C_Line;
  int SigCharFound;
  int T_Col;
  int Jx;
  int InEolCmt;
  int InContLine;
  int DoIndent;
  int Ti;

  str C_Str;
  str TStr;
  str SStr;
  str Cmt_Str;

  char SigChar;

  struct TCommentChars RCC;

  Refresh = false;
  if ( Insert_Mode == false ) {
		// Not inserting a line, go to the first word on the next line
    Cr;
    First_Word;
    goto Exit;
	}
  GetCommentChars( RCC );               // Get comment characters
  if ( Jx = ( GetStatusAtCursor( ) & _gsac_EolComments ) ) {
    switch ( Jx ) {
      case _gsac_EolCmt1 :
        Jx = RCC.nEolColumn1;
				break;

      case _gsac_EolCmt2 :
        Jx = RCC.nEolColumn2;
				break;

      case _gsac_EolCmt3 :
        Jx = RCC.nEolColumn3;
				break;

      case _gsac_EolCmt4 :
        Jx = RCC.nEolColumn4;
				break;
		}
    if ( Jx == 1 ) {
			// In a full line comment, go to column 7
      Cr;
      Goto_Col( 7 );
      goto Exit;
		}
	}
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
//DebugLog( 1, "For_Ind", "%d %d %s", C_Line, C_Col, cur_char );
  SigChar = Cur_Char;
  Goto_Mark;
  Mark_Pos;
	// Find first statement on current line and set indent level
  First_Word;
  if ( C_Col < 7 ) {
    Goto_Col( 7 );
    if ( !At_Eol ) {
      Forward_Till_Not( _for_whitespace );
		}
	}
  T_Col = C_Col;
  if ( OrgCol < T_Col ) {
    T_Col = OrgCol;
    Goto_Col( T_Col );
	}
  Set_Indent_Level;
	// Get first statement
  C_Str = Caps( Remove_Space( Get_Word( _for_word_Delim ) ) );
	// Get next word
  if ( !At_Eol && XPos( Cur_Char, _for_whitespace, 1 ) ) {
    Right;
    TStr = Caps( Get_Word( _for_whitespace ) );
	}
	else {
    TStr = "";
	}
  Goto_Mark;
  Mark_Pos;
  InContLine = 0;
  DoIndent = false;
  if ( C_Str != "IF" ) {
		// Check if in continuation line
    Goto_Col( 6 );
    while ( !XPos( Cur_Char, _for_whitespace, 1 ) && ( C_Line != 1 ) ) {
      ++InContLine;
      Up;
		}
	}
  if ( InContLine ) {
		// Position to first statement
    Right;
    if ( !At_Eol ) {
      Forward_Till_Not( _for_whitespace );
		}
    Mark_Pos;
    SStr = Caps( Remove_Space( Get_Word( _for_word_Delim ) ) );
//DebugLog( 1, "For_Ind", "%d %d %s", InContLine, C_Col, SStr );
    if ( XPos( " " + SStr + " ", " ELSE IF DO ", 1 ) ) {
      switch ( SStr ) {
				case "ELSE" :
          if ( !At_Eol ) {
            Forward_Till_Not( _for_whitespace );
					}
          SStr = Caps( Remove_Space( Get_Word( _for_word_Delim ) ) );
//DebugLog( 1, "For_Ind", "%d %s", C_Col, SStr );
          if ( SStr != "IF" ) {
            Pop_Mark;
						break;
					}

				case "IF" :
          Forward_Till( "(" );
          Jx = LangDoMatch( "F77", "(", "/NM=1/LS=" + str( InContLine + 1 ) );
          if ( Jx == 0 ) {
//DebugLog( 1, "For_Ind", "%d %d %d", Jx, OrgLine, C_Line );
            T_Col = C_Col;
            Jx = OrgLine - C_Line;
            while ( C_Line < OrgLine ) {
              Down;
						}
            Eol;
            call SkipEolComment;
            while ( XPos( Cur_Char, _for_whitespace, 1 ) ) {
              Left;
						}
            if ( ( Cur_Char != ")" ) || Jx || ( T_Col != C_Col )  ) {
              if ( !XPos( Cur_Char, _for_sig_Chars, 1 ) ) {
								if ( find_text( "THEN", 1, _BACKWARD ) ) {
                  DoIndent = true;
								}
                SigChar = "";
                Goto_Mark;
                Set_Indent_Level;
								break;
							}
						}
					}
          SigChar = ",";

				default:
          Pop_Mark;
			}
		}
		else {
      if ( !XPos( SigChar, _for_sig_Chars, 1 ) ) {
        Goto_Mark;
        Set_Indent_Level;
			}
			else {
        Pop_Mark;
			}
		}
	}
  Goto_Mark;
  Cr;
//DebugLog( 1, "For_Ind", "%d [%s][%s]", C_Col, SigChar, C_Str );
  if ( XPos( SigChar, _for_sig_Chars, 1 ) ) {
    Mark_Pos;
		// Add continuation character
    Insert_Mode = false;
    Goto_Col( 6 );
    Text( _for_cont_Char );
    Insert_Mode = true;
    Goto_Mark;
	}
  else if ( !InContLine ) {
    if ( C_Col < 7 ) {
      Goto_Col( 7 );
		}
    if ( ( T_Col != OrgCol ) && ( Svl( C_Str ) != 0 ) ) {
      switch ( C_Str ) {
				case "DO" :
          DoIndent = true;
					break;

				case "ELSE" :
          if ( TStr != "IF" ) {
            DoIndent = true;
						break;
					}

				case "IF" :
          DoIndent = true;
          Mark_Pos;
          Up;
          Goto_Col( 7 );
          Forward_Till( "(" );
          Jx = LangDoMatch( "F77", "(", "/NM=1/LS=1" );
          if ( Jx == 0 ) {
            Eol;
            call SkipEolComment;
            while ( XPos( Cur_Char, _for_whitespace, 1 ) ) {
              Left;
						}
            if ( XPos( Cur_Char, ")" + _for_sig_Chars, 1 ) ) {
              Jx = true;
						}
						else {
              if ( !Find_Text( "THEN", 1, _backward ) ) {
                DoIndent = false;
							}
						}
					}
          if ( Jx ) {
            Goto_Mark;
            T_Col = C_Col;
            Insert_Mode = false;
            Goto_Col( 6 );
            Text( _for_cont_Char );
            Insert_Mode = true;
            Goto_Col( T_Col );
            Mark_Pos;
					}
          Goto_Mark;
					break;
			}
		}
	}
  if ( DoIndent ) {
    Indent;
	}

Exit:
  Refresh = SavRefresh;
	return ( );


	// *** Internal subroutines ***


SkipNoise:
	/* Here we look for the nearest preceding nonblank character.  If it is a
	 * closing comment then we find the nearest opening comment and continue.
	 */
  SigCharFound = false;
	do {
    call SkipEolComment;
  } while ( GetStatusAtCursor( ) & _gsac_EolComments );
  Left;
  while ( Find_Text( "[^ \t\xFF]", 0, _regExp | _backward ) ) {
    if ( ( C_Line == 1 ) && ( C_Col == 1 ) ) {
			// At top of file so get out
			break;
		}
    if ( Jx = ( GetStatusAtCursor( ) & _gsac_Comments ) ) {
			// In a comment
      switch ( Jx ) {
        case _gsac_BlkCmt1 :
          Cmt_Str = RCC.szCloseComment1;
          InEolCmt = false;
					break;

        case _gsac_BlkCmt2 :
          Cmt_Str = RCC.szCloseComment2;
          InEolCmt = false;
					break;

        case _gsac_EolCmt1 :
          Cmt_Str = RCC.szEolComment1;
          InEolCmt = true;
					break;

        case _gsac_EolCmt2 :
          Cmt_Str = RCC.szEolComment2;
          InEolCmt = true;
					break;

        case _gsac_EolCmt3 :
          Cmt_Str = RCC.szEolComment3;
          InEolCmt = true;
					break;

        case _gsac_EolCmt4 :
          Cmt_Str = RCC.szEolComment4;
          InEolCmt = true;
					break;
			}
      if ( InEolCmt ) {
        // Find the Eol comment characters
        Jx = Find_Text( Cmt_Str, 1, _backward );
			}
			else {
				// Find the opening block comment chars
        Jx = ( LangDoMatch( "F77", Cmt_Str, "/NM=1/IC=0" ) == 0 );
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


SkipEolComment:
  if ( Ti = ( GetStatusAtCursor( ) & _gsac_EolComments ) ) {
    switch ( Ti ) {
      case _gsac_EolCmt1 :
        Ti = RCC.nEolColumn1;
        Cmt_Str = RCC.szEolComment1;
				break;

      case _gsac_EolCmt2 :
        Ti = RCC.nEolColumn2;
        Cmt_Str = RCC.szEolComment2;
				break;

      case _gsac_EolCmt3 :
        Ti = RCC.nEolColumn3;
        Cmt_Str = RCC.szEolComment3;
				break;

      case _gsac_EolCmt4 :
        Ti = RCC.nEolColumn4;
        Cmt_Str = RCC.szEolComment4;
				break;
		}
    if ( Ti == 0 ) {
			// Search backward for starting of comment
      Find_Text( Cmt_Str, 1, _backward );
      Left;
		}
    else
    {
      goto_col(ti);
      left;
    }
	}
	ret;

}  // F77Indent

void _F77GetMatchPat( )
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:10

  Function: Locate and return a special pattern to match for FORTRAN-77.

  Entry   : Begin and end char strings as stored in the !F77MatchExtra global

  Exit    : Return_Str  - Pattern to match or "" if a special pattern not found
            g_LangInCmt - true when pattern starts in a comment

	Author	: Dan Hughes

               Copyright (C) 1998 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str Special = "()";
  str BChars = Parse_Str( _mtchBChars, MParm_Str );
  str EChars = Parse_Str( _mtchEChars, MParm_Str );
  str TStr;
  str Word2;
  str SStr;

  int StartInCmt;
  int Found;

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
    Mark_Pos;
    Found = false;
    TStr = Caps( Get_Word( EChars ) );
    if ( Cur_Char == " " ) {
      Mark_Pos;
      Right;
      Word2 = Caps( Get_Word( EChars ) );
      Goto_Mark;
		}
    if ( TStr == "ELSEIF" ) {
      TStr = "IF";
		}
    else if ( TStr == "ELSE" ) {
      if ( Word2 == "IF" ) {
        TStr = Word2;
        Right;
        Right;
			}
		}
    if ( TStr == "IF" ) {
      SStr = "[" + Make_Literal_X( BChars ) + "](IF)|(ELSE)|(THEN)";
      while ( Find_Text( SStr, 0, _regExp ) ) {
        if ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) {
          Right;
					continue;
				}
        SStr = Caps( Copy( Found_Str, 2, 4 ) );
        if ( SStr == "THEN" ) {
          TStr = "\x7F" + SStr + "\x7F";
          Right;
          Found = true;
				}
				break;
			}
		}
    if ( !Found ) {
      Goto_Mark;
      TStr = "";
		}
	}
  StartInCmt = GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String );
  if ( XPos( Cur_Char, Special, 1 ) ) {
    Mark_Pos;
    TStr = "\x7F" + Cur_Char + "\x7F";
	}
  g_LangInCmt = StartInCmt;
  Return_Str = TStr;

}  // _F77GetMatchPat

void F77Match( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 16-Jan-97  14:24

  Function: Find matching Language constructs for the FORTRAN-77 Language.
	Entry   : /HI=1    		- Highlight block
						/RC=1    		-	Restore cursor to original position
            /LS=x       - Limit scope of search to X number of lines
						/NM=1				- Display no messages
						/NA=1				- No check for abort

  Exit    : Return_Int
						 -1					- Search aborted
              0         - Match Found
              1         - No match Found

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  Return_Int = LangDoMatch( "F77", "", MParm_Str );

}  // F77Match

str F77FindTag(
    int Tag     = Parse_Int( "/TAG=", MParm_Str ),
    int SrchFwd = Parse_Int( "/F=", MParm_Str ),
    str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 14-Jan-97  17:30

	Function: Scans for FORTRAN-77 subroutines and funtions.
  Entry   : int tag       - When true will scan and tag functions, else
														will return the next/previous function.     (/TAG=)
            int srchFwd   - true to search for next function else search for
														previous function														(/F=)
            str ParmStr   - Additional parameters

  Exit    : str ( return_str )  The Found function name
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh = Refresh;
  int SrchDir    = _backward;
  int Found;

  str TStr;
	str	TagId[ 100 ];
	str	Object[ 40 ];
	str FindStr;
	str FindStr1;
//	str FindStr = "<TagFOR>";

	FindStr1 = "(subroutine)|(function)";
	FindStr = "^      .@" + FindStr1;

  Refresh = false;
	FindStr = ReTranslate( FindStr, 0 );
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
    TStr = Copy( Get_Line, C_Col, 255 );
    Find_Text( FindStr1, 1, SrchDir | _regExp );
    Object = Get_Word( _for_whitespace );
    Forward_Till( _for_whitespace );
    Forward_Till_Not( _for_whitespace );
    TagId = Get_Word( _for_whitespace + "{(" );
	}
	ret;

}  // F77FindTag

macro F77Cmt trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Jan-97  20:11

	Function: Auto adjust the end of line comments to the end of line column when
						enabled.  Can be called as a template macro.

	Entry   : /C=str				- The comment characters
						/A=1					- Auto adjust (Set when called from a template)

	Author	: Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str TStr = Parse_Str( "/C=", MParm_Str );

  int Adjust      = Parse_Int( "/A=", MParm_Str );
  int SavRefresh  = Refresh;
  int SavCol;
  int BlankLine;

  struct TForProperties RForP;

  Push_Undo;
  Refresh = false;

	// Emulate the typing overwrites block feature since this could be called
	// from a key assignement
  if ( typing_overwrites_block && !persistent_blocks ) {
    if ( CursorInBlock( true ) ) {
      delete_block;
    }
  }
  Mark_Pos;
  First_Word;
  SavCol = C_Col;
  BlankLine = At_Eol;
  Goto_Mark;
  if ( !Adjust ) {
    Adjust = At_Eol && !BlankLine;
	}
  if ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) {
		// In comment or quote skip adjustment and following space
    Adjust = false;
	}
  if ( Adjust ) {
    TStr += " ";
    ForGetProperties( RForP );
    if ( C_Col < RForP.EolCol ) {
      // Adjust only when character is before comment Adjust column
      if ( C_Col != SavCol ) {
        while ( Pos( Cur_Char, _for_whitespace ) && ( C_Col != 1 ) ) {
          Left;
				}
        if ( C_Col != 1 ) {
          Right;
				}
			}
      if ( C_Col < ( RForP.EolCol - 1 ) ) {
        Goto_Col( RForP.EolCol );
			}
			else {
        TStr = "  " + TStr;
			}
		}
	}
  Text( TStr );
  Refresh = SavRefresh;
  Pop_Undo;

}  // F77Cmt

macro F77LabelAdj trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Jan-97  20:11

  Function: Auto Adjust labels when a number is the only character on the line.
	Entry   : /C=str				- The current numeric character.
	Author	: Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str TStr = Parse_Str( "/C=", MParm_Str );

  int SavRefresh    = Refresh;
  int SavInsertMode = Insert_Mode;
  int BlankLine;

  Push_Undo;
  Refresh = false;

	// Emulate the typing overwrites block feature since this could be called
	// from a key assignement
  if ( Typing_Overwrites_Block && !Persistent_Blocks ) {
    if ( CursorInBlock( true ) ) {
      Delete_Block;
    }
  }
  Mark_Pos;
  First_Word;
  BlankLine = At_Eol;
  Goto_Mark;
  if ( BlankLine ) {
    Goto_Col( 1 );
    Insert_Mode = true;
	}
  Text( TStr );
  Insert_Mode = SavInsertMode;
  Refresh = SavRefresh;
  Pop_Undo;

}  // F77LabelAdj
