macro_file C;
/******************************************************************************
														 Multi-Edit Macro File
															 04-Feb-97  15:19

	Function: Language support macros for C/C++ style and the CMac macro languages.

		CSetProperties 		- Dialog to set language specific properties
		CGetProperties 		- Get the language specific properties
		CInitMatch				- Sets the language specifc construct matching globals
		CInit 						- Initializes language specific support
		CIndent						- Performs language specific smart indent
		CIndentTmp				- Insert a language specific indent style template
		_CGetMatchPat			- Locate a language specific match pattern
		CMatch						- Performs language specific construct matching
		CFindTag					- Generate language specific tags

		CCloseBrace				-
		COpenBrace				-
		CCmt							-

	Author  : Dan Hughes

	$Header: /MeWin32/Src/c.s 10    4/09/98 3:16p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Win32.sh

#include Dialog.sh
#include DbTools.sh
#include Language.sh
#include Template.sh
#include MeTools.sh
#include MeTags.sh
#include RegExp.sh
#include C.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

// Properties dialog field constants
#define id_StyleFrame					500
#define id_StyleTxt1					501
#define id_StyleTxt2					502
#define id_StyleTxt3					503
#define id_StyleTxt4					504

#define id_IndentStyle				1002
#define id_EolCol							1003
#define id_ContInd						1004

#define id_MatchHiCB					1100
#define id_ParenHiCB					1101
#define id_BraceHiCB					1102
#define id_BraceAdjCB					1103
#define id_EolCmtAdjCB				1104
#define id_AutoCmtCB					1105
#define id_AutoEolCmtCB       1106      // DLS, Added define
#define id_TagDefinesCB				1107
#define id_BreakAdjCB					1108

void _CShowIndStyle(
		int Dlg = Parse_Int( "/DATAHANDLE=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Oct-95  15:47

	Function: Show the a sample of the indent selected indent style.  Only to be
						called by the CSetProperties macro. ( Internal Function )

	Entry   : int Dlg			- The data handle for the Properties dialog
	Exit    : None

							 Copyright (C) 1995 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Dlg ) {

		str TStr1[ 10 ];
		str TStr2[ 10 ];
		str TStr3[ 10 ];
		str TStr4[ 10 ];

		int Style;

    DlgSetFields( Dlg );
		Style = DlgGetInt( Dlg, id_IndentStyle );
		switch ( Style ) {
			case 1 :
				TStr1 = "if ( ) {";
				TStr2 = "  ++i;";
				TStr3 = "}";
				TStr4 = "";
				break;

			case 2 :
				TStr1 = "if ( )";
				TStr2 = "{";
				TStr3 = "  ++i;";
				TStr4 = "}";
				break;

			case 3 :
				TStr1 = "if ( )";
				TStr2 = "{ ++i;";
				TStr3 = "}";
				TStr4 = "";
				break;

			case 4 :
				TStr1 = "if ( )";
				TStr2 = "  {";
				TStr3 = "  ++i;";
				TStr4 = "  }";
				break;
		}
  	DlgSetStr( Dlg, id_StyleTxt1, TStr1 );
  	DlgUpdateCtrl( Dlg, id_StyleTxt1, 0 );

  	DlgSetStr( Dlg, id_StyleTxt2, TStr2 );
  	DlgUpdateCtrl( Dlg, id_StyleTxt2, 0 );

  	DlgSetStr( Dlg, id_StyleTxt3, TStr3 );
  	DlgUpdateCtrl( Dlg, id_StyleTxt3, 0 );

  	DlgSetStr( Dlg, id_StyleTxt4, TStr4 );
  	DlgUpdateCtrl( Dlg, id_StyleTxt4, 0 );
	}
}  // CShowIndStyle

void CSetProperties(
		str GStr 		= Parse_Str( "/GSTR=", MParm_Str ),
		str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:13

	Function: Set C/C++ specific properties.  Should only be run by the
						LangSetProperties macro.

	Entry   : str GStr			- Name of global string containing properties (/GSTR=)
						str ParmStr		- Misc parameters
							/L=str				- Language name to show on title bar
							/TD=1					- Show tag define option

	Exit    : None

               Copyright (C) 1998 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	str Properties = Global_Str( GStr );
	str Language	 = Parse_Str( "/L=", ParmStr );

	int ShowTag	 = Parse_Int( "/TD=", ParmStr );
	int IndStyle = Parse_Int( _c_prop_IndentStyle, Properties );
	int Options	 = Parse_Int( _c_prop_Options, Properties );
	int EolCol	 = Parse_Int( _c_prop_EolCol, Properties );
	int ContInd	 = Parse_Int( _c_prop_ContInd, Properties );
	int NumOpts	 = 9;
	int Dlg;
	int X;
	int Y;

	if ( Svl( Language ) == 0 ) {
		Language = "C";
	}
	if ( ShowTag ) {
		++NumOpts;
	}
	DlgCreate( Dlg );

	DlgAddCtrl( Dlg, dlg_Static, "&Indent style:",
			1, 1,
			0, 0,
			-1, 0, "" );
	DlgAddCtrl( Dlg, dlg_Choice, "0()1()2()3()",
			dlg_PosOffset + 32, dlg_PosOffset + 0,
			9, 0,
			id_IndentStyle, 0,
			"/CHANGEMAC=_CShowIndStyle" );
	DlgSetInt( Dlg, id_IndentStyle, IndStyle + 1 );

	DlgAddCtrl( Dlg, dlg_BlackFrame, "",
			dlg_PosOffset + 11, dlg_PosOffset + 0,
			15, 3,
			id_StyleFrame, 0, "" );

	DlgAddCtrl( Dlg, dlg_Static, "&Eol comment adjust column:",
			1, dlg_PosOffset + 1,
			0, 0,
			-1, 0, "" );
	DlgAddCtrl( Dlg, dlg_Integer, "",
			dlg_PosOffset + 32, dlg_PosOffset + 0,
			6, 0,
			id_EolCol, 0, "/MIN=0/MAX=" + str( max_Line_Length ) );
	DlgSetInt( Dlg, id_EolCol, EolCol );

	DlgAddCtrl( Dlg, dlg_Static, "&Continuation line indents:",
			1, dlg_PosOffset + 1,
			0, 0,
			-1, 0, "" );
	DlgAddCtrl( Dlg, dlg_Integer, "",
			dlg_PosOffset + 32, dlg_PosOffset + 0,
			6, 0,
			id_ContInd, 0, "/MIN=0/MAX=10" );
	DlgSetInt( Dlg, id_ContInd, ContInd );

	DlgAddCtrl( Dlg, dlg_GroupBox, "Options",
			1, dlg_PosOffset + 1,
			58, NumOpts,
			-1, 0, "" );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Match language structure highlight",
			dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
			id_MatchHiCB, 0, "" );
	DlgSetInt( Dlg, id_MatchHiCB, ( Options & _c_opt_MatchHi ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Parenthesis closure highlight",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_ParenHiCB, 0, "" );
	DlgSetInt( Dlg, id_ParenHiCB, ( Options & _c_opt_ParenHi ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Brace closure highlight",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_BraceHiCB, 0, "" );
	DlgSetInt( Dlg, id_BraceHiCB, ( Options & _c_opt_BraceHi ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Auto adjust brace closure",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_BraceAdjCB, 0, "" );
	DlgSetInt( DLg, id_BraceAdjCB, ( Options & _c_opt_BraceAdj ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "A&uto adjust eol comment",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_EolCmtAdjCB, 0, "" );
	DlgSetInt( Dlg, id_EolCmtAdjCB, ( Options & _c_opt_EolCmtAdj ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Outdent after \"break\"",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_BreakAdjCB, 0, "" );
  DlgSetInt( Dlg, id_BreakAdjCB, ( Options & _c_opt_BreakAdj ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "I&nsert * on <ENTER> in block comment",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_AutoCmtCB, 0, "" );
	DlgSetInt( Dlg, id_AutoCmtCB, ( Options & _c_opt_AutoCmt ) != 0 );

  // 4/3/96 2:06PM DLS: Add new control
  DlgAddCtrl( Dlg, dlg_CheckBox, "Au&to insert eol comment",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_AutoEolCmtCB, 0, "" );
  DlgSetInt( Dlg, id_AutoEolCmtCB, ( Options & _c_opt_AutoEolCmt ) != 0 );

	if ( ShowTag ) {
  	DlgAddCtrl( Dlg, dlg_CheckBox, "Ta&g #defines",
				dlg_PosOffset + 0, dlg_PosOffset + 1,
				0, 0,
      	id_TagDefinesCB, 0, "" );
  	DlgSetInt( Dlg, id_TagDefinesCB, ( Options & _c_opt_TagDefines ) != 0 );
	}

  DlgAddCtrl( Dlg, dlg_PushButton, "OK",
			1, dlg_PosOffset | dlg_Units | ( dlg_Units_HLine * 3 ),
			dlg_StanBtnWidth, 0,
			2001, dlgf_DefButton, "/R=1" );

  DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
			dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
			dlg_StanBtnWidth, 0,
			2000, 0, "/R=0" );

  DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
			dlg_PosOffset + dlg_StanBtnWidth + 25, dlg_PosOffset + 0,
			dlg_StanBtnWidth, 0,
			2002, 0, "/R=2" );

	DlgGetXY( Dlg, id_StyleFrame, X, Y );
	DlgAddCtrl( Dlg, dlg_Static, "",
			dlg_Units | X + 1, dlg_Units | Y,
			10, 0,
			id_StyleTxt1, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static, "",
			dlg_PosOffset + 0, dlg_PosOffset | dlg_Units | 8,
			10, 0,
			id_StyleTxt2, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static, "",
			dlg_PosOffset + 0, dlg_PosOffset | dlg_Units | 8,
			10, 0,
			id_StyleTxt3, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static, "",
			dlg_PosOffset + 0, dlg_PosOffset | dlg_Units | 8,
			10, 0,
			id_StyleTxt4, 0, "" );

	int Result = DlgExecute( Dlg, id_IndentStyle, Language + " Properties Setup",
               hc_Properties + Language, "/INITMAC=_CShowIndStyle", 0 );
	Return_Int = 0;
	if ( Result ) {
		Options = 0;
		if ( DlgGetInt( Dlg, id_MatchHiCB ) != 0 ) {
			Options |= _c_opt_MatchHi;
		}
		if ( DlgGetInt( Dlg, id_ParenHiCB ) != 0 ) {
			Options |= _c_opt_ParenHi;
		}
		if ( DlgGetInt( Dlg, id_BraceHiCB ) != 0 ) {
			Options |= _c_opt_BraceHi;
		}
		if ( DlgGetInt( Dlg, id_BraceAdjCB ) != 0 ) {
			Options |= _c_opt_BraceAdj;
		}
		if ( DlgGetInt( Dlg, id_EolCmtAdjCB ) != 0 ) {
			Options |= _c_opt_EolCmtAdj;
		}
		if ( DlgGetInt( Dlg, id_BreakAdjCB ) != 0 ) {
			Options |= _c_opt_BreakAdj;
		}
		if ( DlgGetInt( Dlg, id_AutoCmtCB ) != 0 ) {
			Options |= _c_opt_AutoCmt;
		}
    if ( DlgGetInt( Dlg, id_AutoEolCmtCB ) != 0 ) {
      Options |= _c_opt_AutoEolCmt;
		}
    if ( ShowTag && ( DlgGetInt( Dlg, id_TagDefinesCB ) != 0 ) ) {
      Options |= _c_opt_TagDefines;
		}
		IndStyle = DlgGetInt( Dlg, id_IndentStyle) - 1;
		Properties = _c_prop_EolCol + str( DlgGetInt( Dlg, id_EolCol ) ) +
				_c_prop_IndentStyle + str( IndStyle ) +
				_c_prop_Options + str( Options ) +
				_c_prop_ContInd + str( DlgGetInt( Dlg, id_ContInd ) );
		Set_Global_Str( GStr, Properties );
	}
	DlgKill( Dlg );

}  // CSetProperties

int CGetProperties( struct TCProperties RCP ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Oct-95  12:36

	Function: Get the specific language properties for the current file.
	Entry   : struct rCP		- A structure to fill with the properties.
	Exit    : int
							True		- Properties fill from Db
							False		- Properties set to internal defaults

							 Copyright (C) 1995 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = false;

	str Language;
	str Properties;
	str LanguageRec[ max_Line_Length ];

	if ( LangGetRecord( Language, LanguageRec ) == _noError ) {
		Properties = Parse_Str( "\x7F" + _db_lang_Properties + "=", LanguageRec );
	}
	RCP.Language = Language;
	if ( Svl( Properties ) != 0 ) {
		RCP.IndStyle 		= Parse_Int( _c_prop_IndentStyle, Properties );
		RCP.Options  		= Parse_Int( _c_prop_Options, Properties );
		RCP.EolCol   		= Parse_Int( _c_prop_EolCol, Properties );
		RCP.ContInd	 		= Parse_Int( _c_prop_ContInd, Properties );
		Result = true;
	}
	else {
		RCP.Options		= _c_opt_MatchHi | _c_opt_ParenHi | _c_opt_BraceAdj |
										_c_opt_EolCmtAdj | _c_opt_BreakAdj;
		RCP.IndStyle	= 0;
		RCP.EolCol   	= 41;
		RCP.ContInd	 	= 1;
	}
	return ( Result );

}  // CGetProperties

void CInitMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the C/C++ style language construct matching globals.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Length( Global_Str( "!CMatchExtra" ) ) == 0 ) {
		// Set word begin/end characters
		Set_Global_Str( "!CMatchExtra",
      	"B=" + " \t\xFF" +
      	"E=" + "* \t\xFF" +
				"D= " );
		// Set begin construct patterns
		Set_Global_Str( "!CMatchBegPat",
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
				"{" +                         // { matching
						"F=1" +
						"B= { " +
						"M=" +
						"E= } " +
						"X=[{}]" +
				"/*" +                         // /* matching
						"F=1" +
						"B= /* " +
						"M=" +
						"E= */ " +
						"X=(/\\*)|(\\*/)" +
				"#IFDEF#IFNDEF#IF#ELSE#ELIF" +  // #ifdef, #ifndef, #else matching
						"F=0" +
						"B= #IFDEF #IFNDEF #IF " +
						"M= #ELSE #ELIF " +
						"E= #ENDIF " +
						"X=\\#(IFDEF)|(IFNDEF)|(IF)|(ELSE)|(ELIF)|(ENDIF)" +
				"" );
		// Set end construct patterns
		Set_Global_Str( "!CMatchEndPat",
				")" +                          // ) matching
						"F=1" +
						"B= ) " +
						"E= ( " +
						"X=[()]" +
				"]" +                          // ] matching
						"F=1" +
						"B= ] " +
						"E= [ " +
						"X=[\\[\\]]" +
				"}" +                          // } matching
						"F=1" +
						"B= } " +
						"E= { " +
						"X=[{}]" +
				"*/" +                         // */ matching
						"F=1" +
						"B= */ " +
						"E= /* " +
						"X=(/\\*)|(\\*/)" +
				"#ENDIF" +                     // #endif matching
						"F=0" +
						"B= #ENDIF " +
						"E= #IFDEF #IFNDEF #IF " +
						"X=\\#(IFDEF)|(IFNDEF)|(IF)|(ENDIF)" +
				"" );
	}
}  // CInitMatch

void CInit( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the C/C++ style language specific settings.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	struct TCProperties RCP;

	CGetProperties( RCP );
	// Setup auto parentheses highlighting
	if ( RCP.Options & _c_opt_ParenHi ) {
		Key_To_Window( Ascii( ")" ), "LangCloseParen /LP=C" );  // ")" key
	}
	else {
		Key_To_Window( Ascii( ")" ), "" );
	}
	// Setup auto end brace highlighting
	if ( RCP.Options & ( _c_opt_BraceHi | _c_opt_BraceAdj ) ) {
    Key_To_Window( Ascii( "}" ), "CCloseBrace" );  // "}" key
	}
	else {
		Key_To_Window( Ascii( "}" ), "" );
	}
	// Setup auto open brace adjust
	if ( RCP.Options & ( _c_opt_BraceAdj ) ) {
		Key_To_Window( Ascii( "{" ), "COpenBrace" );  // "{" key
	}
	else {
		Key_To_Window( Ascii( "{" ), "" );
	}
	// Initialize construct matching patterns
  CInitMatch( );

}  // CInit

void CIndent( ) trans2
/******************************************************************************
																MULTI-EDIT MACRO

	Name: C_IND

	Description: Performs a smart indent each time the Carriage Return or Enter
	key is pressed.  Is called by the macro CR.

	Written by Todd M. Johnson and William M. Miller.

	The algorithm used is to look at the line-ending characters (ignoring
	comments, including C++ '//' comments, labels, and white space) for the
	current and preceding lines, then decide whether and how much to change the
	indentation from that of the current line.  In addition, if the CR was done
	inside a (C-style, / * * /) comment, the "line of asterisks" style of comment
	continuation is automatically supplied.

							 (C) Copyright 1992 by American Cybernetics, Inc.
 *****************************************************************************/
{
  int Outdent_Flag,
      Sig_Char_Found,
      In_Comment,                       // 1 = '/*' comment, 2 = '//' comment
      Curr_Ind,
      Start_Col,
      Start_Line,
      Cur_Char_Line,
      Curr_End_Char,
      Prev_End_Char,
      In_Struct,
      Mark_Count = 0,
      Junk,
      Match_Brace,
      Go_Match_Brace,
      Jx,
      Indent_Number,
      OldRefresh = refresh;
  int DelAutoCmt = false;
  int DoAutoEolCmt;
  int ShowMessage = !Parse_Int( "/NM=", MParm_Str );
  int AutoCmtStar;
	int BreakAdj;

  str LangPrefix = Remove_Space( Parse_Str( "/LP=", MParm_Str ) );

  char Orig_Char ;

  struct TCProperties RCp;

  if ( Insert_Mode == false ) {
		/* If a new line is not being created, just go to the indent level that was
		 * there before and get out. 10-03-90 TR
		 */
    Cr;
    First_Word;
    goto Mac_Exit;
	}
  CGetProperties( RCp );
  if ( Svl( LangPrefix ) == 0 ) {
		LangPrefix = "C";
	}
	// Number of times to indent after a line that does not have ';{}' at the end
	// and flag for outdenting after a closing brace
  Indent_Number = RCp.ContInd;
  switch ( RCp.IndStyle ) {
		case 0 :
		case 1 :
		case 2 :
      Outdent_Flag = false;
			break;

		case 3 :
      Outdent_Flag = true;
			break;
	}
	// Setup auto end of line comment flag
  if ( XPos( "/AEC=", MParm_Str, 1 ) ) {
    DoAutoEolCmt = Parse_Int( "/AEC=", MParm_Str );
  }
  else {
    DoAutoEolCmt = ( RCp.Options & _c_opt_AutoEolCmt );
  }
	/* If you want your end brace to line up with the first word of the
	 * line that the opening brace is on, then set Match_Brace to TRUE
	 */
  if ( XPos( "/ABC=", MParm_Str, 1 ) ) {
    Match_Brace = Parse_Int( "/ABC=", MParm_Str );
  }
  else {
    Match_Brace = RCp.Options & _c_opt_BraceAdj;
  }
  Go_Match_Brace = false;

	// Set outdent after break flag
	if ( XPos( "/ABRK=", MParm_Str, 1 ) ) {
		BreakAdj = Parse_Int( "/ABRK=", MParm_Str );
	}
	else {
		BreakAdj = RCp.Options & _c_opt_BreakAdj;
	}
  Messages = false;
  Refresh = false;
  {Mark_Pos; ++Mark_Count;}

	/* If we are before or at the first character of the first word of the line
	 * then leave the level the same for the line */
	start_col = c_col;
	start_line = c_line;
	first_word;
	if ( ( c_col >= start_col ) && !at_eol ) {
		set_indent_level;
		cr;
		goto mac_exit;
	}
	if ( ( C_Line != 1 ) && ( C_Col == 1 ) && At_Eol ) {
		// On a blank line, leave level the same
		Cr;
		goto Mac_Exit;
	}
  Orig_Char = Cur_Char;
	/* If we are at a directive command (#include or #define), get out */
  if ( Orig_Char == '#' ) {
    {Mark_Pos; ++Mark_Count;}
		Eol;
		Left;
		Jx = Cur_Char == "\\";
    First_Word;
    if ( Cur_Char == '#' ) {
      {Pop_Mark; --Mark_Count;}
      Set_Indent_Level;
			if ( Jx ) {
				Curr_Ind = Indent_Number;
				{Goto_Mark; --Mark_Count;}
				goto Do_Curs;
			}
      Goto_Col( Start_Col );
      Cr;
      goto Mac_Exit;
		}
    {Goto_Mark; --Mark_Count;}
	}
  Goto_Col( Start_Col );

  call Skip_C_Noise;

  // -------- Begin Change 3/27/96 10:26PM (from 01-06-94 11:32pm) DLS
	// If in_comment is 2, we are in a single line (double slash) comment.
	//  skip_c_noise leaves the cursor at the opening	'/'.
	//
  if ( DoAutoEolCmt && ( In_Comment == 2 ) ) {
    // Remember cursor position for later
    {Mark_Pos; ++Mark_Count;}
		// -------------------------------------------------------------------
    // Move three spaces right.
		//
    Right;
    Right;
    Right;
    if ( !At_Eol )  { // we want to insert the slashes below the last
      {Goto_Mark; --Mark_Count;}   // Back to the 1st slash
      Set_Indent_Level;            // This is the new indent level
      {Goto_Mark; --Mark_Count; }  // Back to where enter was pressed
      Cr;
      Text( "// " );
      goto Mac_Exit;
		}
		// -------------------------------------------------------------------
    // MOVE ONE TO THE LEFT, and see if we are still at EOL.
		//
    Left;
    if ( At_Eol ) {
      // -----------------------------------------------------------------
      // OK. We are at the end of a line which has nothing except the double
      // slashes (i.e. not even a space after them).  This means that the
      // user typed //<CR>.  We will insert a dashed-line separator on the
      // current line, insert a <CR>, and put new double-slashes on the
      // next line.
      //
      {Goto_Mark; --Mark_Count;}
      Set_Indent_Level;
      {Goto_Mark; --Mark_Count;}
      Text( ' ' );
      // -----------------------------------------------------------------
      // If you don't like dashed-line, comment out the while loop below!
      //
      while ( C_Col < 75 ) {
        Text( '-' );
      }
      Cr;
      Text( "// " );
      goto Mac_Exit;
		}
		// -------------------------------------------------------------------
    // We got a CR on a line with only slashes and one space.
    // This means that the user wants to delete them IF they were inserted
    // automatically.  If so, we should act as if CR was pressed on the
		// line above (i.e. delete this line entirely).
		// We will do all that, and also set the indent level
		//
    In_Comment = false;
		// -------------------------------------------------------------------
		// Determine if these were inserted automatically, by checking for slashes
    // immediately above these.  If there are, assume automatic slashes
    //
    Goto_Mark;                          // Get back to the 1st slash
    Mark_Pos;
    if ( C_Line != 1 ) {
      Up;
      if ( Cur_Char == '/' ) {
        Right;
        if ( Cur_Char == '/' ) {
          DelAutoCmt = true;            // Flag says 'we did it'
          Down;
          Del_Line;
          Up;
          Eol;
        }
      }
    }
    // -------------------------------------------------------------------
    // If we didn't delete some auto-slashes, then insert some!
    //
    if ( !DelAutoCmt ) {
      {Goto_Mark; --Mark_Count;}   // Back to the 1st slash
      Set_Indent_Level;            // This is the new indent level
      {Goto_Mark; --Mark_Count; }  // Back to where enter was pressed
      Cr;
      Text( "// " );
      goto Mac_Exit;
    }
    // -------------------------------------------------------------------
    // We deleted a line which only had automatically inserted slashes, and
    // the cursor is sitting at EOL of the line above it.  Perform indenting
    // as if we never saw the EOL comment!
    //
    {Pop_Mark; --Mark_Count;}     // Ignore the position of the 1st slash
    Pop_Mark;                     // pop the marker set on entry
    Mark_Pos;                     // replace it with the current position
    call Skip_C_NoiseX;  // no need to check to see if we're in a comment
	}
	// -------- End Change DLS.
	/*-------------------------------------------------------------------------*\
	| If the cursor is inside a comment, Skip_C_Noise leaves it at the opening  |
	| '/'.  We move one character right, to align with the '*', set the indent  |
	| level, do the carriage return, and insert a '* ' to form the line of      |
	| asterisks continuation.                                                   |
	\*-------------------------------------------------------------------------*/
  if ( In_Comment == 1 ) {
    Right;
    Set_Indent_Level;
    Right;
    while ( !At_Eol && ( XPos( Cur_Char, " \t\xFF", 1 ) != 0 ) ) {
      Right;
		}
    Start_Col = C_Col;
    {Goto_Mark; --Mark_Count;}
    Cr;

    if ( XPos( "/ACS=", MParm_Str, 1 ) ) {
      AutoCmtStar = Parse_Int( "/ACS=", MParm_Str );
    }
    else {
      AutoCmtStar = RCp.Options & _c_opt_AutoCmt;
    }
    if ( AutoCmtStar ) {
      Text( "* " );
		}
    Set_Indent_Level;
    goto Mac_Exit;
	}
	/* Here, we are at the top of the file, before any non-comment text.  We just
	 * put everything in column 1 in that case.
	 */
  if ( !Sig_Char_Found ) {
    Goto_Col( 1 );
    Set_Indent_Level;
    {Goto_Mark; --Mark_Count;}
    Cr;
    goto Mac_Exit;
	}
	/* Here we've found the nearest non-noise character.  There are four that
	 * specifically influence indentation decisions, so instead of carrying
	 * around a big string variable, we just save the index into a string of
	 * those four characters.  In addition, we find the first non-blank character
	 * on the line	to determine its indentation.  Furthermore, we check if that
	 * first character is a '}' (probably as a result of the '} name;' at the end
	 * of a structure, union, or enum definition) so we can know how much to
	 * indent later.
	 */
  Cur_Char_Line = C_Line;
//	if ( 1 == ( curr_end_char = pos( cur_char, ";{}" ) ) ) {
  if ( 1 == ( Curr_End_Char = Pos( Cur_Char, ";{}:\\" ) ) ) {
    if ( Find_Text( '{', 1, _backward ) ) {
      ++curr_End_Char;
		}
	}
  Jx = C_Col;                           // store the current column position
  First_Word;
  Set_Indent_Level;
	// Special processing if we have a lone '{' on a line
  if ( ( C_Col == Jx ) && ( Curr_End_Char == 2 ) ) {
    if ( 3 == RCp.IndStyle ) {
      Curr_Ind = 0;
		}
		else {
      Curr_Ind = 1;
		}
    {Goto_Mark; --Mark_Count;}
    goto Do_Curs;
	}
	// Special processing when using indent style 2 and the first char is a '{'
  if ( ( Cur_Char == '{' ) && ( RCp.IndStyle == 2 ) ) {
    Curr_Ind = 1;
    {Goto_Mark; --Mark_Count;}
    goto Do_Curs;
	}
  Curr_Ind = 0;
  Start_Col = C_Col;
  In_Struct = ( Cur_Char == '}' );

	//  Now we get the line ending for the preceding line.
  call Skip_C_NoiseX;  // no need to check to see if we're in a comment
  if ( Sig_Char_Found ) {
//		prev_end_char = pos( cur_char, ";{}" );
    Prev_End_Char = Pos( Cur_Char, ";{}:\\" );
	}
	else {
    Prev_End_Char = 1;                  // treat like semicolon
	}
  {Goto_Mark; --Mark_Count;}
	switch ( Curr_End_Char ) {

		case 1 :                            // semicolon
			// Nearest line-ending char was a semicolon.
			if ( Prev_End_Char == 0 ) {         // if continuation line then undent
				Curr_Ind -= Indent_Number;
			}
			else if ( BreakAdj ) {
				// Outdent after a break;
				Mark_Pos;
				First_Word;
				if ( Lower( Get_Word( " \t\xFF;" ) ) == "break" ) {
					--Curr_Ind;
				}
				Goto_Mark;
			}
			if ( Outdent_Flag & In_Struct ) {
				--Curr_Ind;
			}
			break;

		case 2 :                            // left brace
			// Nearest line-ending char was a left brace.
			++Curr_Ind;
			if ( Prev_End_Char == 0 ) {
				Curr_Ind -= Indent_Number;      // if continuation line then undent
			}
			break;

		case 3 :                            // right brace
			if ( Outdent_Flag ) {
				--Curr_Ind;
			}
			else if ( Match_Brace ) {
				if ( Cur_Char_Line == Start_Line ) {
					Go_Match_Brace = true;
				}
			}
			break;

		case 4 :                            // case statement
			++Curr_Ind;
			break;

		case 5 :                            // backslash
			break;

		default:
			/* If the line-ending character was none of the above, the new line will
			 * be a continuation line, indented Indent_Number times.  However, if the
			 * preceding line-ending character was not ';{}', we assume that the
			 * current line was already a continuation line and no further
			 * indentation is necessary.
			 */
			if ( Prev_End_Char != 0 ) {
				Curr_Ind += Indent_Number;
			}
	}

Do_Curs:
	/* Here we put the cursor at the correct column position, we set the indent
	 * level, return to the original position, and perform the carriage return.
	 */
  Jx = 0;
//	{goto_mark; --mark_count;}
  Cr;
  if ( Curr_Ind > 0 ) {
    while ( Jx < Curr_Ind ) {
      ++Jx;
      Indent;
		}
	}
	else {
    while ( Jx > Curr_Ind  ) {
      --Jx;
      Undent;
		}
	}
  Set_Indent_Level;

  if ( Go_Match_Brace && ( Orig_Char == '}' ) ) {
    Up;
    First_Word;
    {Mark_Pos; ++Mark_Count;}
//		LangDoMatch( "C", "", mparm_str );
    LangDoMatch( LangPrefix, "", MParm_Str );
    First_Word;
    Set_Indent_Level;
    {Goto_Mark; --Mark_Count;}
    First_Word;
    while ( C_Col > Indent_Level ) {
      Back_Space;
		}
    Down;
    if ( ShowMessage ) {
      Make_Message( "} undenting occurred." );
		}
	}

Mac_Exit:
  while ( Mark_Count > 0 ) {
    Pop_Mark;
    --Mark_Count;
	}
  Refresh = OldRefresh;
  Messages = true;
	return ( );


// **** Internal routine ****


Skip_C_NoiseX:
  if ( ( C_Line == 1 ) && ( C_Col == 1 ) ) {
    Sig_Char_Found = false;
		ret;
	}
  Left;
  goto Skip_C_Noise1;

Skip_C_Noise:
	/* This subroutine moves the cursor to the nearest preceding non-whitespace
	 * character.  If there is no such character (the cursor is at the top of the
	 * file), the variable sig_char_found will be FALSE; otherwise, it will be
	 * true.  The macro also sets the variable in_comment appropriately.
	 */

  if ( DoAutoEolCmt ) {
		// If we are doing 'automatic eol comment insertion', and
		// there is a '//' on this line, set in_comment to 2!
    if ( ( GetStatusAtCursor( ) & _gsac_EolComments ) != 0 ) {
      Goto_Col( 1 );
      while ( Find_Text( "//", 1, 0 ) ) {
        if ( GetStatusAtCursor( ) & _gsac_String ) {  // In quotes, skip
          Right;
          Right;
					continue;
				}
				break;
			}
      In_Comment = 2;
      Sig_Char_Found = false;
			ret;
    }
  }
	// Check if we are in a comment before we move
  In_Comment = GetStatusAtCursor( ) & _gsac_BlkComments;
  Left;
  {Mark_Pos; ++Mark_Count;}

  Jx = C_Line;
  if ( GetStatusAtCursor( ) & _gsac_BlkComments ) {
//		if ( LangDoMatch( "C", "*/", "/NM=1/IC=0" ) == 0 ) {
    if ( LangDoMatch( LangPrefix, "*/", "/NM=1/IC=0" ) == 0 ) {
      if ( In_Comment ) {
        {Pop_Mark; --Mark_Count;}
        In_Comment = 1;
        Sig_Char_Found = false;
				ret;
			}
      In_Comment = 0;
      if ( C_Line == Jx  ) {
        Left;
        {Pop_Mark; --Mark_Count;}
			}
			else {
        {Goto_Mark; --Mark_Count;}
			}
      goto Skip_C_Noise1;
		}
	}
  {Goto_Mark; --Mark_Count;}
  In_Comment = false;


Skip_C_Noise1:
	/*  The following code is a loop which skips over comments (including C++
	 * '//' comments) and labels, leaving the cursor on the nearest preceding
	 * non-noise character, if any.
   */
  while ( true ) {
    if ( ( XPos( '#', Get_Line( ), 1 ) > 0 ) ) {
      {Mark_Pos; ++Mark_Count;}
      First_Word;
      if ( Cur_Char == '#' ) {
        {Pop_Mark; --Mark_Count;}
				// If at a compiler directive, get out
        Sig_Char_Found = false;
				break;
			}
      {Goto_Mark; --Mark_Count;}
		}
    if ( ( C_Line == 1 ) && ( C_Col == 1 ) ) {
      Sig_Char_Found = false;
			break;
		}
		/* If there is a '//' on the line, we move the cursor before it and
		 * look some more.
		 */
    if ( ( GetStatusAtCursor( ) & _gsac_EolComments ) != 0 ) {
      Goto_Col( 1 );
      while ( Find_Text( "//", 1, 0 ) ) {
        if ( GetStatusAtCursor( ) & _gsac_String ) {  // In quotes, skip
          Right;
          Right;
					continue;
				}
				break;
			}
      if ( ( C_Col == 1 ) && ( C_Line == 1 ) ) {
        Sig_Char_Found = false;
				break;
			}
      Left;
      goto Skip_C_Noise1;
		}
		/* Here we look for the nearest preceding nonblank character.  If it is a
		 * '/', we check if the preceding character was an asterisk; if so, we
		 * search for the corresponding '/*' and try again.  If the character
		 * before the '/' was not '*', we have found a significant character and
		 * are done.
		 */
    if ( Find_Text( "[^\t ]", 1, _regExp | _backward ) ) {
      if ( Cur_Char == "/" ) {
        Left;
        if ( Cur_Char == "*" ) {
//					junk = LangDoMatch( "C", "*/", "/NM=1/IC=0" );
          Junk = LangDoMatch( LangPrefix, "*/", "/NM=1/IC=0" );
          Left;
          goto Skip_C_Noise1;
				}
        Right;
        Sig_Char_Found = true;
				break;
			}
			/* If the character we found was a colon, we have found a label.  We
		 	 * assume that the label was the first thing on the line and proceed to
			 * the end of the preceding line.  Any other character is significant.
			 */
      if ( Cur_Char == ":" ) {
        if ( C_Line == 1 ) {
          Eol;
          Cr;
          Goto_Col( 1 );
          Indent;
          Set_Indent_Level;
          goto Mac_Exit;
				}
				else {
					// Special test for a case statement
					Mark_Pos;
					First_Word;
					if ( Lower( Get_Word( " \t\xFF" ) ) == "case" ) {
						Goto_Mark;
						Sig_Char_Found = true;
						break;
					}
					Goto_Mark;
				}
        Up;
        Eol;
        goto Skip_C_Noise1;
			}
      Sig_Char_Found = true;
			break;
		}
		/* If we failed to find a nonblank character on the current line, and the
	 	 * cursor is on line 1, we failed to find a significant character;
		 * otherwise, we back up a line and try again.
		 */
    if ( C_Line == 1 ) {
      Sig_Char_Found = false;
			break;
		}
    Up;
    Eol;
	}
	ret;

}  // CIndent

void CIndentTmp(
		str Set  = Parse_Str( "/S=", MParm_Str ),
		str Name = Parse_Str( "/N=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 25-Oct-95  12:45

	Function: Insert the indent style template Name from the template set Set.
	Entry   : str Set     - The template set
						str Name		- The template name

							 Copyright (C) 1995 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	struct TCProperties RCP;

	CGetProperties( RCP );
	if ( RCP.IndStyle == 2 ) {
		Mark_Pos;
		First_Word;
		if ( Cur_Char == '{' ) {
      Word_Right;
			++g_TmpIndentCnt;
			Set_Global_Int( tmp_SavIndent + Str( g_TmpIndentCnt ), g_Original_Col );
			if ( C_Col > g_Original_Col ) {
				g_Original_Col = C_Col;
			}
		}
    Goto_Mark;
	}
	TmpExpand( Set, Name + str( RCP.IndStyle ) );

}  // CIndentTmp

void _CGetMatchPat( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  10:48

  Function: Called by LangDoMatch to locate and return a special pattern to
 						match for C/C++ style languages.

  Exit    : Return_Str  - Pattern to match or "" if a special pattern not found
            g_LangInCmt - True when pattern starts in a comment

	Author	: Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	str Special = "{}()[]/*";
	str TStr;

  int StartInCmt;

	if ( !XPos( Cur_Char, Special + '#', 1 ) ) {
		// If not a special character find one
		Goto_Col( 1 );
		while ( true ) {
			Forward_Till( "{}" );
			if ( XPos( Cur_Char, "{}", 1 ) ) {
				if ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) {
					Right;
					continue;
				}
			}
			break;
		}
		if ( At_Eol ) {
			Goto_Col( 1 );
			while ( true ) {
				Forward_Till( "()" );
				if ( XPos( Cur_Char, "()", 1 ) ) {
					if ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) {
						Right;
						continue;
					}
				}
				break;
			}
		}
	}
	StartInCmt = GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String );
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

}  // _CGetMatchPat

void CMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Apr-96  09:55

  Function: Find matching language constructs for C/C++ style languages.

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
	str TStr 			 = MParm_Str;
	str LangPrefix = Remove_Space( Parse_Str( "/LP=", MParm_Str ) );

	struct TCProperties RCP;

	CGetProperties( RCP );
	if ( Svl( LangPrefix ) == 0 ) {
		LangPrefix = "C";
	}
	if ( RCP.Options & _c_opt_MatchHi ) {
		TStr += "/HI=1";
	}
  Return_Int = LangDoMatch( LangPrefix, "", TStr );

} // CMatch

void CFindTag( ) trans2
/*-----------------09-17-91 03:25pm-----------------
 *    Must be called by TAG_BUILD.
 *	Generates tags for C and C++ files.  Tags the
 *  following:
 *
 * 			function
 *      template
 * 			struct
 *      union
 *      class
 *      #define (if "tag_c_defines" is TRUE)
 *      typedef
 *      enum
 *      global variables and types
 *      @METAG tag    (explicit tag)
 *
 *--------------------------------------------------*/
{
#DEFINE _KEY_STRING 				"{=1[=2==3;=4:=5(=6,=7"
#DEFINE _OPEN_CURLY_BRACE  	1
#DEFINE _OPEN_SQUARE_BRACE 	2
#DEFINE _EQUAL_SIGN        	3
#DEFINE _SEMI_COLON				 	4
#DEFINE _COLON             	5
#DEFINE _OPEN_PAREN        	6
#DEFINE _COMMA             	7

#DEFINE _KEY_STRING2 	"_CLASSDEF=50typedef=51extern=52static=53signed=54unsigned=55struct=100union=101enum=102class=103template=104inline=105volatile=56pascal=57const=58"

#DEFINE _CLASSDEF 		50
#DEFINE _TYPEDEF  		51
#DEFINE _EXTERN   		52
#DEFINE _STATIC   		53
#DEFINE _SIGNED   		54
#DEFINE _UNSIGNED 		55
#DEFINE _VOLATILE 		56
#DEFINE _PASCAL   		57
#DEFINE _CONST    		58
#DEFINE _STRUCT 			100
#DEFINE _UNION  			101
#DEFINE _ENUM   			102
#DEFINE _CLASS  			103
#DEFINE _TEMPLATE 		104
#DEFINE _INLINE   		105

	int savRefresh = refresh;
	int
			src_win = cur_window,
			jx,
			brace_count = 1,
			parm_pos = 0, parm_line = 0,
			char_pushed = FALSE,
			macro_done = FALSE,
			t_reg_exp_stat = reg_exp_stat,
			t_ignore_case = ignore_case,
			brace_count = 0,
			tte = tab_expand,
			mline,mcol,
			else_count = 0,
			parm_type, is_method,
//			saved_obj_line,                        // fix for format problems
			last_line,                             // formatting stuff
//			tag_c_defines = parse_int("/TD=", global_str("METAGS_CONFIG" ))
			tag_c_defines
			;

	char
			Current_Mac_Char;

	str
			current_parm = "",
			member_of[40],
			object_str[40],                        // added [40]
			saved_obj[40],                         // added to get global vars
			keywords[40] = '',                     // added to accumulate keywords
			saved_keywords[40] = '',               // added to accumulate keywords
			base_str,
			operator_set[20] = ":%^<>!-=+/|*&",
			tag_id[80],
			tmp_tag_id[80],  // new line
			tag_str,
			fn[80] = truncate_path( file_name )
			;

	struct TCProperties rCP;

	refresh = FALSE;
	reg_exp_stat = TRUE;
	ignore_case = TRUE;

	// Get Tag defines flag from C properties
	CGetProperties( rCP );
	tag_c_defines = ( rCP.options & _C_OPT_TagDefines ) != 0;

	current_parm = "";
	while ( !at_eof ) {
		call parse_next_parm;
	}
	reg_exp_stat = t_reg_exp_stat;
	ignore_case = t_ignore_case;
	refresh = savRefresh;
	return ( );

// **** Internal routines ****

parse_next_parm:
	{
		call get_next_parm;
		if ( xpos( current_parm, ';//{})', 1 ) ) {
			TagShowProgress( c_line );
			if ( current_parm == '//' ) {
				eol;
			}
			else if ( current_parm == '{' ) {
				left;
				call match;
				if ( !return_int ) {
					++brace_count;
				}
			}
		}
		else if ( str_char( current_parm, 1 ) == '#' ) {
			base_str = "";
			if ( Tag_C_Defines && ( ( Current_Parm == "#define" ) ||
					( Current_Parm == "# define" ) ) ) {
				if ( tag_c_defines ) {                  //
					object_str = current_parm;
					call get_next_parm;
					tag_id = current_parm;
					call process_tag;
				}                                       //
				call process_to_eol;                    //
			}
			else if ( current_parm == "#else" ) {
				call match_else;
			}
			if ( at_eof ) {														//TR This prevents getting
				ret;                                    //   hung in a loop
			}
			call process_to_eol;
		}
		else {
			base_str = "";
			call classify_parm;
			switch ( parm_type ) {
				case _CLASSDEF :
					call process_to_eol;
					break;

				case _STRUCT :
				case _UNION :
				case _ENUM :
				case _CLASS :
				case _TEMPLATE :
					object_str = current_parm;
				pstruct:
					saved_obj = object_str;
					call get_search_str;                      // Search string for beginning of structure
					call get_next_parm;                       //
					if ( current_parm != '{' ) {              // If function has a type
						do {                                    //
							tag_id = current_parm;                // Set possible type id
							call get_next_parm;                   //  and get next parameter.
						}                                       //
						while ( !at_eof &&                      // Search to end of definition
										!(xpos(current_parm,"{[=;:",  1))); // TMJ

						if(current_parm == ";")   // Check for forward defined class,
																			// don't tag it
						{
							if ( parm_type == _class )
							{
								ret;
							}
						}
						if ( current_parm == ":" ) {
							base_str = "\tBASE=";
							do {
								call get_next_parm;
								while ( !at_eof && ( ( current_parm == "public" ) ||
										( current_parm == "private" ) ||
										( current_parm == "protected" ) ||
										( current_parm == "virtual" ) ) )
								{
									call get_next_parm;
								}
								base_str += current_parm;  // Set base
								call get_next_parm;
								if ( current_parm == "," ) {
									base_str += ",";
								}
								else {
									break;
								}
							}
							while(!at_eof  && (current_parm != "{"));

							base_str += "";

							call process_tag2;                    // Process structure type
							while( !at_eof && (current_parm != "{"))
							{
								call get_next_parm;
							}
						}
						else if ( current_parm == '{' ) {       // type is defined so use
							object_str += '_type';                //
							call process_tag2;                    // Process structure type
							object_str = saved_obj;               // Restore object string
						}
						else if ( current_parm == ';' ) {     // Check for simple declaration
							call process_tag2;                    // Process if true and we are
							ret;                                  //  done.
						}
						else if ((parm_type == _struct) &&
									( current_parm == '=' )) {       // Check for init struct
							call PROCESS_INIT_STRUCT;
							ret;
						}
						else if ((parm_type == _struct) &&
								( current_parm == '[' )) {              // Check for array of
								call process_tag2;                      // structures
								call match_bracket;                     //
								call get_next_parm;                     //
								if ( current_parm == '[' ) {            // Check for doubly
									call match_bracket;                   //
									call get_next_parm;                   //
								}                                       //
								ret;
						}
					}
																									// Here for typeless struct

					if ( parm_type == _enum ) {
						call process_enum;
					}
					else {
						left;                                   // Find closing brace to
						call match;                             //  typeless structure.
					}
					call get_next_parm;                     // Get name of structure
					if ( current_parm == ';' ) {          // If type only, we are
						ret;                                //  done.
					}                                     //
					do {                                    //
						call get_search_str;                  // Search string for beginning of structure
						tag_id = current_parm;                // Set possible struct name
						call get_next_parm;                   //  and get next parameter.
						if(xpos(current_parm,"([=;,",1)) {
							object_str = saved_obj;
							if ( current_parm == '[' ) {              // Check for array of
								object_str += '_[]';                    //  structures
								call match_bracket;                     //
								call get_next_parm;                     //
								if ( current_parm == '[' ) {            // Check for doubly
									object_str += '[]';                   //  dimensioned array
									call match_bracket;                   //
									call get_next_parm;                   //
								}                                       //
								call process_tag2;                      // Process struct name
						//    call process_to_semi;                   // Process to end of struct
							}
							else if ( current_parm == '(' ) {       	// Check for procedure returning struct

								/* This currently does not identify typedefs of procedures
									 returning struct, union, etc.  If this is a typedef then
									 the ; represents a valid definition, otherwise it is only
									 a procedure prototype and is not kept. */

								object_str += '_proc';                  //
								left;                                   // Match parens
								call match;                             //
								call get_next_parm;                     //
								if ( current_parm != ';' ) {            // Use if not proc definition
									call process_tag2;                    //
									while ( ! at_eof && (current_parm != '{') ) { //
										call get_next_parm;                 // Process to end of proc
									}                                     //
									if( current_parm == '{') {            //
										left;
										call match;                         //
									}                                     //
								}                                       //

							}
							else if ((parm_type == _struct) &&
										( current_parm == '=' )) {       // Check for init struct
								call PROCESS_INIT_STRUCT;
							}
							else {
								call process_tag2;                      // Process struct name
			 //         call process_to_semi;                   // Process to end of struct
							}                                         //
						}
					}                                       //
					while ( !at_eof && !(current_parm == ";"));

					break;

				case _typedef :
					{
						object_str = current_parm;
						call get_next_parm;
						call  classify_parm;
						if( ( parm_type == _struct ) ||
								( parm_type == _union ) ||
								( parm_type == _enum ) ||
								( parm_type == _class )
								) {
							object_str += '_' + current_parm;
							goto pstruct;
						}
						while ( !at_eof &&	                      // added to allow typedefs
								( Current_Parm != ';' ) ) {	          // of arrays and
							if ( current_parm == '[' ) {            //
								call match_bracket;                   //
								call get_next_parm;                   //
								if ( current_parm == '[' ) {          //
									call match_bracket;                 //
									call get_next_parm;                 //
								}                                     //
							}
							else if ( !XPos( Current_Parm, '()', 1 ) ) { // procedures and
								Tag_Id = Current_Parm;                //
								call Get_Next_Parm;                   //
							}
							else if ( current_parm == '(' ) {     	//
								while ( !At_Eof && ( Current_Parm != ')' ) ) {
									tmp_tag_id = current_parm;          //
									call get_next_parm;                 //
								}                                     //
								call get_next_parm;                   //
								if ( current_parm == '(' ) {          // procedure pointer
									tag_id = tmp_tag_id;                //
									left;                               //
									call match;                         //
									call get_next_parm;                 //
								}                                     //
							}
							else {                                	//
								call get_next_parm;                   //
							}                                       //
						}                                         //
						call process_tag;                         // The following code allows
				 //   call process_to_semi;                   //  for processing of global
					}
					break;

				case _EXTERN :
					{
						call get_next_parm;                       //  procedures. An additional
						if( copy(current_parm,1,1) == '"')
						{
							call get_next_parm;
						}
						if ( current_parm == '{' ) {              //  adjustment was made for
     //         call skip_block;                    //  procedures returning a
						} else {                                  //  procedure pointer.
              goto proc_dec;
							call process_to_semi;                   // The check for '{' if extern
						}                                         //  is because of name mangling
					}
					break;

				case _STATIC :   // stuff in Borland C
						keywords += '_static';          // Setup up keyword prefix
						break;

				case _SIGNED :
						keywords += '_signed';          //  signed keyword
						break;

				case _INLINE :
						keywords += '_inline';
						break;

				case _UNSIGNED :
						keywords += '_unsigned';        //  unsigned keyword.
						break;

				case _PASCAL :
						keywords += '_pascal';
						break;

				case _VOLATILE :
						keywords += '_volatile';
						break;

				case _CONST :
						keywords += '_const';
						break;

				default:
       proc_dec:
						is_method = false;
																											// We have the beginning of
						saved_obj = current_parm + keywords;      //  a declaration at this point.
//						saved_obj_line = c_line;                  // When '-+=([{;,' is not object line.
						while( !at_eof &&                         // Outside while loop is for
									 (current_parm != ';') ) {          //  multiple declarations using ','.
							tag_id = current_parm;                  // We are doing a bunch of
							call get_search_str;
							call get_next_parm;                     //  hocus pocus here because
							if ( (current_parm == ';') ||           //  someone can declare an
									 (current_parm == ',') ) {          //  unsigned or signed int
								if ( str_char(keywords, 1) == '_' ) { //  without including 'int'.
									saved_obj = 'int' + keywords;       // Keywords will start with
								}
								else {	                              //  '_' if no data type
									saved_obj = keywords;               //  was declared in the
								}                                     //  statement.
							}                                       //
							while ( !at_eof &&                      // Pass up all the rest
										!xpos(current_parm, ':-+=([{;,', 1)) { // while keeping
								if ( current_parm == "::" ) {
									is_method = TRUE;
									member_of = tag_id;
								}
								else if ( current_parm == "operator") {
									if ( is_method ) {
										call get_next_parm;
										tag_id = member_of + "::" + current_parm;
										object_str = "operator_method";
										call process_tag;
										call skip_block;
										ret;
									}
								}
								tag_id = current_parm;                //  tag ID one parameter
								call get_search_str;
								call get_next_parm;                   //  behind.
							}
							                            //
							int parm_type2 = parse_int( "" + current_parm + "=", _key_string );

//							call get_search_str;
							if ( parm_type2 == _open_paren ) {      //
								saved_obj = saved_obj + '_proc';      //
//								mark_pos;                             //
//								goto_line(saved_obj_line);            //
//								first_word;                           //
//								tag_str = get_word('');               //
//								goto_mark;                            //
								left;
								call match;                           //TMJ 12-04-92 10:43am
								call get_next_parm;                   //
								if ( current_parm == '(' ) {          // returning procedure ptr
									saved_obj = saved_obj + '_*proc';   //
									tag_id = tmp_tag_id;                //
									left;                               //
									call match;                         //
									call get_next_parm;                 //
								}                                     //
								if ( current_parm != ';' ) {          //
									object_str = saved_obj;             //
									call process_tag2;                  //
									call skip_block;
								}
								else {	                              //
									keywords = '';                      //
								}                                     //
								break;                                //
							}
							else if (parm_type2 == _open_square_brace) {  // global variables
								object_str = saved_obj + '_[]';       //
								call match_bracket;                   //
								call get_next_parm;                   //
								if (current_parm == '[') {            //
									object_str = object_str + '[]';     //
									call match_bracket;                 //
									call get_next_parm;                 //
								}                                     //
								if (current_parm == ',') {            //
									saved_keywords = object_str;        //
									call process_tag;                   //
									keywords = saved_keywords;          //
								}
								else if ( current_parm == ';') {    	//
									call process_tag;                   //
									break;                              //
								}
								else if ( current_parm == '=') {    	// initialized array
									call process_tag;                   //
									call process_to_semi;               //
						 //     break;                              //
								}                                     //
							}
							else if (parm_type2 == _open_curly_brace) {  //
								left;                                 //
								call match;                           //
								break;                                //
							}
							else if (parm_type2 == _semi_colon) {   //
								object_str = saved_obj;               //
								call process_tag;                     //
								break;                                //
							}
							else if (parm_type2 == _equal_sign) {   // initialized variables
								object_str = saved_obj;               //
								call process_tag;                     //
								call process_to_semi;                 //
							}
							else if (parm_type2 == _colon) {       	// initialized variables
								object_str = saved_obj;               //
								call process_tag;                     //
								call process_to_semi;                 //
						 //   break;                                //
							}
							else if (parm_type2 == _comma) {       	// multiple declarations
								object_str = saved_obj;               //
								saved_keywords = object_str;          //
								call process_tag;                     //
								keywords = saved_keywords;            //
							}                                       //
							if ( current_parm != ";" ) {
								call get_next_parm;                   //
							}
						}                                         //
						keywords = "";
			}
		}                                           //
		ret;                                        //
	}

process_init_struct:
	{
		call process_tag2;                   // Process struct name
		call get_next_parm;                  // move past init code
		if( current_parm == '{') {
			left;
			call match;
			call get_next_parm;
		}
	}


skip_block:
	while ( !at_eof && (current_parm != '{') ) {
		call get_next_parm;
	}
	if( current_parm == '{') {
		left;
		call match;
	}
	ret;

																							//
match_else:
	{
		eol;
		++else_count;
		while( !at_eof && else_count ) {
			call get_next_parm;
			if( current_parm == "#ifdef" ) {
				++else_count;
			}
			else if ( current_parm == "#ifndef" ) {
				++else_count;
			}
			else if ( current_parm == "#if" ) {      	 // make usable for
				call get_next_parm;                      // "#if defined()" and
				if( (current_parm == "defined") ||       // "#if !defined()" and
						(current_parm == "!defined") ) {     // "#if ! defined()"
					++else_count;                          //
				}
				else if ( current_parm == "!" ) {      	 //
					call get_next_parm;                    //
					if ( current_parm == "defined") {      //
						++else_count;                        //
					}                                      //
				}                                        //
			}
			else if(current_parm == "#endif" ) {
				--else_count;
			}
		}
		ret;
	}


process_to_eol:
	{                                             // Process to end of line
		last_line = c_line;                         //  insuring that multiline
		do {                                        //  comments and line
			if ( current_parm == '/*' ) {             //  extenders allow the
				call do_comment;                        //  line to extend beyond
				last_line = c_line;                     //  an eol character
			}                                         //
			call get_next_parm2;                      //
		} while ( !at_eof && (last_line == c_line) ); //
		goto_line(last_line);                       //
		eol;                                        //
		left;                                       //
		if ( cur_char == '\' ) {                    //
			call next_line;                           //
			goto process_to_eol;                      //
		}
		else {	                                    //
			eol;                                      //
		}                                           //
		ret;                                        //
	}                                             //


process_to_semi:
	{
		while( !at_eof && (current_parm != ";") && (current_parm != ",")) {
			if( current_parm == "{" ) {
					left;
					call match;

        if (parm_type == _extern) {
					// special case for external prototypes
          ret;
        }
			}
			else if ( current_parm == "(" ) {
				left;
				call match;
			}
			else if ( current_parm  == "[" ) {
				call match_bracket;
			}
			call get_next_parm;
		}
		ret;
	}


process_enum:
	do {
		call get_next_parm;
		if( current_parm != "}") {
			tag_id = current_parm;
			object_str = "enum_item";
			call process_tag2;
			object_str = saved_obj;
			do {
				call get_next_parm;
			}
			while(!at_eof && !((current_parm == ",") || (current_parm == "}")));
		}
	} while(!at_eof && (current_parm != "}"));
	ret;


classify_parm:
	parm_type = parse_int( "" + current_parm + "=", _key_string2 );
	ret;


get_search_str:
	{
		mark_pos;
		first_word;
		tag_str = copy( get_line, c_col, 128 );
		goto_mark;
		ret;
	}


process_tag:
	{
		call get_search_str;

process_tag2:
		TagAddTag( tag_id, object_str, tag_str );
		keywords = '';                     // added keyword support
		ret;
	}


do_comment:
	if ( search_fwd( '{@*|47}||{|47@*}', 0 ) ) {
		if ( found_str == '|47*' ) {
			right;
			right;
			call do_comment;
		}
	}
	right;
	right;
	ret;


match_bracket:
	while ( ( current_parm != ']' ) && !at_eof ) {
		call get_next_parm;
		if ( current_parm == '[' ) {
			call match_bracket;
			call get_next_parm;
		}
	}
	ret;


mac_get_next_char:
	{
		again:
			if ( At_Eol ) {
				Current_Mac_Char = ' ';
				call Next_Line;
				Forward_Till_Not( " \t\xFF" );
				ret;
			}
			Current_Mac_Char = Cur_Char;
			Right;
		ret;
	}


get_next_parm:
	{
		mline = c_line;
		mcol = c_col;
		call get_next_parm2;
		if ( current_parm == '|47*' ) {
			call do_comment;
			goto get_next_parm;
		}
		ret;
	}


Get_Next_Parm2:
	{
		int End_Quote;
		char X_Char;

Parm_Again:
		Current_Parm = '';
		Forward_Till_Not( ' |9|255|12' );
		while ( At_Eol ) {
			call Next_Line;
			Forward_Till_Not( ' |9|255|12' );
			if ( At_Eof ) {
				ret;
			}
		}
		Current_Mac_Char = Cur_Char;
		Parm_Pos = C_Col;
		Right;
		Parm_Line = C_Line;
		if ( XPos( Current_Mac_Char, '{}()[];,',1 ) ) {
			Current_Parm = Current_Mac_Char;
			ret;
		}

		if ( Current_Mac_Char == '/' ) {
			Current_Parm = Current_Mac_Char;
			call Mac_Get_Next_Char;
			if ( Current_Mac_Char == '/' ) {
				Eol;
				goto Parm_Again;
			}
			if ( ( Current_Mac_Char == '*' ) || ( Current_Mac_Char == '=' ) ) {
				Current_Parm += Current_Mac_Char;
			}
			else {
				Left;
			}
			ret;
		}
		if ( Current_Mac_Char == '*' ) {
			Current_Parm = Current_Mac_Char;
			call Mac_Get_Next_Char;
			if ( ( Current_Mac_Char == '=' ) || ( Current_Mac_Char == '/' ) ) {
				Current_Parm += Current_Mac_Char;
			}
			else {
				Left;
			}
			ret;
		}
		if ( XPos( Current_Mac_char, Operator_Set, 1 ) ) {
			do {
				Current_Parm += Current_Mac_Char;
				if ( ( Current_Parm == '{' ) || ( Current_Parm == '}' ) ) {
					ret;
				}
				call Mac_Get_Next_Char;
			} while ( ( XPos( Current_Mac_Char, Operator_Set, 1 ) ) && !At_Eof );
			Left;
			ret;
		}
		if ( Current_Mac_Char == "'" ) {
			end_quote = false;
			do {
				Forward_Till( "'\\");
				if ( At_Eol ) {
					break;
				}
				else if(  Cur_Char == "'"  ) {
					right;
					break;
				}
				else if(  Cur_Char == "\\"  ) {
					right;
					right;
				}
			} while( !end_quote && !at_eof );
			if (!at_eof)
					goto parm_again;
		}
		else if ( Current_Mac_Char == '"' ) {
			end_quote = false;
			do {
				forward_till('"\');
				if (at_eol) {
					break;
				}
				else if ( Cur_Char == '"' ) {
					right;
					break;
				}
				else if( cur_char == '\' ) {
					right;
					right;
				}
			} while( !at_eof);
			if (!at_eof) {
				goto parm_again;
			}
		}
		else {
			Current_Parm = Current_Mac_Char + Get_Word( '|9{}, )([];|0|255|12''' + Operator_Set );
		}
		ret;
	}


Next_Line:
	{
		Down;
		Goto_Col( 1 );
		ret;
	}


match:
	{
	str  Str1[20],Str2[20],  Search_Str ;  /* Strings to match */

	int  Direction,    /* 1 = Search forward, 0 = backward */
					 B_Count,      /* Brace count.  0 = match found */
					 S_Res,        /* Result of last search */
					 pre_count,
					 JX;           /* General purpos */

Find_Match_Str:
		if( current_parm == '(' ) {
			str1 = '(';
			str2 = ')';
		}
		else {
			Str1 = '{';
			Str2 = '}';
		}

start_match:

	Search_Str = '[#"''/' + Str1 + Str2 + ']';

	Reg_Exp_Stat = True;
	Ignore_Case = True;					/* Ignore the search case */
	B_Count = 1;								/* Brace count starts at 1 */
	S_Res = 1;									/* Init search result to true */
	pre_count = 0;
															/* Tell the user what we're matching */

match_loop:     /* Main loop */

		if(  S_Res == 0  ) {           /* If the last search was a failure then exit */
			Goto Error_Exit;
		}

		if(  B_Count == 0  ) {         /* If brace count is zero then success */
			Goto Found_Exit;
		}

			/*   We are going to search not only for the match brace or paren, but
				 also for comments and double and single quotes */
		Right;
		while(  (NOT (At_EOL)) & ((Cur_Char == '|255') |
					(Cur_Char == '|9'))  ) {
			RIGHT;
		}
		S_Res = Search_Fwd( Search_Str, 0);

										/* If the search result was a failure then exit */
	if(  S_Res == 0  ) {
		Goto Error_Exit;
	}

	if( found_str == "#" ) {
		mark_pos;
		first_word;
		if( cur_char == "#" ) {
			pop_mark;
			found_str = get_word(" \t" );
			if(( found_str == "#ifdef" ) || (found_str == "#ifndef") ) {
				if( pre_count > 0 ) {
					++pre_count;
				}
			}
			else if (found_str == "#else" ) {
				if( pre_count == 0 )
					++pre_count;
			}
			else if( found_str == "#endif" ) {
				if( pre_count > 0 ) {
					--pre_count;
				}
			}
			else if (( found_str == "#define" ) && (tag_c_defines) ) {
				// This handles #define's imbedded in structs
				object_str = found_str;
				call get_next_parm;
				tag_id = current_parm;
				call process_tag;
				call process_to_eol;
//beep;
//make_message("os=[" + object_str + "] cp=[" + current_parm + "]");
//read_key;

			}
			eol;
		}
		else
			goto_mark;
		goto match_loop;
	}


	/* If we found the original string then up the count */
	if(  Found_Str == STR1  ) {
		if( pre_count == 0 )
			B_Count = B_Count + 1;
		Goto Match_Loop;
	}
	/* If we found the matching string then decrement the count */
	if(  Found_Str == STR2  ) {
		if( pre_count == 0 )
			B_Count = B_Count - 1;
		Goto Match_Loop;
	}

	/* If we found a single quote the match it  */
	if(  Found_Str == ''''  ) {
		Quote_Loop:
			RIGHT;
			S_Res = Search_Fwd('[\'']',0);
			if(  S_Res == 0  ) {
				Goto Error_Exit;
			}
			if(  Found_Str == '\'  ) {
				right;
				Goto Quote_Loop;
			}
			Goto Match_Loop;
	}

	/* If we found a double quote then match it */
	if(  Found_Str == '"'  ) {
		Quote_Loop2:
				RIGHT;
				S_Res = Search_Fwd('[\"]',0);
			if(  S_Res == 0  ) {
				Goto Error_Exit;
			}
			if(  Found_Str == '\'  ) {
				right;
				Goto Quote_Loop2;
			}
			Goto Match_Loop;
	}

	/* If we found a opening comment then match it */
	if(  (Found_Str == '/')  ) {
			Right;
			if(  (Cur_Char == '*')  ) {
				S_Res = Search_Fwd('@*/',0);
				right;                          // second right is in loop above
			} else if( cur_char == '/' ) {		// Handle possibility of C++ comments
				eol;
			} else {
				left;
			}
			Goto Match_Loop;
	}


error_exit:       /* We go here if no match was found */
	return_int = FALSE;
	goto Macro_Exit;


found_exit:       /* We go here if a match was found */
	right;
	return_int = TRUE;

macro_exit:
	ret;
	}
}  // CFindTag

void CCloseBrace( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-May-97  16:41

	Function: Set the indenting correctly when a closing brace is entered.
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int TRefresh = Refresh;
	int TSearch_Highlight;
	int BlankLine;
	int Jx;

	str LangPrefix = Remove_Space( Parse_Str( "/LP=", MParm_Str ) );

	struct TCProperties rCP;

	CGetProperties( rCP );
	if ( Svl( LangPrefix ) == 0 ) {
		LangPrefix = "C";
	}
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
	if ( ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) == 0 ) {
		// Not in a comment or a quote
		if ( BlankLine && ( rCP.Options & _c_opt_BraceAdj ) ) {
			Mark_Pos;
			LangDoMatch( LangPrefix, '}', "/NM=1/HI=0" + MParm_Str );
      // ------- 3/29/96 2:34PM-- (from 01-06-94 11:03pm DLS) --------------
      // This code (useful for for c_style=0) added so that if the open brace
      // appears on a line OTHER than the one that begins the statement, we
      // will find the REAL first line, by matching the parenthesis!
      if ( Find_Text( ')', 1, _backward ) ) {
				LangDoMatch( LangPrefix, "", "/NM=1" );
      }
			First_Word;
			Jx = C_Col;
			Goto_Mark;
			Goto_Col( Jx );
		}
	}
	Text( '}' );
	if ( rCP.Options & _c_opt_BraceHi ) {
		if ( ( GetStatusAtCursor( ) & _gsac_String ) == 0 ) {
			Left;
			LangDoMatch( LangPrefix, '}', "/RC=1" + MParm_Str + "/HI=1" );
			TSearch_Highlight = Search_Highlight;
			Right;
			Search_Highlight = TSearch_Highlight;
		}
	}
	Refresh = TRefresh;
	Pop_Undo;

}  // CCloseBrace

void COpenBrace( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 10-May-97  16:18

	Function: Set the indenting correctly when an opening brace is entered.
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int SavRefresh = Refresh;
	int BlankLine;
	int Jx;

	str LangPrefix = Remove_Space( Parse_Str( "/LP=", mparm_str ) );

	struct TCProperties rCP;

	CGetProperties( rCP );
	if ( Svl( LangPrefix ) == 0 ) {
		LangPrefix = "C";
	}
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
	if ( ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) == 0 ) {
		// Not in a comment or a quote
		if ( BlankLine ) {
			if ( rCP.Options & _c_opt_BraceAdj ) {
				Mark_Pos;
				Up;
				Eol;
        // This code (useful for for c_style=0) added so that if the open
				// brace appears on a line OTHER than the one that begins the
				// statement, we will find the REAL first line, by matching the
				// parenthesis!
        if ( Find_Text( ')', 1, _backward ) ) {
					LangDoMatch( LangPrefix, "", "/NM=1" );
        }
				First_Word;
				Jx = C_Col;
				Goto_Mark;
				Goto_Col( Jx );
				switch ( rCP.IndStyle ) {
					case 0 :
					case 1 :
					case 2 :
						break;

					case 3 :
						Indent;
						break;
				}
			}
		}
	}
	Text( '{' );
	Refresh = SavRefresh;
	Pop_Undo;

}  // COpenBrace

void CCmt( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Oct-95  20:11

	Function: Auto adjust the end of line comments to the end of line column when
						enabled.  Called from the template macro.

	Entry   : /C=str				- The comment characters.
	Author	: Dan Hughes

							 Copyright (C) 1995 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	str TStr = Parse_Str( "/C=", MParm_Str ) + " ";

	int SavRefresh 		= refresh;
	int SavInsertMode = Insert_Mode;
	int EndFunc				= false;
	int SavCol 				= 0;

	struct TCProperties RCP;

	CGetProperties( RCP );

	Push_Undo;
	Refresh = false;
	Insert_Mode = true;

	if ( RCP.Options & _c_opt_EolCmtAdj ) {
		Mark_Pos;
		First_Word;
		SavCol = C_Col;
		Goto_Mark;
		if ( C_Col != SavCol ) {
			while ( Pos( Cur_Char, " \t\xFF" ) && ( C_Col != 1 ) ) {
				Left;
			}
			if ( C_Col != 1 ) {
				Right;
			}
			if ( ( C_Col == 1 ) && ( Cur_Char == '}' ) ) {
				Right;
				if ( Length( RCP.Language ) != 0 ) {
					Rm( "LangFindFunc" );
					if ( Length( Return_Str ) != 0 ) {
						TStr += Return_Str;
						EndFunc = true;
					}
				}
			}
		}
		if ( C_Col < ( RCP.EolCol - 1 ) && !EndFunc ) {
			Goto_Col( RCP.EolCol );
		}
		else {
			TStr = "  " + TStr;
		}
		if ( XPos( "/*", TStr, 1 ) ) {
			TStr += " */";
			SavCol = 3;
		}
		else {
			SavCol = 0;
		}
	}
	Text( TStr );
	Goto_Col( C_Col - SavCol );
	Insert_Mode = SavInsertMode;
	Refresh = SavRefresh;
	Pop_Undo;

}  // CCmt

void C_BuildCmt( )
/* ******************************************************************************
																MULTI-EDIT MACRO

Name:	C_BUILDCMT

Description:	Builds a C comment block. (called by Language^Template)

							 (C) Copyright 1992 by American Cybernetics, Inc.
****************************************************************************** */
{
  int ic,    /*  the indent column  */
      jx,    /*  general purpose  */
      jk,    /*  general purpose  */
      ti     /*  temp insert mode  */
      ;
  int SavRefresh = Refresh;

  str TStr;   /*  general purpose  */
	str TimeStr;
	str sTime;

	push_undo;

  Refresh = False;
  ti = insert_mode;
	insert_mode = true;
	mark_pos;
	while ((get_line == "") && !at_eof) {
		down;
		first_word;
	}
	if (at_eof) {
		goto_mark;
		text("  */");
		left;
		left;
		left;
		goto exit;
	}
	set_indent_level;
	ic = c_col;

	if (ic == 1) {
		if (find_text("(", 1, 0)) {
			mark_pos;
			if (find_text(")", 0, 0)) {
				right;
				if (cur_char != ";") {
					goto_mark;
					goto build_header;
				}
			}
			goto_mark;
		}
	}

	Goto_Mark;
	Goto_Col( ic );

/* If you don't like the fancy comment construct with the time and date, simply
remove the comments off the following 5 lines, and a very simple comment will
be created.
	Text("  */");
	Left;
	Left;
	Left;
	Goto Exit;
*/
	jx = 0;
	while(  (c_col < 79) & (jx < 50)  ) {
		text('-');
		++jx;
	}
	jk = ic + (jx / 2) - 8;
	if(  jk < (ic + 2)  ) {
		jk = ic + 2;
	}
	goto_col( jk );
	Insert_Mode = False;

  GetProfileString( "intl", "sTime", ":", sTime, 2 );
	// Setup Current time string
  TimeStr  = Str_Del( Time, 6, 3);
  if ( XPos( sTime, TimeStr, 1 ) == 2 ) {
    TimeStr = Str_Del( Time, 5, 3 );
	}
	Text( Date + " " + TimeStr );
	Insert_Mode = True;
	Eol;

	rm('CIndent');
	Mark_Pos;
	rm('CIndent');

	jk = 0;
	while(  (jk < jx)  ) {
		text('-');
		++jk;
	}
  Text( "*/" );
	Goto_Mark;

  goto Exit;


Build_Header:
  First_Word;
  TStr = Get_Word( "(" );
  Goto_Mark;
	Goto_Col( 1 );
  Set_Indent_Level;
  Text( "/************************************************" );
//  Rm( "Cr" );
  Cr;
  Text( " *" );
  Jk = 24 - ( ( Svl( TStr ) + 8 ) / 2 );
  if ( Jk < 3 ) {
    Jk = 3;
	}
  Goto_Col( Jk );
  Text( "--- " + TStr + " ---" );
  Cr;
  Text( " *" );
  Cr;
  Text( " ***********************************************/" );
  Up;
  Eol;
  Indent;

Exit:
  Insert_Mode = Ti;
  Refresh = SavRefresh;
  Pop_Undo;

}  // C_BuildCmt

