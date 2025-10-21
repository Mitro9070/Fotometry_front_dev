macro_file cmdupd;

#include mew.sh
#include win32.sh
#include messages.sh
#include mewlib32.sh
#include mewlogo.sh
#include metools.sh
#include dialog.sh
#include StdDlgs.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

void cmdupd( str s = mparm_str)
{
  set_global_str("!UPD_MAP_NAME", s );
  RM("Update /F=" + _UtilsDir + "MEW80CMD.UPD");
}

void UpdateMaps()
{
  int tw=window_id;
  int dlg,result;
  int FirstTime = true;
  int Jx;

  str tstr;

  refresh = false;



  tstr = CreateUserPath( "MEWHDRS.DB", false );
  if( switch_file(tstr))
  {
    if(file_changed)
      save_file;
    Delete_Window;

  }
  if(file_exists(tstr))
  {
    Del_File( Get_Path(tstr) + "MEWHDRS.OLD");
    error_level = 0;
    Rename_File( tstr, Get_Path(tstr) + "MEWHDRS.OLD");
    error_level = 0;
  }

_Again:
  DlgCreate(dlg);

  DlgAddCtrl( dlg, DLG_Icon, "IC_QUESTION", 1, 3, 0,0,100,0, "" );
  DlgAddCtrl( dlg, DLG_BlackRect, "", 10,  2, 68, 5, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Static, "", 11,  2, 66, 5, 2000, 0, "");
  DlgSetStr( dlg, 2000, "It appears that this version of Multi-Edit has just" +
      " been updated and that your configuration files may need to be updated" +
      " to this release.\r\n\r\n" +
      "Selecting \"Keymap only\" will add the commands, menus, and toolbars" +
      " new to this release but will not add any of the other configuration" +
      " changes.  Selecting \"No\" will add no new items." +
      "\r\n\r\nDo you want to update your configuration files?");

  DlgAddCtrl( dlg, DLG_PushButton, "&Yes(full)", 10, DLG_PosOffset + 6, DLG_StanBtnWidth,0,110,0, "/R=1" );
  DlgAddCtrl( dlg, DLG_PushButton, "&Keymap only", DLG_PosOffset | DLG_StanBtnWidth + 1, DLG_PosOffset, DLG_StanBtnWidth + 6,0,111,0, "/R=4" );
  DlgAddCtrl( dlg, DLG_PushButton, "&No", DLG_PosOffset | Dlg_StanBtnWidth + 7, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=0" );
  DlgAddCtrl( dlg, DLG_PushButton, "No, &and don't ask me again", DLG_PosOffset | Dlg_StanBtnWidth + 1, DLG_PosOffset, 0,0,113,0, "/R=10" );
  //DlgAddCtrl( dlg, DLG_PushButton, "&Help", 35, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=2" );

  Result = DlgExecute( Dlg, 110,"Configuration Update", "Helpstring","", 0 );
  DlgKill( Dlg );

  if ( FirstTime ) {
    FirstTime = false;
    switch ( Result ) {

      case 4 :
        Jx = VerifyDlg( "Only new commands, menus and toolbars will be added.\\n" +
             "All other configuration items will be lost.\\n\\nContinue?",
             "", "", 0, 0 );
        if ( Jx == id_std_No ) {
          goto _Again;
        }
        break;

      case 0 :
      case 10 :
        Jx = VerifyDlg( "All new configuration items, commands, menus and\\n" +
             "toolbars will be lost.\\n\\nContinue?",
             "", "", 0, 0 );
        if ( Jx == id_std_No ) {
          goto _Again;
        }
        break;
    }
  }
  if(result == 10)
  {
    g_Config_Version = _ConfigVer;
    Set_Global_Int('SETUP_CHANGED',Global_Int('SETUP_CHANGED') | $01);
    rm('mewsetup^check_setup');
    return();
  }

  if(result == 0)
  {
    return();
  }

	Set_Global_Str("!LOGO_EXTRA_TEXT", "\r\nUpdating configuration...");

  if(global_int("~mewlogo_window"))
	{
		mewlogo(3);
		ProcessMsgQueue( 40 );
	}

  if(LocateDbPage( _ConfigFile, "CMDMAPLIST.DB", true ))
  {
    int count = 0;
    int jx = 0;


    down;
    goto_col(1);

    while(!at_eof && (cur_char != "\f"))
    {
      tstr = caps(parse_str("FN=", get_line));
      if(Get_Extension(tstr) == "")
      {
        tstr+=".DB";
      }

      jx = 0;
      while(jx < count)
      {
        ++jx;
        if( Global_Str("!UpdateMap#" + str(jx)) == tstr )
        {
          goto skip_inc;
        }
      }

      ++count;
      Set_Global_Str("!UpdateMap#" + str(count),tstr);

    skip_inc:
      down;
    }

    jx = 0;

    while(jx < count)
    {
      ++jx;

      if(file_exists( CreateUserPath(Global_Str("!UpdateMap#" + str(jx)), false) ))
      {
        CmdUpd( Truncate_Extension(Global_Str("!UpdateMap#" + str(jx))));
      }
      Set_Global_Str("!UpdateMap#" + str(jx),"");
    }
  }

  if(result != 4)
  {
    rm("Update /F=" + _UtilsDir + "MEW80.UPD" );
  }

	Set_Global_Str("!LOGO_EXTRA_TEXT", "\r\nConfiguration updated.");
  if(global_int("~mewlogo_window"))
	{
		mewlogo(3);
		ProcessMsgQueue( 40 );
	}
	Set_Global_Str("!LOGO_EXTRA_TEXT", "");
  switch_win_id(tw);

  g_Config_Version = _ConfigVer;

  Set_Global_Int('SETUP_CHANGED',Global_Int('SETUP_CHANGED') | $01);
  rm('mewsetup^check_setup');

}
