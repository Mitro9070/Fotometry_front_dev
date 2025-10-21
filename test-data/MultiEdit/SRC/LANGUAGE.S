// $Header: /MeWin32/Src/LANGUAGE.S 7     4/09/98 3:21p Dan $

macro_file Language;

#ifdef _Mew32_
  #include Win32.sh
  #include Messages.sh
  #include MewLib32.sh
#else
  #include Windows.sh
  #include MewLib.sh
#endif

#include MeTools.sh
#include Language.sh
#include DbTools.sh
#include Db.sh
#include Mew.sh
#include MeTags.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif

int LangGetRecord( str &Language, str &Record ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 19-Oct-95  22:29

	Function: Get the language config record for Language.

	Entry   : str Language	- The language to get the config data for.  If ""
														then use the file name specified in Record or the
														current file name to determine the language.

						str Record		- A variable used to return the record data.  When
														Language is "" Record can contain a file name to
														use to determine the language or "" to use current
														file name.

	Exit    : int
							_NoError					- Record found.
								Language					- The selected language name.
								Record						- The config data for Language.

							_ErrorNoDbRecord	- Error no record found.
								Language					- The selected language or "".
								Record						- "".

							 Copyright (C) 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	int Result = _errorNoDbRecord;
	int RecNum = 0;
	int Flags = _sf_FirstField | _sf_ErrorNoRec | _dbf_NoDelWin;

	if ( Svl( Language ) == 0 ) {
		if ( Svl( Record ) == 0 ) {
      if ( GetStatusAtCursor( ) & _gsac_SecondLang ) {
        if ( GetSecondLanguage( Cur_Window, Language ) ) {

          int T = XPos( "_KEYS", Language, 1 );

          if ( T ) {
            Language = Copy( Language, 1, t - 1 );
          }
          goto _Got_Language;
        }
      }
			Record = File_Name;
		}
		Language = Parse_Str( "\x7F" + "LS=",
			Global_Str( "." + Get_Extension( Record ) ) );
	}

 _Got_Language:
	if ( Svl( Language ) ) {
		Result = _NoError;
		Record = Global_Str( _LangRecGlob + Language );
		if ( Svl( Record ) == 0 ) {
			Record = Language;
      Result = DbGetRecord( _ConfigFile, _db_lang_Page, _db_lang_Type, Record,
					RecNum, Flags, "" );
			if ( Result == _NoError ) {
				Set_Global_Str( _LangRecGlob + Language, Record );
			}
		}
	}
	if ( Result != _NoError ) {
		Record = "";
	}
	return ( Result );

}  // LangGetRec

void LangSetProperties(
		int Dlg 	 = Parse_Int( "/DLGHANDLE=", MParm_Str ),
		int CtrlId = Parse_Int( "/CID=", MParm_Str ),
		str Misc	 = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 16-Aug-95  16:33

  Function: Run the specified Config macro for a selected language to set
 						additional language properties.  This should only run by the
						Language Setup dialog.

  Entry   : int Dlg				- The dialog window handle ( Windows ) (/DLGHANDLE=)
 						int CtrlId		-	The control id of the config macro string (/CID=)
						str Misc			- Misc parameters passed to the Properties macro

  Exit    : None

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	str TStr;

	Error_Level = 1;
	if ( Dlg && CtrlId ) {
  	GetDlgItemText( Dlg, CtrlId, TStr, 254 );
		if ( Svl( TStr ) ) {
			// Run language config macro
			if ( XPos( " ", TStr, 1 ) == 0 ) {
				TStr += " ";
			}
			Error_Level = 0;
			Rm( TStr + Misc );
			if ( Error_Level ) {
				Rm( "MeError" );
			}
		}
	}
	if ( Error_Level ) {
		Make_Message( "No properties for this language." );
		Error_Level = 0;
	}

}  // LangSetProperties

int LangDoMatch(
		str LangPrefix = Parse_Str( "/LP=", MParm_Str ),
		str MatchStr	 = Parse_Str( "/MS=", MParm_Str ),
		str ParmStr		 = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Apr-96  09:55

  Function: Find matching language constructs.

	Entry   : str LangPrefix	- The first three character of the language 	(/LP=)
						str MatchStr		- The string to match, if "" then find string (/MS=)
						str ParmStr			- Additional parameters
              /HI=1           - Highlight matched text
              /BL=1           - Mark the text as a block
							/RC=1    				-	Restore cursor to original position
							/LS=x    				-	Limit scope of search to x number of lines
							/NM=1						- Display no messages
							/NA=1						- No check for abort
							/IC=1						- Starting match in comment
  															(Only used when MatchStr is passed)

	Exit    : Return_Int
						 -1					- Search aborted
							0         - Match found
							1         - No match found

	Author	: Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  int ShowMessage = !Parse_Int( "/NM=", ParmStr );
  int EnableAbort = !Parse_Int( "/NA=", ParmStr );
  int Scope       = Parse_Int( "/LS=", ParmStr );

	int FndWord 		= false;
	int Second_Time = false;
	int DMatch 			= false;
	int SavRefresh	= Refresh;

	int T_Line = C_Line;
	int T_Col  = C_Col;
	int F_Line;
	int F_Col;
	int T_Row;
	int Jx;
	int Jy;
	int Jz;

	int StartInCmt;
	int Direction;   /* 0 = search forward, _Backward = backward */
	int B_Count;     /* Match count.  0 = match found */
	int S_Res;       /* Search results */
	int Flags;
	int StrOnly;
	int SkipMid;
	int ContMatch;

  str GStr                      = "!" + LangPrefix + "Match";
  str BegPat[ max_Line_Length ] = Global_Str( GStr + "BegPat" );
  str EndPat[ max_Line_Length ] = Global_Str( GStr + "EndPat" );
  str BChars;
  str EChars;
  str LangMac;
	str SkipBChars;
	str Delim;

  str Str1;     /* Match strings */
	str MStr1;
	str EStr1;
	str CStr1;
  str IStr1;
	str S_Str;
	str TStr;
	str FStr;
	str Msg;
	str Word2;

  TStr = Global_Str( GStr + "Extra" );
  BChars = Parse_Str( _mtchBChars, TStr );
  EChars = Parse_Str( _mtchEChars, TStr );
  LangMac = "_" + LangPrefix + "GetMatchPat " + TStr;
	Delim = Parse_Str( _mtchDelim, TStr );

	if ( Svl( Delim ) == 0 ) {
		Delim = " ";
	}
	if ( Delim != " " ) {
		DMatch = true;
	}

//	Refresh = true;
	Refresh = false;
	Push_Undo;
	Mark_Pos;

	if ( ( Jx = Svl( MatchStr ) ) != 0 ) {
		TStr = "\x7F" + MatchStr + "\x7F";
		if ( XPos( "/IC=", ParmStr, 1 ) ) {
			StartInCmt = Parse_Int( "/IC=", ParmStr );
		}
		else {
			StartInCmt = ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) );
		}
		Mark_Pos;
		if ( Jx > 1 ) {
			FndWord = -1;
		}
//DebugLog( 1, "DoMatch", "|%s|%s|", tstr, word2 );
	}
	else {
		TStr = "";
	}

Find_Match_Str:
	SkipBChars = " \t\xFF";
	if ( Svl( TStr ) == 0 ) {
  	// Run language specific GetMatchPat macro
  	Rm( LangMac );
  	TStr = Return_Str;
  	StartInCmt = g_langInCmt;
	}
	if ( Svl( TStr ) == 0 ) {
		if ( At_Eol  ) { // If we are at the end of a line then go to the first word
			First_Word;
		}
		while ( XPos( Cur_Char, " \t\xFF", 1 ) && !At_Eol ) {
			Right;
		}
		Mark_Pos;
		// Get the current word
		TStr = "\x7F" + Caps( Get_Word( EChars ) );
		FndWord = true;
		SkipBChars = BChars;
		Word2 = "";
		if ( DMatch ) {
			// Get the next word to support double word matching
			Mark_Pos;
			if ( !At_Eol && ( Cur_Char == " " ) ) {
				Right;
				Word2 = TStr + " " + Caps( Get_Word( EChars ) ) + "\x7F";
				F_Line = C_Line;
				F_Col = C_Col;
				++FndWord;
			}
			Goto_Mark;
		}
		TStr += "\x7F";
	}
//DebugLog( 1, "LangDoMatch", "|%s|", TStr );

	// Setup the search parameters
	if ( ( Jx = XPos( Word2, BegPat, 1 ) ) || ( Jy = XPos( TStr, BegPat, 1 ) ) ) {
//DebugLog( 1, "DoMatch-1", "%d %d|%s|%s|", jx, jy, tstr, word2 );
		if ( Jx ) {
			// Postition cursor after second word
			Goto_Line( F_Line );
			Goto_Col( F_Col );
		}
		else {
			Jx = Jy;
		}
		// Search forward
		Direction = 0;
		CStr1 = "";
    IStr1 = "";
		Jy = XPos( _mtchFlags, BegPat, Jx );
		Jx = XPos( _mtchBeg, BegPat, Jx );
		if ( Jy && ( Jy < Jx ) ) {
			// Get flags
			FStr = Copy( BegPat, Jy + 3, Jx - Jy - 3 );
			Val( Flags, FStr );
      StrOnly   = Flags & _mcf_StrOnly;
      SkipMid   = Flags & _mcf_SkipMid;
			ContMatch = Flags & _mcf_ContMatch;
		}
		else {
			StrOnly = 0;
			SkipMid = 0;
			ContMatch = 0;
		}
		Jy = XPos( _mtchMid, BegPat, Jx + 1 );
		// Get begin patterns
		Str1 = Copy( BegPat, Jx + 3, Jy - Jx - 3 );
		Jx = XPos( _mtchEnd, BegPat, Jy + 1 );
		// Get middle patterns
		MStr1 = Copy( BegPat, Jy + 3, Jx - Jy - 3 );
    Jy = XPos( _mtchExp, BegPat, Jx + 1 );
		// Get end patterns
		EStr1 = Copy( BegPat, Jx + 3, Jy - Jx - 3);
		Jx = XPos( "\x7F", BegPat, Jy + 1 );
		// Get search expression
		S_Str = Copy( BegPat, Jy + 3, Jx - Jy - 3 );
    if ( Jx == XPos( _mtchIgnore, BegPat, Jy + 1 ) ) {
      Jy = XPos( "\x7F", BegPat, Jx + 1 );
      // Get ignore match expression
      IStr1 = Copy( BegPat, Jx + 3, Jy - Jx - 3 );
      Jz = Jx;
      Jx = Jy;
      Jy = Jz;
    }
    if ( Jx == XPos( _mtchCont, BegPat, Jy + 1 ) ) {
			Jy = XPos( "\x7F", BegPat, Jx + 1 );
			// Get continue match expression
			CStr1 = Copy( BegPat, Jx + 3, Jy - Jx - 3 );
		}
		if ( Svl( CStr1 ) ) {
			// Check for special continue expression
			TStr = Copy( TStr, 2, Svl( TStr ) - 2 );
			if ( XPos( Delim + TStr + Delim, Str1, 1 ) ) {
				Mark_Pos;
				Jx = Find_Text( CStr1, 1, _regExp ) != 0;
				Goto_Mark;
				if ( ContMatch == Jx ) {
					goto _NoMatch;
				}
			}
		}
		if ( FndWord && !StrOnly ) {
			S_Str = "(^|[" + Make_Literal_X( BChars ) + "]" + S_Str + "$|[" +
					Make_Literal_X( EChars ) + "])";
		}
	}
	else if ( ( Jx = XPos( Word2, EndPat, 1 ) ) || ( Jy = XPos( TStr, EndPat, 1 ) ) ) {
//DebugLog( 1, "DoMatch-2", "%d %d|%s|%s|", jx, jy, tstr, word2 );
		if ( Jx ) {
			// Postition cursor after second word
			Goto_Line( F_Line );
			Goto_Col( F_Col );
		}
		else {
			Jx = Jy;
			Word2 = "";
		}
		// Search backward
		Direction = _backward;
		MStr1 = "";
		CStr1 = "";
    IStr1 = "";
		Jy = XPos( _mtchFlags, EndPat, Jx );
		Jx = XPos( _mtchBeg, EndPat, Jx );
		if ( Jy && ( Jy < Jx ) ) {
			// Get flags
			FStr = Copy( EndPat, Jy + 3, Jx - Jy - 3 );
			Val( Flags, FStr );
      StrOnly   = Flags & _mcf_StrOnly;
      SkipMid   = Flags & _mcf_SkipMid;
			ContMatch = Flags & _mcf_ContMatch;
		}
		else {
			StrOnly = 0;
			SkipMid = 0;
			ContMatch = 0;
		}
//		Jy = XPos( _mtchEnd, EndPat, Jx + 1 );
		Jz = XPos( _mtchEnd, EndPat, Jx + 1 );
		Jy = XPos( _mtchMid, EndPat, Jx + 1 );
		if ( !Jy || ( Jy > Jz ) ) {
			Jy = Jz;
		}
		// Get begin patterns
		Str1 = Copy( EndPat, Jx + 3, Jy - Jx - 3 );
		Jx = XPos( _mtchExp, EndPat, Jy + 1 );
		if ( Jz != Jy ) {
			// Get middle patterns
			MStr1 = Copy( EndPat, Jy + 3, Jz - Jy - 3 );
			Jy = Jz;
		}
		// Get end patterns
		EStr1 = Copy( EndPat, Jy + 3, Jx - Jy - 3 );
		Jy = XPos( "\x7F", EndPat, Jx + 1 );
		// Get search expression
		S_Str = Copy( EndPat, Jx + 3, Jy - Jx - 3 );
    if ( Jy == XPos( _mtchIgnore, EndPat, Jx + 1 ) ) {
      Jx = XPos( "\x7F", EndPat, Jy + 1 );
      // Get ignore match expression
      IStr1 = Copy( EndPat, Jy + 3, Jx - Jy - 3 );
      Jz = Jy;
      Jy = Jx;
      Jx = Jz;
    }
		if ( Jy == XPos( _mtchCont, EndPat, Jx + 1 ) ) {
			Jx = XPos( "\x7F", EndPat, Jy + 1 );
			// Get continue match expression
			CStr1 = Copy( EndPat, Jy + 3, Jx - Jy - 3 );
		}
		if ( FndWord ) {
			if ( !StrOnly ) {
				S_Str = "(^|[" + Make_Literal_X( BChars ) + "]" + S_Str + "$|[" +
						Make_Literal_X( EChars ) + "])";
			}
			if ( FndWord > 0 ) {
				Pop_Mark;
				Left;
				Mark_Pos;
				Word_Left;
				if ( Svl( Word2 ) ) {
					Word_Left;
				}
				Left;
			}
		}
//DebugLog( 1, "DoMatch-3", "%d|%s|%s|%s|", c_col, str1, estr1, s_str );
	}
	else {
		// If we didn't find a word to match the first time then try again
		if ( !Second_Time ) {
			Pop_Mark;
			Second_Time = true;
			First_Word;
			TStr = "";
			FndWord = false;
			goto Find_Match_Str;
		}

_NoMatch:
		Pop_Mark;
		Goto_Mark;
		Msg = "Nothing to match.";
		goto Macro_Exit;
	}
//DebugLog( 1, "LangDoMatch", "!%s!%s!%s!%s!%s!%s!", TStr, Str1, MStr1, EStr1, S_Str, CStr1 );

	// Start search
	B_Count = 1;
	S_Res = 1;
	if ( ShowMessage ) {
		Msg = "Matching \"" + Copy( TStr, 2, Svl( TStr ) - 2 ) + "\"...";
		if ( EnableAbort ) {
			Msg += "  Press <ESC> to Abort.";
		}
		Make_Message( Msg );
	}
	Working;
	Jx = 1;                               // Set length of found string to 1
	while ( S_Res && B_Count ) {
		if ( EnableAbort ) {
			if ( Check_Key ) {
				if ( ( Key1 == 27 ) && ( Key2 == 1 ) ) {
					// the <ESC> key pressed, abort the search
					Pop_Mark;
					Goto_Mark;
					Return_Int = -1;
					Msg = "Match aborted.";
					break;
				}
			}
		}
		if ( Direction == 0 ) { // Perform search based on direction
			if ( Scope > 0 ) {
//				if ( C_Line > ( T_Line + Scope ) ) {
				if ( C_Line > ( T_Line + Scope - 1 ) ) {
					S_Res = 0;
					break;
				}
			}
			// Position one character after end of last found string
			Goto_Col( C_Col + Jx );
			// Skip delimiter characters
			while ( !At_Eol && XPos( Cur_Char, SkipBChars, 1 ) ) {
				Right;
			}
		}
		else {
			if ( Scope > 0 ) {
//				if ( C_Line < ( T_Line - Scope ) ) {
				if ( C_Line < ( T_Line - Scope - 1 ) ) {
					S_Res = 0;
					break;
				}
			}
			Left;
			// Skip delimiter characters
			while ( ( ( C_Line > 1 ) || ( C_Col > 1 ) ) &&
					XPos( Cur_Char, SkipBChars, 1 ) ) {
				Left;
			}
		}
		S_Res = Find_Text( S_Str, Scope, _regExp | Direction );
		if ( S_Res == 0 ) {                   // If search failed then exit
			break;
		}
		if ( ( GetStatusAtCursor( ) & ( _gsac_Comments | _gsac_String ) ) &&
				!StartInCmt ) {
			continue;
		}
//DebugLog( 1, "LangdoMatch", "%d %d |%s|%s|", c_line, b_count, found_str, get_line );
		FStr = Caps( Found_Str );
//DebugLog( 1, "LangDoMatch", "|%s|", FStr );
		if ( ( Svl( FStr ) > 2 ) && !StrOnly ) {
			// If the first char is a space or a ;
			if ( XPos( Copy( FStr, 1, 1 ), BChars, 1 ) ) {
				FStr = Copy( FStr, 2, 20 );     // then eliminate it
				while ( !At_Eol && XPos( Cur_Char, BChars, 1 ) ) {
					Right;
				}
			}
			// If it ended in a space, ; or . then
			if ( XPos( Copy( FStr, Length( FStr ), 1 ), EChars, 1 ) ) {
				FStr = Copy( FStr, 1, Length( FStr ) - 1 );  // eliminate that char
			}
		}
		if ( DMatch ) {
			// Check if part of a double word when double words are supported
			TStr = "";
			Jx = false;
			Mark_Pos;
			if ( Direction ) {                // Searching backwards
				Left;
				if ( Cur_Char == " " ) {
					Jx = true;
					do {
						TStr = Cur_Char + TStr;
						Left;
					} while ( !XPos( Cur_Char, BChars, 1 ) );
					Right;
				}
				TStr = Caps( TStr ) + FStr;
//				DebugLog( 1, "DoMatch", "%d [%s][%s][%s]", jx, tstr, fstr, found_str );
			}
			else {                            // Searching forwards
				Mark_Pos;
				Goto_Col( C_Col + Svl( FStr ) );
				if ( Cur_Char == " " ) {
					Jx = true;
					do {
						TStr += Cur_Char;
						Right;
					} while ( !XPos( Cur_Char, EChars, 1 ) && !At_Eol );
				}
				Goto_Mark;
				TStr = FStr + Caps( TStr );
//				DebugLog( 1, "DoMatch", "%d [%s][%s][%s]", jx, tstr, fstr, found_str );
			}
			if ( Jx ) {
				Jx = false;
        if ( XPos( Delim + TStr + Delim, IStr1, 1 ) ) {
          // found ignore string so continue to next match
          Jx = true;
        }
        else if ( XPos( Delim + TStr + Delim, Str1, 1 ) ) {
					Jx = true;
					// found the first match string so, increment the match count
					++B_Count;
				}
				else if ( XPos( Delim + TStr + Delim, EStr1, 1 ) ) {
					Jx = true;
					// found the second match string, decrement the match count
					--B_Count;
				}
				else if ( XPos( Delim + TStr + Delim, MStr1, 1 ) ) {
					Jx = true;
//					if ( B_Count == 1 ) {
					if ( B_Count == 1 && !SkipMid ) {
						--B_Count;
					}
				}
			}
			if ( Jx ) {
				// Double word match found so skip single word checks
				Pop_Mark;
				FStr = TStr;
				Jx = Svl( FStr );
				continue;
			}
			Goto_Mark;
		}
    if ( XPos( Delim + FStr + Delim, IStr1, 1 ) ) {
      // found ignore string so continue to next match
    }
    else if ( XPos( Delim + FStr + Delim, Str1, 1 ) ) {
			// found the first match string so, increment the match count
			if ( Svl( CStr1 ) && !Direction ) {
				Mark_Pos;
				Jx = Find_Text( CStr1, 1, _regExp ) != 0;
				if ( ContMatch == Jx ) {
					--B_Count;
					Pop_Mark;
					Eol;
				}
				else {
					Goto_Mark;
				}
			}
			++B_Count;
		}
		else if ( XPos( Delim + FStr + Delim, EStr1, 1 ) ) {
			// found the second match string, decrement the match count
			if ( Svl( CStr1 ) && Direction ) {
				Mark_Pos;
				Jx = Find_Text( CStr1, 1, _regExp ) != 0;
				if ( ContMatch == Jx ) {
					++B_Count;
				}
				Goto_Mark;
			}
			--B_Count;
		}
		else if ( XPos( Delim + FStr + Delim, MStr1, 1 ) ) {
//			if ( B_Count == 1 ) {
			if ( B_Count == 1 && !SkipMid ) {
				--B_Count;
			}
		}
		Jx = Svl( FStr );
	}  // while

	if ( S_Res == 0 ) {                   // Unsuccessful match
		Pop_Mark;
		Goto_Mark;
		if ( Scope > 0 ) {
			Msg = "No match within " + Str( Scope ) + " lines.";
		}
		else {
			Msg = "No match found.";
		}
		Return_Int = 1;
	}
	else if ( B_Count == 0 ) {            // Successful match
		F_Line = C_Line;
		F_Col = C_Col;

		if ( C_Line > T_Line ) {
			Jx = C_Line - T_Line;
		}
		else {
			Jx = T_Line - C_Line;
		}

		Goto_Mark;
		Mark_Pos;
		T_Col = C_Col;
		T_Line = C_Line;

    int Highlight_Block = Parse_Int( "/HI=", ParmStr );

    if ( Parse_Int( "/BL=", ParmStr ) ) {
      Highlight_Block = 2;
    }

		if ( Jx < Win_CHeight ) {
			while ( Jx > 0 ) {
				--Jx;
				if ( F_Line > T_Line ) {
					Down;
				}
				else {
					Up;
				}
			}
		}
		else {
      if ( Highlight_Block == 1 ) {
        Highlight_Block = false;
			}
		}
		// Remove position marker
		Pop_Mark;
    if ( Parse_Int( "/RC=", ParmStr ) ) {
			// Return to original position
			Goto_Mark;
		}
		else {
			Pop_Mark;
			Goto_Line( F_Line );
			Goto_Col( F_Col );
		}
		if ( Highlight_Block ) {
			if ( F_Line > T_Line ) {
				F_Col += Svl( FStr );
			}
			else if ( T_Line > F_Line ) {
				++T_Col;
			}
			else {
				if ( F_Col > T_Col ) {
					F_Col += Svl( FStr );
				}
				else {
					++T_Col;
				}
			}
      if ( Highlight_Block == 2 ) {
        if ( F_Line == T_Line ) {
          if ( F_Col > T_Col ) {
            Jx = T_Col;
            T_Col = F_Col;
            F_Col = Jx;
          }
        }
        if ( F_Line > T_Line ) {
          Jx = T_Col;
          T_Col = F_Col;
          F_Col = Jx;

          Jx = T_Line;
          T_Line = F_Line;
          F_Line = Jx;
        }
        Block_Line1 = F_Line;
        Block_Line2 = T_Line;
        Block_Col1 = F_Col;
        Block_Col2 = T_Col - 1;
        Block_Stat = 3;
      }
      else {
        Set_Highlight( F_Line, F_Col, T_Line, T_Col );
      }
		}
		Msg = "Match found.";
		Return_Int = 0;
	}

Macro_Exit:
	if ( ShowMessage ) {
		Make_Message( Msg );
	}
	Refresh = SavRefresh;
	Pop_Undo;
	Redraw;
  g_LangInCmt = 0;
  return ( Return_Int );

}  // LangDoMatch

void LangCloseParen(
		str LangPrefix = Parse_Str( "/LP=", MParm_Str ),
		str ParmStr 	 = MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 09-Apr-96  13:59

	Function: Auto match the opening paren for the specified language.

  Entry   : str LangPrefix  - The language name
						str ParmStr			- Additional parameters ( See LangDoMatch )

	Exit    : None
	Author  : Dan Hughes

							 Copyright (C) 1996 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
	int SavRefresh = Refresh;
	int TSearch_Highlight;

  Push_Undo;
	Refresh = False;
  Text( ")" );
  if ( ( ( GetStatusAtCursor( ) & _gsac_Comments ) == 0 ) &&
      Svl( LangPrefix ) ) {
  	Left;
  	LangDoMatch( LangPrefix, ")", ParmStr + "/RC=1/HI=1/LS=20" );
		TSearch_Highlight = Search_Highlight;
		Right;
		Search_Highlight = TSearch_Highlight;
	}
	Refresh = SavRefresh;
  Pop_Undo;

}  // LangCloseParen

int Match( ) trans2
/******************************************************************************
																MULTI_EDIT MACRO

	Function: Calls the matching macro defined for the language specified by
						the filename extension of the current file.  If no macro is defined,
						the macro name is determined by the first three characters of the
						language type followed by 'MTCH'. For example, the pascal matching
						macro would be named 'PASMTCH', the C macro would be 'CMTCH'

							 (C) Copyright 1992 by American Cybernetics, Inc.
******************************************************************************/
{
	str TStr;
	str Language;
	str LanguageRec[ max_Line_Length ];

	Error_Level = 1;
	if ( LangGetRecord( Language, LanguageRec ) == _noError ) {
		TStr = Parse_Str( "\x7F" + _db_lang_MatchMac + "=", LanguageRec );
	}
  Return_Int = 0;
	if ( Svl( TStr ) == 0 ) {
		if ( Svl( Language ) != 0 ) {
			TStr = Copy( Language, 1, 8 ) + "^" + Copy( Language, 1, 3 ) +
          "Mtch " + MParm_Str + "/HI=1";
		}
	}
	if ( Svl( TStr ) != 0 ) {
		Error_Level = 0;
    Rm( TStr + " " + MParm_Str );
	}
	if ( Error_Level != 0 ) {
		Make_Message( "NOT Supported for this file extension." );
		Error_Level = 0;
	}
  return ( Return_Int );

}  // Match

void Lang_Menu( ) trans2
/******************************************************************************
															 Multi-Edit Macro
														 12-06-1996--12  22:41

	Function: Menu of language types for extension setup.
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

						Copyright (C) 1991-1996 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	// GET_DB_RECORD stores the initial amount of records in global_int("@LANGI")
	str ExtraParms = "";
	str LangRec[ max_Line_Length ];
	str Language[ 40 ];
	str TStr;

  int OldWinId = Window_Id;
	int List_Mode 	= Parse_Int( "/LM=", MParm_Str );
	int SavRefresh 	= Refresh;
	int Jx;
  int scid = GetSysCmdWid();

  refresh = false;

	if ( Parse_Int( "/CE=", MParm_Str ) ) {
    if(scid)
        switch_window(scid);
		ExtraParms = "/NL=1" + "/FV=" +
				Parse_Str( "LS=", Global_Str( "." + Get_Extension( File_Name ) ) );
	}
	int SavWinId 		= Window_Id;

	if ( !XPos( "/LM=", MParm_Str, 1 ) ) {
		List_Mode = 2;
	}
	Mark_Pos;
//  RM( "Get_Db_Record /NDF=1/F=" + _ConfigFile +
//			"/DPT=LANGUAGE.DB/DBF=LANG/AGLO=@LANGI/#=1");
	GetDbRecord( _ConfigFile, "LANGUAGE.DB", "LANG", "", 1, 0, "", 0,
			"/AGLO=@LANGI" );
	Switch_Win_Id( SavWinId );
	Goto_Mark;
  Db( _ConfigFile, "LANGUAGE.DB", _Headers, "LANGUAGE.HDR",
			"Languages", "Language Setup", "@LANG", List_Mode,
			ExtraParms + "/NDH=1/PRE=LANG/H=" + languages_HelpLink +
			"/BMP=BT_SETUP_108/FV=" + Parse_Str( "/STR=", MParm_Str ) +
			"/MACRO=Lang_Warning"
			);

	Set_Global_Int( "@LANGI", 0 );
	// Clear language record global
	Set_Global_Str( _LangRecGlob +
			Parse_Str( "\x7F" + "LANG=", Global_Str( "@Lang" ) ) , "" );

	LangRec = Global_Str( "@Lang" );
	Language = Parse_Str( "\x7F" + "LANG=", LangRec );
	if ( LangRec != Global_Str( "@TLang" ) ) {
		// Update tag filename global
		TStr = Parse_Str( "\x7F" + _db_lang_TagFile + "=", LangRec );
		TStr = TranslateCmdLine( TStr, "" );
		Set_Global_Str( _tag_FName_Glob + Language, TStr );
		// Update the language properties for all windows associated with Language
		TStr = Parse_Str( "\x7F" + _db_lang_InitMac + "=", LangRec );
		if ( Svl( TStr ) == 0  ) {
			TStr = Copy( Language, 1, 8 ) + "^" + Copy( Language, 1, 3 ) + "SetX";
		}
		if ( Svl( TStr ) != 0 ) {
			Refresh = false;
			do {
				// Run only for window associated with language
				if ( Length( Keywords_Str ) != 0 ) {
					Jx = XPos( "_", Keywords_Str, 1 ) - 1;
					if ( Caps( Language ) == Caps( Copy( Keywords_Str, 1, Jx ) ) ) {
						Rm( TStr );
					}
				}
				Switch_Window( Cur_Window + 1 );
			} while ( Window_Id != SavWinId );
			Refresh = SavRefresh;
		}
	}
  switch_window(OldWinId);
	Set_Global_Str( "@TLang", "" );
	Set_Global_Str( "@Lang", "" );

}  // Lang_Menu

void Lang_Warning trans2
/*******************************************************************************
															 MULTI-EDIT MACRO

Name:  LANG_WARNING

Description:  Warns user that he cannot just arbitrarily add language types
							without having support for them.  Also handles the
							reinitializing of syntax highlighting parameters on the fly.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	str Language[ 40 ];
	str LangRec[ max_Line_Length ];

	int SavWinId = Window_Id;

	Mark_Pos;
	if ( ( Parse_Int( "/P=", MParm_Str ) ) ) {
		LangRec = Global_Str( "@Lang" );
		Language = Parse_Str( "\x7F" + "LANG=", LangRec );
		if ( LangRec != Global_Str( "@TLang" ) ) {
			// Only update when a change was made
//		if ( Svl( LangRec ) > ( Svl( Language ) + 6 ) ) {
      Set_Global_Str( "@" + Copy( Language, 1, 26 ) + "_SYNTAX", LangRec );
			// This will reinit the syntax highliting for this language
			Rm( "Set_Syntax_Parms /LANG=" + Language );
		}
		if ( Parse_Int( "/NOCHECK=", MParm_Str ) == 0 ) {
			//check record count against orignal amount
			Mark_Pos;
//      Rm( "Get_Db_Record /NDF=1/F=" + _ConfigFile +
//					"/DPT=LANGUAGE.DB/DBF=LANG/AGLO=@TLANGI/FV=" + Language );
			GetDbRecord( _ConfigFile, "LANGUAGE.DB", "LANG", Language, 0, 0, "",
					0, "/AGLO=@TLANGI" );
			Goto_Mark;
			if ( Global_Int( "@TLANGI" ) > Global_Int( "@LANGI" ) ) {
				Rm( "MEERROR^MessageBox /T=WARNING/B=1/M=If you added a new language" +
						" types, be sure that you have the appropriate support macros." );
			}
			Set_Global_Int( "@TLangI", 0 );
		}
	}
	else {
		Set_Global_Str( "@TLang", Global_Str( "@Lang" ) );
	}
	Switch_Win_Id( SavWinId );
	Goto_Mark;

}  // Lang_Warning

void _CommentCode( struct TCommentChars rCC )
/******************** Multi-Edit VOID Macro Function ************************

 NAME:        _CommentCode               *INTERNAL*

 DESCRIPTION: Translates current block mark into a comment block
							If block_stat = 0,  current line using open,close comment string
															1,  current line using eol comment string
															2,  remainder of current line using eol string
															3,  start,end block mark with comment chars

 PARAMETERS:  None

 RETURNS:     (void)

 COMMENTS:

 NOTES:       NOTES: Beware of creating nested comments.  Most languages
							do not support them.


*****************************10-06-94 01:53pm*******************************/
{
	int TRefresh 					 = Refresh;
	int TInsert_Mode 			 = Insert_Mode;
	int TPersistent_Blocks = Persistent_Blocks;
	int KeepMarking				 = g_KeepBlkMarking;
	int BLin1 						 = Block_Line1;
	int BLin2 						 = Block_Line2;
	int BCol1 						 = Block_Col1;
	int BCol2 						 = Block_Col2;
	int SavBlk					   = 0;
	int LenOC1 						 = Length( rCC.szOpenComment1 );
	int LenCC1 						 = Length( rCC.szCloseComment1 );
	int LenOC2 						 = Length( rCC.szOpenComment2 );
	int LenCC2 						 = Length( rCC.szCloseComment2 );
	int Jx;
	int Jy;

	str TStr[ Max_Line_Length ];

	Push_Undo;
	Mark_Pos;

	Refresh = False;
	Persistent_Blocks = True;

	// Check if cursor in a block
	if ( CursorInBlock( True ) == False ) {
		// Push block on stack and hide if block marked
	 	SavBlk = PushBlock( True );
	}
	switch ( Block_Stat ) {
		case _StrBlock :										// stream mark - open and close
			Insert_Mode = True;
			if ( ( LenOC1 == 0 ) && ( LenCC1 == 0 ) ) {
				if ( Length( rCC.szEOLComment1 ) ) {
					// Use EOL comment on each line
					for ( Jx = BLin1; Jx <= BLin2; ++Jx ) {
						Goto_Line( Jx );
						if ( Jx == BLin1 ) {
							Goto_Col( BCol1 );
						}
						else if ( ( BCol2 == 0 ) && ( BLin2 == Jx ) ) {
							break;
						}
						else {
							Goto_Col( 1 );
						}
						if ( Shorten_Str( Get_Line( ) ) != '' ) {
							Text( rCC.szEOLComment1 );
						}
					}
				}
			}
			else {
				if ( LenOC2 && LenCC2 ) {
					// Check to see if there are already comment1 characters
					Mark_Pos;
					Goto_Line( BLin1 );
					Goto_Col( BCol1 );
					while ( Jy = Find_Text( rCC.szOpenComment1, BLin2 - BLin1 + 1, 0 ) ) {
						if ( C_Line <= BLin2 ) {
							if ( ( C_Line == BLin2 ) && ( C_Col > BCol2 ) ) {
								// No comment1 chars in block
								Jy= 0;
								break;
							}
							Right;
							if ( ( GetStatusAtCursor( ) & _GSAC_BlkCmt1 ) == 0 ) {
								// Not in comment, check for more
								continue;
							}
						}
						else {
							Jy = 0;
						}
						break;
					}
					if ( Jy ) {
						// Use comment2 characters
						rCC.szCloseComment1 = rCC.szCloseComment2;
						rCC.szOpenComment1 = rCC.szOpenComment2;
					}
					Goto_Mark;
				}
				Goto_Line( BLin2 );
				Goto_Col( BCol2 + 1 );
				Text( rCC.szCloseComment1 );
				Block_Col2 = C_Col - 1;

				Goto_Line( BLin1 );
				Goto_Col( BCol1 );
				Text( rCC.szOpenComment1 );
				Block_Col1 = BCol1;
			}
			break;

		case _ColBlock :										// column mark - use eol if available
																				//               else use open,close
//			if ( BCol1 == BCol2 ) {
				call CommentLine;
//			}
			break;

		case _LinBlock :					 	// line mark     - try eol, else open,close
			call CommentLine;
			break;

		case 0 :                  // no block mark - open and close line
		default:
			BLin1 = C_Line;
			BCol1 = 1;
			BLin2 = C_Line;
			call CommentLine;
	}
	Insert_Mode = TInsert_Mode;
	Goto_Mark;
	if ( Block_Stat == 0 ) {
		Down;
	}
	// Pop block off stack and show if one pushed
	if ( SavBlk ) {
		PopBlock( True );
	}
	else if ( KeepMarking < 1 ) {
		Block_End;
	}
	Pop_Undo;
	Redraw;
	Persistent_Blocks = TPersistent_Blocks;
	Refresh = TRefresh;
	return ( );


CommentLine:
	if ( Length( rCC.szEOLComment1 ) ) {
		// Insert EOL comment on each on
		Insert_Mode = True;
		for ( Jx = BLin1; Jx <= BLin2; ++Jx ) {
			Goto_Line( Jx );
			Goto_Col( BCol1 );
			TStr = Get_Line( );
			if ( Shorten_Str( TStr ) != '' ) {
				Text( rCC.szEOLComment1 );
			}
		}
	}
	else {
		// Use open and close comment around each line
		Insert_Mode = False;            // Overwrite
		for ( Jx = BLin1; Jx <= BLin2; ++Jx ) {
			Goto_Line( Jx );
			Goto_Col( BCol1 );
			TStr = Get_Line( );
			if ( Shorten_Str( TStr ) != '' ) {
				Jy = 0;
				if ( LenOC2 && LenCC2 ) {
					Mark_Pos;
					Tabs_To_Spaces( TStr );
					Jy = 1;
					// Try to find open comment 1 chars in line
					while ( Jy = XPos( rCC.szOpenComment1, TStr, Jy ) ) {
						++Jy;
						Goto_Col( Jy );
						if ( ( GetStatusAtCursor( ) & _GSAC_BlkCmt1 ) != 0 ) {
							break;                    // Found comment
						}
					}
					TStr = Get_Line( );
					Goto_Mark;
				}
				TStr = Copy( TStr, BCol1, Svl( TStr ) - BCol1 + 1 );
				if ( Jy ) {
					Text( rCC.szOpenComment2 + TStr + rCC.szCloseComment2 );
				}
				else {
					Text( rCC.szOpenComment1 + TStr + rCC.szCloseComment1 );
				}
			}
		}
	}
	ret;

}  // _CommentCode

void _UncommentCode( struct TCommentChars rCC )
/******************** Multi-Edit VOID Macro Function ************************

 NAME:         _UncommentCode                *INTERNAL*

 DESCRIPTION:  Translates current block mark to uncommented code block

 PARAMETERS:   None

 RETURNS:      void

 COMMENTS:

 NOTES:       Beware of creating nested comments.  Most languages
							do not support them.

*****************************10-13-94 03:34pm*******************************/
{
	int sv_refresh 	= refresh;
	int sv_pb 			= persistent_blocks;
	int KeepMarking	= g_KeepBlkMarking;
	int BLin1 			= Block_Line1;
	int BLin2 			= Block_Line2;
	int BCol1 			= Block_Col1;
	int BCol2 			= Block_Col2;
	int SavBlk 			= 0;
	int LenOC1			= Length( rCC.szOpenComment1 );
	int LenCC1			= Length( rCC.szCloseComment1 );
	int LenOC2			= Length( rCC.szOpenComment2 );
	int LenCC2			= Length( rCC.szCloseComment2 );
	int Jx;
	int Jy;

	str TStr[ Max_Line_Length ];
	str If_Begin_Char = "^[ \t\xFF]*";
	str srchkey;
	str szFilExt;
	str szExtRef;
	str szLanguageRecord;

	Push_Undo;
	Mark_Pos;

	/* >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> */
	Refresh = False ;
	Persistent_Blocks = True;

	// Check if cursor in a block
	if ( CursorInBlock( True ) == False ) {
		// Push block on stack and hide if block marked
	 	SavBlk = PushBlock( True );
	}
	switch ( Block_Stat ) {
		case _StrBlock :										// stream mark - open and close
			Goto_Line( BLin1 );
			Goto_Col( BCol1 );
			TStr = Get_Line( );
//			if ( ( Jx = Length( rCC.szEOLComment1 ) ) != 0 ) {
//				if ( Lower( Copy( TStr, BCol1, Jx ) ) == rCC.szEOLComment1 ) {
//				}
//			}
//			if ( ( Jx = Length( rCC.szEOLComment2 ) ) != 0 ) {
//				if ( Lower( Copy( TStr, BCol1, Jx ) ) == rCC.szEOLComment2 ) {
//				}
//			}
			if ( ( Jx = Length( rCC.szOpenComment1 ) ) != 0 ) {
				if ( Caps( Copy( Get_Line( ), BCol1, Jx ) ) ==
						Caps( rCC.szOpenComment1 ) ) {
					Mark_Pos;
					Goto_Line( BLin2 );
					Goto_Col( BCol2 );
					Jy = Length( rCC.szCloseComment1 );
					if ( Caps( Copy( Get_Line( ), BCol2 - Jy + 1, Jy ) ) ==
							Caps( rCC.szCloseComment1 ) ) {
						Goto_Col( BCol2 - Jy + 1 );
						Del_Chars( Jy );
						Block_Col2 = C_Col - 1;
						Goto_Mark;
						Del_Chars( Jx );
						break;
					}
					else {
						Pop_Mark;
					}
				}
			}
			if ( ( Jx = Length( rCC.szOpenComment2 ) ) != 0 ) {
				if ( Caps( Copy( Get_Line( ), BCol1, Jx ) ) ==
						Caps( rCC.szOpenComment2 ) ) {
					Mark_Pos;
					Goto_Line( BLin2 );
					Goto_Col( BCol2 );
					Jy = Length( rCC.szCloseComment2 );
					if ( Caps( Copy( Get_Line( ), BCol2 - Jy + 1, Jy ) ) ==
							Caps( rCC.szCloseComment2 ) ) {
						Goto_Col( BCol2 - Jy + 1 );
						Del_Chars( Jy );
						Block_Col2 = C_Col - 1;
						Goto_Mark;
						Del_Chars( Jx );
						break;
					}
					else {
						Pop_Mark;
					}
				}
			}
			break;

		case _ColBlock :										// column mark - use eol if available
																				//               else use open,close
			If_Begin_Char = '';
			for ( Jx = BLin1; Jx <= BLin2; ++Jx ) {
				Goto_Line( Jx );
				Goto_Col( BCol1 );
				TStr = Get_Line( );
				Tabs_To_Spaces( TStr );
				if ( Shorten_Str( TStr ) != '' ) {
					if ( ( Jy = Length( rCC.szEOLComment1 ) ) != 0 ) {
						if ( Caps( Copy( TStr, BCol1, Jy ) ) == Caps( rCC.szEOLComment1 ) ) {
							Del_Chars( Jy );
							continue;
						}
					}
					if ( ( Jy = Length( rCC.szEOLComment2 ) ) != 0 ) {
						if ( Caps( Copy( TStr, BCol1, Jy ) ) == Caps( rCC.szEOLComment2 ) ) {
							Del_Chars( Jy );
							continue;
						}
					}
					if ( ( Jy = Length( rCC.szEOLComment3 ) ) != 0 ) {
						if ( Caps( Copy( TStr, BCol1, Jy ) ) == Caps( rCC.szEOLComment3 ) ) {
							Del_Chars( Jy );
							continue;
						}
					}
					if ( ( Jy = Length( rCC.szEOLComment4 ) ) != 0 ) {
						if ( Caps( Copy( TStr, BCol1, Jy ) ) == Caps( rCC.szEOLComment4 ) ) {
							Del_Chars( Jy );
							continue;
						}
					}
					if ( LenOC1 ) {
						if ( Caps( Copy( TStr, BCol1, LenOC1 ) ) ==
								Caps( rCC.szOpenComment1 ) ) {
							call UncommentLine1;
							continue;
						}
					}
					if ( LenOC2 ) {
						if ( Caps( Copy( TStr, BCol1, LenOC2 ) ) ==
								Caps( rCC.szOpenComment2 ) ) {
							call UncommentLine2;
							continue;
						}
					}
				}
			}
			break;

		case _LinBlock :										// line mark - try eol, else open,close
			for ( Jx = BLin1; Jx <= BLin2; ++Jx ) {
				Goto_Line( Jx );
				call UncommentLine;
			}
			break;

		case 0 :                  // no block mark - uncomment current line
		default:
			BCol1 = 1;
			call UncommentLine;
			break;
	}
	Goto_Mark;
	if ( Block_Stat == 0 ) {
		Down;
	}
	// Pop block off stack and show if one pushed
	if ( SavBlk ) {
		PopBlock( True );
	}
	else if ( KeepMarking < 1 ) {
		Block_End;
	}
	Pop_Undo;
	Redraw;
	Persistent_Blocks = sv_PB;
	Refresh = sv_Refresh;
	return ( );


UncommentLine:
	if ( Shorten_Str( Get_Line( ) ) != "" ) {  // Process current line not blank
		if ( rCC.szEOLComment1 != "" ) {    // Eol comment 1
			Goto_Col( BCol1 );
			SrchKey = If_Begin_Char + Make_Literal_X( rCC.szEOLComment1 );
			if ( Find_Text( SrchKey, 1, _RegExp ) ) {
				Forward_Till_Not( " \t\xFF" );
				Del_Chars( Length( rCC.szEOLComment1 ) );
				ret;
			}
		}
		if ( rCC.szEOLComment2 != "" ) {    // Eol comment 2
			Goto_Col( BCol1 );
			SrchKey = If_Begin_Char + Make_Literal_X( rCC.szEOLComment2 );
			if ( Find_Text( SrchKey, 1, _RegExp ) ) {
				Forward_Till_Not( " \t\xFF" );
				Del_Chars( Length( rCC.szEOLComment2 ) );
				ret;
			}
		}
		if ( LenOC1 ) {                     // Open comment 1
			Goto_Col( BCol1 );
			SrchKey = If_Begin_Char +  Make_Literal_X( rCC.szOpenComment1 );
			if ( Find_Text( SrchKey, 1, _RegExp ) ) {

UncommentLine1:
				Push_Undo;
				Forward_Till_Not( " \t\xFF" );
				Del_Chars( LenOC1 );
				Eol;
				Pop_Undo;
				SrchKey = Make_Literal_X( rCC.szCloseComment1 ) + "[ \t\xFF]*$";
				if ( Find_Text( SrchKey, 1, _RegExp | _Backward ) ) {
					Del_Chars( LenCC1 );
					ret;
				}
				else {
					Undo;
				}
			}
		}
		if ( LenOC2 ) {                     // Open comment 2
			Goto_Col( BCol1 );
			SrchKey = If_Begin_Char + Make_Literal_X( rCC.szOpenComment2 );
			if ( Find_Text( SrchKey, 1, _RegExp ) ) {

UncommentLine2:
				Push_Undo;
				Forward_Till_Not( " \t\xFF" );
				Del_Chars( LenOC2 );
				Eol;
				Pop_Undo;
				SrchKey = Make_Literal_X( rCC.szCloseComment2 ) + "[ \t\xFF]*$";
				if ( Find_Text( SrchKey, 1, _RegExp | _Backward ) ) {
					Del_Chars( LenCC2 );
				}
				else {
					Undo;
				}
			}
		}
	}
	ret;

}  // _UncommentCode

void GetCommentChars( struct TCommentChars rCC )
/******************************************************************************
															 Multi-Edit Macro
															 29-Jun-95  12:04

  Function: Fill the tCommentChars rCC structure with the comment chars for the
						language specified by the current file.

  Entry   : struct tCommentChars rCC	- Structure to contain comment chars

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	str szLanguageType;
	str szLanguageRecord[ max_Line_Length ];

	if ( LangGetRecord( szLanguageType, szLanguageRecord ) == _NoError ) {
		rCC.szOpenComment1  = Parse_Str( "\x7F" + _db_lang_OpenCmt1 + "=", szLanguageRecord );
		rCC.szCloseComment1 = Parse_Str( "\x7F" + _db_lang_CloseCmt1 + "=", szLanguageRecord );
		rCC.szEOLComment1   = Parse_Str( "\x7F" + _db_lang_EolCmt1 + "=", szLanguageRecord );
		rCC.nEOLColumn1			= Parse_Int( "\x7F" + _db_lang_EolCol1 + "=", szLanguageRecord );

		rCC.szOpenComment2  = Parse_Str( "\x7F" + _db_lang_OpenCmt2 + "=", szLanguageRecord );
		rCC.szCloseComment2 = Parse_Str( "\x7F" + _db_lang_CloseCmt2 + "=", szLanguageRecord );
		rCC.szEOLComment2   = Parse_Str( "\x7F" + _db_lang_EolCmt2 + "=", szLanguageRecord );
		rCC.nEOLColumn2			= Parse_Int( "\x7F" + _db_lang_EolCol2 + "=", szLanguageRecord );

		rCC.szEOLComment3   = Parse_Str( "\x7F" + _db_lang_EolCmt3 + "=", szLanguageRecord );
		rCC.nEOLColumn3			= Parse_Int( "\x7F" + _db_lang_EolCol3 + "=", szLanguageRecord );
		rCC.szEOLComment4   = Parse_Str( "\x7F" + _db_lang_EolCmt4 + "=", szLanguageRecord );
		rCC.nEOLColumn4			= Parse_Int( "\x7F" + _db_lang_EolCoL4 + "=", szLanguageRecord );

		if ( rCC.szOpenComment1 == "" ) {
			rCC.szOpenComment1 = rCC.szOpenComment2;
		}
		if ( rCC.szCloseComment1 == "" ) {
			rCC.szCloseComment1 = rCC.szCloseComment2;
		}
		if ( rCC.szEOLComment1 == "" ) {
			if ( rCC.szEOLComment2 != "" ) {
				rCC.szEOLComment1 = rCC.szEOLComment2;
				rCC.nEOLColumn1		= rCC.nEOLColumn2;
			}
			else if ( rCC.szEOLComment3 != "" ) {
				rCC.szEOLComment1 = rCC.szEOLComment3;
				rCC.nEOLColumn1		= rCC.nEOLColumn3;
			}
			else if ( rCC.szEOLComment4 != "" ) {
				rCC.szEOLComment1 = rCC.szEOLComment4;
				rCC.nEOLColumn1		= rCC.nEOLColumn4;
			}
		}
	}
	else {
		// die (do nothing, maybe a message)
		rCC.szOpenComment1  = "";
		rCC.szCloseComment1 = "";
		rCC.szEOLComment1   = "";
		rCC.nEOLColumn1			= 0;

		rCC.szOpenComment2  = "";
		rCC.szCloseComment2 = "";
		rCC.szEOLComment2   = "";
		rCC.nEOLColumn2			= 0;

		rCC.szEOLComment3   = "";
		rCC.nEOLColumn3			= 0;
		rCC.szEOLComment4   = "";
		rCC.nEOLColumn4			= 0;
	}
}  // GetCommentChars

void Comment( )
/******************************************************************************
															 Multi-Edit Macro
															 29-Jun-95  12:08

  Function: Control function for comment support macros.  Autodetects whether
						to comment or uncomment a code block.


							 Copyright (C) 1994-95 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int TRefresh = Refresh;
	int TPersistent_Blocks = Persistent_Blocks;
	int bCommentTheCode;
	int Jx;

	str TStr[ max_Line_Length ];

	struct TCommentChars rCC;

	Push_Undo;
	Refresh = False;
	Persistent_Blocks = True;

	GetCommentChars( rCC );

 	// ... insert code ... comment or uncomment code block
	if ( ( ( rCC.szOpenComment1 != "" ) && ( rCC.szCloseComment1 != "" ) ) ||
			( rCC.szEOLComment1 != "" ) ) {
		// using the first line or current line,
		// determine whether to comment code or uncomment code
		// ( there is no "toggle comments/uncomments in code block" !!! )
		bCommentTheCode = True;
		Mark_Pos;
		if ( CursorInBlock( True ) ) {
			Goto_Line( Block_Line1 );
			Goto_Col( Block_Col1 );
		}
		else {
			Goto_Col( 1 );										// No block marked, use line
		}
		if ( !Block_Stat ) {
			Block_Line2 = C_Line;
		}
		while ( C_Line <= Block_Line2 ) {   // Skip leading blank lines
			TStr = Get_Line( );
			Tabs_To_Spaces( TStr );
			if ( Svl( TStr ) ) {
				break;
			}
			Down;
		}
		if ( C_Line <= Block_Line2 ) {      // Only process non blank lines
			if ( ( Jx = Length( rCC.szEOLComment1 ) ) != 0 ) {
				if ( Caps( Copy( TStr, C_Col, Jx ) ) == Caps( rCC.szEOLComment1 ) ) {
					bCommentTheCode = False;
					goto Process;
				}
			}
			if ( ( Jx = Length( rCC.szEOLComment2 ) ) != 0 ) {
				if ( Caps( Copy( TStr, C_Col, Jx ) ) == Caps( rCC.szEOLComment2 ) ) {
					bCommentTheCode = False;
					goto Process;
				}
			}
			if ( ( Jx = Length( rCC.szEOLComment3 ) ) != 0 ) {
				if ( Caps( Copy( TStr, C_Col, Jx ) ) == Caps( rCC.szEOLComment3 ) ) {
					bCommentTheCode = False;
					goto Process;
				}
			}
			if ( ( Jx = Length( rCC.szEOLComment4 ) ) != 0 ) {
				if ( Caps( Copy( TStr, C_Col, Jx ) ) == Caps( rCC.szEOLComment4 ) ) {
					bCommentTheCode = False;
					goto Process;
				}
			}
			if ( ( Jx = Length( rCC.szOpenComment1 ) ) != 0 ) {
				if ( Caps( Copy( TStr, C_Col, Jx ) ) == Caps( rCC.szOpenComment1 ) ) {
					bCommentTheCode = False;
					goto Process;
				}
			}
			if ( ( Jx = Length( rCC.szOpenComment2 ) ) != 0 ) {
				if ( Caps( Copy( TStr, C_Col, Jx ) ) == Caps( rCC.szOpenComment2 ) ) {
					bCommentTheCode = False;
				}
			}

Process:
			Goto_Mark;
			if ( bCommentTheCode ) {
				_CommentCode( rCC );
			}
			else {
				_UncommentCode( rCC );
 			}
		}
		else if ( Block_Stat ) {
			Goto_Mark;
		}
		else {
			Pop_Mark;
		}
	}
	Pop_Undo;
	Persistent_Blocks = TPersistent_Blocks;
	Refresh = TRefresh;

}  // Comment

void CommentCode( )
/******************************************************************************
															 Multi-Edit Macro
															 29-Jun-95  12:11

  Function: Translates current block mark into a comment block
							If Block_Stat = 0,  current line using open,close comment string
															1,  current line using eol comment string
															2,  remainder of current line using eol string
															3,  start,end block mark with comment chars

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	struct TCommentChars rCC;

	GetCommentChars( rCC );
	_CommentCode( rCC );

}  // CommentCode

void UnCommentCode( )
/******************************************************************************
															 Multi-Edit Macro
															 29-Jun-95  12:11

  Function: Translates current block mark to uncommented code block.

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	struct TCommentChars rCC;

	GetCommentChars( rCC );
	_UncommentCode( rCC );

}  // UnCommentCode

str LangFindFunc( str ParmStr = MParm_Str ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Jan-97  23:23

	Function: Returns the name of the previous/next function.
	Entry   : /F=1		- Search for next function name else find previous
						/NR=1		- Do not restore cursor else restore to starting position
						/W=1		- Write the found string to the current line
											(Useful in templates)

	Exit    : str ( return_str ) - The found function.
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
********************************************************************( ldh )***/
{
	str TStr;
	str Language;
	str LanguageRec[ max_Line_Length ];

	int TRefresh = Refresh;

	Refresh = false;
	Error_Level = 1;
	if ( LangGetRecord( Language, LanguageRec ) == _noError ) {
		TStr = Parse_Str( "\x7F" + _db_lang_FindTagMac + "=", LanguageRec );
	}
  Return_Int = 0;
	Return_Str = "";
	if ( Svl( TStr ) == 0 ) {
		if ( Svl( Language ) != 0 ) {
			TStr = Copy( Language, 1, 8 ) + "^" + Copy( Language, 1, 3 ) +
          "FindTag";
		}
	}
	if ( Svl( TStr ) != 0 ) {
		Error_Level = 0;
		Mark_Pos;
    Rm( TStr + " " + ParmStr );
		if ( Parse_Int( "/NR=", ParmStr ) ) {
			Pop_Mark;
		}
		else {
			Goto_Mark;
		}
		if ( Parse_Int( "/W=", ParmStr ) == 1 ) {
			// Write function name in current line.  Useful for template support.
			Text( Return_Str );
		}
		Make_Message( Return_Str );
	}
	if ( Error_Level != 0 ) {
		Make_Message( "NOT Supported for this file extension." );
		Error_Level = 0;
	}
	Refresh = TRefresh;
  return ( Return_Str );

}  // LangFindFunc
