#include win32.sh
#include messages.sh
#include mew.sh
#include mewlib32.sh
#include dialog.sh
#include metools.sh
#include dbtools.sh
#include borland.sh

macro_file borland

#define _delphi_30 1

void Borland_GetConfig(  ) trans2
{
	int tw = window_id;
	int tr = refresh;
	int ti;
	str tstr;

	refresh = false;

  if(LocateDbPage( _ConfigFile, "DELPHI_INT.CFG", false  ))
	{
		down;
		goto_col(1);
		while ((!at_eof) && (cur_char != "\f")  )
		{
			tstr = caps(Get_Word("="));
			right;
			switch ( tstr )
			{
				case "DELPHIPATH" :
							tstr = remove_space( Get_Word(""));
							if(  ((SVL(tstr) > 0) &
									(Copy(tstr,SVL(tstr),1) != '\'))  ) {
								tstr += '\';
							}

							DelphiPath = tstr;
							break;

				case "DELPHIHOTKEY" :
							DelphiHotKey = Remove_Space(Get_Word(""));
							break;

				case "DELPHIAUTOSAVE" :
							ti = 0;
							tstr = Remove_Space(Get_Word(""));
							val( ti, tstr );
							DelphiAutoSave = ti;
							break;

        case "DELPHIENABLED" :
							ti = 0;
							tstr = Remove_Space(Get_Word(""));
							val( ti, tstr );
              DelphiEnabled = ti;
							break;

			}
			down;
			goto_col(1);
		}
	}
//  else
//  {
//    rm("Borland_Wizard");
//  }

  GetProfileString( _mew_ini, "Delphi2Path", "", tstr, 255 );
  Delphi2Path = AddTrailingSlash(tstr);

  GetProfileString( _mew_ini, "Delphi2HotkeyStr", "", tstr, 255 );
  Delphi2Hotkey = tstr;

  BorlandSafetySave = GetProfileInt( _mew_ini, "BorlandSafetySave", 1 );
  Delphi2Enabled = GetProfileInt( _mew_ini, "Delphi2Enabled", 0 );
  BorlandTrackProjects = GetProfileInt( _mew_ini, "BorlandTrackProjects", 0 );

  GetProfileString( _mew_ini, "Delphi3Path", "", tstr, 255 );
  Delphi3Path = AddTrailingSlash(tstr);

  GetProfileString( _mew_ini, "Delphi3HotkeyStr", "", tstr, 255 );
  Delphi3Hotkey = tstr;

  Delphi3Enabled = GetProfileInt( _mew_ini, "Delphi3Enabled", 0 );

  GetProfileString( _mew_ini, "CBuilderPath", "", tstr, 255 );
  CBuilderPath = AddTrailingSlash(tstr);

  GetProfileString( _mew_ini, "CBuilderHotkeyStr", "", tstr, 255 );
  CBuilderHotkey = tstr;

  CBuilderEnabled = GetProfileInt( _mew_ini, "CBuilderEnabled", 0 );



	switch_win_id( tw );
	refresh = tr;
} // Borland_GetConfig


/*******************************************************************************
  Borland_SetConfig - 10/8/95 11:04PM

 by Todd M. Johnson, copyright 1995 by American Cybernetics, Inc.

********************************************************************************/
int Borland_SetConfig(  ) trans2
{
	int tline;
	int tw = window_id;
	int tr = refresh;
	str tstr[2048];
	int result = FALSE;

	refresh = false;


  DelphiPath = AddTrailingSlash(DelphiPath);
  Delphi2Path = AddTrailingSlash(Delphi2Path);

  if(LocateDbPage( _ConfigFile, "DELPHI_INT.CFG", TRUE  ))
	{
		result = TRUE;
		tline = c_line;
		down;
		goto_col(1);
		block_begin;
		while ((!at_eof) && (cur_char != "\f")  )
		{
			down;
		}
		up;
		if( c_line > tline )
		{
			delete_block;
		}
		block_off;
		goto_line(tline);
		eol;
		cr;
    put_line( "DelphiEnabled=" + str(DelphiEnabled) );
		eol;
		cr;
		put_line( "DelphiPath=" + DelphiPath );
		eol;
		cr;
		put_line( "DelphiHotKey=" + DelphiHotKey);
		eol;
		cr;
		put_line( "DelphiAutosave=" + str(DelphiAutoSave));

		WritePrivateProfileString("Multi-Edit", "HotKey" ,
			str(parse_int("/K1=",DelphiHotKey) + (parse_int("/K2=", DelphiHotKey) << 8 )), "DELPHI.INI" );
		WritePrivateProfileString("Multi-Edit", "Path" , me_path, "DELPHI.INI" );
		WritePrivateProfileString("Multi-Edit", "Autosave" , str(DelphiAutoSave), "DELPHI.INI" );

    if(DelphiEnabled)
    {
      WritePrivateProfileString("Experts", "ExptMEW", me_path + "BORLAND\\MEWEXPT.DLL", "DELPHI.INI" );
    }
    else
    {
      WritePrivateProfileString1("Experts", "ExptMEW", 0, "DELPHI.INI" );
    }

		int count = GetPrivateProfileInt("Transfer", "Count", 0, "DELPHI.INI" );
		int jx;
		for ( jx = 0; jx < count; jx++  )
		{
			GetPrivateProfileString( "Transfer", "Title" + str(jx), "", tstr, 254,"DELPHI.INI" );
			if(copy(tstr,1,10) == "Multi-Edit")
			{
				break;
			}
		}
		if(jx >= count)
			++count;

		WritePrivateProfileString("Transfer", "Count",str(count), "DELPHI.INI" );
		WritePrivateProfileString("Transfer", "Title" + str(jx),"Multi-Edit    " + parse_str("/KL=", DelphiHotKey), "DELPHI.INI" );
		WritePrivateProfileString("Transfer", "Path" + str(jx), me_path + "MEW32.EXE", "DELPHI.INI" );
		WritePrivateProfileString("Transfer", "WorkingDir" + str(jx), "", "DELPHI.INI" );
		WritePrivateProfileString("Transfer", "Params" + str(jx), "$EDNAME \"-L $ROW \" \"-C $COL \"", "DELPHI.INI" );

		// Now update the keymap with the latest keyname
    if( global_int("!DelphiActivateWcmd"))
		{

      Borland_SetHotKey( "Borland Integration", global_int("!DelphiActivateWcmd"), DelphiHotKey );
		}
	}

  WriteProfileString(_mew_ini, "BorlandSafetySave", Str(BorlandSafetySave) );
  WriteProfileString(_mew_ini, "BorlandTrackProjects", Str(BorlandTrackProjects) );
  WriteProfileString(_mew_ini, "BorlandMewExecute", me_path + "MEW32.EXE" );

  WriteProfileString(_mew_ini, "Delphi2Enabled", str(delphi2enabled) );
  WriteProfileString(_mew_ini, "Delphi2Path", delphi2path );
  WriteProfileString(_mew_ini, "Delphi2HotKey" ,
      str(parse_int("/K1=",Delphi2HotKey) + (parse_int("/K2=", Delphi2HotKey) << 8 )));
  WriteProfileString(_mew_ini, "Delphi2HotKeyStr", Delphi2HotKey );
  if( global_int("!Delphi2ActivateWcmd") )
  {
    Borland_SetHotKey( "Borland Integration", global_int("!Delphi2ActivateWcmd"), Delphi2HotKey );
  }

  WriteProfileString(_mew_ini, "Delphi3Enabled", str(Delphi3enabled) );
  WriteProfileString(_mew_ini, "Delphi3Path", Delphi3path );
  WriteProfileString(_mew_ini, "Delphi3HotKey" ,
      str(parse_int("/K1=",Delphi3HotKey) + (parse_int("/K2=", Delphi3HotKey) << 8 )));
  WriteProfileString(_mew_ini, "Delphi3HotKeyStr", Delphi3HotKey );
  if( global_int("!Delphi3ActivateWcmd") )
  {
    Borland_SetHotKey( "Borland Integration", global_int("!Delphi3ActivateWcmd"), Delphi3HotKey );
  }

  WriteProfileString(_mew_ini, "CBuilderEnabled", str(CBuilderenabled) );
  WriteProfileString(_mew_ini, "CBuilderPath", CBuilderpath );
  WriteProfileString(_mew_ini, "CBuilderHotKey" ,
      str(parse_int("/K1=",CBuilderHotKey) + (parse_int("/K2=", CBuilderHotKey) << 8 )));
  WriteProfileString(_mew_ini, "CBuilderHotKeyStr", CBuilderHotKey );
  if( global_int("!CBuilderActivateWcmd") )
  {
    Borland_SetHotKey( "Borland Integration", global_int("!CBuilderActivateWcmd"), CBuilderHotKey );
  }

  if(delphi2enabled)
  {
    Borland_SetRegistry( "Delphi\\2.0", "MEWEX32", me_path + "borland\\mewex32.dll", parse_str("/KL=", Delphi2HotKey) )
  }
  else
  {
    Borland_KillRegistry("Delphi\\2.0", "MewEx32" );
  }

  if(delphi3enabled)
  {
    Borland_SetRegistry( "Delphi\\3.0", "MEWEX32", me_path + "borland\\mewex32d.dll", parse_str("/KL=", Delphi3HotKey) )
  }
  else
  {
    Borland_KillRegistry("Delphi\\3.0", "MewEx32" );
  }

  if(CbuilderEnabled)
  {
    Borland_SetRegistry( "C++Builder\\1.0", "MEWEX32", me_path + "borland\\mewex32c.dll", parse_str("/KL=", CbuilderHotKey) )
  }
  else
  {
    Borland_KillRegistry("C++Builder\\1.0", "MewEx32" );
  }

  RebuildWcmds();
	switch_win_id(tw);
	refresh = tr;
	return(result);
} // Borland_SetConfig


int Borland_CheckActive(  ) {

	int result;
  result = Borland_IsAvail();
  if( result )
	{
    MessageBox(frame_handle, "The Borland IDE will not reflect the configuration changes until it is re-started.", "Warning: Borland IDE is Active", mb_ok );
	}
	return(result);

} // Borland_CheckActive

/*******************************************************************************
  Borland_IntConfig - 10/8/95 10:21PM

 Borland Integration configuration

 by Todd M. Johnson, copyright 1995 by American Cybernetics, Inc.

********************************************************************************/

#define _right_offset 2
#define _middle_offset 28

int Borland_IntConfig() trans
{
	str tstr[255];
  int dlg,result = 0;


  Borland_GetConfig();

	if ( DelphiPath == "" )
	{
		GetPrivateProfileString( "Library", "ComponentLibrary", "", tstr, 255 , "DELPHI.INI" );
		if ( tstr != "" )
		{
			DelphiPath = Get_Path( tstr );
		}
	}

	DlgCreate(dlg);

	//DlgAddCtrl( dlg, DLG_Icon, "IC_EXCLAMATION", 1, 1, 0,0,100,0, "" );
  //DlgAddCtrl( dlg, DLG_BitmapStatic, "MEWDELPHI", 2, 6, 0,0,-1,0, "" );

  //DlgAddCtrl( dlg, DLG_BlackRect, "", 13, DLG_Units | 4, 64, 13, -1, 0, "" );
  DlgAddCtrl( dlg, DLG_GroupBox, "Delphi 1.0 Integration", _right_offset - 1, DLG_Units | 5, 82, 4, -1, 0, "" );

  DlgAddCtrl( dlg, DLG_CheckBox, "&Enabled", _right_offset, Dlg_PosOffset + 1, 0, 1,5001,0, "" );
  DlgSetInt( dlg, 5001, DelphiEnabled );

  DlgAddCtrl( dlg, DLG_Static, "&Hotkey:", DLG_PosOffset + 15, DLG_PosOffset | Dlg_Units | 1, 0, 1,-1,0, "" );
  DlgAddCtrl( dlg, DLG_Keycode, DelphiHotKey, Dlg_PosOffset + 9, DLG_PosOffset, 19, 1, 2000, 0, "" );

  DlgAddCtrl( dlg, DLG_Static, "&Autosave:", DLg_PosOffset + 23, Dlg_PosOffset, 0, 0,-1,0, "" );
  DlgAddCtrl( dlg, DLG_Choice, "Off()Whole project()Active file only()", Dlg_PosOffset | 12, DLG_PosOffset, 21, 0,2500,0, "" );
  DlgSetInt( dlg, 2500, DelphiAutoSave + 1);

  DlgAddCtrl( dlg, DLG_Static, "&Binary path:", _right_offset, Dlg_PosOffset | Dlg_Units | 18, 0, 1,-1,0, "" );
  DlgAddCtrl( dlg, DLG_Text,  DelphiPath , Dlg_PosOffset + 13, DLG_PosOffset, 43, 1,1000,0, "" );
	DlgAddCtrl( dlg, DLG_DirButton,  "..." , DLG_PosOffset + 44, DLG_PosOffset, 4, 0,1001,0, "/SID=1000" );


  if(_delphi_30)
  {
    DlgAddCtrl( dlg, DLG_GroupBox, "Delphi 2.0/3.0 and C++Builder Integration", _right_offset - 1, Dlg_PosOffset + 2, 82, 7, -1, 0, "" );
  }
  else
  {
    DlgAddCtrl( dlg, DLG_GroupBox, "Delphi 2.0 and C++Builder Integration", _right_offset - 1, Dlg_PosOffset + 2, 82, 6, -1, 0, "" );
  }


  DlgAddCtrl( dlg, DLG_CheckBox, "&Project tracking", _right_offset, Dlg_PosOffset | 1, 0, 1,5004,0, "" );
  DlgSetInt( dlg, 5004, BorlandTrackProjects );


  DlgAddCtrl( dlg, DLG_CheckBox, "Safety a&utosave", _middle_offset, DLG_PosOffset, 0, 0,2501,0, "" );
  DlgSetInt( dlg, 2501, BorlandSafetySave);

  DlgAddCtrl( dlg, DLG_Static, "Enabled", _right_offset + 9, Dlg_PosOffset | Dlg_Units | 18, 0, 1,-1,0, "" );
  DlgAddCtrl( dlg, DLG_Static, "Binary path", Dlg_PosOffset + 20, Dlg_PosOffset, 0, 1,-1,0, "" );
  DlgAddCtrl( dlg, DLG_Static, "Hotkey", Dlg_PosOffset + 34, DLG_PosOffset, 0, 1,-1,0, "" );

  DlgAddCtrl( dlg, DLG_Static,   "Delphi &2:", _right_offset, Dlg_PosOffset + 1, 0, 1,-1,0, "" );

  DlgAddCtrl( dlg, DLG_CheckBox, "", _right_offset + 12, Dlg_PosOffset, 0, 1,5002,0, "" );
  DlgSetInt( dlg, 5002, Delphi2Enabled );

  DlgAddCtrl( dlg, DLG_Text,  Delphi2Path , Dlg_PosOffset + 5, DLG_PosOffset, 35, 1,1011,0, "" );
  DlgAddCtrl( dlg, DLG_DirButton,  "..." , DLG_PosOffset + 35, DLG_PosOffset, 4, 0,1012,0, "/SID=1011" );

  DlgAddCtrl( dlg, DLG_Keycode, Delphi2HotKey, Dlg_PosOffset + 6, DLG_PosOffset, 20, 1, 2001, 0, "" );

  if(_delphi_30)
  {
    DlgAddCtrl( dlg, DLG_Static,   "Delphi &3:", _right_offset, Dlg_PosOffset + 1, 0, 1,-1,0, "" );
    DlgAddCtrl( dlg, DLG_CheckBox, "",_right_offset + 12, Dlg_PosOffset, 0, 1,6002,0, "" );
    DlgSetInt( dlg, 6002, Delphi3Enabled );

    DlgAddCtrl( dlg, DLG_Text,  Delphi3Path , Dlg_PosOffset + 5, DLG_PosOffset, 35, 1,6011,0, "" );
    DlgAddCtrl( dlg, DLG_DirButton,  "..." , DLG_PosOffset + 35, DLG_PosOffset, 4, 0,6012,0, "/SID=6011" );

    DlgAddCtrl( dlg, DLG_Keycode, Delphi3HotKey, Dlg_PosOffset + 6, DLG_PosOffset, 20, 1, 6001, 0, "" );
  }

  DlgAddCtrl( dlg, DLG_Static,   "C&++Builder:", _right_offset, Dlg_PosOffset + 1, 0, 1,-1,0, "" );
  DlgAddCtrl( dlg, DLG_CheckBox, "", _right_offset + 12, Dlg_PosOffset, 0, 1,7002,0, "" );
  DlgSetInt( dlg, 7002, CBuilderEnabled );


  DlgAddCtrl( dlg, DLG_Text,  CbuilderPath , Dlg_PosOffset + 5, DLG_PosOffset, 35, 1,7011,0, "" );
  DlgAddCtrl( dlg, DLG_DirButton,  "..." , DLG_PosOffset + 35, DLG_PosOffset, 4, 0,7012,0, "/SID=7011" );

  DlgAddCtrl( dlg, DLG_Keycode, CBuilderHotKey, Dlg_PosOffset + 6, DLG_PosOffset, 20, 1, 7001, 0, "" );


  DlgAddCtrl( dlg, DLG_PushButton, "Ok", 2, DLG_PosOffset + 2, DLG_StanBtnWidth,0,110,0, "/R=1" );
  DlgAddCtrl( dlg, DLG_PushButton, "Cancel", DLG_PosOffset + 11, DLG_PosOffset, DLG_StanBtnWidth,0,111,0, "/R=0" );
  DlgAddCtrl( dlg, DLG_PushButton, "&Help", 72, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=2" );

  result = DlgExecute( dlg, 110,"Borland IDE Integration Configuration", "Borland Configure","", 0 );
	if ( result )
	{
    DelphiEnabled = DlgGetInt(dlg, 5001 );
		DelphiPath = DlgGetStr( dlg, 1000 );
		DelphiHotKey = DlgGetStr( dlg, 2000 );
    DelphiAutosave = DlgGetInt( dlg, 2500 ) - 1;

    BorlandSafetySave = DlgGetInt( dlg, 2501 );
    BorlandTrackProjects = DlgGetInt( dlg, 5004 );

    Delphi2Enabled = DlgGetInt(dlg, 5002 );
    Delphi2Path = DlgGetStr( dlg, 1011 );
    Delphi2HotKey = DlgGetStr( dlg, 2001 );

    if(_delphi_30)
    {
      Delphi3Enabled = DlgGetInt(dlg, 6002 );
      Delphi3Path = DlgGetStr( dlg, 6011 );
      Delphi3HotKey = DlgGetStr( dlg, 6001 );
    }

    CBuilderEnabled = DlgGetInt(dlg, 7002 );
    CBuilderPath = DlgGetStr( dlg, 7011 );
    CBuilderHotKey = DlgGetStr( dlg, 7001 );


    Borland_SetConfig();
    Borland_CheckActive();
	}
	DlgKill(dlg);
  return(result);
} // Borland_IntConfig


/*******************************************************************************
  Borland_Wizard - 10/10/95 12:27PM

 by Todd M. Johnson, copyright 1995 by American Cybernetics, Inc.

********************************************************************************/
#define _frame_x 14
#define _frame_y 2
#define _frame_h 8
#define _frame_w 61
#define _text_x 15
#define _text_y 2
#define _text_w _frame_w - 2
#define _button_y ( _frame_y + _frame_h + 1 )
#define _button_x ( (_frame_x + _frame_w) -  35 )
#define _title "Multi-Edit/Borland IDE Integration Wizard"

void Borland_Wizard(  ) trans
{
	int dlg,result;
	str tstr;
	int on_step1;
	int done = 0;
	if(delphipath == "")
		DelphiAutoSave = 1;

  if(delphi2path == "")
  {
    BorlandSafetySave = 1;
    BorlandTrackProjects = 0;
    GetProfileString( _mew_ini, "Delphi2Path", "", tstr, 255 );
    Delphi2Path = AddTrailingSlash(tstr);
  }

  if(delphi3path == "")
  {
    BorlandSafetySave = 1;
    GetProfileString( _mew_ini, "Delphi3Path", "", tstr, 255 );
    Delphi3Path = AddTrailingSlash(tstr);
  }

  if(CBuilderpath == "")
  {
    BorlandSafetySave = 1;
    GetProfileString( _mew_ini, "CBuilderPath", "", tstr, 255 );
    CBuilderPath = AddTrailingSlash(tstr);
  }

  Borland_CheckActive();

step1:
	on_step1 = DLGF_Disable;
	call create_base;
  DlgAddCtrl( dlg, DLG_Static, "You will now be taken through the steps necessary to integrate Multi-Edit with the Delphi and C++Builder IDEs." +
                          "\r\n\nIn order for this process to succeed, you MUST already have Delphi and/or C++Builder installed on your system.",
                           _text_x, _text_y, _text_w, 6,-1,0, "" );

  DlgAddCtrl( dlg, DLG_Static, "IMPORTANT: Be sure to completely read the file BORLAND.TXT!"+
                          "  It contains important information on the use and limitations of this integration package.",
                         _text_x, _text_y + 4, _text_w, 2, -1, 0, "" );

  result = DlgExecute( dlg, 111,_title, "Borland Configure","", 0 );
	DlgKill(dlg);
	switch ( result )
	{
	case 0 :
		goto exit;
	}
	on_step1 = 0;

step2:
	GetPrivateProfileString( "Library", "ComponentLibrary", "", tstr, 255 , "DELPHI.INI" );
	if ( tstr != "" )
	{
		DelphiPath = Get_Path( tstr );
	}

	DlgCreate(dlg);

	call create_base;

  DlgAddCtrl( dlg, DLG_Static, "From the following dialog you should verify that the paths to the BIN directoy of each Borland product is correct, " +
                          "and then choose which integrations are to be enabled, as well as the hot key to be used for each one."
                          ,
                           _text_x, _text_y, _text_w, 3,-1,0, "" );

  DlgAddCtrl( dlg, DLG_Static, "NOTES: The hotkey must be different for each Borland product.  " +
                           "It is recommended that the Safety Autosave feature be left on.  This feature " +
                           "will cause modified files to be saved by the Borland IDE each time the IDE is activated.",
                           _text_x, Dlg_PosOffset + 4, _text_w, 3,-1,0, "" );

  result = DlgExecute( dlg, 1000,_title, "Borland Configure","", 0 );
	DlgKill(dlg);
	switch ( result )
	{
	case 0 :
		goto exit;

	case 10 :
		goto step1;
	}

step3:
  if(!Borland_IntConfig())
    goto step2;


step4:
	done = 1;
	call create_base;
  if( Borland_SetConfig() )
	{
		DlgAddCtrl( dlg, DLG_Static,"",
													 	_text_x, _text_y,  _text_w,8,2222,0, "" );
    DlgSetStr(dlg, 2222,  "Multi-Edit/Borland IDE integration is complete.  The following should be noted: \r\n" +
														"\r\nThe \"Network File-Locking\" feature is incompatible with the Delphi integration and has been " +
                            "turned off. Both Multi-Edit and the IDE must always have read/write access to the files\r\n" +
														"\r\nThe \"Save files when switching tasks\" and \"Reload changed files when switching back\" " +
                            "features in Multi-Edit must be enabled for Delphi 1.0 integration to work.  These features have " +
                            "now been enabled.  NOTE: Delphi 2.0(and above) and C++Builder integration does not require these features to be enabled.");

    result = DlgExecute( dlg, 112,_title, "Borland Configure","", 0 );
		DlgKill(dlg);
		ActivateFlags |= _SaveOnDeactivate | _ReloadOnActivate | _ChangedOnTime | _ChangedOnAttr;
		File_Locking = false;
		Set_Global_Int('SETUP_CHANGED',Global_Int('SETUP_CHANGED') | $01);

	}
	else
	{
    DlgAddCtrl( dlg, DLG_Static, "Multi-Edit/Borland IDE integration failed.",
													 	_text_x, _text_y,  _text_w, 2,-1,0, "" );

    result = DlgExecute( dlg, 112,"! Integration Failed !", "Borland Configure","", 0 );
		DlgKill(dlg);
	}

exit:
	return();

create_base:
	DlgCreate(dlg);
	DlgAddCtrl( dlg, DLG_BitmapStatic, "MEWDELPHI", 2, 3, 0,0,-1,0, "" );
	DlgAddCtrl( dlg, DLG_BlackFrame, "", _frame_x, _frame_y, _frame_w, _frame_h, -1, 0, "" );

	if(done)
	{
		DlgAddCtrl( dlg, DLG_PushButton, "&Finish", DLG_PosOffset + 16 + 12 + 12, _button_y, DLG_StanBtnWidth,0,112,0, "/R=0" );
	}
	else
	{
		DlgAddCtrl( dlg, DLG_PushButton, "< &Back", _button_x, _button_y, DLG_StanBtnWidth,0,110,on_step1, "/R=10" );
		DlgAddCtrl( dlg, DLG_PushButton, "&Next >", DLG_PosOffset + 11, DLG_PosOffset, DLG_StanBtnWidth,0,111,DLGF_DefButton, "/R=1" );
		DlgAddCtrl( dlg, DLG_PushButton, "Cancel", DLG_PosOffset + 14, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=0" );
	}
	ret;
} // Borland_Wizard



void Borland_UnInstall(  ) trans2 {
/******************************************************************************
																											 Multi-Edit Macro
																												11/1/95 10:26AM

  Function: Uninstalls the borland integration

                                   copyright 1995 by American Cybernetics, Inc.
********************************************************************( ldh )***/
	WritePrivateProfileString2("Multi-Edit", 0 , 0, "DELPHI.INI" );
	WritePrivateProfileString1("Experts", "ExptMEW", 0, "DELPHI.INI" );

	int count = GetPrivateProfileInt("Transfer", "Count", 0, "DELPHI.INI" );
	int jx;
	str tstr;

	for ( jx = 0; jx < count; jx++  )
	{
		GetPrivateProfileString( "Transfer", "Title" + str(jx), "", tstr, 254,"DELPHI.INI" );
		if(copy(tstr,1,10) == "Multi-Edit")
		{
			break;
		}
	}
	if(jx < count)
	{
		WritePrivateProfileString1("Transfer", "Title" + str(jx),0, "DELPHI.INI" );
		WritePrivateProfileString1("Transfer", "Path" + str(jx), 0, "DELPHI.INI" );
		WritePrivateProfileString1("Transfer", "WorkingDir" + str(jx), 0, "DELPHI.INI" );
		WritePrivateProfileString1("Transfer", "Params" + str(jx), 0, "DELPHI.INI" );
	}

  WriteProfileString(_mew_ini, "BorlandTrackProjects", "" );
  WriteProfileString(_mew_ini, "BorlandMewExecute", "" );
  WriteProfileString(_mew_ini, "BorlandSafetySave", "");

  WriteProfileString(_mew_ini, "Delphi2Enabled", "" );
  WriteProfileString(_mew_ini, "Delphi2Path", "" );
  WriteProfileString(_mew_ini, "Delphi2HotKey" , "");
  WriteProfileString(_mew_ini, "Delphi2HotKeyStr", "" );

  WriteProfileString(_mew_ini, "Delphi3Enabled", "" );
  WriteProfileString(_mew_ini, "Delphi3Path", "" );
  WriteProfileString(_mew_ini, "Delphi3HotKey" , "");
  WriteProfileString(_mew_ini, "Delphi3HotKeyStr", "" );


  int rhandle;
  int regerror;

  int tb=4,tt,count;
  int jx;
  int jy;

  // Remove the expert DLL from the registry

  Borland_KillRegistry("Delphi\\2.0", "MewEx32" );
  Borland_KillRegistry("Delphi\\3.0", "MewEx32" );
  Borland_KillRegistry("C++Builder\\1.0", "MewEx32" );


  MessageBox(frame_handle,"Borland integration has been removed.", "Please Note", mb_ok);
}  // Borland_UnInstall

/*******************************************************************************
  BorInstall - 10/10/95 3:22PM

 by Todd M. Johnson, copyright 1995 by American Cybernetics, Inc.

********************************************************************************/
void BorInstall(  ) trans2
{
  rm("Update^Install /A=2/F=" + me_path + "BORLAND\\INSTALL.LST");

	Return_Str = me_path + "BORLAND\\BORLAND.TXT";
	Rm( "LdFiles /LC=0/CW=2/NRL=1" );
} // BorInstall




void Borland_SetRegistry( str keyroot, str expertname, str dllname, str hotkey )
/********************************************************************
  by Todd M. Johnson  11/25/96 3:56PM

  Function: Set the registry for Delphi or Ebony
  Entry   : The registry key name below Software\Borland\

********** (c)1996 by American Cybernetics, Inc. *******************/
{

    int roothandle;
    int rhandle;
    int regerror;

    int tb=4,tt,count;
    int jx, disposition;
    int jy;
    struct _reg_temp rt;

    if( (regerror = RegOpenKeyEx( HKEY_CURRENT_USER,
      "Software\\Borland\\" + keyroot, 0,
      KEY_QUERY_VALUE | KEY_SET_VALUE | KEY_CREATE_SUB_KEY , roothandle
      )) == 0)
    {

      // Set the expert DLL
      if( (regerror = RegCreateKeyEx( roothandle,
        "Experts", 0,"",0,
        KEY_QUERY_VALUE | KEY_SET_VALUE | KEY_CREATE_SUB_KEY , 0, rhandle, disposition
        )) == 0)
      {

        rt.t1 = dllname;
        tt = REG_SZ;
        rt.i1 = length(rt.t1) + 1;
        RegSetValueEx( rhandle, expertname, 0,tt, &rt.t1, rt.i1 );

        RegCloseKey( rhandle );
      }

      // Set the tools menu
      if( (regerror = RegCreateKeyEx( roothandle,
        "Transfer", 0,"",0,
        KEY_QUERY_VALUE | KEY_SET_VALUE | KEY_CREATE_SUB_KEY , 0,rhandle, disposition
        )) == 0)
      {

        rt.i1 = 260;
        RegQueryValueEx( rhandle, "Count",0, &tt, &rt.t1, &rt.i1 );


        val(count,rt.t1);

        for ( jx = 0; jx < count; jx++  )
        {
          rt.i1 = 260;
          RegQueryValueEx(rhandle,"Title" + str(jx), 0, &tt, &rt.t1, &rt.i1 );
          if( jy = xpos( "&",rt.t1, 1 ))
          {
            rt.t1 = str_del(rt.t1,jy,1 );
          }

          if(caps(copy(rt.t1,1,10)) == "MULTI-EDIT")
          {
            break;
          }
        }

        if(jx >= count)
          ++count;

        rt.t1 = str(count);
        tt = REG_SZ;
        rt.i1 = length(rt.t1) + 1;
        RegSetValueEx( rhandle, "Count", 0,tt, &rt.t1, rt.i1 );

        rt.t1 = "Multi-Edit\t" + HotKey;
        tt = REG_SZ;
        rt.i1 = length(rt.t1) + 1;
        RegSetValueEx( rhandle, "Title" + str(jx), 0,tt, &rt.t1, rt.i1 );

        rt.t1 = me_path + "MEW32.EXE";
        tt = REG_SZ;
        rt.i1 = length(rt.t1) + 1;
        RegSetValueEx( rhandle, "Path" + str(jx), 0,tt, &rt.t1, rt.i1 );

        rt.t1 = "";
        tt = REG_SZ;
        rt.i1 = length(rt.t1) + 1;
        RegSetValueEx( rhandle, "WorkingDir" + str(jx), 0,tt, &rt.t1, rt.i1 );

        rt.t1 = "";
        tt = REG_SZ;
        rt.i1 = length(rt.t1) + 1;
        RegSetValueEx( rhandle, "Parms" + str(jx), 0,tt, &rt.t1, rt.i1 );

        RegCloseKey( rhandle );
      }
      RegCloseKey( roothandle );
    }


}  // Borland_SetRegistry




void Borland_SetHotKey( str sectionname, int wcmdid, str keycodestr )
{
  int flags = _sf_ErrorNoRec | _dbf_NoSwitchWin | _dbf_NoDelWin;
  str kstr;
  int k1,k2;
  str tstr[2048],tstr2[2048];
  int tr;

  if(wcmdid)
  {
    tstr2 = "WCMD=" + str(wcmdid );
    tr =DbGetCmd( WCmdMapName, sectionname, tstr2, flags );
    if(!tr)
    {
      var_parse_str( "KEY=", tstr2, kstr );
      if(kstr != keycodestr)
      {
        tstr = tstr2;
        var_remove_str( "KEY=", tstr );
        tstr += "KEY=" + keycodestr;
        flags = _dbf_NoSwitchWin | _dbf_NoDelWin | _dbf_Update | _dbf_ReplaceRec;
        tr = DbPutCmd( WCmdMapName, sectionname, tstr2, flags, tstr, "");
        flags = 0;
      }
    }
  }

}


void Borland_KillRegistry(str keyroot, str expertname )
{
  int regerror, rhandle;
  if( (regerror = RegOpenKeyEx( HKEY_CURRENT_USER,
    "Software\\Borland\\" + keyroot + "\\Experts", 0,
    KEY_QUERY_VALUE | KEY_SET_VALUE | KEY_CREATE_SUB_KEY , rhandle
    )) == 0)
  {

    RegDeleteValue( rhandle, expertname );

    RegCloseKey( rhandle );
  }

}



int Borland_GetHwnd( str title )
{
  int hw = 0;

  hw = LocateTopWindowTitle32( "TAppBuilder", title );
  return(hw);
}

void Borland_Parse( int n, str &prefix, &title )
{
  switch ( n )
  {
    case 1 :
             prefix = _Delphi1Prefix;
             title = _Delphi1Title;
             break;

    case 2 : prefix = _Delphi2Prefix;
             title  = _Delphi2Title;
             break;

    case 3 : prefix = _Delphi3Prefix;
             title  = _Delphi3Title;
             break;

    case 4 : prefix = _CBuilderPrefix;
             title  = _CBuilderTitle;
             break;

  }
}

void Borland_Activate( str prefix = parse_str("/P=", mparm_str),
                       str title = parse_str("/T=", mparm_str) )
/********************************************************************
                                                    Multi-Edit Macro
                                                      4/24/96 4:56PM
********************************************************************/
{
  int jx;
  int tw = Borland_GetHwnd( title );

  int n = parse_int("/N=", mparm_str);
  Borland_Parse( n, prefix, title );

  if( tw )
  {
    int tt = LocateThreadWindow32( GetWindowThread32(tw,0), "TApplication" );

    if(tt)
      SetForeGroundWindow32( tt );
  }
  else
  {
    Wcmd_Execute(0, Global_Int(prefix + "LaunchWcmd"),0);
  }
}  // Delphi2Activate


void Borland_Command( str delphi1command = parse_str("/D1=", mparm_str),
                     str delphi2command = parse_str("/D2=", mparm_str ),
                     str delphi3command = parse_str("/D3=", mparm_str),
                     str bcppbuildercommand = parse_str("/BC1=", mparm_str))
{

  if(delphi2command == "")
    delphi2command = delphi1command;
  if(delphi3command == "")
    delphi3command = delphi2command;
  if(bcppbuildercommand == "")
    bcppbuildercommand = delphi2command;

  int tw;
  if( tw = Borland_GetHwnd( _Delphi3Title ) )
  {
    ActivateWinMenu32( tw, delphi3command, 3);
  }
  else
  if( tw = Borland_GetHwnd( _CBuilderTitle ) )
  {
    ActivateWinMenu32( tw, bcppbuildercommand, 3);
  }
  else
  if( tw = Borland_GetHwnd( _Delphi2Title ) )
  {
    ActivateWinMenu32( tw, delphi2command, 3);
  }
  else
  if( tw = Borland_GetHwnd( _Delphi1Title ) )
  {
    make_message( delphi1command );
    ActivateWinMenu32( tw, delphi1command, 3);
  }
//  {
//    rm("AppMenu /A=DELPHI/C=TAppBuilder/M=" + delphi1command );
//  }
}

int Borland_IsAvail()
{
  int result = (Borland_GetHwnd( _Delphi3Title ) != 0) * 3;

  if(!result)
    result =  (Borland_GetHwnd( _CBuilderTitle ) != 0) * 4;

  if(!result)
    result =  (Borland_GetHwnd( _Delphi2Title ) != 0) * 2;

  if(!result)
    result =  (Borland_GetHwnd( _IvoryTitle ) != 0) * 3;

  if(!result)
  {
    result = (Borland_GetHwnd( _Delphi1Title ) != 0);
  }
  if(parse_int("/I=", mparm_str))
  {
    return(result == 0);
  }
  return(result);
}


int Borland_IsActive( )
{

  int n = parse_int("/N=", mparm_str);
  int res = ( Borland_IsAvail() == n );

  return( res );
}




int Borland_Disabled( )
{
  int result = 1;
  str prefix, title;
  int n = parse_int("/N=", mparm_str);
  Borland_Parse(n, prefix,title );

  if( Global_Int( prefix + "Enabled") )
  {
    int t = Borland_IsAvail();
    if( (t == n) || (t==0) )
    {
      result = 0;
    }
  }
  return(result);
}
