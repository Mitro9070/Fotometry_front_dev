macro_file Pascal;
/******************************************************************************
														 Multi-Edit Macro File
															 05-Feb-97  14:02

	Function: Language support macros for Pascal style languages

		PasSetProperties	- Dialog to set language specific properties
		PasGetProperties 	- Get the language specific properties
		PasInitMatch			- Sets the language specifc construct matching globals
		PasInit 					- Initializes language specific support
		PasIndent					- Performs language specifec smart indent
		PasIndentTmp			- Insert a language specific indent style template
		_PasGetMatchPat		- Locate a language specific match pattern
		PasMatch					- Performs language specific construct matching
		PasFindTag				- Generate language specific tags

    PasCloseParen     - Auto match the opening paren

	Author  : Dan Hughes

 	$Header: /MeWin32/Src/pascal.s 4     4/09/98 3:23p Dan $

						 Copyright (C) 1991-97 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Dialog.sh
#include DbTools.sh
#include Language.sh
#include Template.sh
#include MeTags.sh
#include Pascal.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

// Properties dialog field constants
#define id_StyleFrame           500
#define id_StyleTxt1            501
#define id_StyleTxt2            502
#define id_StyleTxt3            503
#define id_StyleTxt4            504

#define id_IndentStyle          1002
#define id_ProcIndent           1003

#define id_MatchHiCB            1100
#define id_ParenHiCB            1101
#define id_AutoEndAdjCB         1102
#define id_TagImpCB             1103

void _PasShowIndStyle(
    int Dlg    = Parse_Int( "/DATAHANDLE=", MParm_Str ),
    int Change = Parse_Int( "/CH=", MParm_Str ),
    int Focus  = Parse_Int( "/FOCUS=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Feb-97  14:02

	Function: Show the a sample of the indent selected indent style.  Only to be
						called by the PasSetProperties macro. ( Internal Function )

	Entry   : int Dlg			- The data handle for the Properties dialog
						int Change	- Set TRUE when called when entry changed
						int Focus		- Set TRUE when called and the field just got the focus

							Copyright (C) 1995-97 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	if ( dlg && ( focus || change ) ) {

		str tstr1[ 18 ];
		str tstr2[ 18 ];
		str tstr3[ 18 ];
		str tstr4[ 18 ];

		int style;

    DlgSetFields( dlg );
		if ( parse_int( "/PI=", mparm_str ) ) {
			style = DlgGetInt( dlg, ID_PROCINDENT );
			switch ( style ) {
				case 1 :
					tstr1 = "procedure Name;";
					tstr2 = "begin";
					tstr3 = "  Test;";
					tstr4 = "end;";
					break;

				case 2 :
					tstr1 = "procedure Name;";
					tstr2 = "  begin";
					tstr3 = "    Inc(I);";
					tstr4 = "  end;";
					break;

				case 3 :
					tstr1 = "procedure Name;";
					tstr2 = "  begin";
					tstr3 = "  Inc(I);";
					tstr4 = "  end;";
					break;
			}
		}
		else {
			style = DlgGetInt( dlg, ID_INDENTSTYLE );
			switch ( style ) {
				case 1 :
					tstr1 = "if I=1 then begin";
					tstr2 = "  Inc(I);";
					tstr3 = "end;";
					tstr4 = "";
					break;

				case 2 :
					tstr1 = "if I=1 then";
					tstr2 = "begin";
					tstr3 = "  Inc(I);";
					tstr4 = "end;";
					break;

				case 3 :
					tstr1 = "if I=1 then";
					tstr2 = "  begin";
					tstr3 = "  Inc(I);";
					tstr4 = "  end;";
					break;

				case 4 :
					tstr1 = "if I=1 then";
					tstr2 = "  begin";
					tstr3 = "    Inc(I);";
					tstr4 = "  end;";
					break;
			}
		}
  	DlgSetStr( dlg, ID_STYLETXT1, TSTR1 );
  	DlgUpdateCtrl( dlg, ID_STYLETXT1, 0 );

  	DlgSetStr( dlg, ID_STYLETXT2, tstr2 );
  	DlgUpdateCtrl( dlg, ID_STYLETXT2, 0 );

  	DlgSetStr( dlg, ID_STYLETXT3, tstr3 );
  	DlgUpdateCtrl( Dlg, ID_STYLETXT3, 0 );

  	DlgSetStr( dlg, ID_STYLETXT4, tstr4 );
  	DlgUpdateCtrl( dlg, ID_STYLETXT4, 0 );
	}
	return_int = 0;

}  // _PasShowIndStyle

void PasSetProperties(
		str gstr 		= parse_str( "/GSTR=", mparm_str ),
		str parmStr = mparm_str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:11

	Function: Set Pascal and Delhpi specific properties.  Should only be run by
						the LangSetProperties macro.

	Entry   : str gstr			- Name of global string containing properties (/GSTR=)
						str parmStr		- Misc parameters
							/L=str				- Language name to show on title bar

               Copyright (C) 1998 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	str properties = global_str( gstr );
	str language	 = parse_str( "/L=", parmStr );

	int options	 	 = parse_int( _PAS_PROP_OPTIONS, properties );
	int indStyle	 = parse_int( _PAS_PROP_INDENTSTYLE, properties );
	int procIndent = parse_int( _PAS_PROP_PROCINDENT, properties );
	int dlg;
	int x;
	int y;

	if ( svl( language ) == 0 ) {
		language = "Pascal";
	}
	DlgCreate( dlg );

	DlgAddCtrl( dlg, DLG_STATIC, "&Indent style:",
			1, 1,
			0, 0,
			-1, 0, "" );
	DlgAddCtrl( dlg, DLG_CHOICE, "0()1()2()3()",
			DLG_POSOFFSET + 26, DLG_POSOFFSET + 0,
			9, 0,
			ID_INDENTSTYLE, 0,
			"/CHANGEMAC=_PasShowIndStyle //CH=1/FOCUSMAC=_PasShowIndStyle" );
	DlgSetInt( dlg, ID_INDENTSTYLE, indStyle + 1 );

	DlgAddCtrl( dlg, DLG_BLACKFRAME, "",
			DLG_POSOFFSET + 12, DLG_POSOFFSET + 0,
			20, 3,
			ID_STYLEFRAME, 0, "" );

	DlgAddCtrl( dlg, DLG_STATIC, "&Function indent style:",
			1, DLG_POSOFFSET + 1,
			0, 0,
			-1, 0, "" );
	DlgAddCtrl( dlg, DLG_CHOICE, "0()1()2()",
			DLG_POSOFFSET + 26, DLG_POSOFFSET + 0,
			9, 0,
			ID_PROCINDENT, 0,
			"/CHANGEMAC=_PasShowIndStyle //CH=1//PI=1" +
			"/FOCUSMAC=_PasShowIndStyle //PI=1" );
	DlgSetInt( dlg, ID_PROCINDENT, procIndent + 1 );

	DlgAddCtrl( dlg, DLG_GROUPBOX, "Options",
			1, DLG_POSOFFSET + 2,
			58, 5,
			-1, 0, "" );

	DlgAddCtrl( dlg, DLG_CHECKBOX, "&Match language structure highlight",
			DLG_POSOFFSET + 1, DLG_POSOFFSET + 1,
			0, 0,
			ID_MATCHHICB, 0, "" );
	DlgSetInt( dlg, ID_MATCHHICB, ( options & _PAS_OPT_MATCHHI ) != 0 );

	DlgAddCtrl( dlg, DLG_CheckBox, "&Parenthesis closure highlight",
			DLG_POSOFFSET, DLG_POSOFFSET + 1,
			0, 0,
			ID_PARENHICB, 0, "" );
	DlgSetInt( dlg, ID_PARENHICB, ( options & _PAS_OPT_PARENHI ) != 0 );

	DlgAddCtrl( dlg, DLG_CHECKBOX, "&Auto adjust \"END\" and \"UNTIL\"",
			DLG_POSOFFSET + 0, DLG_POSOFFSET + 1,
			0, 0,
			ID_AUTOENDADJCB, 0, "" );
	DlgSetInt( dlg, ID_AUTOENDADJCB, ( options & _PAS_OPT_AUTOENDADJ ) != 0 );

	DlgAddCtrl( dlg, DLG_CheckBox, "Ta&g IMPLEMENTATION section",
			DLG_PosOffset + 0, DLG_PosOffset + 1,
			0, 0,
			ID_TagImpCB, 0, "" );
	DlgSetInt( dlg, ID_TagImpCB, ( options & _PAS_OPT_TagImp ) != 0 );

  DlgAddCtrl( dlg, DLG_PUSHBUTTON, "OK",
			1, DLG_POSOFFSET | DLG_UNITS | ( DLG_UNITS_HLINE * 3 ),
			DLG_STANBTNWIDTH, 0,
			2001, DLGF_DEFBUTTON, "/R=1" );

  DlgAddCtrl( dlg, DLG_PUSHBUTTON, "Cancel",
			DLG_POSOFFSET + DLG_STANBTNWIDTH + 2, DLG_POSOFFSET + 0,
			DLG_STANBTNWIDTH, 0,
			2000, 0, "/R=0" );

  DlgAddCtrl( dlg, DLG_PUSHBUTTON, "&Help",
			DLG_POSOFFSET + DLG_STANBTNWIDTH + 2, DLG_POSOFFSET + 0,
			DLG_STANBTNWIDTH, 0,
			2002, 0, "/R=2" );

	DlgGetXY( dlg, ID_STYLEFRAME, x, y );
	DlgAddCtrl( dlg, DLG_STATIC, "",
			DLG_UNITS | x + 1, DLG_UNITS | y,
			18, 0,
			ID_STYLETXT1, 0, "" );
	DlgAddCtrl( dlg, DLG_STATIC, "",
			DLG_POSOFFSET + 0, DLG_POSOFFSET | DLG_UNITS | 8,
			18, 0,
			ID_STYLETXT2, 0, "" );
	DlgAddCtrl( Dlg, dlg_Static, "",
			DLG_POSOFFSET + 0, DLG_POSOFFSET | DLG_UNITS | 8,
			18, 0,
			ID_StyleTxt3, 0, "" );
	DlgAddCtrl( dlg, DLG_STATIC, "",
			DLG_POSOFFSET + 0, DLG_POSOFFSET | DLG_UNITS | 8,
			18, 0,
			ID_STYLETXT4, 0, "" );

	int result = DlgExecute( dlg, ID_INDENTSTYLE, language + " Properties Setup",
               hc_Properties + Language, "/INITMAC=_PasShowIndStyle", 0 );
	return_int = 0;
	if ( result ) {
		options = 0;
		if ( DlgGetInt( dlg, ID_MATCHHICB ) != 0 ) {
			options |= _PAS_OPT_MATCHHI;
		}
		if ( DlgGetInt( dlg, ID_PARENHICB ) != 0 ) {
			options |= _PAS_OPT_PARENHI;
		}
		if ( DlgGetInt( dlg, ID_AUTOENDADJCB ) != 0 ) {
			options |= _PAS_OPT_AUTOENDADJ;
		}
		if ( DlgGetInt( dlg, ID_TAGIMPCB ) != 0 ) {
			options |= _PAS_OPT_TAGIMP;
		}
		indStyle = DlgGetInt( dlg, ID_INDENTSTYLE ) - 1;
		procIndent = DlgGetInt( dlg, ID_PROCINDENT ) - 1;
		properties = _PAS_PROP_OPTIONS + str( options ) +
				_PAS_PROP_INDENTSTYLE + str( indStyle ) +
				_PAS_PROP_PROCINDENT + str( procIndent );
		set_global_str( gstr, properties );
	}
	DlgKill( dlg );

}  // PasSetProperties

int PasGetProperties( struct TPasProperties RPasP ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 20-Oct-95  12:36

	Function: Get the specific language properties for the current file.
	Entry   : struct RPasP		- A structure to fill with the properties.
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
		Properties = Parse_Str( "\x7F" + _db_Lang_Properties + "=", LanguageRec );
	}
	RPasP.Language = Language;
	if ( Svl( Properties ) != 0 ) {
		RPasP.Options  = Parse_Int( _pas_Prop_Options, Properties );
		RPasP.IndStyle = Parse_Int( _pas_Prop_IndentStyle, Properties );
		RPasP.ProcInd	 = Parse_Int( _pas_Prop_ProcIndent, Properties );
		Result = true;
	}
	else {
		RPasP.Options  = _pas_Opt_ParenHi | _pas_Opt_AutoendAdj;
		RPasP.IndStyle = 0;
		RPasP.ProcInd	 = 0;
	}
	return ( Result );

}  // PasGetProperties

void PasInitMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the Pascal/Delphi language construct matching globals.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Length( Global_Str( "!PasMatchExtra" ) ) == 0 ) {
		// Set word begin/end characters
  	Set_Global_Str( "!PasMatchExtra",
      	"B= ;)\t\xFF" +
      	"E= ;.(\t\xFF" +
				"D= " );
		// Set begin construct patterns
  	Set_Global_Str( "!PasMatchBegPat",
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
      	"{" +                          // { matching
						"F=1" +
          	"B= { " +
          	"M=" +
          	"E= } " +
          	"X=[{}]" +
      	"(*" +                         // (* matching
						"F=1" +
          	"B= (* " +
          	"M=" +
          	"E= *) " +
          	"X=(\\(\\*)|(\\*\\))" +
      	"ASMBEGINCASECLASSEXCEPTFINALLYOBJECTRECORD" +
            "F=0" +
          	"B= ASM BEGIN CASE CLASS EXCEPT FINALLY OBJECT RECORD " +
          	"M=" +
          	"E= END " +
          	"X=(END)|(ASM)|(BEGIN)|(CASE)|(CLASS)|(EXCEPT)|(FINALLY)|(OBJECT)|(RECORD)" +
      	"TRY" +
            "F=0" +
          	"B= TRY " +
          	"M=" +
          	"E= EXCEPT FINALLY " +
          	"X=(EXCEPT)|(FINALLY)|(TRY)" +
      	"REPEAT" +
            "F=0" +
          	"B= REPEAT " +
          	"M=" +
          	"E= UNTIL " +
          	"X=(UNTIL)|(REPEAT)" +
      	"$IFDEF$IFNDEF$IFOPT$ELSE" +
            "F=0" +
          	"B= $IFDEF $IFNDEF $IFOPT " +
          	"M= $ELSE " +
          	"E= $ENDIF " +
          	"X=\\$(ENDIF)|(IFDEF)|(IFNDEF)|(IFOPT)|(ELSE)" +
				"" );
		// Set end construct patterns
  	Set_Global_Str( "!PasMatchEndPat",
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
      	"*)" +                         // *) matching
						"F=1" +
          	"B= *) " +
          	"E= (* " +
          	"X=(\\(\\*)|(\\*\\))" +
      	"END" +
            "F=0" +
          	"B= END " +
          	"E= ASM BEGIN CASE CLASS OBJECT RECORD TRY " +
          	"X=(ASM)|(BEGIN)|(CASE)|(CLASS)|(OBJECT)|(RECORD)|(TRY)|(END)" +
      	"UNTIL" +
            "F=0" +
          	"B= UNTIL " +
          	"E= REPEAT " +
          	"X=(REPEAT)|(UNTIL)" +
      	"$ENDIF" +
            "F=0" +
          	"B= $ENDIF " +
          	"E= $IFDEF $IFNDEF $IFOPT " +
          	"X=\\$(IFDEF)|(IFNDEF)|(IFOPT)|(ENDIF)" +
				"" );
	}
}  // PasInitMatch

void PasInit( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the Pascal style language construct matching globals.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	struct TPasProperties RPasP;

	// Set default file global
	if ( Length( Global_Str( "PasDefFile" ) ) == 0 ) {
		Set_Global_Str( "PasDefFile", "<FILE>" );
	}
	PasGetProperties( RPasP );
	// Setup auto parentheses highlighting
  if ( RPasP.Options & _pas_opt_ParenHi ) {
		Key_To_Window( Ascii( ")" ), "PasCloseParen" );  // ")" key
	}
	else {
		Key_To_Window( Ascii( ")" ), "" );
	}
	// Initialize construct matching patterns
	PasInitMatch( );

}  // PasInit

void PasIndent( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 06-Dec-96  23:01

	Function: This macro will perform a smart indent when the <ENTER> key is
						pressed.  This macro is called by the macro CR.

	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

						Copyright (C) 1991-1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh    = Refresh;
  int SavInsertMode = Insert_Mode;
  int OrgCol        = C_Col;
  int SigCharFound;
  int Ind_Count;
  int IndentFlag;
  int OutdentFlag;
  int Jx;
  int InEolCmt;

  str WStr = " USES VAR TYPE CONST IF WHILE REPEAT WITH FOR ELSE CASE TRY FINALLY EXCEPT ";
  str C_Str;          /* Word to check for indent */
  str TStr[ max_Line_Length ];

  char Found_Char;

	struct TPasProperties rPasP;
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
    if ( LangDoMatch( "Pas", TStr, "/NM=1/IC=0" ) == 0 ) {
      Right;
      Set_Indent_Level;
      Goto_Mark;
      Cr;
      goto Exit;
		}
    Goto_Mark;
	}
	// Get properties and setup flags
  PasGetProperties( RPasP );
  switch ( RPasP.IndStyle ) {
		case 0 :
		case 1 :
      IndentFlag  = true;
      OutdentFlag = false;
			break;

		case 2 :
      IndentFlag  = false;
      OutdentFlag = true;
			break;

		case 3 :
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
  Set_Indent_Level;                     // Set the indent level

  Goto_Mark;
  First_Word;                           // Go to the first word on the line
	// Get the current word, removing any extra space
  C_Str = " " + Remove_Space( Caps( Get_Word( "; (,{" ) ) ) + " ";

  // This next bit of code gets the last character of the preceeding word
  if ( XPos( C_Str, " BEGIN ASM ", 1 ) ) {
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
    if ( XPos( C_Str, " PROCEDURE FUNCTION BEGIN ASM ", 1 ) ) {
      if ( XPos( C_Str, " BEGIN ASM ", 1 ) ) {
        if ( Found_Char != ";" ) {
          if ( RPasP.IndStyle != 2 ) {
            Indent;
					}
				}
        else if ( RPasP.ProcInd != 2 ) {
          Indent;
				}
			}
      else if ( RPasP.ProcInd ) {
        Indent;
			}
		}
    else if ( ( Found_Char != ";" ) && XPos( C_Str, WStr, 1 ) ) {
      if ( IndentFlag ) {
        Indent;
			}
		}
    else if ( RPasP.Options & _pas_opt_AutoEndAdj ) {
			// Auto adjust end and until statements
      if ( XPos( C_Str, " END UNTIL ", 1 ) ) {
        Mark_Pos;
        Up;
        First_Word;
        Mark_Pos;
        LangDoMatch( "Pas", C_Str, "/NM=1" );
				// Set indent level to first word on opening construct line
        First_Word;
        Set_Indent_Level;
        Goto_Mark;
				// Need to move line to start in indent column
        if ( Indent_Level > C_Col ) {
          TStr = Get_Word( "" );        // Get rest of the line
          Put_Line( "" );               // Blank the line
          Goto_Col( Indent_Level );
          Text( TStr );                 // Insert saved line at indent level
				}
				else {
					if ( indent_level < c_col ) {
						// Remove leading blanks
            Jx = C_Col - Indent_Level;
            Goto_Col( Indent_Level );
            Del_Chars( Jx );
					}
				}
        Goto_Mark;
        Goto_Col( Indent_Level );
        if ( OutdentFlag ) {
          Undent;
				}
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
    if ( ( C_Line == 1 ) && ( c_col == 1 ) ) {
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
        Jx = ( LangDoMatch( "Pas", TStr, "/NM=1/IC=0" ) == 0 );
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

}  // PasIndent

void PasIndentTmp(
    str Set     = Parse_Str( "/S=", MParm_Str ),
    str Name    = Parse_Str( "/N=", MParm_Str ),
    int ProcInd = Parse_Int( "/PI=", MParm_Str )
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 25-Oct-95  12:45

	Function: Insert the indent style template Name from the template set Set.
	Entry   : str Set     - The template set
						str Name		- The template name
						int ProcInd	- Set true to specify procedure indent style else
													use normal indent style

							 Copyright (C) 1995 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  struct TPasProperties RPasP;

  int Style;

  PasGetProperties( RPasP );
  if ( ProcInd ) {
    Style = RPasP.ProcInd;
	}
	else {
    Style = RPasP.IndStyle;
	}
  TmpExpand( Set, Name + Str( Style ) );

}  // PasIndentTmp

void _PasGetMatchPat( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  10:48

  Function: Called by LangDoMatch to locate and return a special pattern to
 						match for Pascal style languages.

  Entry   : Begin and end char strings as stored in the !PasMatchExtra global

  Exit    : Return_Str  - Pattern to match or "" if a special pattern not found
            g_LangInCmt - True when pattern starts in a comment

	Author	: Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	str Special = "{}()[]*";
  str BChars = Parse_Str( _mtchBChars, MParm_Str );
  str EChars = Parse_Str( _mtchEChars, MParm_Str );
	str TStr;

  int StartInCmt;
	int Col;
	int Jx;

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
	StartInCmt = ( GetStatusAtCursor( ) & ( _GSAC_Comments | _GSAC_String ) );
	if ( XPos( Cur_Char, Special, 1 ) ) {
		Mark_Pos;
		TStr = Cur_Char;
		switch ( Cur_Char ) {
			case '{' :
				Col = C_Col;
				Right;
				EChars = Caps( Get_Word( " }" ) );
				if ( Jx = XPos( Copy( EChars, 1, 3 ), "$IF$EL$EN", 1 ) ) {
					TStr = EChars;
					Pop_Mark;
					Left;
					if ( Jx == 7 ) {
						Mark_Pos;
					}
					else {
						Jx = C_Col;
						Goto_Col( Col );
						Right;
						Mark_Pos;
						Col = Jx;
					}
				}
				Goto_Col( Col );
				StartInCmt = 1;
				break;

			case '(' :
				Right;
				if ( Cur_Char == '*' ) {
					StartInCmt = 1;
					TStr += Cur_Char;
				}
				else {
					Left;
				}
				break;

			case ')' :
				if ( C_Col != 1 ) {
					Left;
				}
				if ( Cur_Char == '*' ) {
					StartInCmt = 1;
					TStr = Cur_Char + TStr;
				}
				else {
					Right;
				}
				break;

			case '*' :
				Right;
				if ( Cur_Char == ')' ) {
					StartInCmt = 1;
					TStr += Cur_Char;
					Pop_Mark;
					Mark_Pos;
					Left;
				}
				else {
					Left;
					Left;
					if ( Cur_Char == '(' ) {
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

}  // _PasGetMatchPat

void PasMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Apr-96  09:55

  Function: Find matching language constructs for Pascal style languages.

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

  struct TPasProperties RPasP;

  PasGetProperties( RPasP );
  if ( RPasP.Options & _pas_opt_MatchHi ) {
    TStr += "/HI=1";
	}
  Return_Int = LangDoMatch( "Pas", "", TStr );

}  // PasMatch

str PasFindTag(
    int Tag     = Parse_Int( "/TAG=", MParm_Str ),
    int SrchFwd = Parse_Int( "/F=", MParm_Str ),
    str Params  = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 16-Jan-97  01:50

	Function: Build tags for Pascal style files. Called by Tag_Build.
	Entry   : int tag       - When TRUE will scan and tag functions, else
														will return the next/previous function.     (/TAG=)
						int srchFwd   - TRUE to search for next function else search for
														previous function														(/F=)
						str parmStr   - Additional parameters

	Exit    : str ( return_str )  The found function name
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh = Refresh;
  int SrchDir    = _backward;
  int Found;
  int Done;
  int Scan_Imp;

	str FindStr;
	str	TStr;
	str	Object_Str[ 128 ];
	str	Tag_Id[ 100 ];
	str	Current_Parm[ 128 ];
	str	Separaters[ 40 ] = " \t\xFF~!@#$%^{}()&*()+=|\"':;<>?,/~`[]";

  struct TPasProperties RPasP;

	Refresh = false;
	if ( Tag ) {
		// Get Tag implementation flag from Pascal properties
    PasGetProperties( RPasP );
    Scan_Imp = ( RPasP.Options & _pas_opt_TagImp ) != 0;
		Tof;
		SrchDir = 0;
		FindStr = "(unit)|(program)|(library)";
		call Do_Search;
    FindStr = "(record)|(object)|(class)";
		if ( Found ) {
			Object_Str = Found_Str;
			call Get_Next_Object;
			Tag_Id = Current_Parm;
			call Process_Tag;

			switch ( Found_Str ) {

				case "unit" :
					FindStr += "|(implementation)";
    			if ( Scan_Imp ) {
						break;
    			}

				default:
					FindStr += "|(procedure)|(function)|(constructor)|(destructor)";
			}
		}
		else {
			FindStr += "|(procedure)|(function)|(constructor)|(destructor)";
		}
		Done = false;
		while ( !Done ) {
			call Do_Search;
			if ( Found ) {
				switch ( Object_Str = Found_Str ) {

					case "object" :
					case "class" :
						Object_Str += "\tBASE=";
						Mark_Pos;
						call Get_Next_Object;
						if ( Current_Parm == "(" ) {
							call Get_Next_Object;
							Object_Str += Current_Parm;
						}
						Object_Str += " ";
						Goto_Mark;

					case "record" :
						Mark_Pos;
						/* this is the old way that did not take into account that the
					 	* identifier * and/or the = sign might be on a line above the
					 	* keyword first_word;
					 	*/
						TStr = "=";
						call Scan_Back;
						if ( Svl( Tag_Id ) == 0 ) {
							TStr = "a-z";
							call Scan_Back;
							if ( Svl( Tag_Id ) == 0 ) {
								Word_Left;
								call Get_Next_Object;
								Tag_Id = Current_Parm;
							}
						}
						call Process_Tag;
						Goto_Mark;
						Forward_Till( Separaters );
						break;

					case "procedure" :
					case "function" :
					case "constructor" :
					case "destructor" :
						call Get_Next_Object;
						if ( Current_Parm != ";" ) {
							Tag_Id = Current_Parm;
							call Process_Tag;
						}
						break;

					case "implementation" :
						if ( !Scan_Imp ) {
							Done = true;
						}
            FindStr = "(record)|(object)|(class)|(procedure)|(function)|" +
                      "(constructor)|(destructor)";
						break;
				}
			}
			else {
				break;
			}
		}
	}
	else {
		// Do function find
		if ( SrchFwd ) {
			SrchDir = 0;
		}
		FindStr = "(procedure)|(function)";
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
				Pop_Mark;
				Tag_Id = Current_Parm;
			}
			break;
		}
	}
	Refresh = SavRefresh;
	return ( Return_Str = Tag_Id );

// **** Internal routines ****


Scan_Back:
	do { // find desired stuff while skipping over any comments
		if ( !Find_Text( "[" + TStr + "})]", 0, _regexp | _backward ) ) {
			goto Bad_Scan;
		}
		if ( Found_Str == "}" ) { // {} comment, skip over it
			if ( !Find_Text( "{", 0, _backward ) ) {
				goto Bad_Scan;
			}
		}
		else if ( Found_Str == ")" ) { // (* *) comment, skip over it
			if ( !Find_Text( "(", 0, _backward ) ) {
				goto Bad_Scan;
			}
		}
	} while ( XPos( Found_Str, "{}()", 1 ) );
	Tag_Id = "";
	ret;


Bad_Scan:
	Tag_Id = "UNKNOWN";
	ret;


Process_Tag:
	Mark_Pos;
	First_Word;
	TStr = Get_Word( "" );
	Goto_Mark;
	TagAddTag( Tag_Id, Object_Str, TStr );
	ret;


Do_Search:
	while ( Found = Find_Text( FindStr, 0, SrchDir | _regexp ) ) {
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
				Found_Str = Lower( Found_Str );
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
		if ( XPos( Cur_Char, "+=-);*^[]$%@~!&<>,?/", 1 ) ) {
			Current_Parm = Cur_Char;
			Right;
			break;
		}
		Current_Parm = Get_Word( Separaters );
		break;
	} while ( !At_Eof );
	ret;

}  // PasFindTag

void PasCloseParen( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 09-Apr-96  15:24

	Function: Auto match the opening paren for the Pascal style languages.
	Entry   : mparm_str			- Additional parameters ( See LangDoMatch )
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  int SavRefresh        = Refresh;
  int TSearch_Highlight = 0;

  Push_Undo;
  Refresh = false;
  Text( ")" );
  if ( ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) == 0 ) {
    Left;
    if ( C_Col > 1 ) {
      Left;
      if ( Cur_Char == "*" ) {
        Right;
        goto Done;
			}
      Right;
		}
    LangDoMatch( "Pas", "", MParm_Str + "/RC=1/HI=1/LS=20" );
    TSearch_Highlight = Search_Highlight;

  Done:
    Right;
    Search_Highlight = TSearch_Highlight;
	}
  Refresh = SavRefresh;
  Pop_Undo;

}  // PasCloseParen
