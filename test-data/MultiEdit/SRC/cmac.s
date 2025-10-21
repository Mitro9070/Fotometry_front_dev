macro_file CMac;
/******************************************************************************
														 Multi-Edit Macro File
															 04-Feb-97  15:19

	Function: Language support macros for the CMac macro language.

		Use the macros in C.S except for the following:

		CmacInitMatch			- Sets the language specifc construct matching globals
		CmacInit 					- Initializes language specific support
		_CmacGetMatchPat	- Locate a language specific match pattern
		CmacFindTag				- Generate language specific tags

	Author  : Dan Hughes

	$Header: /MeWin32/Src/cmac.s 4     11/19/97 10:23p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Language.sh
#include MeTools.sh
#include MeTags.sh
#include RegExp.sh
#include C.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif


void CmacInitMatch( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the CMAC macro language construct matching globals.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Length( Global_Str( "!CmacMatchExtra" ) ) == 0 ) {
		// Set word begin/end characters
		Set_Global_Str( "!CmacMatchExtra",
      	"B=" + " \t\xFF" +
      	"E=" + "* \t\xFF" +
				"D= " );
		// Set begin construct patterns
		Set_Global_Str( "!CmacMatchBegPat",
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
		Set_Global_Str( "!CmacMatchEndPat",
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
}  // CmacInitMatch

void CmacInit( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  11:23

  Function: Sets the CMAC macro language specific settings.
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
 *******************************************************************( ldh )***/
{
	struct TCProperties RCP;

	CGetProperties( RCP );
	// Setup auto parentheses highlighting
	if ( RCP.Options & _c_opt_ParenHi ) {
		Key_To_Window( Ascii( ")" ), "LangCloseParen /LP=CMAC" );  // ")" key
	}
	else {
		Key_To_Window( Ascii( ")" ), "" );
	}
	// Setup auto brace highlighting
	if ( RCP.Options & ( _c_opt_BraceHi | _c_opt_BraceAdj ) ) {
		Key_To_Window( Ascii( "}" ), "CCloseBrace /LP=CMAC" );  // "}" key
	}
	else {
		Key_To_Window( Ascii( "}" ), "" );
	}
	// Setup auto open brace adjust
	if ( RCP.Options & ( _c_opt_BraceAdj ) ) {
		Key_To_Window( Ascii( "{" ), "COpenBrace /LP=CMAC" );  // "{" key
	}
	else {
		Key_To_Window( Ascii( "{" ), "" );
	}
	// Initialize construct matching patterns
  CmacInitMatch( );

}  // CmacInit

void _CmacGetMatchPat( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 05-Apr-96  10:48

  Function: Called by LangDoMatch to locate and return a special pattern to
 						match for CMAC macro language.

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
	StartInCmt = GetStatusAtCursor( ) & _gsac_Comments;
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

}  // _CmacGetMatchPat

str CmacFindTag(
		int Tag			= Parse_Int( "/TAG=", MParm_Str ),
		int SrchFwd	= Parse_Int( "/F=", MParm_Str ),
		str ParmStr	= MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 09-Jan-97  17:30

	Function: Scans for CMAC funtions.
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
	int SrchDir 	 = _backward;
	int Found;

	str	TStr;
	str	Object[ 40 ];
	str	TagId[ 100 ];
//	str FindStr = "<TagCMA>";
	str FindStr;

	FindStr = "^<b0>" +
			"(macro<b1><vc><b0>.@)|" +
			"((int)|(str)|(void)|(real)<b1><vc><b0>\\(<b0>[^;=]@[^;]@)" +
			"$";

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

}  // CmacFindTag

void CmacCmt( ) trans2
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

	int SavRefresh 		= Refresh;
	int SavInsertMode = Insert_Mode;
	int EndFunc				= false;
	int SAvCol 				= 0;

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

}  // CmacCmt

void CMABuildCmt( )	trans2
/****************************Multi-Edit Macro********************************

 NAME:         CMABuildCmt

 DESCRIPTION:  Builds a comment block for CMAC.  The type of comment block
							 depends on the cursor location.  If the cursor is on column
							 1, the line before the word "macro", then a block like this
							 one will be built.

 PARAMETERS:   None.

 RETURNS:      None.

 ---------------------------------------------------------------------------
 MODIFICATIONS
 ---------------------------------------------------------------------------
 041293[scm]	 Function comments now avail for macro,void,str,int,real

 ****************************09-23-91 01:39pm*******************************/
{
	int ic, jx, jk,
			t_ins = insert_mode;

	insert_mode = TRUE;
	push_undo;
	refresh = false;
	mark_pos;
	left;
	if( cur_char == '*' ) {
		left;
	}
	ic = c_col;
	first_word;
	if(ic != c_col ) {
		goto_mark;
		goto exit;
	}
	if( c_col == 1 ) {
		down;
		// (3-31-93)[SCM]  we now have several types of macro functions!
		str scmbff;
		str cmtheading;
		switch ( lower(get_word(' |9|255')) )
		{
			case 'macro' :
				cmtheading = '***************************Multi-Edit Macro********************************';
				goto docmt;
				break;
			case 'void'  :
				cmtheading = '******************* Multi-Edit VOID Macro Function ************************';

				goto docmt;
				break;
			case 'str'   :
				cmtheading = '****************** Multi-Edit STRING Macro Function ***********************';
				goto docmt;
				break;
			case 'int'   :
				cmtheading = '***************** Multi-Edit INTEGER Macro Function ***********************';
				goto docmt;
				break;
			case 'real'  :
				cmtheading = '******************* Multi-Edit REAL Macro Function ************************';
docmt:
				word_right;
				return_str = get_word(' {/|9|255'); // org: ' {/|9|255;'
				scmbff = return_str;
				if ( str_char(scmbff,length(return_str)) != ';' )
				{
					up;
					goto_mark;
					text(cmtheading);
					cr; cr; goto_col(1);
					text(' NAME:         ' + return_str );
					cr; cr; goto_col(1);
					text(' DESCRIPTION:  '); mark_pos;
					cr; cr; goto_col(1);
					text(' PARAMETERS:   ');
					cr; cr; goto_col(1);
					text(' RETURNS:      ');
					cr; cr; goto_col(1);
					text('*****************************' + date + ' ' + str_del( time, 6,3 ) + '*******************************/');
					goto_mark;
				}
				else {
					goto do_c;
				}
				break; // end case 'macro'
			default :
				goto do_c;
		} // end switch

	}
	else {
do_c:
		goto_mark;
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
		insert_mode = false;
    text( date + ' ' + TranslateCmdLine("<CTIME>", file_name));
		insert_mode = true;
		eol;

		Rm( "CIndent /LP=CMAC" );
		Mark_Pos;
		Rm( "CIndent /LP=CMAC" );

		jk = 0;
		while(  (jk < jx)  ) {
			text('-');
			++jk;
		}
		text('*/');
		Goto_Mark;

	}

exit:
	pop_undo;
	insert_mode = t_ins;

}  // CMABuildCmt
