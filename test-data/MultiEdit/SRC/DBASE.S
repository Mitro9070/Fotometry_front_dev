macro_file DBase;
/******************************************************************************
														 Multi-Edit Macro File
                               03-Jul-97  13:52

  Function: Language support macros for dBase languages.

		DbaSetProperties	- Dialog to set language specific properties
		DbaGetProperties 	- Get the language specific properties
		DbaInitMatch			- Sets the language specifc construct matching globals
		DbaInit 					- Initializes language specific support
		DbaIndent					- Performs language specifec smart indent
		_DbaGetMatchPat		- Locate a language specific match pattern
		DbaMatch					- Performs language specific construct matching
		DbaFindTag				- Generate language specific tags

	Author  : Dan Hughes

  $Header: /MeWin32/Src/DBASE.S 2     4/09/98 3:19p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Dialog.sh
#include DbTools.sh
#include Language.sh
#include MeTags.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

// xBase language properties structure
structure TDbaProperties {
  str Language;
  int Options;
}

#define _dba_prop_Options       "/O="

// Options flag constants
#define _dba_opt_MatchHi        0x0001
#define _dba_Opt_ParenHi        0x0002

// Dialog field constants
#define id_MatchHiCB            1100
#define id_ParenHiCB            1101

void DbaSetProperties(
    str GStr    = Parse_Str( "/GSTR=", MParm_Str ),
    str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 17-Jan-97  14:40

	Function: Set dBase specific properties.  Should only be run by the
						LangSetProperties macro.

	Entry   : str gstr			- Name of global string containing properties (/GSTR=)
						str parmStr		- Misc parameters
							/L=str				- Language name to show on title bar

	Exit    : None

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str Properties = Global_Str( GStr );
  str Language   = Parse_Str( "/L=", ParmStr );

  int Options = Parse_Int( _dba_prop_Options, Properties );
  int Dlg;
  int X;
  int Y;

  if ( Svl( Language ) == 0 ) {
    Language = "DBase";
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
  DlgSetInt( Dlg, id_MatchHiCB, ( Options & _dba_opt_MatchHi ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Parenthesis closure highlight",
      dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_ParenHiCB, 0, "" );
  DlgSetInt( Dlg, id_ParenHiCB, ( Options & _dba_opt_ParenHi ) != 0 );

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
      Options |= _dba_opt_MatchHi;
		}
    if ( DlgGetInt( Dlg, id_ParenHiCB ) != 0 ) {
      Options |= _dba_opt_ParenHi;
		}
    Properties = _dba_prop_Options + str( Options );
    Set_Global_Str( GStr, Properties );
	}
  DlgKill( Dlg );

}  // DbaSetProperties

int DbaGetProperties( struct TDbaProperties RDbaP ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 17-Jan-97  14:45

	Function: Get the specific language properties for the current file.
  Entry   : struct RDbaP    - A structure to fill with the properties.
	Exit    : int
							True		- Properties filled from Db
							False		- Properties set to internal defaults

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
    RDbaP.Language = Language;
    RDbaP.Options  = Parse_Int( _dba_prop_Options, Properties );
    Result = true;
	}
	else {
    RDbaP.Options = _dba_opt_MatchHi | _dba_opt_ParenHi;
	}
  return ( Result );

}  // DbaGetProperties

void DbaInitMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the DBase Language construct matching globals.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  if ( Length( Global_Str( "!DbaMatchExtra" ) ) == 0 ) {
		// Set word begin/end characters
    Set_Global_Str( "!DbaMatchExtra",
      	"B=" + "\xFF\t " +
      	"E=" + "\xFF\t " +
				"D=" + "|" );
		// Set begin construct patterns
    Set_Global_Str( "!DbaMatchBegPat",
				"(" +                          // ( matching
						"F=1" +
						"B=|(|" +
						"M=" +
						"E=|)|" +
						"X=[()]" +
				"[" +                          // [ matching
						"F=1" +
						"B=|[|" +
						"M=" +
						"E=|]|" +
						"X=[\\[\\]]" +
				"{" +                         	// { matching
						"F=1" +
						"B=|{|" +
						"M=" +
						"E=|}|" +
						"X=[{}]" +
				"/*" +                         // /* matching
						"F=1" +
						"B=|/*|" +
						"M=" +
						"E=|*/|" +
						"X=(/\\*)|(\\*/)" +
				"IFELSEELSEIF" +             // if, elseif, else matching
            "F=0" +
						"B=|IF|" +
						"M=|ELSE|ELSEIF|" +
						"E=|ENDIF|" +
						"X=(ENDIF)|(IF)|(ELSE)|(ELSEIF)" +
				"TEXT" +                       // text matching
            "F=0" +
						"B=|TEXT|" +
						"M=" +
						"E=|ENDTEXT|" +
						"X=(ENDTEXT)|(TEXT)" +
				"DO CASECASEOTHERWISE" +     // do case, case, otherwise matching
            "F=0" +
						"B=|DO CASE|" +
						"M=|CASE|OTHERWISE|" +
						"E=|ENDCASE|" +
						"X=(ENDCASE)|(CASE)|(OTHERWISE)|(DO CASE)" +
				"DO WHILE" +          					// do while matching
            "F=0" +
						"B=|DO WHILE|" +
						"M=" +
						"E=|ENDDO|" +
						"X=(ENDDO)|(DO WHILE)" +
				"FOR" +                        // for matching
            "F=0" +
						"B=|FOR|" +
						"M=" +
						"E=|NEXT|" +
						"X=(NEXT)|(FOR)" +
				"#IFDEF#IFNDEF#ELSE" +       // #ifdef, #ifndef, #else matching
            "F=0" +
						"B=|#IFDEF|#IFNDEF|" +
						"M=|#ELSE|" +
						"E=|#ENDIF|" +
						"X=\\#(IFDEF)|(IFNDEF)|(ELSE)|(ENDIF)" +
				"" );
		// Set end construct patterns
    Set_Global_Str( "!DbaMatchEndPat",
				")" +                          // ) matching
						"F=1" +
						"B=|)|" +
						"E=|(|" +
						"X=[()]" +
				"]" +                          // ] matching
						"F=1" +
						"B=|]|" +
						"E=|[|" +
						"X=[\\[\\]]" +
				"}" +                          // } matching
						"F=1" +
						"B=|}|" +
						"E=|{|" +
						"X=[{}]" +
				"*/" +                         // */ matching
						"F=1" +
						"B=|*/|" +
						"E=|/*|" +
						"X=(/\\*)|(\\*/)" +
				"ENDIF" +                      // endif matching
            "F=0" +
						"B=|ENDIF|" +
						"E=|IF|" +
						"X=(IF)|(ENDIF)" +
				"ENDTEXT" +                    // endtext matching
            "F=0" +
						"B=|ENDTEXT|" +
						"E=|TEXT|" +
						"X=(TEXT)|(ENDTEXT)" +
				"ENDDO" +              				// enddo matching
            "F=0" +
						"B=|ENDDO|" +
						"E=|DO WHILE|" +
						"X=(DO WHILE)|(ENDDO)" +
				"ENDCASE" +              			// endcase matching
            "F=0" +
						"B=|ENDCASE|" +
						"E=|DO CASE|" +
						"X=(DO CASE)|(ENDCASE)" +
				"NEXT" +                       // next matching
            "F=0" +
						"B=|NEXT|" +
						"E=|FOR|" +
						"X=(FOR)|(NEXT)" +
				"#ENDIF" +                     // #endif matching
            "F=0" +
						"B=|#ENDIF|" +
						"E=|#IFDEF|#IFNDEF|" +
						"X=\\#(IFDEF)|(IFNDEF)|(ENDIF)" +
				"" );
	}
}  // DbaInitMatch

void DbaInit( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the DBase style Language construct matching globals.
  Entry   : None
  Exit    : None
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  struct TDbaProperties RDbaP;

  DbaGetProperties( RDbaP );
	// Setup auto parentheses highlighting
  if ( RDbaP.Options & _dba_opt_ParenHi ) {
    Key_To_Window( Ascii( ")" ), "LangCloseParen /LP=Dba" );   // ")" key
	}
	else {
    Key_To_Window( Ascii( ")" ), "" );
	}
	// Initialize construct matching patterns
	DbaInitMatch( );

}  // DbaInit

void DbaIndent( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-May-96  17:22

	Function: Perform smart indent for dBase when <ENTER> key is pressed.  Called
						by the Cr macro.

	Entry   : None
	Exit    : None
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh    = Refresh;
  int SavInsertMode = Insert_Mode;
  int OrgCol        = C_Col;
  int T_Col;
  int SigCharFound;
  int InEolCmt;
  int Jx;

  str C_Str;
  str S_Str;
  str TStr;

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
    if ( LangDoMatch( "Dba", TStr, "/NM=1/IC=0" ) == 0 ) {
      Right;
      Set_Indent_Level;
      Goto_Mark;
      Cr;
      goto Exit;
		}
    Goto_Mark;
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
  SigChar = Cur_Char;
  First_Word;                           // Go to the first word on the line
  Set_Indent_Level;                     // Set the indent level

  Goto_Mark;
  First_Word;                           // Go to the first word on the line
	// Get the current word, removing any extra space
  C_Str = " " + Remove_Space( Caps( Get_Word( "; (,{" ) ) ) + " ";
  Right;
  S_Str = " " + Remove_Space( Caps( Get_Word( "; (,{" ) ) ) + " ";
  Goto_Col( OrgCol );                   // Put cursor on original position
  Cr;

  if ( Svl( C_Str ) ) {
		// If DO CASE or DO WHILE indent
    if ( ( C_Str == " DO " ) && XPos( S_Str, " CASE WHILE ", 1 ) ) {
      Indent;
		}
		else {
      Jx = 0;
      Jx |= XPos( C_Str, " NEXT CASE OTHERWISE ", 1 );
      Jx |= ( XPos( " END", C_Str, 1 ) != 0 ) * 0x100;
      Jx |= ( XPos( " ELSE", C_Str, 1 ) != 0 ) * 0x200;
      if ( Jx ) {
				// Do undent processing
        if ( Jx & 0x200 ) {
          TStr = "ENDIF";
				}
        else if ( ( Jx & 0x0FF ) > 2 ) {
          TStr = "ENDCASE";
          Jx = 0;
				}
				else {
          TStr = "";
				}
        Mark_Pos;
        Up;
        First_Word;
        Mark_Pos;
        LangDoMatch( "Dba", TStr, "/NM=1" );
        if ( Jx == 0 ) {
          Insert_Mode = false;
          Indent;
          Insert_Mode = SavInsertMode;
				}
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
            T_Col = C_Col - Indent_Level;
            Goto_Col( Indent_Level );
            Del_Chars( T_Col );
					}
				}
        Goto_Mark;
        Goto_Col( Indent_Level );
			}
      // If the word is in this list then Indent
      if ( ( C_Col != OrgCol ) &&
          ( XPos( C_Str, " PROCEDURE FUNCTION FOR CASE OTHERWISE IF ", 1 ) ||
          XPos( " ELSE", C_Str, 1 ) ) ) {
        Indent;
			}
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
        Jx = ( LangDoMatch( "Dba", TStr, "/NM=1/IC=0" ) == 0 );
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

}  // DbaIndent

void _DbaGetMatchPat( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  10:48

  Function: Locate and return a special pattern to match for DBase languages.

  Entry   : Begin and end char strings as stored in the !DbaMatchExtra global

  Exit    : Return_Str  - Pattern to match or "" if a special pattern not found
            g_LangInCmt - true when pattern starts in a comment

	Author	: Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	str Special = "{}()[]/*";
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
  StartInCmt = GetStatusAtCursor( ) & ( _gsac_Comments | _GSAC_String );
  if ( XPos( Cur_Char, Special, 1 ) ) {
    Mark_Pos;
    TStr = Cur_Char;
    switch ( Cur_Char ) {
			case '/' :
        Right;
        if ( Cur_Char == '*' ) {
					StartInCmt = 1;
          TStr += Cur_Char;
				}
				else {
          Left;
          Left;
          if ( Cur_Char == '*' ) {
						StartInCmt = 1;
            TStr = Cur_Char + TStr ;
            Right;
						Pop_Mark;
            Mark_Pos;
            Left;
					}
					else {
            TStr = '';
					}
				}
				break;

			case '*' :
        Right;
        if ( Cur_Char == '/' ) {
					StartInCmt = 1;
          TStr += Cur_Char;
					Pop_Mark;
          Mark_Pos;
          Left;
				}
				else {
          Left;
          Left;
          if ( Cur_Char == '/' ) {
						StartInCmt = 1;
            TStr = Cur_Char + TStr ;
						Pop_Mark;
            Mark_Pos;
					}
					else {
            TStr = '';
					}
				}
				break;
		}
    TStr = "\x7F" + TStr + "\x7F";
	}
  g_LangInCmt = StartInCmt;
  Return_Str = TStr;

}  // _DbaGetMatchPat

void DbaMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Apr-96  09:55

  Function: Find matching Language constructs for DBase style languages.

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

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  str TStr = MParm_Str;

  struct TDbaProperties RDbaP;

  DbaGetProperties( RDbaP );
  if ( RDbaP.Options & _dba_opt_MatchHi ) {
    TStr += "/HI=1";
	}
  Return_Int = LangDoMatch( "Dba", "", TStr );

}  // DbaMatch

str DbaFindTag(
    int Tag     = Parse_Int( "/TAG=", MParm_Str ),
    int SrchFwd = Parse_Int( "/F=", MParm_Str ),
    str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Jan-97  12:53

	Function: Builds tags for xBase files.
  Entry   : int Tag       - When true will scan and Tag functions, else
														will return the next/previous function.     (/TAG=)
            int SrchFwd   - true to search for next function else search for
														previous function														(/F=)
            str ParmStr   - Additional parameters

  Exit    : str ( return_str )  The found function name
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int TRefresh = Refresh;
  int SrchDir  = _backward;
  int Found;
  int Jx;

  str TStr;
  str Object[ 40 ];
  str TagId[ 100 ];
  str FindStr;
  str Types;
  str EndClass;

  Refresh = false;
  if ( Tag ) {
    // Do Tag scan
    FindStr = "(proc)|(func)|(method)|(class)|(access)|(assign)";
    Types = " static init Exit ";
    EndClass = "(EndClass)|(end class)";
    Tof;
    SrchDir = 0;
    // mod to create a Tag from the .prg file name
    TagAddTag( Truncate_Extension( File_Name ), "FILE", File_Name )
    TagShowProgress( C_Line );
    while ( true ) {
      call Do_Search;
      if ( Found ) {
        TagAddTag( TagId, Object, TStr );
			}
			else {
				break;
			}
		}
	}
	else {
		// Do function find
    FindStr = "(proc)|(func)|(method)";
    if ( SrchFwd ) {
      SrchDir = 0;
		}
    call Do_Search;
	}
  Refresh = TRefresh;
  return ( return_str = TagId );

// **** Internal routines ****

Do_Search:
  while ( Found = Find_Text( FindStr, 0, SrchDir | _regExp ) ) {
    TagId = "";
    if ( Tag ) {
      TagShowProgress( C_Line );
		}
    if ( ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) == 0 ) {
			// Not in a comment or quote
      Jx = C_Col;
      First_Word;
      Object = lower( Get_Word( " \t\xFF{" ) );
      if ( XPos( " " + Object + " ", Types, 1 ) ) {
        Object += "_";
        Word_Right;
			}
      else if ( Object == "create" ) {
        Object = "";
        Word_Right;
			}
			else {
        Object = "";
        First_Word;
			}
      if ( Jx == C_Col ) {
        Object += Lower( Get_Word( " \t\xFF{" ) );
        Word_Right;
        TagId = Get_Word( " \t\xFF(" );
        Mark_Pos;
        First_Word;
        TStr = Get_Word( "" );
        Goto_Mark;
        if ( !SrchDir ) {
          if ( Object == "class" ) {
						// Skip to end of class definition
            Find_Text( EndClass, 0, _regExp );
					}
				}
				break;
			}
      Goto_Col( Jx );
		}
    if ( SrchDir ) {
      Left;
		}
		else {
      Right;
		}
	}
	ret;

}  // DbaFindTag
