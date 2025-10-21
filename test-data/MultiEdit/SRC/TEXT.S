macro_file Text;
/******************************************************************************
														 Multi-Edit Macro File
															 15-Oct-97  16:45

	Function: `description`
	Author  : Dan Hughes

	$Header: /MeWin32/Src/TEXT.S 11    2/03/98 11:37p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *****************************************************************************/
#ifdef _Mew32_
	#include Win32.sh
	#include Messages.sh
	#include MewLib32.sh
#else
	#include Windows.sh
	#include MewLib.sh
#endif

#include MeTools.sh
#include Dialog.sh
#include MewHelp.sh
#include StdDlgs.sh
#include Mew.sh
#include ResWin.sh
#include Text.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif

#define hc_Bookmarks		"BOOKMARKS"
#define hc_RetRand			"RETRIEVE RANDOM ACCESS MARK"
#define hc_SetRand			"SET RANDOM ACCESS MARK"
#define hc_ClrRand			"CLEAR RANDOM ACCESS MARK"
#define hc_ChangeCase		"CHANGING CASE"


// Bookmark results dialog list filename
#define _bkm_Filename				"Bookmark.tmp"

// Bookmarks results dialog control ids
#define id_bkm_SetStr			201

#define id_bkm_GlobalCB		501

#define id_bkm_ViewBtn		1100
#define id_bkm_GotoBtn		1101
#define id_bkm_ClearBtn		1102
#define id_bkm_ClrAllBtn	1103
#define id_bkm_SetBtn			1104

#define id_bkm_Listbox    1000

// Bookmark results window field constants
#define _bml_CheckMark		"\x7F" + "CM="
#define _bml_MarkNo				"\x7F" + "#="
#define _bml_Text					"\x7F" + "T="
#define _bml_File					"\x7F" + "F="

void ChangeCharCase( ) trans2 {

	int SavRefresh 		= Refresh;
	int SavInsertMode = Insert_Mode;

	char TChar = Cur_Char;

	Push_Undo;
	Insert_Mode = True;
	Refresh = False;
	TChar = Translate( Cur_Char, "", "" );
	if ( TChar != Cur_Char ) {
		Del_Char;
		Text( TChar );
	}
	else {
		Right;
	}
	while ( At_Eol && !At_Eof) {
		Down;
		Goto_Col( 1 );
	}
	Redraw;
	Pop_Undo;
	Refresh = SavRefresh;
	Insert_Mode = SavInsertMode;

}  // ChangeCharCase


macro CHNGCASE TRANS2 {
/********************************MULTI-EDIT MACRO******************************

Name:  CHNGCASE

Description:  Changes the case of a block of text.

Parameters:  /U=1			Uppercase
							 =0			Lowercase
						 /T=0			Line
							 =1			Word
							 =2			Block

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	int  jx, tc, ti, casetype, blocktype,
			 tb1, tbs, tb2, tbl1, tbl2, tbc1, tbc2,
			 tpb = persistent_blocks;
	str  tstr ;

	push_undo;
	refresh = false;
	ti = insert_mode;
	insert_mode = true;
	casetype = parse_int('/U=', mparm_str);
	blocktype = parse_int('/T=', mparm_str);

	if(  blocktype == 0  ) {
		if(  casetype  ) {
			put_line( caps(get_line));
		} else {
			put_line( lower(get_line));
		}
	}
	if(  blocktype == 1  ) {
		if(  not(at_eol) & (xpos(cur_char,word_delimits,1) != 0)  ) {
			word_right;
		} else {
			if(  c_col > 1  ) {
				left;
				if(  xpos(cur_char,word_delimits,1)  ) {
					right;
				} else {
					right;
					word_left;
				}
			}
		}
		tc = c_col;
		tstr = get_word(word_delimits);
		if(  casetype  ) {
			tstr = caps(tstr);
		} else {
			tstr = lower(tstr);
		}

		goto_col(tc);
		del_chars( svl(tstr) );
		text( tstr );
	}
	if(  (block_stat != 0) & (blocktype == 2)  ) {
		persistent_blocks = TRUE;
		block_end;
		tbl1 = block_line1; tbl2 = block_line2;
		tbc1 = block_col1; tbc2 = block_col2;
		tbs = block_stat;
		mark_pos;
		jx = block_line1;
		while(  jx <= tbl2  ) {
			goto_line(jx);
			if(  tbs == 1  ) {
				if(  casetype  ) {
					put_line( caps(get_line));
				} else {
					put_line( lower(get_line));
				}
			}
			if(  tbs == 2  ) {
				goto_col(tbc1);
				tstr = copy(get_line, tbc1, tbc2 - tbc1 + 1);
				del_chars( svl(tstr) );
				if(  casetype  ) {
					tstr = caps(tstr);
				} else {
					tstr = lower(tstr);
				}
				text( tstr );
			}
			if(  tbs == 3  ) {
				goto_col(1);
				tb1 = 1;
				tstr = get_line;
				tb2 = svl( tstr );
				if(  jx == tbl1  ) {
					 goto_col(tbc1);
					 tb1 = tbc1;
				}
				if(  jx == tbl2  ) {
					tb2 = tbc2;
				}
				del_chars( tb2 - tb1 + 1);
				tstr = copy( tstr, tb1, tb2 - tb1 + 1);
				if(  casetype  ) {
					tstr = caps(tstr);
				} else {
					tstr = lower(tstr);
				}
				text(tstr);
			}
			++jx;
			down;
		}
		if(  tbs == 3  ) {
			goto_line(tbl1);
			goto_col(tbc1);
			str_block_begin;
			goto_line(tbl2);
			goto_col(tbc2 + 1);
			block_end;
		}
		goto_mark;
	}
	insert_mode = ti;
	pop_undo;
	persistent_blocks = tpb;
	redraw;
}

macro TEXTSORT TRANS2 {
/********************************MULTI-EDIT MACRO******************************

Name:	TextSort

Description:	Sorts lines of text.

Parameters:		/C=nn			Starting column of sort field.
							/L=nn			# of characters in sort field.
							/CASE			Ignore case of field.
							/D				Sort in descending order.
							/B				Sort the marked line block.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	int  tw, old_block_stat,
					 descending,
					 caps_on, sl, el,
					 c,
					 l,
					 tpb = persistent_blocks;
					 ;

		persistent_blocks = TRUE;
		push_undo;
		tw = wrap_stat;
		wrap_stat = false;
		insert_mode = true;
		refresh = false;
		working;
		mark_pos;
		old_block_stat = 0;
		Descending = xpos( '/D', MParm_Str, 1 ) == 0;
		Caps_On = Xpos( '/CASE', MParm_Str, 1 ) != 0;
		c = parse_int( '/C=', MParm_Str );
		l = parse_int( '/L=', MParm_Str );
		if(  c == 0  ) {
			c = 1;
		}
		if(  l == 0  ) {
			l = max_line_length;
		}

		if(  xpos( '/B', MParm_Str, 1 ) != 0  ) {
		 /* if(  Block_Stat != 1  ) {
				Make_Message( 'No line block marked.');
				goto exit;
			}*/
			old_block_stat = block_stat;
			sl = block_line1;
			el = block_line2;
			block_off;
		} else {
			eof;
			sl = 1;
			el = c_line;
			tof;
		}
		Make_Message( 'Sorting...' );
		qsort_lines( sl, el, descending, c, l, caps_on );
		Make_Message( 'Text sorted.');


exit:
		if(  old_block_stat > 0  ) {
			goto_line(sl);
			block_begin;
			goto_line(el);
			block_end;
		}
		wrap_stat = tw;
		pop_undo;
		refresh = true;
		goto_mark;
		persistent_blocks = tpb;

}

macro CENTER TRANS2 {
/********************************************************************************
																MULTI-EDIT MACRO

Name: CENTER

Description: Centers the line the cursor is on between column 1 and the right
							margin.


							 (C) Copyright 1991 by American Cybernetics, Inc.
********************************************************************************/

	int jx,oim=Insert_Mode;
	str tstr;
	refresh = false;
	Goto_Col(1);
	Push_Undo;
	Insert_Mode = True;
/* Delete leading spaces */
	while(  NOT(At_EOL) & (XPOS(Cur_Char,'|255|9|32',1) != 0)  ) {
		Del_Char;
	}
/* Store line into variable */
	Tstr = Shorten_Str(Get_Line);
	jx = Svl(Tstr);
	if(  jx > 0  ) {
		jx = (Right_Margin / 2) - (jx / 2);
/* Blank out existing line */
		Put_line('');
		Goto_Col(jx);
/* Put line at new position.  Works with tabs as spaces, or tabs. */
		Text(TStr);
	}
	redraw;
	Pop_Undo;
	Insert_mode=oim;
}


macro OPENLN TRANS2 {
/********************************************************************************
																MULTI-EDIT MACRO

Name: openln

Description: Opens a line below the current line, without moving the cursor.

							 (C) Copyright 1991 by American Cybernetics, Inc.
********************************************************************************/

	int  temp_ins ;
	push_undo;
	temp_ins = insert_mode;
	insert_mode = true;
	Mark_Pos;
	CR;
	Goto_Mark;
	Make_Message('Line opened.');
	insert_mode = temp_ins;
	pop_undo;
}

void OpenSpace ()
{
/********************************************************************************
																MULTI-EDIT MACRO

Name: OpenSpace

Description: Opens a blank space without moving the cursor.

               (C) Copyright 1997 by American Cybernetics, Inc.
********************************************************************************/

  int tInsert = Insert_Mode;
  push_undo;
	insert_mode = true;
	Mark_Pos;
  Text( " " );
	Goto_Mark;
	pop_undo;
  insert_mode = tInsert;
  make_message("Opened Space");
}

void SwapLines ()
/********************************************************************
                                                       Multi-Edit Macro
                                                        9/18/97 2:53PM

  Function: `Swap  the bottom line with the top line.
  Entry   : `entry`
  Exit    : `exit`

               (C) Copyright 1997 by American Cybernetics, Inc.

***********************************************************************/

{

  int tPB = Persistent_Blocks;
  Persistent_Blocks = True;
  Down;
  Block_Begin;
  Block_End;
  Up;
  Move_Block;
  Block_Off;
  Persistent_Blocks = tPB;
  make_message("Lines Swapped");
}  //  Swap_Line

void SwapWords ( int InInt = Parse_Int( "/I=", MParm_Str ))
{
  int tPB = Persistent_Blocks;
  Persistent_Blocks = True;
  Right;
  Word_Left;
  Str_Block_Begin;
  Word_Right;
  Block_End;

  if ( InInt== 0)
  {
    Word_Left;
    Word_Left;
    Move_Block;
  }
  else
  {
    Word_Right;
    Move_Block;
  }
  Block_off;

  Persistent_Blocks = tPB;
  make_message("Words Swapped");
}


macro Reformat Trans2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	REFORMAT

Description: Reformats the current paragraph from the current cursor position
						 down.

Parameters:
									/RC=n		1 = Restore Cursor position when done

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	if (read_only) {
		RM("MESSAGEBOX /B=2/T=Error/M=Can't reformat a paragraph in a read-only window!");
	} else {
		Push_Undo;
		Word_Wrap_Line( TRUE, Parse_Int('/RC=',MParm_Str) != 0);
		Pop_Undo;
		Make_Message('Paragraph reformatted.');
	}
}

macro Justify TRANS2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	JUSTIFY

Description: Justifies the current paragraph from the current cursor position
						 down.

Parameters:
									/RC=n		1 = Restore Cursor position when done

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	int  jx,jy,rr,jk, ti, tw, OldRefresh = Refresh,
					rc = Parse_Int('/RC=',Mparm_Str) ;

	push_undo;
	tw = wrap_stat;
	wrap_stat = false;
	ti = insert_mode;
	insert_mode = true;
	refresh = false;
	if(  Right_Margin > 132  ) {
		Make_Message('Right Margin too big.');
		Goto Exit2;
	}
	Make_Message('Justifying paragraph...');
	if(  (rc)  ) {
		Mark_Pos;
	}
	Working;
MAIN_LOOP:
	down;
	goto_col(1);
	if(  AT_EOL  ) {
		goto EXIT;
	}
	if(  Xpos(page_str,get_line,1)  ) {
		goto exit;
	}
	up;
M2:
	first_word;
/* remove trailing spaces */
	put_line( Shorten_Str(Get_Line) );
	jx = 0;

/* Count existing spaces */
SPACE_LOOP:
	if(  cur_char == ' '  ) {
		jx = jx + 1;
	}
	right;
	if(  NOT( AT_EOL )  ) {
		goto space_loop;
	}
	eol;
	left;
	jy = Right_Margin - c_col;
	if(  (jy <= 0) | (jX <= 0)  ) {
		goto NEXT_LINE;
	}
	rr = jx / jy;
	first_word;
	jx = 0;
	jk = 0;
/* Add in extra spaces until desired line length is reached */
	while(  NOT( AT_EOL )  ) {
		if(  cur_char == ' '  ) {
			jx = jx + 1;
			if(  jx >= rr  ) {
				if(  jk < jy  ) {
					jk = jk + 1;
					text(' ');
					right;
				}
				jx = 0;
			}
		}
		right;
	}

/* Repeat until at end of paragraph */
	if(  c_col > Right_Margin  ) {
		goto NEXT_LINE;
	}
	GOTO M2;
NEXT_LINE:
	down;
	eol;
	if(  c_col == 1  ) {
		goto EXIT;
	}
	if(  hard_cr != ''  ) {
		if(  xpos(hard_cr, get_line, 1)  ) {
			goto EXIT;
		}
	}

	GOTO MAIN_LOOP;

EXIT:
/* Move back to origninal position or to next paragraph */
	if(  (rc)  ) {
		Goto_Mark;
	} else {
		while ((get_line == "") && (!at_eof)) {
			Down;
		}
		first_word;
	}
	Make_Message('Paragraph justified.');
EXIT2:
	refresh = OldRefresh;
	wrap_stat = tw;
	pop_undo;
	redraw;
	insert_mode = ti;
}

macro UNJUSTIF TRANS2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	UNJUSTIF

Description: Unjustifies the current paragraph from the current cursor position
						 down.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	int  tw, OldRefresh = refresh;
	push_undo;
	tw = wrap_stat;
	wrap_stat = false;

	mark_pos;
	refresh = false;

	Make_Message('Unjustifying paragraph...');
	Working;
main_loop:
	first_word;
/* Check for end of paragraph */
	if(  AT_EOL  ) {
		goto EXIT;
	}
	if(  hard_cr != ''  ) {
		if(  xpos(hard_cr, get_line, 1)  ) {
			goto EXIT;
		}
	}
	while(  NOT( AT_EOL )  ) {
/* Skip over end of sentences, etc. */
		if(  pos(cur_char,'.!?:')  ) {
			right;
			right;
		}
/* Otherwise, remove occurances of more than one space */
		if(  cur_char == ' '  ) {
			right;
			while(  cur_char == ' '  ) {
				del_char;
			}
		}
		right;
	}
	down;
	goto Main_Loop;
EXIT:
	Make_Message('Paragraph Unjustified...');
	wrap_stat = tw;
	pop_undo;
	refresh = OldRefresh;
	goto_mark;
	redraw;

}

int CheckRuler ()
{
  int tw = GetSysCmdWid();
  if(!tw)
      tw = cur_window;
  return (RulerStatus(tw));
}
/*******************************************************************************
  Ruler - 9/6/95 3:22PM
  Toggle the Ruler on/off for the current window

 by John K. Perona, Copyright 1995 by American Cybernetics, Inc.

********************************************************************************/
#define file_meerr  (user_id + "MEERR.TMP")

void Ruler(win = parse_int("/WIN=", mparm_str)  )
{
  int jx;
  int t_win = cur_window;
  int t_refresh = refresh;

  refresh = False;
  if ( g_DefaultAllRuler && (win == 0) )
  {
    for ( jx = 1; jx <= Window_Count; jx++ )
    {
      switch_window (jx);
      if ( truncate_path (file_name) != file_meerr)
      {
        if ( window_handle && (RulerStatus(jx) == 0))
        {
          break;
        }
      }
    }
    if ( jx == (Window_Count + 1) )
    {
      for (jx = 1; jx <= Window_Count; jx++  )
      {
        switch_window (jx);
        if ( truncate_path (file_name) != file_meerr)
        {
          if (window_handle && (RulerStatus(jx) != 0))
          {
            RulerOff (jx);
          }
        }
      }
    }
    else
    {
      for (jx = 1; jx <= Window_Count; jx++  )
      {
        switch_window (jx);
        if ( truncate_path (file_name) != file_meerr)
        {
          if ( Window_handle && (RulerStatus(jx) == 0))
          {
            RulerOn (jx);
          }
        }
      }
    }
  }
  else
  {
    if( !win )
      win = GetSysCmdWid();


    if ( win == 0 )
    {
      win = cur_window;
    }

    if ( RulerStatus (win) == 0 )
    {
      RulerOn  (win);
    } else {
      RulerOff (win);
    }
  }
  refresh = t_refresh;
  switch_window (t_win);
} // Ruler

/*******************************************************************************
  Set_Ruler_Zero - 9/8/95 2:06PM

 by John K. Perona, Copyright 1995 by American Cybernetics, Inc.

********************************************************************************/
void Set_Ruler_Zero( win = parse_int("/WIN=", mparm_str),
                     ps = parse_int("/POS=", mparm_str) )
{
  if ( win == 0 )
  {
    win = cur_window;
  }
  if ( ps == 0 )
  {
    ps = c_col;
  }
  RulerZero (win, ps);
} // Set_Ruler_Zero

macro End_Of_Paragraph trans2 {
/********************************MULTI-EDIT MACRO******************************

Name: END_OF_PARAGRAPH

Description:  Finds the end of the current paragraph.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
  int first_word_col = 0;

	Refresh = FALSE;
LOOP:
  if(first_word_col != 0)
  {
    if(word_wrap_style & 2)
    {
      first_word;
      if( c_col != first_word_col)
      {
        up;
        eol;
        goto exit;
      }
    }
  }
	if(  (copy(get_line, 1, length(page_str)) == page_str)  ) {
		goto EXIT;
	}
	EOL;
	if(  (c_col == 1) | (At_EOF)  ) {
		goto EXIT;
	}
	LEFT;
	if(  cur_char == Hard_CR  ) {
		goto exit;
	}
  first_word;
  first_word_col = c_col;
	DOWN;
	GOTO LOOP;
EXIT:
}

macro Next_Paragraph trans2 {
/********************************MULTI-EDIT MACRO******************************

Name: NEXT_PARAGRAPH

Description:  Finds the beginning of the next paragraph.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	RM( 'End_Of_Paragraph' );
	Refresh = FALSE;
LOOP:
	DOWN;
	First_Word;
	if(  (cur_char == Hard_Cr) | (At_EOL) |
			(copy(get_line, 1, length(page_str)) == page_str)  ) {
		if(  Not(At_EOF)  ) {
			Goto LOOP;
		}
	}
}


macro MARKPOS trans2 {
/********************************MULTI-EDIT MACRO******************************

Name: MARKPOS

Description:  Just acts as an interface to the macro function MARK_POS.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	mark_pos;
	make_message('Position marked.');
 // display_line;
}

macro GOTOMARK trans2 {
/********************************MULTI-EDIT MACRO******************************

Name: GOTOMARK

Description:  Just acts as an interface to the macro function GOTO_MARK.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	if( mark_stack_count == 0 ) {
		make_message('No markers on stack.');
	} else {
		goto_mark;
		make_message('Position retrieved.');
	}
}

macro Set_Mark trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Description:	Uses the new random access marker stack to set 10 markers.
				If SET_MARK is executed without parameters, the user is prompted
				to press a number key (0-9, 0=10) to specify the marker #.  If a
				value of 1-10 is passed as a parameter, then the specified mark
				is set without prompting the user.

Parameters:		MParm_Str can contain 1-10 to denote setting that particular mark.

							(C) Copyright 1991-95 by American Cybernetics, Inc.
*******************************************************************************/
{
	int BookMark = 0;

	Val( BookMark, MParm_Str );
	SetRandomMark( BookMark, 0, "" );
	Return_Int = 100;

}  // Set_Mark

macro Get_Mark no_break trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Description:	Uses the new random access marker stack to retrieve 10 markers.
						If Get_Mark is executed without parameters, the user is prompted
						to press a number key (0-9, 0=10) to specify the marker #.  If a
						value of 1-10 is passed as a parameter, then the specified mark
						is retrieved without prompting the user.

Parameters:		MParm_Str can contain 1-10 to denote going directly to the mark.

							(C) Copyright 1991-95 by American Cybernetics, Inc.
*******************************************************************************/
{
	int BookMark = 0;

	Val( BookMark, MParm_Str );
	GetRandomMark( BookMark, 0 );
	Return_Int = 100;

}  // Get_Mark

macro Clr_Mark no_break trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Description:  Uses the new random access marker stack to clear 10 markers.
						If CLR_MARK is executed without parameters, the user is prompted
						to press a number key (0-9, 0=10) to specify the marker #.  If a
						value of 1-10 is passed as a parameter, then the specified mark
						is cleared without prompting the user.  Will also have the ability
						to clear all the markers.

Parameters:		MParm_Str can contain 1-10 to denote clearing that particular mark.
							Use 100 to clear all marks.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
	int BookMark = 0;

	Val( BookMark, MParm_Str );
	ClearRandomMark( BookMark, 0 );
	Return_Int = 100;

}  // Clr_Mark

int RandomMarkDlg( int Type, int GlobalMarks, str HelpCtx ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Sep-95  22:57

  Function:
  Entry   :
  Exit    :
  Globals :
  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int ActiveWinId  = Window_Id;
	int SavRefresh	 = Refresh;
	int Dlg;
	int Jx;
	int Bc;
	int Jk;
	int Line;
	int Position;
	int Row;
	int Offset;
	int DefaultBtn = 2;
	int DisableBtn = 0;
	int BookMark	 = 0;

	str Title = " Random Access Mark";
	str TStr	 = "Set  Get  Clear";

	if ( GlobalMarks ) {
		Title = " Global" + Title;
	}
	Title = Remove_Space( Copy( TStr, ( Type * 5 ) + 1, 5 ) ) + Title;

	Refresh = False;
	DlgCreate( Dlg );

	DlgAddCtrl( Dlg, dlg_BlackFrame, "",
			Dlg_PosOffset, Dlg_PosOffset + (Dlg_Units | 12),
			61, DLG_Units | 15,
			1010, 0, "" );

	for ( Jk = 1; Jk <= 9; ++Jk ) {
		Jx = True;
		if ( GlobalMarks == 1 ) {
			Jx = Global_Int( _g_GBmGlobal + Str( Jk ) );
			if ( !Switch_Win_Id( Jx ) ) {
				Jx = False;
				Line = 0;
			}
		}
		if ( Jx ) {
			Get_Mark_Record( Jk, 2, Line, Position, Row, Offset );
		}
		if ( Line > 0 ) {
			DisableBtn = 0;
			DlgAddCtrl( Dlg, dlg_BitmapStatic, "CHKMRK0",
					3 + ( 6 * ( Jk -  1 ) ), 1,
					0, 0,
					200 + Jk, 0, "" );
		}
		else {
			switch ( Type ) {
				case _bm_Set :
					if ( DefaultBtn == 2 ) {
						DefaultBtn = Jk + 100;
					}
					break;

					case _bm_Get :
					case _bm_Clear :
						DisableBtn = dlgf_Disable;
						break;
			}
		}
		DlgAddCtrl( Dlg, dlg_PushButton, "&" + Str( Jk ),
				2 + ( 6 * ( Jk -  1 ) ), 2,
				4, 0,
				100 + Jk, DisableBtn, "/R=" + Str( Jk + 100 ) );
	}
	Jk = 10;
	Jx = True;
	if ( GlobalMarks == 1 ) {
		Jx = Global_Int( _g_GBmGlobal + Str( Jk ) );
		if ( !Switch_Win_Id( Jx ) ) {
			Jx = False;
			Line = 0;
		}
	}
	if ( Jx ) {
		Get_Mark_Record( Jk, 2, Line, Position, Row, Offset );
	}
	if ( Line > 0 ) {
		DisableBtn = 0;
		DlgAddCtrl( Dlg, DLG_BitmapStatic, "CHKMRK0",
				3 + ( 6 * ( Jk -  1 ) ), 1,
				0, 0,
				200 + Jk, 0, "" );
	}
	else {
		switch ( Type ) {
			case _bm_Set :
				if ( DefaultBtn == 2 ) {
					DefaultBtn = Jk + 100;
				}
				break;

				case _bm_Get :
				case _bm_Clear :
					DisableBtn = dlgf_Disable;
					break;
		}
	}
	DlgAddCtrl( Dlg, dlg_PushButton, "1&0",
			2 + ( 6 * ( Jk - 1 ) ), 2,
			4, 0,
			100 + Jk, DisableBtn, "/R=" + Str( Jk + 100 ) );

	DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
			5, 4,
			dlg_StanBtnWidth, 0,
			2, 0, "/R=0" );

	if ( Type == _bm_Clear ) {
		DlgAddCtrl( Dlg, dlg_PushButton, "Clear &All",
				dlg_PosOffset + dlg_StanBtnWidth + 2, dlg_PosOffset + 0,
				0, 0,
				1000, 0, "/R=200" );
	}

	DlgAddCtrl( Dlg, dlg_PushButton, "&Help",
			48, dlg_PosOffset + 0,
			dlg_StanBtnWidth, 0,
			3, 0, "/R=2" );

	Return_Int = DlgExecute( Dlg, DefaultBtn, Title, HelpCtx, "", 0 );
	DlgKill( Dlg );

	if ( Return_Int > 0 ) {
		BookMark = Return_Int - 100;
	}
	Switch_Win_Id( ActiveWinId );
	Refresh = SavRefresh;
	return ( BookMark );

}  // RandomMarkDlg

int SetRandomMark(
	int BookMark 		= Parse_Int( "/B=", MParm_Str ),
	int GlobalMarks	= Parse_Int( "/M=", MParm_Str ),
	str Label		 		= Parse_Str( "/L=", MParm_Str )
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Sep-95  18:36

  Function:
  Entry   :
  Exit    :
  Globals :
  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int ActiveWinId  = Window_Id;
	int SavRefresh	 = Refresh;
	int SavTabExpand = Tab_Expand;
	int Jx;

	if ( GlobalMarks == 0 ) {
		GlobalMarks = g_GlobalBookMarks;
	}
	if ( BookMark == 0 ) {
		BookMark = RandomMarkDlg( _bm_Set, GlobalMarks, hc_SetRand );
	}
	if ( ( BookMark > 0 ) && ( BookMark < 11 ) ) {
		Refresh = False;
		// Get label
		if ( Svl( Label ) == 0 ) {
			Tab_Expand = False;
			Label = Remove_Space( Get_Line( ) );
			if ( Svl( Label ) > _maxSize_Bookmark ) {
				Label = Copy( Label, 1, _maxSize_Bookmark );
			}
			Tab_Expand = SavTabExpand;
		}
		if ( GlobalMarks == 1) {
			Jx = Global_Int( _g_GBmGlobal + Str( BookMark ) );
			if ( Jx ) {
				Set_Global_Int( _g_GBmGlobal + Str( BookMark ), 0 );
				if ( Switch_Win_Id( Jx ) ) {
					Set_Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( BookMark ), "" );
					Set_Mark_Record( BookMark, 2, 0, 0, 0, 0 );
				}
			}
		}
		Switch_Win_Id( ActiveWinId );
		Set_Mark( BookMark );
		if ( GlobalMarks == 1 ) {
			if ( BriefMode ) {
				Rm( "BRIEF^BrFindBuffer /ID=1/B=" + Str( Buffer_Id ) );
				Set_Global_Int( _g_GBmGlobal + Str( BookMark ), Return_Int );
			}
			else {
				Set_Global_Int( _g_GBmGlobal + Str( BookMark ), Window_Id );
			}
			Set_Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( BookMark ),
					"G" + Label );
		}
		else {
			Set_Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( BookMark ),
					" " + Label );
		}
		BookmarksUpdate( );
		Make_Message( "Bookmark #" + Str( BookMark ) + " set." );
		Refresh = SavRefresh;
		Redraw;
	}
	return ( Return_Int = BookMark );

}  // Set_Mark

int GetRandomMark(
	int BookMark 		= Parse_Int( "/B=", MParm_Str ),
	int GlobalMarks	= Parse_Int( "/M=", MParm_Str ),
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 15-Sep-95  23:26

  Function:
  Entry   :
  Exit    :
  Globals :
  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int ActiveWinId  = Window_Id;
	int SavRefresh	 = Refresh;
	int SavTabExpand = Tab_Expand;
	int BufferId;
	int Jx;

	if ( GlobalMarks == 0 ) {
		GlobalMarks = g_GlobalBookMarks;
	}
	if ( BookMark == 0 ) {
		BookMark = RandomMarkDlg( _bm_Get, GlobalMarks, hc_RetRand );
	}
	if ( ( BookMark > 0 ) && ( BookMark < 11 ) ) {
		Refresh = False;
		if ( GlobalMarks == 1 ) {
			Jx = Global_Int( _g_GBmGlobal + Str( BookMark ) );
			if ( Switch_Win_Id( Jx ) ) {
        Rm( "Select_Window" );
			}
		}
		Get_Mark( BookMark );
		Make_Message( "Bookmark #" + Str( BookMark ) + " retrieved." );
		Refresh = SavRefresh;
		Redraw;
	}
	return ( Return_Int = BookMark );

}  // GetRandomMark

int ClearRandomMark(
	int BookMark 		= Parse_Int( "/B=", MParm_Str ),
	int GlobalMarks	= Parse_Int( "/M=", MParm_Str ),
	) trans2
/******************************************************************************
															 Multi-Edit Macro
															 16-Sep-95  00:53

  Function:
  Entry   :
  Exit    :
  Globals :
  Macros  :

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/
{
	int ActiveWinId  = Window_Id;
	int SavRefresh	 = Refresh;
	int SavTabExpand = Tab_Expand;
	int Jx;
	int Jy;

	if ( GlobalMarks == 0 ) {
		GlobalMarks = g_GlobalBookMarks;
	}
	if ( BookMark == 0 ) {
		BookMark = RandomMarkDlg( _bm_Clear, GlobalMarks, hc_ClrRand );
	}
	if ( ( BookMark > 0 ) && ( BookMark < 11 ) ) {
		if ( GlobalMarks == 1 ) {
			Refresh = False;
			Jx = Global_Int( _g_GBmGlobal + Str( BookMark ) );
			Set_Global_Int( _g_GBmGlobal + Str( BookMark ), 0 );
			if ( Switch_Win_Id( Jx ) ) {
				Set_Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( BookMark ), "" );
				Set_Mark_Record( BookMark, 2, 0, 0, 0, 0 );
				Switch_Win_Id( ActiveWinId );
			}
			Refresh = SavRefresh;
			Redraw;
		}
		else {
			Set_Mark_Record( BookMark, 2, 0, 0, 0, 0 );
			Set_Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( BookMark ), "" );
		}
		BookmarksUpdate( );
		Make_Message( "Bookmark #" + Str( BookMark ) + " cleared." );
	}
	else if ( BookMark == 100 ) {
		Refresh = False;
		if ( GlobalMarks == 1 ) {
			for ( Jy = 1; Jy < 11; ++Jy ) {
				Jx = Global_Int( _g_GBmGlobal + Str( Jy ) );
				Set_Global_Int( _g_GBmGlobal + Str( Jy ), 0 );
				if ( Switch_Win_Id( Jx ) ) {
					Set_Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( Jy ), "" );
					Set_Mark_Record( Jy, 2, 0, 0, 0, 0 );
				}
			}
			Switch_Win_Id( ActiveWinId );
		}
		else {
			for ( Jy = 1; Jy < 11; ++Jy ) {
				Set_Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( Jy ), "" );
				Set_Mark_Record( Jy, 2, 0, 0, 0, 0 );
			}
		}
		BookmarksUpdate( );
		Make_Message( "All bookmarks cleared." );
		Refresh = SavRefresh;
		Redraw;
	}
	return ( Return_Int = BookMark );

}  // ClearRandomMark

void Bookmarks( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 14-Oct-97  16:49

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int M 				= Parse_Int( "/M=", MParm_Str );
  int Dlg 			= Parse_Int( "/DLG=", MParm_Str );
	int ActiveWin = Window_Id;
	int SRefresh	= Refresh;

	Refresh = false;
  switch ( M ) {

		case 0 :
  		if ( !g_BookmarkTab ) {
   			g_BookmarkTab = RwAddDlg( "Bookmarks", 0,
												"/CM=1/RESTR=Text^Bookmarks //NS=1" +
												"/IM=BT_SR_116_S/BM=Bookmarks" );
  		}
  		if ( Parse_Int( "/NS=", MParm_Str ) ) {
      	Switch_Win_Id( ActiveWin );
			}
			else if ( g_BookmarkTab ) {
  			RwShow( _rws_Activate, g_BookmarkTab );
				PostMessage( g_BookmarkDlg, wm_ShowWindow, 1, sw_OtherUnzoom );
			}
			break;

    case 1 :
  		if ( !Switch_Win_Id( g_BookmarkWin ) ) {
    		Create_Window;
  		}
			File_Name 		= _bkm_Filename;
  		Window_Attr 	= _wa_System | _wa_Hidden;
			g_BookmarkWin = Window_Id;
      Switch_Win_Id( ActiveWin );
			call _BuildCtrls;
      break;

    case 2 :
      break;

    case 3 :
      if ( Switch_Win_Id( g_BookmarkWin ) ) {
      	Delete_Window;
      	Switch_Win_Id( ActiveWin );
			}
			g_BookmarkWin = 0;
      g_BookmarkTab = 0;
      break;
  }
	Refresh = SRefresh;
	return ( );

// **** Internal Routines ****


_BuildCtrls:

	DlgAddCtrl( Dlg, dlg_Checkbox, "Gl&obal",
			1, dlg_Units,
			0, 0,
			id_bkm_GlobalCB, 0, "" );
	DlgSetInt( Dlg, id_bkm_GlobalCB, g_GlobalBookmarks != 0 );

	DlgAddCtrl( Dlg, dlg_PushButton, "&Goto",
			dlg_PosOffset + 11, dlg_PosOffset,
			10, dlg_Units | 10,
      id_bkm_GotoBtn, dlgf_DefButton, "" );

	DlgAddCtrl( Dlg, dlg_PushButton, "&View",
			dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
			10, dlg_Units | 10,
      id_bkm_ViewBtn, 0, "" );

	DlgAddCtrl( Dlg, dlg_PushButton, "&Clear",
			dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
			10, dlg_Units | 10,
      id_bkm_ClearBtn, 0, "" );

	DlgAddCtrl( Dlg, dlg_PushButton, "Clear &All",
			dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
			10, dlg_Units | 10,
      id_bkm_ClrAllBtn, 0, "" );

	DlgAddCtrl( Dlg, dlg_PushButton, "&Set",
			dlg_PosOffset | dlg_Units | ( dlg_Units_Per_Col * 10 ) + 2, dlg_PosOffset,
			10, dlg_Units | 10,
      id_bkm_SetBtn, 0, "" );

	DlgAddCtrl( Dlg, dlg_Static, "&Text",
			dlg_PosOffset + 11, dlg_Units,
			0, 0,
			-1, 0, "" );

	DlgAddCtrl( Dlg, dlg_Text, "",
			dlg_PosOffset, dlg_PosOffset,
			50, dlg_Units | 10,
      id_bkm_SetStr, 0, "/M=" + str ( _maxSize_Bookmark ) );

  DlgAddCtrl( Dlg, dlg_Listbox, _bml_CheckMark + "/T=4/HT=15/W=15" +
			_bml_MarkNo + "/W=3" + _bml_Text + "/W=" + Str( _maxSize_Bookmark + 3 ) +
			_bml_File + "/W=255",
      1, 2,
			95, 3,
			id_bkm_Listbox, dlgf_lb_HScroll,
			"/INCO=1/WIN=" + Str( g_BookmarkWin ) );

  Return_Str = "/HOOK=_BookmarkDlgProc //TC=" + Parse_Str( "/TC=", MParm_Str ) +
						 	 "/H=" + hc_Bookmarks;
	ret;

}  // BookMarks

int _BookmarkDlgProc(
	int &RetVal,
	int Window,
	int	Message,
	int	WParam,
	int	LParam,
	str Parms
	) trans2 no_break
/******************************************************************************
															 Multi-Edit Macro
															 14-Oct-97  16:52

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int LstCtrl 	= GetDlgItem( Window, id_bkm_Listbox );
	int SRefresh	= Refresh;
	int ActiveWin	= Window_Id;
	int Line;

	str TStr[ max_Line_Length ];

  switch ( Message ) {

    case wm_NewActiveMDI :
			if ( g_BookMarkBuf != Buffer_Id ) {
				call _UpdateLst;
			}
			break;

    case wm_Command :
      switch ( WParam & 0xffff ) {

        case dlg_WCmd_Init :
					g_BookmarkDlg = Window;
          break;

				case id_bkm_GlobalCB :
					if ( ( WParam >> 16 ) == bn_Clicked ) {
						g_GlobalBookmarks = SendDlgItemMessage( Window, id_bkm_GlobalCB,
																bm_GetCheck, 0, 0 );
						call _UpdateLst;
						SetFocus( LstCtrl );
					}
					break;

				case 998 :
				case id_bkm_GotoBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {
						Line = SendMessage( LstCtrl, lb_GetCurSel, 0, 0 );
						GetRandomMark( Line + 1, 0 );
						if ( g_BookmarkHide ) {
          		RwShow( _rws_Hide, -1 );
						}
						SetFocus( Window_Handle );
					}
					break;

				case id_bkm_ViewBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {
						Line = SendMessage( LstCtrl, lb_GetCurSel, 0, 0 );
						GetRandomMark( Line + 1, 0 );
					}
					SetFocus( LstCtrl );
					break;

				case id_bkm_ClearBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {
						Line = SendMessage( LstCtrl, lb_GetCurSel, 0, 0 );
						ClearRandomMark( Line + 1, 0 );
					}
//					if ( g_BookmarkHide ) {
//          	RwShow( _rws_Hide, -1 );
//					}
//					else {
						SetFocus( LstCtrl );
//					}
					break;

				case id_bkm_ClrAllBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {
						ClearRandomMark( 100, 0 );
					}
					if ( g_BookmarkHide ) {
          	RwShow( _rws_Hide, -1 );
					}
					else {
						SetFocus( LstCtrl );
					}
					break;

				case id_bkm_SetBtn :
					if ( ( WParam >> 16 ) == bn_Clicked ) {
						Line = SendMessage( LstCtrl, lb_GetCurSel, 0, 0 );
  					GetWindowText( GetDlgItem( Window, id_bkm_SetStr ), TStr,
								_maxSize_Bookmark );
						SetRandomMark( Line + 1, 0, TStr );
						SetDefaultButton( Window, id_bkm_GotoBtn );
						if ( g_BookmarkHide ) {
          		RwShow( _rws_Hide, -1 );
						}
						else {
							SetFocus( LstCtrl );
						}
					}
					break;

				case id_bkm_SetStr :
        	switch ( WParam >> 16 ) {

						case en_SetFocus :
							SetDefaultButton( Window, id_bkm_SetBtn );
							break;
					}
					break;

				case id_bkm_Listbox :
        	switch ( WParam >> 16 ) {

          	case lbn_SetFocus :
							SetDefaultButton( Window, id_bkm_GotoBtn );
							break;

						case lbn_SelChange :
							Refresh = false;
							Switch_Win_Id( g_BookmarkWin );
							TStr = Get_Line( );
							Switch_Win_Id( ActiveWin );

							TStr = Parse_Str( _bml_Text, TStr );
							if ( Svl( TStr ) == 0 ) {

								int STab_Expand = Tab_Expand;

								Tab_Expand = false;
								TStr = Remove_Space( Get_Line( ) );
								if ( Svl( TStr ) > _maxSize_Bookmark ) {
									TStr = Copy( TStr, 1, _maxSize_Bookmark );
								}
								Tab_Expand = STab_Expand;
							}
							SetDlgItemText( Window, id_bkm_SetStr, TStr );
							Refresh = SRefresh;
							break;
					}
					break;
			}
			break;

    case wm_Destroy :
      RetVal = 0;
      // Deallocate globals
			g_BookmarkDlg = 0;
			g_BookmarkCur = 0;
      break;

    case wm_ShowWindow :
			if ( WParam ) {
				if ( g_BookmarkCur < 1 ) {
					call _UpdateLst;
				}
				if ( g_BookmarkCur != 0 ) {
        	SetFocus( LstCtrl );
				}
        g_BookmarkCur	= 1;
				SetDefaultButton( Window, id_bkm_GotoBtn );
			}
			break;

    case wm_Size :

      struct TRect Tr;

      int W = ( LParam & 0xffff );
      int H = ( LParam >> 16 );
			int	Bh;

      GetWindowRect( GetDlgItem( Window, id_bkm_GotoBtn ), &Tr );
      Bh = Tr.Bottom - Tr.Top;

      SetWindowPos( GetDlgItem( Window, id_bkm_Listbox ), 0, 1, Bh + 7, W,
					H - Bh - 6, swp_NoActivate | swp_NoZOrder );

      break;
	}
	return ( DlgMessageProc( RetVal, Window, Message, WParam, LParam, Parms ) );

// **** Internal Routines ****


_UpdateLst:

	int Jx;
	int Jk;
	int Col;
	int Row;
	int Offset;
	int LstWin;
	int CurLine;

	str Label[ _maxSize_Bookmark ];

	Refresh = false;
	// Reset to the current window
	g_BookMarkBuf = Buffer_Id;

	// First clear the listbox
	Switch_Win_Id( g_BookmarkWin );
	LstWin	= Cur_Window;
	Erase_Window;
	File_Name = _bkm_Filename;

	// Back to original window
	Switch_Win_Id( ActiveWin );

	if ( ( CurLine = SendMessage( LstCtrl, lb_GetCurSel, 0, 0 ) ) < 0 ) {
	 	CurLine = 0;
	}
	// Set list count to 0
	SendMessage( LstCtrl, lb_ResetContent, 0, 0 );

	// Check to see if any random marks set
	for ( Jk = 1; Jk < 11; ++Jk ) {
		SendMessage( LstCtrl, lb_AddString, 0, 0 );
		TStr = _bml_MarkNo + Str( Jk );
		// Now see if this window has any previous marks and text set.
		if ( g_GlobalBookMarks ) {
			Jx = Global_Int( _g_GBmGlobal + Str( Jk ) );
			if ( !Switch_Win_Id( Jx ) ) {
				Put_Line_To_Win( TStr, Jk, LstWin, false );
				continue;
			}
		}
		Label = Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( Jk ) );
		if ( Svl( Label ) != 0 ) {
      TStr += _bml_Text + Copy( Label, 2, _maxSize_Bookmark );
			TStr += _bml_File + File_Name;
		}
		Get_Mark_Record( Jk, 2, Line, Col, Row, Offset );
		// Get it if button is used, put a check mark next to that number
		if ( Line > 0 ) {
			TStr = _bml_CheckMark + "1" + TStr;
		}
		else {
			// Clear global
			Set_Global_Str( _g_BmGlobal + Str( Buffer_Id ) + Str( Jk ), "" );
		}
		Put_Line_To_Win( TStr, Jk, LstWin, false );
	}
	Switch_Window( LstWin );
	File_Changed = false;
	SendMessage( LstCtrl, lb_SetCurSel, CurLine, 0 );

	Switch_Win_Id( ActiveWin );
	Refresh = SRefresh;
	ret;

}  // _BookmarkDlgProc

void BookmarksUpdate( ) trans2
/******************************************************************************
															 Multi-Edit Macro
															 04-Sep-97  11:28

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( g_BookmarkDlg ) {
		g_BookmarkCur = 0;
		PostMessage( g_BookmarkDlg, wm_ShowWindow, 1, sw_OtherUnzoom );
	}
}  // BookmarksUpdate


// --------------------  C A S E   C O N V E R S I O N -----------------

// Save this as chngcase.sh or in text.sh
//prototype chngcase
//{
//  void ChangeCase(int nBackCompat, nDirection, nTextType);
//  void ChangeCaseStdDlg();
//  void ChangeCaseBtnDlg();
//  void CCPushBtnDlg();
//}


/******************* Multi-Edit STRING Local Macro Function *****************

 NAME:        Get_Alpha_Word

 DESCRIPTION: Get the next word that contains alphabetic characters
							limit scan within the currently marked block

 PARAMETERS:  int tbl1, tbl2, tbc1, tbc2 - marked block boundaries

 RETURNS:     str, the next word containing alpha chars

*****************************10-03-94 08:17am*******************************/
str Get_Alpha_Word(int tbl1, tbl2, tbc1, tbc2);
{
	str tstr  = '';
	str tstr2 = '';

	str cmpstr1, cmpstr2;

	int currcol, i, jz, valid_alphabetic;

	str addl_word_delimits = '1234567890-~+=';

	int ll, jl, keep_scanning;

mark_pos;
	jl = tbl1;
	keep_scanning = False;

	while ( jl <= tbl2 )
	{
		goto_line(jl);
		if ( (jl == tbl1) || (block_stat == 2) )
		{
			goto_col(tbc1);
		}
		else
		{
			goto_col(1);
		}

		// skip any leading non-alphas
		forward_till_not(word_delimits+addl_word_delimits);
		if ( (block_stat == 2) && (c_col > tbc2) )
		{

		}
		else
		if (!at_eol)
		{
			tstr = get_word(word_delimits);
			if ( (c_col > tbc2) && (block_stat == 2) )
			{
				tstr = copy(tstr,1,(c_col-tbc2));
			}

			if ( block_stat )
			{
				cmpstr1 = tstr;
				if ( !at_eol )
				{
					break; // the while loop
				}
			}
			else
			{
				break;
			}

		}
		jl++;
	}

// ---- scan for next word in block, starting at last line and col

	while ( jl <= tbl2 )
	{
		// skip any leading non-alphas
		forward_till_not(word_delimits+addl_word_delimits);

		if (!at_eol)
		{
			currcol = c_col;
			tstr2 = get_word(word_delimits);
			if ( (c_col > tbc2) && (block_stat) )
			{
				if ( (jl == tbl2) || (block_stat == 2) )
				{
					tstr2 = copy(tstr2,1,(tbc2-currcol+1));
				}
			}

			if ( block_stat )
			{
				cmpstr2 = tstr2;
				break; // the while loop
			}
			else
			{
				break;
			}

		}

		jl++;
	}


goto_mark;
	if ( block_stat )
	{
		tstr = cmpstr1+cmpstr2;
	}
	return (tstr);
}




/******************** Multi-Edit VOID Macro Function ************************

 NAME:        ChangeCase

 DESCRIPTION: Changes the case of a word, line, or block of text

 PARAMETERS:

		Function arguments:

			if  nBackCompat == 0   use new style of changing case

							nDirection  = 1     convert word/block to lowercase
							nTextType   = ?

							nDirection  = 2     convert word/block to upper Case
							nTextType   = ?     for either word or block
																	depending on block_stat

							nDirection  = 3     convert word/block to proper case
							nTextType   = ?

							nDirection  = 4     convert word/block to inverted case
							nTextType   = ?     (toggle case)

							nDirection  = 0     text is scanned to determine
							nTextType   = ?     most likely conversion
																	(lower to upper to proper)
																	(upper to proper to lower)
																	(proper to lower to upper)





			if nBackCompat == 1:       Backwards compatible with TEXT^CHNGCASE,

							nDirection  = 0    to lower
													= 1    to upper

							nTextType   = 0    line
													= 1    word
													= 2    block

			if nBackCompat == nDirection == 0 nTextType == 0



 -- or --


		Command-line arguments:

			if /B == 0                 new style

							/U           = 0    word/block is scanned to determine
							/T           = ?    most likely conversion
																	(lower to upper to proper)
																	(upper to proper to lower)
																	(proper to lower to upper)


							/U            = 1   word/block is converted to lowercase
							/T            = ?

							/U            = 2   word/block is converted to uppercase
							/T            = ?   (ignored)

							/U            = 3   word/block is converted to proper case
							/T            = ?

							/U            = 4   case of word/block is toggled
							/T            = ?






		 if /B == 1:          backwards compatible with text^chngcase

							/U          = 0   Lowercase
													= 1   Uppercase


							/T          = 0   Line
													= 1   Word
													= 2   Block




 RETURNS:      (void)

							 NOTE: return_str and return_int are preserved


 COMMENTS:

		new style of changing case:

							- if a block is marked, then the text within the block
								is case-converted.
								NOTE: the block remains marked.

							- if there is no block mark, then the nearest word to the
								cursor position (within 1 character) is case-converted,
								otherwise, no case conversion is performed

							- the word (or first word in block) is scanned for current
								case.  case conversions are done by this method:

									if lower, convert to upper
									if upper, convert to proper
									if proper, convert to lower


*****************************09-30-94 11:43am*******************************/
void ChangeCase
(
	int nBackCompat= parse_int('/B=',mparm_str),
	int nDirection = parse_int('/U=',mparm_str),
	int nTextType  = parse_int('/T=',mparm_str)
)
{
	int  jx, tc, ti, tl, casetype, blocktype,
			 tb1, tbs, tb2, tbl1, tbl2, tbc1, tbc2,
			 tpb = persistent_blocks;
  str  tstr[MAX_LINE_LENGTH] ;
	str  cctstr,cctstr2,cctstr3;

	int jz,asval,lx,lcb,lsb;

	int sv_x = c_col;
	int sv_y = c_line;
	int t_x, t_x2;

	int sv_refresh = refresh;
	int sv_return_int = return_int;
	str sv_return_str = return_str;

	str copyresult;
	str prevchar;
	str newchar;

	int force_proper;
	int force_lower;
	int force_upper;
	int force_toggle;

	push_undo;
/* >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> */    refresh = false;
	ti = insert_mode;
	insert_mode = true;


	cctstr = '';


	if ( nBackCompat )                // Old style
	{
		RM( 'TEXT^CHNGCASE '+
					'/U='+str(nDirection) +
					'/T='+str(nTextType)
			 );

	}
	else                              // New Style of changing case
	{

		force_lower  = (nDirection == 1);
		force_upper  = (nDirection == 2);
		force_proper = (nDirection == 3);
		force_toggle = (nDirection == 4);


		if ( block_stat )
		{
			persistent_blocks = TRUE;
			block_end;
			make_message('');
			tbl1 = block_line1; tbl2 = block_line2;
			tbc1 = block_col1; tbc2 = block_col2;
			tbs = block_stat;
			mark_pos;
			jx = block_line1;

			mark_pos;
			if ( tbs == 1 )
				goto_col(1);

			cctstr = Get_Alpha_Word(tbl1,tbl2,tbc1,tbc2);
			if ( cctstr == '' )
				goto ccexit;

			if ( force_lower )
				return_int = 1;
			else if ( force_upper )
				return_int = 2;
			else if ( force_proper )
				return_int = 3;
			else if ( force_toggle )
			{
				return_int = 4;
			}
			else
				call cc_GetDirection;

			nDirection = return_int;
			goto_mark;

			working;
			while(  jx <= tbl2  ) {
				goto_line(jx);

				if(  tbs == 1  )                  // line
				{
					switch ( nDirection )
					{
						case 1 :        // lower
							put_line( lower(get_line));
							break;
						case 2 :        // upper
							Put_Line( caps(get_line));
							break;
						case 3 :        // proper
							cctstr = '';
							cctstr2 = get_line;
							goto_col(1);
							while ( !at_eol )
							{
								tstr = get_word(word_delimits);
								if ( svl(tstr) )
								{
									tstr = caps(str_char(tstr,1))+lower(str_del(tstr,1,1));
									tl = svl(tstr);
									if ( tl > 1 )
									{
										for ( lx = 2; lx < tl; lx++ )
										{
											if ( str_char(tstr,lx) == '_' )
											{
												tstr = copy( tstr, 1, lx)+
																caps( str_char( tstr, lx+1))+
																copy( tstr, lx+2, tl-lx-1);
											}
										}
									}
								}
								else
								{
									t_x = c_col;
									word_right;
									tstr += Copy(cctstr2,t_x,c_col-t_x);
								}
								cctstr += tstr;
							}
							put_line(cctstr);
							break;

						Case 4 :  // Toggle Case, line

							 goto_col(1);
							 insert_mode = false;  // OVERWRITE
							 while ( !at_eol )
							 {
									forward_till_not(word_delimits + '|255');
									if ( ( ascii(cur_char) > 96 ) &&
										 ( ascii(cur_char) < 123)
										 )
									{
										 text(caps(cur_char));
									}

									else if ( ( ascii(cur_char) > 64 ) &&
													 ( ascii(cur_char) < 91)
												)
									{
										 TEXT(LOWER(CUR_char));
									}
									else
									{
										 right; // let it go
									}

							 }
							 insert_mode = True;
							 break;
					}
				}

				else if(  tbs == 2  )                  // column
				{
					goto_col(tbc1);
					cctstr3 = get_line;
					forward_till_not('|255|9 ');  // Skip  over leading white space
					tb1 = c_col;
					tstr = copy(get_line, tb1, tbc2 - tb1 + 1);
					lcb = svl(tstr);
					mark_pos;
					switch ( nDirection )
					{
						case 1 :
							tstr = lower(tstr);
							break;
						case 2 :
							tstr = caps(tstr);
							break;
						case 3 :        // proper
							cctstr = '';
							cctstr2 = '';

							while ( c_col <= tbc2 )
							{
								newchar = cur_char;
								if ( c_col == tbc1 )
								{
									mark_pos;


									left;
									if ( c_line == jx )
									{
										prevchar = cur_char;
										if ( !xpos(prevchar,word_delimits+' 1234567890-~+=',1) )
										{
											newchar = lower(newchar);
										}
										else
										{
											newchar = caps(newchar);
										}
									}
									else
									{
										newchar = caps(newchar);
									}

									goto_mark;
								}
								else
								{
									if ( force_upper )
									{
										newchar = caps(cur_char);
									}
									else if ( force_lower )
									{
										newchar = lower(cur_char);
									}
									else if ( force_proper )
									{
										newchar = caps(cur_char);
									}
									else
										newchar = cur_char;
								}

								cctstr = get_word(word_delimits);
								if ( svl(cctstr)  )
								{
									cctstr = newchar+lower(str_del(cctstr,1,1));
									tl = svl(cctstr);
									if ( tl > 1 )
									{
										for ( lx = 2; lx < tl; lx++ )
										{
											if ( str_char(cctstr,lx) == '_' )
											{
												cctstr = copy( cctstr, 1, lx)+
																caps( str_char( cctstr, lx+1))+
																copy( cctstr, lx+2, tl-lx-1);
											}
										}
									}
								}
								else
								{
									t_x = c_col;
									word_right;
									if ( jx == c_line )
									{
										copyresult = Copy(cctstr3,t_x,c_col-t_x);
										cctstr += copyresult;
									}
									else
									{

										cctstr = '';
										word_left;
										goto_col(tbc2+1);
									}
								}
								cctstr2 += cctstr;
							}

// ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
							tstr = copy(cctstr2,1,lcb);
							break;

						case 4 :    // toggle case, column

							 goto_col(tb1);
							 insert_mode = false;  // OVERWRITE
							 while ( c_col <= tbc2 )
							 {
									forward_till_not(word_delimits);
									if ( c_col <= tbc2 )
									{

										 if ( ( ascii(cur_char) > 96 ) &&
												( ascii(cur_char) < 123)
												)
										 {
												text(caps(cur_char));
										 }

										 else if ( ( ascii(cur_char) > 64 ) &&
															( ascii(cur_char) < 91)
													 )
										 {
												text(lower(cur_char));
										 }
										 else
										 {
												right; // let it go
										 }
									}

							 }
							 insert_mode = True;

							break;
					}
					goto_mark;
					insert_mode = false;
					if ( nDirection != 4 )
						text( tstr );
					insert_mode = true;
				}

				else if(  tbs == 3  ) {              // stream
					goto_col(1);
					tstr = get_line;
					tb2 = svl( tstr );
					if ( tb2 != 0 )
					{
						if(  jx == tbl1  ) {
							 goto_col(tbc1);
							 tb1 = tbc1;
						}
						if(  jx == tbl2  ) {
							tb2 = tbc2;
						}
						forward_till_not ('|255|9 ');
						tb1 = c_col;

						mark_pos;
						cctstr3 = get_line;
						tstr = copy( tstr, tb1, tb2 - tb1 + 1);
						lsb  = svl(tstr);
						switch ( nDirection )
						{
							case 1 :
								tstr = lower(tstr);
								break;
							case 2 :
								tstr = caps(tstr);
								break;
							case 3 :

// .................................................................

								cctstr = '';
								cctstr2 = '';

								while ( c_col <= tb2 )
								{
								newchar = cur_char;
								if ( (c_col == tbc1) && (jx == tbl1) )
								{
									mark_pos;


									left;
									if ( c_line == jx )
									{
										prevchar = cur_char;
										if ( !xpos(prevchar,word_delimits+' 1234567890-~+=',1) )
										{
											newchar = lower(newchar);
										}
										else
										{
											newchar = caps(newchar);
										}
									}
									else
									{
										newchar = caps(newchar);
									}

									goto_mark;
								}
								else
								{
									newchar = caps(cur_char);
								}

									cctstr = get_word(word_delimits);
									if ( svl(cctstr) )
									{
										//cctstr = caps(str_char(cctstr,1))+lower(str_del(cctstr,1,1));
										cctstr = newchar+lower(str_del(cctstr,1,1));
										tl = svl(cctstr);
										if ( tl > 1 )
										{
											for ( lx = 2; lx < tl; lx++ )
											{
												if ( str_char(cctstr,lx) == '_' )
												{
													cctstr = copy( cctstr, 1, lx)+
																	caps( str_char( cctstr, lx+1))+
																	copy( cctstr, lx+2, tl-lx-1);
												}
											}
										}
									}
									else
									{
										t_x = c_col;
										word_right;
										if ( jx == c_line )
										{
											cctstr += Copy(cctstr3,t_x,c_col-t_x);
										}
										else
										{
											cctstr = '';
											word_left;
											goto_col(tbc2+1);
										}
									}
									cctstr2 += cctstr;
								}

	// ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
								tstr = copy(cctstr2,1,lsb);

								break;

							case 4 :    // toggle case, stream

							 insert_mode = false;  // OVERWRITE
							 while ( c_col <= tb2 )
							 {
									forward_till_not(word_delimits);
									if ( ( ascii(cur_char) > 96 ) &&
										 ( ascii(cur_char) < 123)
										 )
									{
										 text(caps(cur_char));

									}

									else if ( ( ascii(cur_char) > 64 ) &&
													 ( ascii(cur_char) < 91)
												)
									{
										 text(lower(cur_char));

									}
									else
									{
										 right; // let it go
									}

							 }
							 insert_mode = True;

								break;
						}
						goto_mark;
						insert_mode = false;
						if ( nDirection != 4 )
							 text(tstr);
						insert_mode = true;
					}
				}

				++jx;
				down;
			}

			if(  tbs == 3  ) {
				goto_line(tbl1);
				goto_col(tbc1);
				str_block_begin;
				goto_line(tbl2);
				goto_col(tbc2 + 1);
				block_end;
			}
			goto_mark;

		}
		else
		{
			// ------------------------------------------------------------
			// convert case of a word

			if(  not(at_eol) & (xpos(cur_char,word_delimits,1) != 0)  ) {
				right;
			} else {
				if(  c_col > 1  ) {
					left;
					if(  xpos(cur_char,word_delimits,1)  ) {
						right;
					} else {
						right;
						word_left;
					}
				}
			}
			tc = c_col;
			tstr = get_word(word_delimits);

			cctstr = tstr;
			if ( force_lower )
				return_int = 1;
			else if ( force_upper )
				return_int = 2;
			else if ( force_proper )
				return_int = 3;
			else if ( force_toggle )
			{
				return_int = 4;
			}
			else
				call CC_GetDirection;         // determine tolower,toupper,toproper
			nDirection = return_int;

			switch ( nDirection )
			{
				case  1:
					tstr = lower(tstr);
					break;
				case  2:
					tstr = caps(tstr);
					break;
				case  3:
					if ( svl(tstr)>1 )
					{
						tstr = caps(str_char(tstr,1))+lower(str_del(tstr,1,1));
					}
					else
					{
						tstr = Copy(tstr,1,svl(tstr));
					}
					tl = svl(tstr);
					if ( tl > 1 )
					{
						for ( jx = 2; jx < tl; jx++ )
						{
							if ( str_char(tstr,jx) == '_' )
							{
								tstr = copy(tstr, 1, jx)+
												caps( str_char( tstr, jx+1))+
												copy( tstr, jx+2, tl-jx-1);
							}
						}
					}

					break;

				case 4 :    // toggle case, word
					tl = svl(tstr);
					for ( jx = 0; jx < tl; jx++ )
					{
						if ( ( ascii(str_char(tstr,jx+1)) > 96 ) &&
								( ascii(str_char(tstr,jx+1)) < 123)
								)
						{
							tstr = copy(tstr,1,jx)+
											caps(str_char(tstr,jx+1))+
											copy(tstr,jx+2,tl-jx+1);
						}

						else if ( ( ascii(str_char(tstr,jx+1)) > 64 ) &&
											( ascii(str_char(tstr,jx+1)) < 91)
									)
						{
							tstr = copy(tstr,1,jx)+
											lower(str_char(tstr,jx+1))+
											copy(tstr,jx+2,tl-jx+1);
						}
						else
						{
						}

					}
					break;

				case  0:
				default:
					tstr = lower(tstr);
					break;

			}

			goto_col(tc);
			del_chars( svl(tstr) );
			text( tstr );

			// ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

		}
	}
	goto ccexit; //

cc_GetDirection:        // determine how the word should be converted
	cctstr2 = lower(cctstr);


		jz = 0;
		while ( jz <= svl(cctstr) )
		{
			++jz;
			asval = ascii(copy(cctstr2,jz,1));
			if ( (asval > 96) && (asval < 123) )       // isAlpha
			{
				 break; // the do..while loop
			}
		}
	if ( cctstr == caps(cctstr) )
	{
		return_int = 3;     // upper to proper
	}
	else if ( cctstr == cctstr2 )
	{
		return_int = 2; // lower to upper
	}
	else
	{
		return_int = 1;                  // to lower
	}
ret;


ccexit:

	return_int = sv_return_int;
	return_str = sv_return_str;
	goto_line(sv_y);
	goto_col(sv_x);

	insert_mode = ti;
	pop_undo;
	persistent_blocks = tpb;
	refresh = sv_refresh;
	redraw;


}


#define idd_Lower   1000
#define idd_Upper   1001
#define idd_Proper  1002
#define idd_Toggle  1003

void ChangeCaseStdDlg()
{
	int dlg;
	int result;
	int m = 0;
  int Ctrl_Id = 2000;


	DlgCreate(dlg);


  DlgAddCtrl( Dlg, dlg_BitmapStatic, "BT_ED_126",
			1, 1, 0,0,
			1009, 0, "" );

  DlgAddCtrl( Dlg, dlg_GroupBox,    "Options",
      7, dlg_Units | 2,
      18, 5,
      Ctrl_Id,
			0,"" );

  DlgAddCtrl( Dlg, dlg_RadioButton, "&lowercase",
      dlg_PosOffset + 1, dlg_PosOffset+1,
      0, 0,
      idd_Lower,
			0,"");
  DlgAddCtrl( Dlg, dlg_RadioButton, "&UPPERCASE",
      dlg_PosOffset, dlg_PosOffset + 1,
      0, 0,
      idd_Upper,
			0,"" );


  DlgAddCtrl( Dlg, dlg_RadioButton, "&Proper Case",
      dlg_PosOffset, dlg_PosOffset + 1,
      0, 0,
      idd_Proper,
			0,"" );

  DlgAddCtrl( Dlg, dlg_RadioButton, "&Toggle case",
      dlg_PosOffset, dlg_PosOffset + 1,
      0, 0,
      idd_Toggle,
			0,"" );


	DlgAddCtrl( dlg, DLG_PushButton, "OK",
			28, DLG_Units | 10,
			10,0,
			2010,
			DLGF_DefButton,"/R=1" );
	DlgAddCtrl( dlg, DLG_PushButton, "Cancel",
			Dlg_PosOffset,DLG_PosOffset|Dlg_Units|Dlg_Units_Line_Half,
			10,0,
			2011,
			0,"/R=0" );
	DlgAddCtrl( dlg, DLG_PushButton, "&Help",
			Dlg_PosOffset,DLG_PosOffset|Dlg_Units|Dlg_Units_Line_Half,
			10,0,
			2012,
			0,"/R=2" );

	DlgSetInt(dlg,IDD_LOWER,  1);
	DlgSetInt(dlg,IDD_UPPER,  0);
	DlgSetInt(dlg,IDD_PROPER, 0);
	DlgSetInt(dlg,IDD_TOGGLE, 0);

	result = DlgExecute( dlg, IDD_LOWER, "Change Case", hc_ChangeCase, "", 0 );
	if(result)
	{
		int how;
		int bs;
		bs = 1 + (block_stat>0);
		if ( DlgGetInt(dlg,IDD_LOWER) )
		{
			how = 1;
		}
		else if ( Dlggetint(dlg,IDD_UPPER) )
		{
			how = 2;
		}
		Else if ( DlgGetInt(dlg,IDD_PROPER) )
		{
			how = 3;
		}
		Else if ( DlgGetInt(dlg,IDD_TOGGLE) )
		{
			how = 4;
		}
		else
		{
			how = 1;
		}
		rm('CASECHG^CHANGECASE /B=0/U='+str(how));
	}

	DlgKill(dlg);

}

// simple menu-like dialog with single-action trigger
void ChangeCaseBtnDlg( )
{
	int dlg;
	int result;
	int m = 0;
	int ctrl_id = 2000;


  DlgCreate( Dlg );

  DlgAddCtrl( Dlg, dlg_BitmapStatic, "BT_ED_126",
			22, 1, 0,0,
			1009, 0, "" );

  DlgAddCtrl( Dlg, dlg_PushButton, "&lowercase  ",
      dlg_Units | 5, dlg_Units | 2,
      16, 0,
      idd_Lower,
      0, "/R=11" );

  DlgAddCtrl( Dlg, dlg_PushButton, "&UPPERCASE  ",
      dlg_PosOffset, dlg_PosOffset | dlg_Units | dlg_Units_Line_Half,
      16, 0,
      idd_Upper,
      0, "/R=12" );

  DlgAddCtrl( Dlg, dlg_PushButton, "&Proper Case",
      dlg_PosOffset, dlg_PosOffset | dlg_Units | dlg_Units_Line_Half,
      16, 0,
      idd_Proper,
      0, "/R=13" );

  DlgAddCtrl( Dlg, dlg_PushButton, "&Toggle case",
      dlg_PosOffset, dlg_PosOffset | dlg_Units | dlg_Units_Line_Half,
      16, 0,
      idd_Toggle,
      0, "/R=14" );

  DlgAddCtrl( Dlg, dlg_PushButton, "Cancel",
      20, dlg_Units | 20 ,
      10, 0,
			2011,
      0, "/R=0" );
	DlgAddCtrl( dlg, DLG_PushButton, "&Help",
			Dlg_PosOffset,Dlg_PosOffset|Dlg_Units|Dlg_Units_line_half,
			10,0,
			2012,
			0,"/R=2" );


  Result = DlgExecute( Dlg, idd_Lower, "Change Case", hc_ChangeCase, "", 0 );

	if(result)
	{
		rm('CASECHG^CHANGECASE /B=0/U='+str(result-10));
	}

	DlgKill(dlg);

}


// general purpose menu dialog - works under dos & windows

void CCPushBtnDlg()
{
	str choicetext =
				"lower case()"
			+ "UPPER CASE()"
			+ "Proper Case()"
			+ "Toggle case()";

	RM("USERIN^XMENU /T=1/B=1/S=1/L=Change Case/M="+choicetext +
			"/X=35" +
			"/Y=8");

	if(return_int)
	{
			rm('CASECHG^CHANGECASE /B=0/U='+STR(return_int));
	}

}
