Macro_file KeyMac;
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	KEYMAC

Description: Macros that handle keystroke macros.

KEYMAC_LIST		- Brings up a list of keystroke macros.
KEYMAC_EDIT		- Allows user to edit individual keystrokes in a keystroke macro.
KEYMAC_CHECK	- Checks for key assignment conflicts in keystroke macros.
DOUBLE_127		- Finds any ASCII 127 '' characters in a keystroke macro data
								string and doubles it so it may be stored in .DB format.
KEYMAC_K_PROMPT - Provides a prompt for a keystroke for keystroke macro editing.
KEYMAC_ADD_TEMP - Allows user to save a temporary keystroke macros permanently.
MAKEKEYMAC		- Takes the keystroke macro information and puts it into
								a global variable.

							 (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************************/

#ifdef _Mew32_
  #include Win32.sh
  #include Messages.sh
  #include MewLib32.sh
#else
  #include Windows.sh
  #include MewLib.sh
#endif

#include Dialog.sh
#include StdDlgs.sh
#include Mew.sh
#include Db.sh
#include metools.sh
#include keymac.sh

#define KEYMAC_ED_ADD_CTRL  1000
#define KEYMAC_ED_DEL_CTRL  1001
#define KEYMAC_ED_CHNG_CTRL 1002
#define KEYMAC_ED_LIST_CTRL 1200

global
{
  int g_KeyEditFlag   "KM_EditFlag";
}

Prototype KeyMac
{
  int   _Keymac_Key_Prompt      ( str title, int k1, k2);

  void  _Keymac_Check           ( int pflag, int cancelled);
  void  _Keymac_Add_Temp        ( int window, int dlg);
  int   _Keymac_Conflict_Dialog ( str d_str, int key, int flag );
  void  _Keymac_Dialog_Check    ( int dlg_result, str t_rec, int key_type, int mode );

  void  Double_127  ();
  void  Fix_127     (int fix_flag, str t_rec);

  void  Keymac_List (str description);
  int   RecordMode  ();
  void  MakeKeyMac  ();
}

struct RecMsg {
  Word Message;
  Word ParamL;
  Word ParamH;
	int  time;
}
#define RecLength 10

void Double_127 () Trans2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	DOUBLE_127

Description: Finds any ASCII 127 '' characters in a keystroke macro data
						 string and doubles it so it may be stored in .DB format.
             Expects the buffer to be in global KEYBUF.

							 (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************************/
	str Buffer[max_line_length];
  int k_int;

  Buffer  = g_KeyBuf;
  k_int   = -1;

  while (True)
  {
    k_int = XPos('|127', Buffer, k_int + 2);
    if (k_int == 0)
    {
      break;
    }
    Buffer = Str_Ins('|127', Buffer, k_int);
  }

  g_Keybuf = Buffer;
}

void Fix_127 ( int fix_flag, str t_rec[max_line_length] )
/********************************************************************
                              Multi-Edit Macro
                               3/13/97 1:58PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1998 by American Cybernetics, Inc.
***********************************************************************/
{

  if (Fix_Flag)
  {
    Fix_Flag = XPos('S=', get_line, 1);
    if (Fix_Flag)
    {
      g_KeyBuf = Copy(Get_Line, Fix_Flag + 3, max_line_length);
		}
  }
  else
  {
    Fix_Flag = XPos('S=', t_rec, 1);
    if (Fix_Flag)
    {
      g_KeyBuf = Copy(t_rec, Fix_Flag + 3, max_line_length);
		}
	}
  if (Fix_Flag == 0)
  {
    g_KeyBuf = "";
	}
//  Fix_Flag = 0;
}  // Fix_127

int _Keymac_Key_Prompt (  str title = parse_str ("/T=", mparm_str),
                          int k1 = parse_int("/K1=",mparm_str),
                          int k2 = parse_int("/K2=",mparm_str)
                        )
{
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	KEYMAC_K_PROMPT

Description: Provides a prompt for a keystroke for keystroke macro editing.

               (C) Copyright 1998 by American Cybernetics, Inc.
*****************************************************************(jkp)**********/

	str tstr = "/K1=" + str(k1) + "/K2=" + str(k2);
	int result = 0;
  int ti;

  str kstr = Set_KeyCode( tstr, frame_handle, "", SK_Nodelete | SK_NoCurrentAssign);

	if(tstr != kstr)
	{
		result = 1;
	}

	return_int = parse_int ("/K1=", kstr) | (parse_int ("/K2=", kstr) << 8);
	return_str = parse_str ("/KL=", kstr);
	Return(result);
}

int _Keymac_Conflict_Dialog( str d_str, int key, int flag )
/********************************************************************
                            Multi-Edit Macro
                              3/13/97 2:26PM

  Function: Puts up a dialog asking how to proceed on a keyboard conflict
  Entry   : str d_str   : macro string to display
            int key     : key that is in conflict
            int flag    : 1 = "Override" Button
                          0 = " Replace" Button
  Exit    : int : 1 if Assign New
                  3 if replace or override
                  0 if Cancel

              copyright 1998 by American Cybernetics, Inc.
***********************************************************************/
{
  int dlg;
  DlgCreate (dlg);

  DlgAddCtrl( dlg, DLG_Icon, str(IDI_EXCLAMATION),
    1, 1, 0, 0,
    -1, 0, "");
  DlgAddCtrl( dlg, DLG_Static, "Key <" + make_key_name (key) + "> is already assigned to the",
    Dlg_PosOffset + 8, Dlg_PosOffset, 0, 0,
    -1, 0, "");
  DlgAddCtrl( dlg, DLG_Static, d_str,
    Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0,
    -1, 0, "");
  DlgAddCtrl( dlg, DLG_PushButton, "Assign &New",
    Dlg_PosOffset, Dlg_PosOffset + 1, 15, 0,
    1001, 0, "/R=1");

  str tstr [25] = "&Replace";
  if ( flag)
  {
    tstr = "&Override";
  }
  DlgAddCtrl( dlg, DLG_PushButton, tstr,
    Dlg_PosOffset + 17, Dlg_PosOffset, 15, 0,
    1003, 0, "/R=3");

  DlgAddCtrl( dlg, DLG_PushButton, "&Cancel",
    Dlg_PosOffset + 17,  Dlg_PosOffset, Dlg_StanBtnWidth, 0,
    1002, 0, "/R=0");

  int result = DlgExecute (dlg, 1001, "Warning!", "", "", 0);
  return (result);
}  // _Keymac_Conflict_Dialog

void _Keymac_Dialog_Check( int dlg_result, str t_rec[max_line_length], int key_type, int key_mode )
/********************************************************************
                              Multi-Edit Macro
                               3/13/97 1:54PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1998 by American Cybernetics, Inc.
***********************************************************************/
{

	str t_str [max_line_length];

  if (dlg_result == 1) {
    _Keymac_Key_Prompt("Enter a New Key Assignment", 0, 0);

    Fix_127 (0, t_rec);
		t_str = Global_Str ( "@KMG#");
		var_remove_str ( 'KEY=', t_str);

    Set_Global_Str("@KMG#",
      'D='   	+ Parse_Str('D=', t_rec) +
      'KEY=' 	+ "/KL=" + return_str +
                	"/K1=" + str ( return_int & 0xff) +
                	"/K2=" + str ((return_int >> 8) & 0xff) +
      'M='   	+ str (key_mode) +
			'RS='  	+ Parse_Str( 'RS=', t_rec ) +
			'DL='  	+ Parse_Str( 'DL=', t_rec ) +
			'CAP0='  + Parse_Str( 'CAP0=', t_rec ) +
			'CAP1='  + Parse_Str( 'CAP1=', t_rec ) +
			'NUM0='  + Parse_Str( 'NUM0=', t_rec ) +
			'NUM1='  + Parse_Str( 'NUM1=', t_rec ) +
			'INS0='  + Parse_Str( 'INS0=', t_rec ) +
			'INS1='  + Parse_Str( 'INS1=', t_rec ) +
      'S='   	+ g_KeyBuf);
  }
  else if (dlg_result == 3)
  {
    if (key_type == -1) {
/* Erase the conflicting keystroke.  Leave the new one intact. */
      Fix_127 (1, t_rec);
      Put_Line( 'D=' 		+ Parse_Str ( 'D=', Get_Line) +
                'M=' 		+ Parse_Str ( 'M=', Get_Line) +
								'RS='  	+ Parse_Str ( 'RS=', get_line ) +
								'DL='  	+ Parse_Str ( 'DL=', get_line ) +
								'CAP0='  + Parse_Str ( 'CAP0=', get_line ) +
								'CAP1='  + Parse_Str ( 'CAP1=', get_line ) +
								'NUM0='  + Parse_Str ( 'NUM0=', get_line ) +
								'NUM1='  + Parse_Str ( 'NUM1=', get_line ) +
								'INS0='  + Parse_Str ( 'INS0=', get_line ) +
								'INS1='  + Parse_Str ( 'INS1=', get_line ) +
                'S=' 		+ g_keybuf);

      Set_Global_Int('@DB_NEED_REBUILD!',1);
    }
  }
  else
  {
    Fix_127 (0, T_Rec);
    Set_Global_Str('@KMG#',
      'D=' 		+ Parse_Str ( 'D=',T_Rec) +
      'M=' 		+ str				( key_mode) +
			'RS='  	+ Parse_Str ( 'RS=', t_rec ) +
			'DL='  	+ Parse_Str ( 'DL=', t_rec ) +
			'CAP0='  + Parse_Str ( 'CAP0=', t_rec ) +
			'CAP1='  + Parse_Str ( 'CAP1=', t_rec ) +
			'NUM0='  + Parse_Str ( 'NUM0=', t_rec ) +
			'NUM1='  + Parse_Str ( 'NUM1=', t_rec ) +
			'INS0='  + Parse_Str ( 'INS0=', t_rec ) +
			'INS1='  + Parse_Str ( 'INS1=', t_rec ) +
      'S=' 		+ g_KeyBuf);
  }
}  // Keymac_Dialog_Check

void _Keymac_Check (int pflag      = Parse_Int( "/P=", mparm_str),
                    int cancelled  = Parse_Int( "/C=", mparm_str)
                   ) Trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Name: _KEYMAC_CHECK

Description: Checks for key assignment conflicts in keystroke macros from the Keymac
              List.  This is setup to be called from DB

               (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************************/
{
  int dlg;
  int result = 0;

  str d_str;
  str t_rec[max_line_length];


  if ( pflag || Cancelled)
  {
    int T_Refresh = Refresh;
    Refresh   = False;

    T_Rec = Global_Str("@KMG#");
    Fix_127 (0, t_rec);

    if ((Cancelled == 0) && (g_KeyEditFlag == 0))
    {
      Double_127 ();
		}

    str k_str = Parse_Str('D=', t_rec);
    if (Parse_Str('D=', t_rec) == "")
    { /* Don't allow a blank description, put a default one in */
      k_str = "(unnamed)";
    }


    Set_Global_Str("@KMG#",
      'D='   	+ K_Str +
			'KEY=' 	+ Parse_Str( 'KEY=',T_Rec) +
      'M='   	+ Parse_Str( 'M=',T_Rec) +
			'RS='  	+ Parse_Str( 'RS=', t_rec ) +
			'DL='  	+ Parse_Str( 'DL=', t_rec ) +
			'CAP0='  + Parse_Str( 'CAP0=', t_rec ) +
			'CAP1='  + Parse_Str( 'CAP1=', t_rec ) +
			'NUM0='  + Parse_Str( 'NUM0=', t_rec ) +
			'NUM1='  + Parse_Str( 'NUM1=', t_rec ) +
			'INS0='  + Parse_Str( 'INS0=', t_rec ) +
			'INS1='  + Parse_Str( 'INS1=', t_rec ) +
      'S='   + g_KeyBuf);

    do
    {
      result = 0;

      t_rec = Global_Str('@KMG#');
      str k_str   = Parse_Str ('KEY=', T_Rec);
      int m_int   = Parse_Int ('M=', T_Rec);
      int k_type  = 0;
      int k1 = Parse_Int("/K1=", k_str);
      int k2 = Parse_Int("/K2=", k_str);

      int k_int   = k1 | (k2 << 8);

      if ( (k1 != 0) || (k2 != 0) )  // if there is a key defined search list
      {
        Mark_Pos;
        int k_Line = C_Line;
        Tof;

        while (True)
        {
          if (find_text ("KEY=" + make_literal_x(k_str) + "|$", 0, _RegExp | _CaseSensitive))
          {
            if (C_Line == K_Line) {
              Eol;
              continue;
            }
            k_type = -1;
            break;
          }
          break;
        }

        if ( !k_type)                   // Next, check for a conflict in memory
        {                               // With existing macros etc.
          k_type  = Inq_Key (k1, k2, m_int, k_str);
        }

        int d_flag = 1;
        if (k_type)
        {
          if ( k_type == -1)
          {
            d_str = "Keystroke Macro: " + Parse_Str( "D=", t_rec );
            d_flag = 0;
          }
          else
          {
            d_str = "Macro";
          }
          result = _Keymac_Conflict_Dialog (d_str, k_int, d_flag);
          _Keymac_Dialog_Check (result, t_rec, k_type, m_int);
        }
        else
        {
          int wcmd = Wcmd_Key (0, k_int);
          if ( wcmd )
          {
            int w_key1, w_key2;
            int flags = 0;
            str db_str, cmdline;

            Wcmd_Find( 0, wcmd, flags, w_key1, w_key2, cmdline, db_str);
            d_str = "Keyboard Command: " + Parse_Str( "NAME=", db_str );

            result = _Keymac_Conflict_Dialog (d_str, k_int, d_flag);
            _Keymac_Dialog_Check (result, t_rec, k_type, m_int);
          }
        }
        Goto_Mark;
      }
    }
    while (result == 1 );

		Refresh = T_Refresh;
	}
  g_KeyEditFlag = 0;
  g_KeyBuf      = "";
  Return_Int    = 1;
  return ( );
}

void _Keymac_Add_Temp (int window = Parse_Int( "/DLGHANDLE=", mparm_str ),
                       int dlg = Parse_Int( "/DATAHANDLE=", mparm_str)
                      ) Trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	KEYMAC_ADD_TEMP

Description: Allows user to save a temporary keystroke macros permanently.

							 (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************************/
{
  int Amount    = g_KeyTempCount;
  int t_id      = Window_Id;
  int t_Refresh = Refresh;
  int t_key;

	Refresh = False;
  if (Amount > 0)
  {
    int Count = 0;
    Create_Window;
    while (Count < Amount)
    {
      ++Count;
      t_key = Global_Int('!KMTRANS_KEY' + str(Count));
      Put_Line ( Make_Key_Name ( t_key ));
      Down;
    }
    Tof;

    int dlg ;
    DlgCreate (dlg);
    DlgAddCtrl( dlg, DLG_ListBox, "",
      1, 1, 40, 5, 1001,
      0, "/WIN=" + str (cur_window));
    DlgAddCtrl( dlg, DLG_PushButton, "&Select",
      Dlg_PosOffset | Dlg_Units + 1, Dlg_PosOffset | Dlg_Units + 65, Dlg_StanBtnWidth, 0,
      1005, DLGF_DefButton, "/R=1");
    DlgAddCtrl( dlg, DLG_PushButton, "&Cancel",
      Dlg_PosOffset + Dlg_StanBtnWidth + 1, Dlg_PosOffset, Dlg_StanBtnWidth, 0,
      1006, 0, "/R=0");

    int result = DlgExecute (dlg, 1001, "Temporary Macro to Save", "", "", 0);

    DlgKill (dlg);

    return_int = 0;
    if (result == 1)
    {
      Count = C_Line;
      t_key = global_Int('!KMTRANS_KEY' + str(Count));

      g_KeyBuf = Global_Str('!KMTRANS_BUF' + str(Count));
      RM ("Keymac_Load /LM=1" +
        "/M=" + str (mode) +
				"/ST=" + str ( Global_Int ( "!KMTRANS_F" + str (count))) +
        "/D=" + Make_Key_Name ( t_key ) +
				"/DL=" + str (1) +
        "/K=" + str (t_key));

  /* Get rid of the formerly temporary keystroke macro from the list */
      Return_int = count;
      RM("DELETEITEM /G=!KMTRANS_BUF/T=0/#=" + Str(amount));
      Return_int = count;
      RM("DELETEITEM /G=!KMTRANS_KEY/T=1/#=" + Str(amount));
      Return_int = count;
      RM("DELETEITEM /G=!KMTRANS_F/T=1/#=" + Str(amount));
      g_KeyTempCount = amount - 1;

      return_int = 1;
    }
    Delete_Window;
  }
  Switch_Win_Id (t_id);
	Refresh = T_Refresh;
}


void Keymac_List (str description) Trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	KEYMAC_LIST

Description: Brings up a list of keystroke macros.

Entry:  str description : if not blank then bring up the mathching described
          keystroke macro for editing

               (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************(jkp)********/
{
/* Unload all keys first */
	RM('Keymac_Load /LM=2');

/* Bring up editing menu */
  do
  {

    int flag = False;

    int dlg = 0;
    if (g_KeyTempCount > 0)
    {
      DlgCreate (dlg);
      DlgAddCtrl( dlg, DLG_PushButton, "Save &Temporary Macro",
        Dlg_PosOffset,  Dlg_PosOffset, 46, 0, 5001, 0, "/M=_Keymac_Add_Temp");
    }
    str dbc_str = "";
    if ( description != "")
    {
      dbc_str = "/NL=2/FFLD=D/FV=" + description;
    }

    DB (_ConfigFile, "KEYMAC.DB", _Headers, "KEYMAC.HDR",
        "Recorded Macro Manager",
        "Editing Recorded Macro",
        "@KMG#", 3,
        "/BMP=BT_GN_122/ADH=" + str (dlg) + "/ADF=1" +
        "/ABT=&Playback/CBT=&Done" +
        "/H=Keystroke Macros" +
        "/NDF=1/NOALPHA=1/PRE=KM" + dbc_str +
        "/CANMAC=1/MACRO=_Keymac_Check"
      );

    if ( dlg)
    {
      if (DlgGetInt (dlg, 5001) == 100)
        flag = True;

      DlgKill (dlg);
    }
  }
  while ( flag);

  int t_mode = Return_Int;
	RM('KEYMAC_LOAD');
  if (t_mode == 1)                      // Play Macro
  {
/* Run keystroke macro from menu by temporarily assigning it to a non existant
keystroke, invoking the keystroke, then unassigning it. */
    str k_str[max_line_length] = Global_Str('@KMG#');
		T_Mode = Parse_int('M=',K_Str);
		if (T_Mode == mode) {
/* Don't do it unless we are in the same mode */
//      Set_Global_Str ('@KMTEMP!#', Reconvert_String(Parse_str('S=',K_Str)));
      Set_Global_Str ('@KMTEMP!#', Reconvert_String ( Parse_str('S=',K_Str)));
      int t_int = 0;
      t_int |= (Parse_Int( 'CAP0=', k_str) & 0x03) << 30;
      t_int |= (Parse_Int( 'CAP1=', k_str) & 0x03) << 28;
      t_int |= (Parse_Int( 'NUM0=', k_str) & 0x03) << 26;
      t_int |= (Parse_Int( 'NUM1=', k_str) & 0x03) << 24;
      t_int |= (Parse_Int( 'INS0=', k_str) & 0x03) << 22;
      t_int |= (Parse_Int( 'INS1=', k_str) & 0x03) << 20;
      t_int |= Parse_Int( 'RS=',   k_str) << 16;
      t_int |= Parse_Int( 'DL=',   k_str) & 0xffff;
      Set_Global_Int ('@KMTEMP_F!#', t_int);
      Global_To_Key ( $FFFF, 'B=@KMTEMP!#F=@KMTEMP_F!#', T_Mode);
      Pass_Key($FF,$FF);
		}
	}

}

void Keymac_Edit_Del ()
{

	int hlist = GetDlgItem(parse_int("/DLGHANDLE=",mparm_str),Keymac_Ed_list_Ctrl);

  SendMessage(hlist, LB_DELETESTRING, c_line - 1, 0);
	del_line;
  SendMessage(hlist, LB_SETCURSEL, c_line - 1, 0);

  Return();
}

int Km_Chk_Shiftstat (int check_mode)
{
	int ret_value = 0,
			search_result;
	str t_str;

	if (check_mode & 2) {
		t_str = "Shift";
		Call DO_CHECK;
		if (search_result) {
			ret_value |= 2;
		}
	}


	if (check_mode & 4) {
		t_str = "Ctrl";
		Call DO_CHECK;
		if (search_result) {
			ret_value |= 4;
		}
	}


	if (check_mode & 8) {
		t_str = "Alt";
		Call DO_CHECK;
		if (search_result) {
			ret_value |= 8;
		}
	}

  Return(ret_value);


DO_CHECK:
	mark_pos;
	search_result = 0;

	if (parse_str("KNAME=",get_line) != t_str) { // don't do the check if the key is the same as what we are looking for
		if (Find_Text("KNAME=" + t_str + "$|[^+]", 0, _Backward | _RegExp)) {
			if (xpos("KeyDown",get_line,6)) {  // see if it is a keydown
				search_result = 1;
			}
		}
	}
	goto_Mark;
  Ret;
}

int Keymac_Edit_Chng (int dlghandle = parse_int("/DLGHANDLE=",mparm_str))
{
	int hlist = GetDlgItem(dlghandle,Keymac_Ed_list_Ctrl),
			paraml,
			t_int,
			k1,
			msg1,
			msg2,
			increment,
			paramh = parse_int("PARAMH=",get_line) & 0x7FFF,
      t_time = parse_int("TIME=",get_line),
			ret_value = 0,
			t_insert_mode = insert_mode;

	str kname, msgtext;

  if (_Keymac_Key_Prompt("Edit Keystroke", parse_int("K1=",Get_line), parse_int("K2=",Get_line))) {
		insert_mode = true;
		paraml = (return_int & 0xff);
		paraml = paraml | (MapVirtualKey(paraml,0) << 8);
		paramh = paramh | (return_int & 0x8000);

		t_int = KM_CHK_SHIFTSTAT(0xF);
		msgtext = "";
		msg1 = WM_KEYDOWN;
		msg2 = WM_KEYUP;

		if (return_int & 0x0200) { // shift
			if (!(t_int & 2)) {
// if not already in a shifted state, add the appropriate key messages
				kname = "Shift";
				paramh = 1;
				k1 = VK_SHIFT;
				increment = 1;
				call INSERT_SHIFTSTAT;
			}
		}
		if (return_int & 0x0400) { // ctrl
			if (!(t_int & 4)) {
				kname = "Ctrl";
				paramh = 1;
				k1 = VK_CONTROL;
				increment = 2;
				call INSERT_SHIFTSTAT;
			}
		}
		if (return_int & 0x0800) { // alt
			if (!(t_int & 8)) {
				msg1 = WM_SYSKEYDOWN;
				msg2 = WM_SYSKEYUP;
				msgtext = "SYS";
				kname = "Alt";
				paramh = 1;
				k1 = VK_MENU;
				increment = 3;
				call INSERT_SHIFTSTAT;
			}
		}

		put_line("MSGTXT=" + parse_str("MSGTXT=",get_line) +
						"KNAME=" 	+ return_str +
						"MSG=" 		+ parse_str("MSG=",get_line) +
						"PARAML=" 	+ str(paramL) +
						"PARAMH=" 	+ str(paramH) +
            "TIME=" 		+ parse_str("TIME=",get_line) +
						"K1=" 			+ str(return_int & 0xff) +
						"K2=" 			+ str(return_int >> 8)
						);
//    sendmessage(hlist, LB_ADDSTRING, c_line - 1, 0);
		ret_value = 1;
	}

	insert_mode = t_insert_mode;

	sendmessage(hlist, LB_SETCURSEL, c_line - 1, 0);

	return_int = 0;
  Return(ret_value);

Insert_Shiftstat:
	goto_col(1);
	cr;
	up;
	put_Line("MSGTXT=" + msgtext + "KeyDownKNAME=" + kname +
					"MSG=" 		+ str(msg1) +
					"PARAML=" 	+ str((MapVirtualKey(k1,0) << 8) | k1) +
					"PARAMH=" 	+ str(paramh) +
          "TIME=" 		+ str(t_time - increment) +
					"K1=" 			+ str(k1) +
					"K2=1"
					);
  SendMessage(hlist, LB_ADDSTRING, c_line - 1, 0);
	down;
	eol;
	cr;
	put_Line("MSGTXT=" + msgtext + "KeyUpKNAME=" + kname +
					"MSG=" 		+ str(msg2) +
					"PARAML=" 	+ str((MapVirtualKey(k1,0) << 8) | k1) +
					"PARAMH=" 	+ str(paramh) +
          "TIME=" 		+ str(t_time + increment) +
					"K1=" 			+ str(k1) +
					"K2=" 			+ str(0x02)
					);
	up;
  SendMessage(hlist, LB_ADDSTRING, c_line - 1, 0);
  Ret;

}

void Keymac_Edit_Add ()
{
	int dlghandle = parse_int("/DLGHANDLE=",mparm_str),
			hlist = GetDlgItem(dlghandle,Keymac_Ed_list_Ctrl),
			t_insert_mode = insert_mode;

	str t_str[max_line_length];

	insert_mode = true;
	goto_col(1);
	cr;
	up;
	put_line("MSGTXT=KeyDownMSG=" + str(WM_KEYDOWN));

	if (keymac_edit_chng(dlghandle)) {
		t_str = get_line;
		sendmessage(hlist, LB_ADDSTRING, c_line - 1, 0);
// put matching keyup event
		eol;
		cr;
		put_line("MSGTXT=KeyUp" +
						"KNAME=" 	+ parse_str("KNAME=",t_str) +
						"MSG=" 		+ str(WM_KEYUP) +
						"PARAML=" 	+ parse_str("PARAML=",t_str) +
						"PARAMH=" 	+ parse_str("PARAMH=",t_str) +
            "TIME=" 		+ str (parse_int("TIME=",t_str) + 1) +
						"K1=" 			+ parse_str("K1=",t_str) +
						"K2=" 			+ parse_str("K2=",t_str)
						);
		sendmessage(hlist, LB_ADDSTRING, c_line - 1, 0);
	} else {
		del_line;
	}

	insert_mode = t_insert_mode;

return_int = 0;

	RETURN();

}

void Keymac_Edit () trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Name:	KEYMAC_EDIT

Description: Allows the user to edit inividual keystrokes in a keystroke macro

							 (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************************/
{
  Str Key_Buf[max_line_length], t_key_buf[max_line_length];
	Str Key_Rec_Str [RecLength];
	Str tstr[256], tstr2[40], T_Return_Str;
  Int Index, Active_Window, Menu_Window, param, k1, k2;
  Int Result, Choice, check_mode = 0;
  Int T_Insert_Mode, TBc, T_Refresh, T_Truncate_Spaces, dlg;
  Struct RecMsg rs;



	Active_Window     = Window_Id;
	T_Truncate_Spaces = Truncate_Spaces;
	T_Return_Str      = Return_Str;
	T_Refresh         = Refresh;
	T_Insert_Mode     = Insert_Mode;
	Refresh           = False;

	Choice  = 1;
	Key_Buf = t_key_buf = Reconvert_String(Global_Str('@KM!'));

	Create_Window;
	Menu_Window   = Window_Id;
	File_Name     = Fexpand('KEYMAC.TMP');

	int jx = 1;
	int l  = svl(key_buf);
	while (jx <= l) {
		Key_Rec_Str = Copy (Key_Buf, jx, RecLength);
		if ( Length (Key_Rec_Str) < sizeof (rs) ) {
			MsgDlg ( " Keystroke Macro appears to be Corrupt!", "Error", "", 1);
			goto Exit2;
		}
		str_to_struct (rs, Key_Rec_Str);
		jx += RecLength;

		tstr = "MSGTXT=";
		switch ( rs.message )
		{
			// Handle Keyboard cases
			case WM_KEYDOWN :
				tstr += "KeyDown";
				goto keystr;
			case WM_SYSKEYDOWN :
				tstr += "SysKeyDown";
				goto keystr;
			case WM_KEYUP :
				tstr += "KeyUp";
				goto keystr;
			case WM_SYSKEYUP :
				tstr += "SysKeyUp";
KeyStr:
				param = ((rs.paramL & 0xff00) << 8) | ((rs.paramH & 0x8000) << 9) | (rs.paramH & 0x7fff);
				k1 = (rs.paramL & 0xFF);

				GetKeyNameText (param, tstr2, 30);
				put_line("KNAME=" + tstr2); // we do this so that KM_CHK_SHIFTSTAT will work
// we need to check the shift status and artificially set the value k2
				k2 = 1 | KM_CHK_SHIFTSTAT(check_mode);


				tstr2 = Make_Key_Name (Make_Word (k1, k2));

				if (tstr2 == "Shift") {
					check_mode |= 2;
				}
				if (tstr2 == "Ctrl") {
					check_mode |= 4;
				}
				if (tstr2 == "Alt") {
					check_mode |= 8;
				}

				tstr = tstr +
							"KNAME=" 	+ tstr2 +
							"MSG=" 		+ str(rs.message) +
							"PARAML=" 	+ str(rs.paramL) +
							"PARAMH=" 	+ str(rs.paramH) +
              "TIME="   	+ str(rs.time) +
							"K1=" 			+ str(k1) +
							"K2=" 			+ str(k2);
				break;
			// Handle Mouse Cases

		}

		Put_Line(tstr);
		Down;
	}
	File_Changed = False;
	Tof;

	DlgCreate( dlg );

	DlgAddCtrl( dlg,
							DLG_BitmapStatic,
							"BT_GN_122",
							1,
							1,
							0,
							0,
							1100,
							0,
							"" );

	DlgAddCtrl( dlg,
							Dlg_ListBox,
							"MSGTXT=/W=25KNAME=/W=30",
							15,
							1,
							50,
							6,
							KEYMAC_ED_LIST_CTRL,
							0,
							'/INCO=1/WIN='+str(cur_window));

	DlgAddCtrl( dlg,
							DLG_PushButton,
							"&Add",
							1,
							3,
							Dlg_StanBtnWidth,
							0,
							KEYMAC_ED_ADD_CTRL,
							0,
							"/R=10/M=KEYMAC_EDIT_ADD");

	DlgAddCtrl( dlg,
							DLG_PushButton,
							"&Delete",
							Dlg_PosOffset,
							DLG_PosOffset + Dlg_units + 18,
							Dlg_StanBtnWidth,
							0,
							KEYMAC_ED_DEL_CTRL,
							0,
							"/R=11/M=KEYMAC_EDIT_DEL");

	DlgAddCtrl( dlg,
							DLG_PushButton,
							"&Change",
							Dlg_PosOffset,
							DLG_PosOffset + dlg_units + 18,
							Dlg_StanBtnWidth,
							0,
							KEYMAC_ED_CHNG_CTRL,
							0,
							"/R=12/M=KEYMAC_EDIT_CHNG");

	DlgAddCtrl( dlg,
							DLG_PushButton,
							"OK",
							1,
							Dlg_PosOffset + dlg_units + 20,
							Dlg_StanBtnWidth,
							0,
							1003,
							Dlgf_DefButton,
							"/R=1");

	DlgAddCtrl( dlg,
							DLG_PushButton,
							"Cancel",
							DLG_PosOffset + Dlg_StanBtnWidth + 2,
							DLG_PosOffset,
							Dlg_StanBtnWidth,
							0,
							1004,
							0,
							"/R=0");

	DlgAddCtrl( dlg,
							DLG_PushButton,
							"&Help",
							Dlg_PosOffset + Dlg_StanBtnWIdth + 31,
							DLG_PosOffset,
							Dlg_StanBtnWidth,
							0,
							1005,
							0,
							"/R=2");

	if (DlgExecute( dlg, 1003, "Edit Keystrokes", "", "", 0)) {
		tof;
		key_buf = "";
		while (!at_eof) {
			rs.message 	= parse_int("MSG=",		get_line);
			rs.paraml 	= parse_int("PARAML=",	get_line);
			rs.paramh 	= parse_int("PARAMH=",	get_line);
      rs.time 		= parse_int("TIME=",		get_line);

			struct_to_Str(tstr, rs);
			key_buf += tstr;
			down;
		}
	} else {
		key_buf = t_key_buf;
	}

	DlgKill(Dlg);

Exit:
/* We must double any "" characters even if we did not edit the string */
	g_Keybuf = Key_Buf;
	RM('Double_127');
	Set_Global_Str('@KM!',Convert_String (g_Keybuf));
Exit2:
	if (Switch_Win_Id(Menu_Window)) {
		Delete_Window;
	}
	if (Switch_Win_Id(Active_Window)) {
	}
	Insert_Mode = T_Insert_Mode;
  Return_Str  = T_Return_Str;
  Refresh     = T_Refresh;
  g_KeyEditFlag = 1;
}

int make_flag_neg( int flags )
/********************************************************************
															Multi-Edit Macro
																3/2/98 8:46AM

	Function: Makes the state flags into -1,0,1
	Entry   : flags
	Exit    : flags modified

Copyright 1998 by American Cybernetics, Inc.
															 John K. Perona
***********************************************************************/


{
	int result = flags;
	if ( (result & 0x03) == 0x03) {
		result = -1;
	}
	return ( Result );

}  // make_flag_neg

void Keymac_Load 	(	int load_mode = Parse_Int( "/LM=", mparm_str),   // 0 = load, 1 = save, 2 = unload all
										int k_int			= Parse_Int( "/K=", mparm_str ),   // Key1 ored with key2
										str desc			= Parse_str( "/D=", mparm_str ),   // Description
										int e_mode		= Parse_Int( "/M=", mparm_str ),   // editor mode
										int state			= Parse_Int( "/ST=", mparm_str ),  //  flags for caps, num, insert state
										int flags			= Parse_Int( "/RS=", mparm_str ),
										int k_delay		= Parse_Int( "/DL=", mparm_str ),
									 	int no_error  = Parse_Int( "/NE=", mparm_str )  // Show error box = 0
					)
/*******************************************************************************
																MULTI_EDIT MACRO

Name: KEYMAC_LOAD

Description:  Loads, saves, erases keystroke macros from KEYMAC.DB

							 (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************************/
{
  int Keymac_Window,
      T_Mode;

	str k_str;

  int T_Refresh     = Refresh;
  Refresh       = False;

	int T_Insert_Mode = Insert_Mode;
  int Keymac_Count  = 0;
	int Active_Window = Window_Id;


  if (LocateDbPage( _ConfigFile, "KEYMAC.DB", True) == 0) {
		if ( no_error) {
			Error_Level = 0;
      Goto Exit;
		}
    Msgdlg ("Can't find KEYMAC.DB for use with keystroke macro.",
            "Error in " + _ConfigFile,
            "",
            1);
    Goto Exit;
	}

  Eol;

	if (Load_Mode == 1) {
    Double_127 ();
    if (Find_Text ("^|\f", 0, _RegExp)) {  // Goto last record
			Up;
    }
    else
    {
			Eof;
      if(  (C_Col == 1)  )
      {
				Up;
			}
		}
		Eol;
		Insert_Mode = True;
		Cr;
    Put_Line( 'D='   + desc +
              'KEY=/KL' + Make_Key_Name (k_int) +
                    "/K1=" + str (k_int & 0xff) + "/K2=" + str ((k_int >> 8) & 0xff)  +
              'M='   + str (e_mode) +
              'CAP0='  + str ( make_flag_neg ((state >> 30) & 0x03)) +
              'CAP1='  + str ( make_flag_neg ((state >> 28) & 0x03)) +
              'NUM0='  + str ( make_flag_neg ((state >> 26) & 0x03)) +
              'NUM1='  + str ( make_flag_neg ((state >> 24) & 0x03)) +
              'INS0='  + str ( make_flag_neg ((state >> 22) & 0x03)) +
              'INS1='  + str ( make_flag_neg ((state >> 20) & 0x03)) +
              'RS='  + str (flags) +
              'DL='  + str (k_delay) +
              'S='   + Convert_String( g_KeyBuf));
		g_KeyBuf = '';
	} else {
/* Find each keystroke macro record and set up the global and key assignment */
		Down;
		Goto_Col(1);
		while ((Not(At_Eof)) & (Cur_Char != '|12')) {
			if (Get_Line != '') {
				T_Mode = Parse_Int('M=',Get_Line);
        if ((T_Mode != 0) & (T_Mode != 1) & (T_Mode != 3) & (T_Mode != 255))
        {                     /* Make sure the ME mode is a legal value */
					T_Mode = 0;
				}

				K_str = Parse_str ( 'KEY=',Get_Line);
				if ( svl ( k_str))
				{
					k_int = (parse_int("/K2=",k_str) << 8) | (parse_int("/K1=",k_str));
          if (k_int)              // Only load those macros who have a key assigned to them */
          {
						++keymac_count;
            if (Load_Mode == 2)   // This will unload the macros from memory */
            {
							set_global_str ('@KM!#' + str (keymac_count), '');
							set_global_int ('@KM_F!#' + str (keymac_count), 0);
							Unassign_key (k_int, t_mode);
            }
            else
            {
							int t_int = 0;
							t_int |= (Parse_Int( 'CAP0=', get_line) & 0x03) << 30;
							t_int |= (Parse_Int( 'CAP1=', get_line) & 0x03) << 28;
							t_int |= (Parse_Int( 'NUM0=', get_line) & 0x03) << 26;
							t_int |= (Parse_Int( 'NUM1=', get_line) & 0x03) << 24;
							t_int |= (Parse_Int( 'INS0=', get_line) & 0x03) << 22;
							t_int |= (Parse_Int( 'INS1=', get_line) & 0x03) << 20;
							t_int |=  Parse_Int( 'RS=', 	get_line) << 16;
							t_int |=  Parse_Int( 'DL=', 	get_line) & 0xffff;

							set_global_str ('@KM!#' + str (keymac_count), Reconvert_String (Parse_str('S=',Get_Line)));
							set_global_int ('@KM_F!#' + str (keymac_count), t_int);

							global_to_key ( k_int, 'B=@KM!#' + str ( keymac_count) + "F=@KM_F!#" + str ( keymac_count), t_mode);
						}
					}
				}
			}
			Down;
		}
    if (Load_Mode == 2)
    {
      set_global_int('@KEYMACRO_COUNT@', 0);
      Error_Level = 0;
    }
    else
    {
			set_global_int('@KEYMACRO_COUNT@', keymac_count );
		}
	}

Exit:
	Switch_Win_id(Active_Window);
	Insert_Mode = T_Insert_Mode;
	Refresh = T_Refresh;
}


// Used by menus
int RecordMode ( )
/********************************************************************
                              Multi-Edit Macro
                                2/3/97 5:16PM

  Function: Gets status of current keystroke recording mode.  This macro is
            called by the menu system to display checkmark.
  Entry   :
  Exit    : Returns true if recording

                Copyright 1998 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  return ( GetRecord());

}  // RecordMode

void MakeKeyMac (int state = Parse_Int( "/ST=", mparm_str )) Trans2
/********************************MULTI-EDIT MACRO******************************

Name: MakeKeyMac

Description:  Takes the keystroke macro information and puts it into
  a global variable.  Called by the kernal when a keystroke macro is finished
  recording.

							 (C) Copyright 1998 by American Cybernetics, Inc.
*******************************************************************************/
{

	int dlg;

	DlgCreate (dlg);

  DlgAddCtrl (dlg, DLG_PushButton, "Save &Permanant",
    1, 1, 0, 0,
    2100, DLGF_DefButton, "/R=10");
  DlgAddCtrl (dlg, DLG_PushButton, "Current &Session Only",
    DLG_PosOffset + 20, 1, 0, 0,
    2101, 0, "/R=11");
  DlgAddCtrl (dlg, DLG_PushButton, "Cancel",
    DLG_PosOffset + 30, 1, 0, 0,
    2103, 0, "/R=0");

	int result = DlgExecute (dlg, 2100, "Macro Recorded", "", "", 0);
	DlgKill( Dlg );

  if (result == 10) /* Add the macro to the list */
  {
    g_Keybuf = Get_Record_Buffer;
    str tstr = "(Unnamed - " + double_slashes(date) + " " + time + ")";
    Rm ( "Keymac_Load /LM=1/ST=" + str (state) + "/D=" + tstr );
    Keymac_List (tstr);
  }
  else if (Result == 11)
  {
Check_Again:
    if (_Keymac_Key_Prompt("Define Key Assignment", 0, 0))
    {
      str d_str;
      str k_str;
      int k_int = return_int;

      int k1 =  k_int & 0xff;
      int k2 = (k_int >> 8) & 0xff;

      // check for a conflict in memory
      // With existing macros etc.
      int k_type  = Inq_Key (k1, k2, 0, k_str);

      if (k_type)
      {
        d_str = "Keystroke Macro - " + Parse_Str( "B=", k_str);
        switch (_Keymac_Conflict_Dialog (d_str, k_int, 1))
        {
          case 1 :
            goto Check_Again;
            break;

          case 0 :
            goto Cancel;
            break;

        }
      }
      else
      {
        int wcmd = Wcmd_Key (0, k_int);
        if ( wcmd )
        {
          int w_key1, w_key2;
          int flags = 0;
          str db_str, cmdline;

          Wcmd_Find( 0, wcmd, flags, w_key1, w_key2, cmdline, db_str);
          d_str = "Keyboard Command: " + Parse_Str( "NAME=", db_str );

          switch( _Keymac_Conflict_Dialog (d_str, k_int, 1))
          {
            case 1 :
              goto Check_Again;
              break;

            case 0 :
              goto Cancel;
              break;
          }
        }
      }
      // Its clear go ahead and define it
      int count =  g_KeyTempCount + 1;
      g_KeyTempCount = count;
      Set_Global_Str  ('!KMTRANS_BUF' + str (Count), Get_Record_Buffer);
      Set_Global_Int  ('!KMTRANS_KEY' + str (Count), k_int);
			Set_Global_Int  ('!KMTRANS_F' + str (Count), state & 0xffff0000);
      Global_To_Key   (k_int, "B=!KMTRANS_BUF" + str(Count) + "F=!KMTRANS_F" + str (Count), Mode);
    }
  }
Cancel:
	Update_Status_Line;
	return ( );
}