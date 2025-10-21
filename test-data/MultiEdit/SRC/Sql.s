macro_file Sql;
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:43

	Function: Language support macros for SQL style languages.

		SqlSetProperties	- Dialog to set language specific properties
		SqlGetProperties 	- Get the language specific properties
		SqlInitMatch			- Sets the language specifc construct matching globals
		SqlInit 					- Initializes language specific support
		SqlIndent					- Performs language specifec smart indent
		SqlIndentTmp			- Insert a language specific indent style template
		_SqlGetMatchPat		- Locate a language specific match pattern
		SqlMatch					- Performs language specific construct matching
		SqlFindTag				- Generate language specific tags

		SqlCloseBrace			-
		SqlCmt						-

	Author  : Dan Hughes

 	$Header: /MeWin32/Src/Sql.s 2     4/09/98 3:24p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
#include Language.sh
#include Template.sh
#include DbTools.sh
#include Dialog.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

// SQL style language properties structure
structure TSQLProperties {
	str Language;
	int IndStyle;
	int ProcInd;
	int Options;
}
// SQL style properties field constants
#define _sql_prop_IndentStyle   "/IS="
#define _sql_prop_ProcIndent    "/PI="
#define _sql_prop_Options       "/O="

// SQL style properties options constants
#define _sql_opt_ParenHi        0x0001
#define _sql_opt_UndAfterEnd    0x0002
#define _sql_opt_Matchhi        0x0004


// Properties dialog field constants
#define id_StyleFrame						500
#define id_StyleTxt1						501
#define id_StyleTxt2						502
#define id_StyleTxt3						503
#define id_StyleTxt4						504

#define id_IndentStyle					1002
#define id_ProcIndent						1003

#define id_ParenHiCB						1101
#define id_UndAfterEndCB				1102
#define id_MatchHiCB						1103

void _SqlShowIndStyle(
	int Dlg 	 = Parse_Int( "/DATAHANDLE=", MParm_Str ),
	int Change = Parse_Int( "/CH=", MParm_Str ),
	int Focus	 = Parse_Int( "/FOCUS=", MParm_Str )
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:32

	Function: Show the a sample of the indent selected indent style.  Only to be
            called by the SQLSetProperties macro. ( Internal Function )

	Entry   : int Dlg			- The data handle for the Properties dialog
						int Change	- Set TRUE when called when entry changed
						int Focus		- Set TRUE when called and the field just got the Focus

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Dlg && ( Focus || Change ) ) {

		str TStr1[ 18 ];
		str TStr2[ 18 ];
		str TStr3[ 18 ];
		str TStr4[ 18 ];

		int Style;

    DlgSetFields( Dlg );
		if ( Parse_Int( "/PI=", MParm_Str ) ) {
			Style = DlgGetInt( Dlg, id_ProcIndent );
			switch ( Style ) {
				case 1 :
          TStr1 = "PROCEDURE";
          TStr2 = "BEGIN";
          TStr3 = "  CODE";
          TStr4 = "END";
					break;

				case 2 :
          TStr1 = "PROCEDURE";
          TStr2 = "  BEGIN";
          TStr3 = "    CODE";
          TStr4 = "  END";
					break;

				case 3 :
          TStr1 = "PROCEDURE";
          TStr2 = "  BEGIN";
          TStr3 = "  CODE";
          TStr4 = "  END";
					break;
			}
		}
		else {
			Style = DlgGetInt( Dlg, id_IndentStyle );
			switch ( Style ) {
				case 1 :
          TStr1 = "IF condition THEN";
          TStr2 = "  CODE";
          TStr3 = "END IF";
					TStr4 = "";
					break;

        case 2 :
          TStr1 = "IF condition THEN";
          TStr2 = "  CODE";
          TStr3 = "  END IF";
					TStr4 = "";
					break;

        case 3 :
          TStr1 = "IF condition THEN";
          TStr2 = "    CODE";
          TStr3 = "  END IF";
					TStr4 = "";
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
	}
	Return_Int = 0;

}  // _SqlShowIndStyle

void SqlSetProperties(
	str GStr 		= Parse_Str( "/GSTR=", MParm_Str ),
	str ParmStr = MParm_Str
	) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:11

  Function: Set SQL specific properties.  Should only be run by
						the LangSetProperties macro.

	Entry   : str GStr			- Name of global string containing properties (/GSTR=)
						str ParmStr		- Misc parameters
							/L=str				- Language name to show on title bar

	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	str Properties = Global_Str( GStr );
	str Language	 = Parse_Str( "/L=", ParmStr );

  int IndStyle   = Parse_Int( _sql_prop_IndentStyle, Properties );
  int ProcIndent = Parse_Int( _sql_prop_ProcIndent, Properties );
  int Options    = Parse_Int( _sql_prop_Options, Properties );
	int Dlg;
	int X;
	int Y;

	if ( Svl( Language ) == 0 ) {
    Language = "Sql";
	}
	DlgCreate( Dlg );

	DlgAddCtrl( Dlg, dlg_Static, "&Indent Style:",
			1, 1,
			0, 0,
			-1, 0, "" );
  DlgAddCtrl( Dlg, dlg_Choice, "0()1()2()",
			dlg_PosOffset + 26, dlg_PosOffset + 0,
			9, 0,
			id_IndentStyle, 0,
      "/CHANGEMAC=_SqlShowIndStyle //CH=1/FOCUSMAC=_SqlShowIndStyle" );
	DlgSetInt( Dlg, id_IndentStyle, IndStyle + 1 );

	DlgAddCtrl( Dlg, dlg_BlackFrame, "",
			dlg_PosOffset + 12, dlg_PosOffset + 0,
			20, 3,
			id_StyleFrame, 0, "" );

	DlgAddCtrl( Dlg, dlg_Static, "&Function indent Style:",
			1, dlg_PosOffset + 1,
			0, 0,
			-1, 0, "" );
	DlgAddCtrl( Dlg, dlg_Choice, "0()1()2()",
			dlg_PosOffset + 26, dlg_PosOffset + 0,
			9, 0,
			id_ProcIndent, 0,
      "/CHANGEMAC=_SqlShowIndStyle //CH=1//PI=1" +
      "/FOCUSMAC=_SqlShowIndStyle //PI=1" );
	DlgSetInt( Dlg, id_ProcIndent, ProcIndent + 1 );

	DlgAddCtrl( Dlg, dlg_GroupBox, "Options",
			1, dlg_PosOffset + 2,
			58, 4,
			-1, 0, "" );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Match Language structure highlight",
			dlg_PosOffset + 1, dlg_PosOffset + 1,
			0, 0,
			id_MatchHiCB, 0, "" );
  DlgSetInt( Dlg, id_MatchHiCB, ( Options & _sql_opt_Matchhi ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Parenthesis closure highlight",
			dlg_PosOffset, dlg_PosOffset + 1,
			0, 0,
			id_ParenHiCB, 0, "" );
  DlgSetInt( Dlg, id_ParenHiCB, ( Options & _sql_opt_ParenHi ) != 0 );

	DlgAddCtrl( Dlg, dlg_CheckBox, "&Undent After End",
			dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
			id_UndAfterEndCB, 0, "" );
  DlgSetInt( Dlg, id_UndAfterEndCB, ( Options & _sql_opt_UndAfterEnd ) != 0 );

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

	int Result = DlgExecute( Dlg, id_IndentStyle, Language + " Properties Setup",
               hc_Properties + Language, "/INITMAC=_SQLShowIndStyle", 0 );
	Return_Int = 0;
	if ( Result ) {
		Options = 0;
		if ( DlgGetInt( Dlg, id_MatchHiCB ) != 0 ) {
      Options |= _sql_opt_Matchhi;
		}
		if ( DlgGetInt( Dlg, id_ParenHiCB ) != 0 ) {
      Options |= _sql_opt_ParenHi;
		}
		if ( DlgGetInt( Dlg, id_UndAfterEndCB ) != 0 ) {
      Options |= _sql_opt_UndAfterEnd;
		}
		IndStyle 	 = DlgGetInt( Dlg, id_IndentStyle ) - 1;
		ProcIndent = DlgGetInt( Dlg, id_ProcIndent ) - 1;
    Properties = _sql_prop_IndentStyle + str( IndStyle ) +
        			 	 _sql_prop_ProcIndent + str( ProcIndent ) +
        				 _sql_prop_Options + str( Options );
		Set_Global_Str( GStr, Properties );
	}
	DlgKill( Dlg );

}  // SqlSetProperties

int SqlGetProperties( struct TSqlProperties RSqlP ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-95  13:46

	Function: Get the specific Language Properties for the current file.

  Entry   : struct RSqlP    - A structure to fill with the Properties.

	Exit    : int
							true		- Properties fill from Db
							false		- Properties set to internal defaults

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
  RSqlP.Language = Language;
	if ( Svl( Properties ) != 0 ) {
    RSqlP.IndStyle = Parse_Int( _sql_prop_IndentStyle, Properties );
    RSqlP.ProcInd  = Parse_Int( _sql_prop_ProcIndent, Properties );
    RSqlP.Options  = Parse_Int( _sql_prop_Options, Properties );
		Result = true;
	}
	else {
    RSqlP.IndStyle = 0;
    RSqlP.ProcInd  = 0;
    RSqlP.Options  = _sql_opt_ParenHi | _sql_opt_UndAfterEnd;
	}
	return ( Result );

}  // SqlGetProperties

void SqlInitMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:26

  Function: Sets the SQL Language construct matching globals.

  Author  : Dave Rutlidge, Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( Length( Global_Str( "!SqlMatchExtra" ) ) >= 0 ) {
		// Set word begin/end characters
    Set_Global_Str( "!SqlMatchExtra",
      	"B= \t\xFF" +
        "E= \t\xFF;" +
        "D=|" );
		// Set begin construct patterns
    Set_Global_Str( "!SqlMatchBegPat",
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
        "{" +                          // { matching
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
        "WHEN" +                       // when then
						"F=0" +
            "B=|WHEN|" +
            "M=" +
            "E=|THEN|" +
            "X=(WHEN)|(THEN)" +
        "IFDECLAREBEGINEXCEPTION" +  // if, block
						"F=0" +
            "B=|IF|DECLARE|BEGIN|" +
            "M=|ELSIF|EXCEPTION|" +
            "E=|END IF|END|" +
            "X=(IF)|(ELSIF)|(END IF)|(DECLARE)|(BEGIN)|(EXCEPTION)|(END)" +
        "WHILEFOR" +                  // for/while loops
						"F=0" +
            "B=|FOR|WHILE|" +
            "M=" +
            "E=|LOOP|" +
            "X=(FOR)|(WHILE)|(LOOP)" +
        "" );
		// Set end construct patterns
    Set_Global_Str( "!SqlMatchEndPat",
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
        "END IFEND" +                 // if, block
						"F=0" +
            "B=|END IF|END|" +
            "E=|IF|DECLARE|BEGIN|" +
            "X=(END IF)|(IF)|(DECLARE)|(BEGIN)|(END)" +

        "THEN" +                       // when then
						"F=0" +
            "B=|THEN|" +
            "E=|WHEN|" +
            "X=(WHEN)|(THEN)" +
        "LOOP" +                       // for/while loops
						"F=0" +
            "B=|LOOP|" +
            "E=|FOR|WHILE|" +
            "X=(FOR)|(WHILE)|(LOOP)" +
        "" );
	}
}  // SqlInitMatch

void SqlInit( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:23

  Function: Sets the SQL Style Language construct matching globals.

  Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	struct TSqlProperties RSqlP;

  SQLGetProperties( RSqlP );
	// Setup auto parentheses highlighting
	if ( RSqlP.Options & _sql_opt_ParenHi ) {
  	Key_To_Window( Ascii( ")" ), "LangCloseParen /LP=Sql" );  // ")" key
	}
	else {
		Key_To_Window( Ascii( ")" ), "" );
	}
	// Initialize construct matching patterns
  SqlInitMatch( );

}  // SqlInit

void SqlIndent( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:49

	Function: This macro will perform a smart indent when the <ENTER> key is
						pressed.  This macro is called by the macro CR.
	Entry   : `entry`
	Exit    : `exit`

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int	SavRefresh 		= Refresh;
	int OrgCol 		 		= C_Col;
	int SigCharFound;
	int IndentFlag;
	int OutdentFlag;
	int	Jx;
	int InEolCmt;

  str WStr = " PROCEDURE DECLARE BEGIN FOR IF ELSIF ELSE EXCEPTION ";
  str C_Str;          // Word to check for indent
	str TStr[ max_Line_Length ];

  char Found_Char;

  struct TSqlProperties RSqlP;
	struct TCommentChars RCc;

	Refresh = false;
	if ( Insert_Mode == false ) {
		// Not inserting a line, go to the first word on the next line
		Cr;
		First_Word;
		goto Exit;
	}
	GetCommentChars( RCc );               // Get comment characters
	if ( Jx = ( GetStatusAtCursor( ) & _gsac_BlkComments ) ) {
		// In a block comment
		switch ( Jx ) {
			case _gsac_BlkCmt1 :
				TStr = RCc.szCloseComment1;
				break;

			case _gsac_BlkCmt2 :
				TStr = RCc.szCloseComment2;
				break;
		}
		Mark_Pos;
    if ( LangDoMatch( "SQL", TStr, "/NM=1/IC=0" ) == 0 ) {
			Right;
			Set_Indent_Level;
			Goto_Mark;
			Cr;
			goto Exit;
		}
		Goto_Mark;
	}
	// Get Properties and setup flags
  SqlGetProperties( RSqlP );
  switch ( RSqlP.IndStyle ) {
    case 0 :
			IndentFlag  = true;
			OutdentFlag = true;
      break;

    case 1 :
      IndentFlag  = false;
      OutdentFlag = false;
      break;

    case 2 :
      IndentFlag  = true;
      OutdentFlag = true;
      break;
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
	Found_Char = Cur_Char;
	First_Word;                           // Go to the first word on the line
	Set_Indent_Level;      	              // Set the indent level

	Goto_Mark;
	First_Word;              							// Go to the first word on the line
	// Get the current word, removing any extra space
	C_Str = " " + Remove_Space( Caps( Get_Word( "; (,{" ) ) ) + " ";

  // This next bit of code gets the last character of the preceeding word
  if ( XPos( C_Str, " BEGIN ", 1 ) ) {  /* was " BEGIN ASM " */
		Mark_Pos;
		Goto_Col( OrgCol );
		Left;
		call SkipNoise;
		Found_Char = Cur_Char;
		Goto_Mark;
  }

	Goto_Col( OrgCol );                   // Put cursor on original position
	Cr;
	if ( Svl( C_Str ) ) {
		// If the word is in this list then indent
    if ( XPos( C_Str, " PROCEDURE DECLARE CREATE SELECT BEGIN WHEN FOR IF ELSIF ELSE EXCEPTION ", 1 ) ) {
      if ( XPos( C_Str, " BEGIN ", 1 ) ) {  /* was " BEGIN ASM " */
				if ( Found_Char != ";" ) {
          if ( RSqlP.IndStyle != 2 ) {
            Indent;
          }
				}
        else if ( RSqlP.ProcInd != 2 ) {
					Indent;
        }
			}
       else if ( RSqlP.ProcInd ) {
				Indent;
      }
		}
		else if ( ( Found_Char != ";" ) && XPos( C_Str, WStr, 1 ) ) {
			if ( IndentFlag ) {
				Indent;
			}
		}
    else if ( RSqlP.Options & _sql_opt_UndAfterEnd ) {
			if ( C_Str == " END " ) {
				Undent;
      }
		}
	}

Exit:
	Refresh = SavRefresh;
	return ( );


// **** Internal routines ****

SkipNoise:
  // Here we look for the nearest preceding nonblank character.  If it is a
  // closing comment then we find the nearest opening comment and continue.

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
					TStr = RCc.szCloseComment1;
					InEolCmt = false;
					break;

				case _gsac_BlkCmt2 :
					TStr = RCc.szCloseComment2;
					InEolCmt = false;
					break;

				case _gsac_EolCmt1 :
					TStr = RCc.szEolComment1;
					InEolCmt = true;
					break;

				case _gsac_EolCmt2 :
					TStr = RCc.szEolComment2;
					InEolCmt = true;
					break;

				case _gsac_EolCmt3 :
					TStr = RCc.szEolComment3;
					InEolCmt = true;
					break;

				case _gsac_EolCmt4 :
					TStr = RCc.szEolComment4;
					InEolCmt = true;
					break;
			}
			if ( InEolCmt ) {
				// Find the Eol comment characters
				Jx = Find_Text( TStr, 1, _backward );
			}
			else {
				// Find the opening block comment chars
        Jx = ( LangDoMatch( "Sql", TStr, "/NM=1/IC=0" ) == 0 );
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

}  // SqlIndent

void SqlIndentTmp(
	str Set 		= Parse_Str( "/S=", MParm_Str ),
	str Name 		= Parse_Str( "/N=", MParm_Str ),
	int ProcInd = Parse_Int( "/PI=", MParm_Str )
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:45

	Function: Insert the Indent Style template Name from the template Set Set.

	Entry   : str Set     - The template Set
						str Name		- The template Name
						int ProcInd	- Set true to specify procedure Indent Style else
													use normal Indent Style
	Exit    : None

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  struct TSqlProperties RSqlP;

	int Style;

  SqlGetProperties( RSqlP );
	if ( ProcInd ) {
    Style = RSqlP.ProcInd;
	}
	else {
    Style = RSqlP.IndStyle;
	}
	TmpExpand( Set, Name + str( Style ) );

}  // SqlIndentTmp

void _SqlGetMatchPat( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:48

  Function: Called by LangDoMatch to locate and return a special pattern to
            match for SQL Style Languages.

  Entry   : None

  Exit    : return_str  - Pattern to match or "" if a special pattern not found
            g_LangInCmt - true when pattern starts in a comment

  Author  : Dave Rutlidge

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str Special = "()[]/*";
	str TStr;

  int StartInCmt;

	if ( !XPos( Cur_Char, Special + "#", 1 ) ) {
		// If not a Special character find one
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

}  // _SqlGetMatchPat

void SqlMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:51

  Function: Find matching Language constructs for SQL style languages.

	Entry   : /HI=1    		- Highlight block
						/RC=1    		-	Restore cursor to original position
						/LS=x    		-	Limit scope of search to X number of lines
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

	struct TSqlProperties RSqlP;

	SqlGetProperties( RSqlP );
	if ( RSqlP.Options & _sql_opt_Matchhi ) {
		TStr += "/HI=1";
	}
  Return_Int = LangDoMatch( "SQL", "", TStr );

}  // SqlMatch

void SetCol(
	int ReqCol = Parse_Int( "/C=", MParm_Str )
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  13:53

	Function: This macro will position the cursor to the specified column if it
						is beyond the end of the line

 Entry   : int ReqCol		- The column to set.

 Exit    : none

 Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  Eol;
  if ( ReqCol > C_Col ) {
    Goto_Col( ReqCol );
  }
}  // SetCol
