macro_file Ada;
/******************************************************************************
														 Multi-Edit Macro File
															 27-Dec-97  18:30

	Function: Language support file for Ada.

		AdaSetProperties	- Dialog to set language specific properties
		AdaGetProperties 	- Get the language specific properties
		AdaInitMatch			- Sets the language specifc construct matching globals
		AdaInit 					- Initializes language specific support
    AdaIndent         - Performs language specific smart indent
		_AdaGetMatchPat		- Locate a language specific match pattern
		AdaMatch					- Performs language specific construct matching
		AdaFindTag				- Generate language specific tags

	Author  : Dan Hughes

	$Header: /MeWin32/Src/Ada.s 6     4/09/98 3:15p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
#include Dialog.sh
#include DbTools.sh
#include Language.sh
#include MeTags.sh
#include RegExp.sh

#ifdef _Debug_
  #include Win32.sh
  #include MsgLog.sh
#endif

// Ada language properties structure
structure TAdaProperties {
  str Language;
  int Options;
}

#define _ada_prop_Options       "/O="

// Options flag constants
#define _ada_opt_MatchHi        0x0001
#define _ada_opt_ParenHi        0x0002

// Dialog field constants
#define id_MatchHiCB            1100
#define id_ParenHiCB            1101

void AdaSetProperties(
    str GStr    = Parse_Str( "/GSTR=", MParm_Str ),
    str ParmStr = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:05

	Function: Set Ada specific properties.  Should only be run by the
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

  int Options = Parse_Int( _ada_prop_Options, Properties );
  int Dlg;
  int X;
  int Y;

  if ( Svl( Language ) == 0 ) {
    Language = "Ada";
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
  DlgSetInt( Dlg, id_MatchHiCB, ( Options & _ada_opt_MatchHi ) != 0 );

  DlgAddCtrl( Dlg, dlg_CheckBox, "&Parenthesis closure highlight",
      dlg_PosOffset + 0, dlg_PosOffset + 1,
			0, 0,
      id_ParenHiCB, 0, "" );
  DlgSetInt( Dlg, id_ParenHiCB, ( Options & _ada_opt_ParenHi ) != 0 );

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
      Options |= _ada_opt_MatchHi;
		}
    if ( DlgGetInt( Dlg, id_ParenHiCB ) != 0 ) {
      Options |= _ada_opt_ParenHi;
		}
    Properties = _ada_prop_Options + str( Options );
    Set_Global_Str( GStr, Properties );
	}
  DlgKill( Dlg );

}  // AdaSetProperties

int AdaGetProperties( struct TAdaProperties RAdaP ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 27-Dec-97  18:26

	Function: Get the specific language properties for the current file.
  Entry   : struct RAdaP	- A structure to fill with the properties.
	Exit    : int
							True				- Properties filled from Db
							False				- Properties set to internal defaults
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
    RAdaP.Language = Language;
    RAdaP.Options  = Parse_Int( _ada_prop_Options, Properties );
    Result = true;
	}
	else {
    RAdaP.Options = _ada_opt_MatchHi | _ada_opt_ParenHi;
	}
  return ( Result );

}  // AdaGetProperties

void AdaInitMatch( ) trans2
/********************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:05

  Function: Sets the global variable for the Ada construct matching
  Entry   : None
  Exit    : None

  Author  : Dan Hughes

            Copyright (C) 1998 by American Cybernetics, Inc.
***********************************************************************/
{
  if ( Length( Global_Str( "!AdaMatchExtra" ) ) == 0 ) {
		// Set word begin/end characters and delimiter
    Set_Global_Str( "!AdaMatchExtra",
      	"B=\t\xFF " +
      	"E=\t\xFF ;" +
				"D=|" );
		// Set begin construct patterns
    Set_Global_Str( "!AdaMatchBegPat",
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
        "BEGINPACKAGEEXCEPTION" +
            "F=0" +
            "B=|BEGIN|PACKAGE|" +
            "M=|EXCEPTION|" +
            "E=|END|" +
            "X=(BEGIN)|(PACKAGE)|(END)|(EXCEPTION)" +
            "I=|END IF|END CASE|END LOOP|END RECORD|" +
        "IFELSEELSIF" +
						"F=0" +
            "B=|IF|" +
            "M=|ELSE|ELSIF|" +
            "E=|END IF|" +
            "X=((END )@IF)|(ELSE)|(ELSIF)" +
        "CASE" +
						"F=0" +
            "B=|CASE|" +
            "M=" +
            "E=|END CASE|" +
            "X=(END )@CASE" +
        "LOOP" +
						"F=0" +
            "B=|LOOP|" +
            "M=" +
            "E=|END LOOP|" +
            "X=(END )@LOOP" +
        "RECORD" +
						"F=0" +
            "B=|RECORD|" +
            "M=" +
            "E=|END RECORD|" +
            "X=(END )@RECORD" +
        "" );
    // Set end construct patterns
    Set_Global_Str( "!AdaMatchEndPat",
				")" +                          // ) matching
						"F=1" +
						"B=|)|" +
            "M=" +
						"E=|(|" +
						"X=[()]" +
				"]" +                          // ] matching
						"F=1" +
						"B=|]|" +
            "M=" +
						"E=|[|" +
						"X=[\\[\\]]" +
        "END" +
            "F=0" +
            "B=|END|" +
            "M=" +
            "E=|BEGIN|PACKAGE|" +
            "X=(BEGIN)|(PACKAGE)|(END)|(IF)|(CASE)|(LOOP)|(RECORD)" +
            "I=|IF|END IF|CASE|END CASE|LOOP|END LOOP|RECORD|END RECORD|" +
        "END IF" +
						"F=0" +
            "B=|END IF|" +
            "M=" +
            "E=|IF|" +
            "X=(END )@IF" +
        "END CASE" +
						"F=0" +
            "B=|END CASE|" +
            "M=" +
            "E=|CASE|" +
            "X=(END )@CASE" +
        "END LOOP" +
						"F=0" +
            "B=|END LOOP|" +
            "M=" +
            "E=|LOOP|" +
            "X=(END )@LOOP" +
        "END RECORD" +
						"F=0" +
            "B=|END RECORD|" +
            "M=" +
            "E=|RECORD|" +
            "X=(END )@RECORD" +
        "" );
  }
}  // AdaInitMatch

void AdaInit( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 27-Dec-97  18:29

  Function: Sets the Ada language construct matching globals.
  Entry   : None
  Exit    : None
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
  struct TAdaProperties RAdaP;

  AdaGetProperties( RAdaP );
	// Setup auto parentheses highlighting
  if ( RAdaP.Options & _ada_opt_ParenHi ) {
    Key_To_Window( Ascii( ")" ), "LangCloseParen /LP=Ada" );   // ")" key
	}
	else {
    Key_To_Window( Ascii( ")" ), "" );
	}
	// Initialize construct matching patterns
	AdaInitMatch( );

}  // AdaInit

void AdaIndent( ) trans2
/******************************************************************************
															 Multi-Edit Macro
                               11-Mar-98  15:09

	Function: Perform smart indent for Ada when <ENTER> key is pressed.  Called
						by the Cr macro.
	Entry   : None
	Exit    : None
	Author  : Dan Hughes

               Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  // Stubbed for now until we have time to get it right
  int T_Indent = Indent_Style;

  Indent_Style = 1;
  Rm( "Cr" );
  Indent_Style = T_Indent;
  return ( );

    str Key_Word = " BEGIN IF ELSIF ELSE LOOP WHILE";
    str C_Str;
    str TStr[max_Line_Length];

    int SavRefresh  = Refresh;
    int OrgCol      = C_Col;
    int Jx;
	int count = 0;


    char Found_Char;

    First_Word;
    C_Str = " " + Remove_Space( Caps( Get_Word( "; (,{" ) ) ) + " ";
    Jx = XPos( C_Str, Key_Word, 1 );
    if ( Jx ) {
		First_Word;
		down;
		Indent;
		count = 1;
    }
    else if ( Find_Text('END', 1 , _Backward ) ){
		mark_pos;
		First_Word;
		LangDoMatch( "Ada", "", TStr );
		Set_Indent_Level;
		GoTo_Mark;

		eol;
		cr;

		count = 2;
    }
	else {
		EOL;
		cr;
		count = 3;
	}
	make_message(str(Count));
 }  // AdaIndent

void _AdaGetMatchPat( ) trans2
/******************************************************************************
															 Multi-Edit Macro
                               07-Apr-98  18:03

  Function: Locate and return a special pattern to match for the ADA language.

  Entry   : Begin and end char strings as stored in the !AbaMatchExtra global

  Exit    : Return_Str  - Pattern to match or "" if a special pattern not found
            g_LangInCmt - True when pattern starts in a comment

	Author	: Dan Hughes

               Copyright (C) 1998 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	str Special = "()[]";
  str BChars = Parse_Str( _mtchBChars, MParm_Str );
  str EChars = Parse_Str( _mtchEChars, MParm_Str );
	str TStr;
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
    if ( XPos( " " + TStr + " ", " FOR WHILE ", 1 ) ) {
      Right;
      SStr = "[" + Make_Literal_X( BChars ) + "](WHILE)|(FOR)|(LOOP)";
      while ( Find_Text( SStr, 0, _regExp ) ) {
        if ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) {
          Right;
					continue;
				}
        SStr = Caps( Copy( Found_Str, 2, 4 ) );
        if ( SStr == "LOOP" ) {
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

}  // _AdaGetMatchPat

void AdaMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 27-Dec-97  18:30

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

  struct TAdaProperties RAdaP;

  AdaGetProperties( RAdaP );
  if ( RAdaP.Options & _ada_opt_MatchHi ) {
    TStr += "/HI=1";
	}
  Return_Int = LangDoMatch( "Ada", "", TStr );

}  // AdaMatch

str AdaFindTag(
		int Tag			= Parse_Int( "/TAG=", MParm_Str ),
		int SrchFwd	= Parse_Int( "/F=", MParm_Str ),
		str ParmStr	= MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 27-Dec-97  18:30

	Function: Scans for VBasic funtions.
	Entry   : int Tag       - When TRUE will scan and tag functions, else
														will return the next/previous function.     (/TAG=)
						int SrchFwd   - TRUE to search for next function else search for
														previous function														(/F=)
						str ParmStr   - Additional parameters

	Exit    : str ( Return_Str )  The found function name
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	return ( Return_Str = "" );

}  // AdaFindTag

/* Reserved words

abort
abs
abstract
accept
access
aliased
all
and
array
at
begin
body
case
constant
declare
delay
delta
digits
do
else
elsif
end
entry
exception
exit
for
function
generic
goto
if
in
is
limited
loop
mod
new
not
null
of
or
others
out
package
pragma
private
procedure
protected
raise
range
record
rem
renames
requeue
return
reverse
select
separate
subtype
tagged
task
terminate
then
type
until
use
when
while
with
xor


abort abs abstract accept access aliased all and array at begin body case constant declare delay delta digits do else elsif end entry exception exit for function generic goto if in is limited loop mod new not null of or others out package pragma private procedure protected raise range record rem renames requeue return reverse select separate subtype tagged task terminate then type until use when while with xor

*/
