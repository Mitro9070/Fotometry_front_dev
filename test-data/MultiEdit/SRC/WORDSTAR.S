macro_file WORDSTAR;

#include window.sh

/******************************************************************************
														MULTI-EDIT MACRO FILE

Name:		WORDSTAR

Description:  This macro file contains macros to emulate a subset of common
							Wordstar key commands.  It is not our intention to completely
							mimic Wordstar, but to provide a less painful transition from
							Wordstar to Multi-Edit.

WORDSTAR				- Initializes the editor for Wordstar emulation
CTRLW						- Performs Wordstar-like scroll down
CTRLZ						- Performs Wordstar-like scroll up
DELWORDR				- Delete word right
HOMEKEY					- Special processing for the home key
ENDKEY					- Special processing for the end key
RIGHTMAR				- Sets right margin
LEFTMAR					- Sets left margin
RESETMAR				- Resets margin
INDENT					- Performs Wordstar like indent
UNDENT					- Performs Wordstar like undent

               (C) Copyright 1997 by American Cybernetics, Inc.
*****************************************************************************/

macro WORDSTAR {
/*******************************************************************************
															MULTI-EDIT MACRO

Name:		WORDSTAR

Description:  Initializes the editor for Wordstar emulation

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	Right_Margin = 80;
	Set_Global_Int('Margin_Released',FALSE);
	Set_Global_Int('Left_Margin',1);
	Set_Global_Int('Right_Margin',Right_Margin);
	Set_Global_Int('Name_La',0);
	Set_Global_Int('Stat_La',0);
	Word_Delimits = ' .,:;!?';
	Indent_Style = 0;
	Goto_Col(1);
	Set_Indent_Level;


}

void CTRLW  ()
{
	Push_Undo;
  if (c_line > Win_CHeight) {
    RM('ScrollDn');
  } else {
    make_message('Top of File is Visible');
  }
	Pop_Undo;
}
void CTRLZ ()
{
	Push_Undo;
	RM('ScrollUp');
	Pop_Undo;
}
void HomeKey ()
{
	Push_Undo;
  RM('^TopWin');
  Goto_Col(1);
	Pop_Undo;
}
void EndKey ()
{
	Push_Undo;
  RM('^BotWin');
  if (At_Eol) {
    Eol;
	}
	Pop_Undo;
}

void Right_Margin  ()
{
  int J2,J3;

	Set_Global_Int('!W_IINT_1',Right_Margin);
  Set_Global_Str('!W_IPARM_1','/TP=1/C=1/L=1/W=3/H=WP/T=RIGHT MARGIN COLUMN NUMER (<ESC> for cursor column)?/MIN=1/MAX=254');
	RM( 'USERIN^DATA_IN /PRE=!W_/#=1/T=RIGHT MARGIN/X=8/Y=3');
	if (Return_int) {
		J2 = Global_Int('!W_IINT_1');
	} else {
		J2 = C_Col;
	}
	Set_Global_Int('!W_IINT_1',0);
	J3 = Pos('R',Format_Line);
	if (J3 == 0) {
		J3 = Pos('r',Format_Line);
	}
	if (J3 != 0) {
		Format_Line = Str_Del(Format_Line,J3,1);
		Format_Line = Str_Ins(' ',Format_Line,J3);
	}
	Format_Line = Str_Del(Format_Line,J2,1);
	Format_Line = Str_Ins('R',Format_Line,J2);
	Right_Margin = J2;
	Set_Global_Int('Right_Margin',J2);
}

void Left_Margin  ()
{
	int J2;
	Push_Undo;

	Set_Global_Int('!W_IINT_1',Indent_Level);
  Set_Global_Str('!W_IPARM_1','/TP=1/C=1/L=1/W=3/H=WP/T=LEFT MARGIN COLUMN NUMER (<ESC> for cursor column)?/MIN=1/MAX=254');
	RM( 'USERIN^DATA_IN /PRE=!W_/#=1/T=LEFT MARGIN/X=8/Y=3');
	if (Return_int) {
		J2 = Global_Int('!W_IINT_1');
		Refresh = FALSE;
		Messages = FALSE;
		Mark_Pos;
		Goto_Col(J2);
		Set_Indent_Level;
		Goto_Mark;
		Messages = True;
		Refresh = TRUE;
	} else {
		Set_Indent_Level;
		J2 = C_Col;
	}
	Set_Global_Int('!W_IINT_1',0);

	Set_Global_Int('Left_Margin',J2);
	Pop_Undo;
}

void Reset_Margin ()
{
	Refresh = FALSE;
	Messages = FALSE;
	Mark_Pos;
	if (NOT(Global_Int('Margin_Released'))) {
		Set_Global_Int('Margin_Released',TRUE);
		Right_Margin = 254;
		Goto_Col(1);
	} else {
		Set_Global_Int('Margin_Released',FALSE);
		Goto_Col(Global_Int('Left_Margin'));
		Right_Margin = Global_Int('Right_Margin');
	}
	Set_Indent_Level;
	Goto_Mark;
	Refresh = TRUE;
	Redraw;
	Messages = TRUE;
}
void Wrap_Toggle ()
{
  wrap_stat = wrap_stat == 0;
}

macro Indent {
	Indent;
	Set_Global_Int('Left_Margin',C_Col);
}
macro Undent {
	Undent;
	Set_Global_Int('Left_Margin',C_Col);
}

macro Eol_Or_80
{
  Refresh = FALSE;
  Push_Undo;
  Eol;
  if (C_Col > 80) {
    Goto_Col(1);
    Goto_Col(80);
  }
  Pop_Undo;
  Refresh = TRUE;
  Redraw;
}


void Save_Reload ()
{
  RM('MEUTIL1^SAVEFILE');
  if (Return_Int == 1) {
    RM('MEUTIL1^LOADFILE');
  }
}
void Del_file ()
{
  str FName = '';
  Set_Global_Str('!W_ISTR_1','');
  Set_Global_Str('!W_IPARM_1','/C=0/L=1/W=60/ML=80/H=/T=');
  RM( 'USERIN^DATA_IN /PRE=!W_/#=1/T=Name of File to Delete?/X=3/Y=4');
  if (Return_Int) {
    FName = Global_Str('!W_ISTR_1');
    if (File_Exists(FName)) {
      Del_File(FName);
      if (Error_Level) {
        RM('MEERROR');
      } else {
        Make_Message(Caps(FName) + ' Deleted.');
      }
    } else {
      RM('MEERROR^MessageBox /B=1/T=ERROR/M=FILE ' + Caps(FName) + ' NOT FOUND!');
    }
  }
  Set_Global_Str('!W_ISTR_1','');
}
