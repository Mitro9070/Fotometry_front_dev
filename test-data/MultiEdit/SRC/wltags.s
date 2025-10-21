macro_file wltags;

#include win32.sh
#include messages.sh
#include mew.sh
#include dialog.sh
#include metools.sh
#include weblair.sh
#include wlparse.sh
#include db.sh
#include MewHelp.sh



void wl_LoadTagList() trans2
/********************************************************************
  by Todd M. Johnson  8/29/96 2:32PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

********** (c)1996 by American Cybernetics, Inc. *******************/
{
	int jx;
  str tstr,tstr2[max_line_length];
  int tr = refresh;
  int tw = window_id;

  refresh = false;
  working;

	TStr =  First_Global( jx );
	while ( Tstr != '' )
	{
    if (copy(tstr,1,4) == "@WL:") {
			if(  jx == 1  ) {
				set_global_int(tstr,0);
			} else {
				set_global_str(tstr,'');
			}
      TStr = First_Global(jx);
		}
    else
		{
			TStr = Next_Global(jx);
		}
	}

  working;
  g_wl_TagListSet = TRUE;
  if ( LocateDbPage( _WLHTML, "HTML_Attributes.CFG", false  ))
  {
    down;
    goto_col(1);

    while((cur_char != "\f") && !at_eof)
    {
      tstr2=get_line;
      var_parse_str("TAG=", tstr2,tstr);
      if(tstr != "")
      {
        Set_Global_Str( "@WL:" + tstr, tstr2 );
      }
      down;
    }
  }

  switch_win_id(tw);
  refresh = tr;
}  //  wl_LoadTagList


  /* -----------------9/17/96 3:56PM-------------------
    Internal function to create the syntax highlighting
    line
   --------------------------------------------------*/
void wl_TagCreateSyntax() trans
{
  str ts1[2048];
  str ts2[2048];

	int jx;
	str tstr;
  int tr = refresh;
  int tw = window_id;

  refresh = false;

  if ( LocateDbPage( _WLHTML, "HTML_Attributes.CFG", false  ))
  {
    down;
    goto_col(1);
    while((cur_char != "\f") && !at_eof)
    {
      tstr = parse_str("TAG=", get_line);
      if(tstr != "")
      {
        if(parse_int("MT=", get_line) & 3)
          ts1+=tstr+" ";
        else
          ts2+=tstr+" ";
      }
      down;
    }
  }

  switch_win_id(tw);
  put_line(ts1);
  down;
  put_line(ts2);
  refresh = tr;
  redraw;

}

/* This is where I am building the tag list
A ADDRESS APPLET B BIG BLINK BLOCKQUOTE BODY CAPTION CENTER CITE CODE COL COLGROUP COMMENT DIV DL DFN DIR EM FONT FORM FRAMESET NOFRAMES H1 H2 H3 H4 H5 H6 HEAD HTML I IFRAME KBD LISTING MAP MARQUEE MENU OBJECT OL P PLAINTEXT PRE S SAMP SCRIPT NOSCRIPT SELECT SMALL STRIKE STRONG STYLE SPAN SUB SUP TABLE TD TH TR TEXTAREA TITLE TT U UL VAR XMP
AREA PARAM BASE BASEFONT BGSOUND SOUND BR DD DT EMBED FRAME HR INPUT IMG ISINDEX LI LINK META NEXTID NOBR OPTION WBR
*/



void wl_EditHtmlDataList() trans2
{
	int trf = refresh;

	refresh = false;

	int this_window = window_id;

		// edit the list of defined toolboxes or directly edit a toolbox
    db (_WLHTML,"HTML_Attributes.CFG",
        _Headers, "WLHTMLLIST.HDR",
        "HTML Tag Database", "","!WL_HTMLEDITSTR",
			  0,
        '/BMP=BT_HTML_172/PRE=_HTML'+
			  '/NOALPHA=1'+
			  '/NDF=1/NDH=1'+
        '/CANMAC=0/DELMAC=0/MOVE=1/EMAC=wl_EditHtmlTagData'
	// if called to directly edit a toolbox/toolset
    //   '/BMP=BT_GN_111/FFLD=BOXID'+
   //    "/H=" + TOOLBAR_HELPLINK +
   //    '/MACRO=REC_PROCESS'
			 );

  wl_LoadTagList();

	refresh = trf;
	switch_win_id(this_window);
  set_global_str(global_str("!WL_HTMLEDITSTR"), "");
}

void wl_TagDbHelp(int dlghandle = parse_int("/DLGHANDLE=",mparm_str),
                  int datahandle = parse_int("/DATAHANDLE=", mparm_str)) trans2
{
  str tstr;
  GetDlgItemText( dlghandle, 3001, tstr, 255 );
  wl_TagHelp(tstr);
}


void wl_EditHtmlTagData( ) trans2
{
	str page_title;
  str tstr[max_line_length] = global_str(parse_str("/GLO=",mparm_str)),
      nwfn;
	int tr = refresh;
  int tw = window_id, nw;
  int flags = 0;
  int dlg;
  //make_message(tstr);
  int match = 1;
  int indstyle = 1;

	refresh = false;

  DlgCreate(dlg);

  flags = parse_int("MT=", tstr );

  if( flags & _wl_FM_Tag_MatchReq )
    match = 2;

  if( flags & _wl_FM_Tag_MatchOpt )
    match = 3;


  if( flags & _wl_FM_Tag_Indent )
    indstyle = 2;

  if( flags & _wl_FM_Tag_IndentIgn )
    indstyle = 3;

  DlgAddCtrl( dlg, DLG_BlackFrame, "",1,DLG_Units | DLG_Units_Hline,70,DLG_Units |
    ((DLG_Units_Per_Line * 13) + DLG_Units_Qline ), -1,0, "");

  DlgAddCtrl( dlg, DLG_Static, "&Name:",2,DLG_Units | DLG_Units_Hline + 1,0,0, -1,0, "");
  DlgAddCtrl( dlg, DLG_Text, parse_str("TAG=", tstr),DLG_PosOffset + 12,DLG_PosOffset,35,0, 3001,0, "/ML=32");

  DlgAddCtrl( dlg, DLG_Static, "Description:",2,Dlg_PosOffset + 1,0,0, -1,0, "");
  DlgAddCtrl( dlg, DLG_Text, parse_str("DESC=", tstr),DLG_PosOffset + 12,DLG_PosOffset,55,0, 3051,0, "/ML=128");

  DlgAddCtrl( dlg, DLG_Static, "Child of:",2,Dlg_PosOffset + 1,0,0, -1,0, "");
  DlgAddCtrl( dlg, DLG_Text, parse_str("CH=", tstr),DLG_PosOffset + 12,DLG_PosOffset,55,0, 3052,0, "/ML=128");

  DlgAddCtrl( dlg, Dlg_Static, "Indenting:", 2,Dlg_PosOffset | Dlg_Units | 16, 0, 0, -1, 0, "");

  DlgAddCtrl( dlg, DLG_Choice, "Same()One level()Leave existing()", Dlg_PosOffset | 12,DLG_PosOffset,22,0, 3004,0, "");
  DlgSetInt( dlg, 3004, indstyle );

  int xx,yy;
  DlgGetXY( dlg, 3004, xx,yy );



  DlgAddCtrl( dlg, Dlg_Static, "Closing tag:", 2,Dlg_PosOffset | Dlg_Units | 16, 0,0, -1, 0, "");

  DlgAddCtrl( dlg, DLG_Choice, "None()Required()Optional()", Dlg_PosOffset | 12,DLG_PosOffset,22,0, 3002,0, "");
  DlgSetInt( dlg, 3002, match );

  DlgAddCtrl( dlg, DLG_CheckBox, "Reset level",2,Dlg_PosOffset | 1,0,0, 3003 ,0, "");
  DlgSetInt( dlg, 3003, (Flags & _wl_FM_Tag_NewLevel) != 0);




  int fpos = 44;

  DlgAddCtrl( dlg, DLG_GroupBox, 'Formatting', fpos,  Dlg_Units | yy, 26, Dlg_Units | 76, -1, 0, "");

  DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_HTML_OTAG", Dlg_PosOffset | Dlg_Units | 5,  Dlg_PosOffset | DLG_Units | 8, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_HTML_CTAG", Dlg_PosOffset | Dlg_Units | 17,  Dlg_PosOffset, 0, 0, -1, 0, "");

  ++fpos;

  DlgAddCtrl( dlg, DLG_CheckBox, "",fpos,Dlg_PosOffset | Dlg_Units | 8,0,0, 3005 ,0, "");
  DlgAddCtrl( dlg, Dlg_CheckBox,"Start new line", dlg_posoffset | 5, Dlg_PosOffset,0,0, 3045,0, "");
  DlgSetInt( dlg, 3005, (Flags & _wl_FM_Tag_Bol) != 0);


  DlgAddCtrl( dlg, DLG_CheckBox, "",fpos,Dlg_PosOffset | 1,0,0, 3006 ,0, "");
  DlgAddCtrl( dlg, Dlg_CheckBox,"End of line", dlg_posoffset | 5, Dlg_PosOffset,0,0, 3046,0, "");
  DlgSetInt( dlg, 3006, (Flags & _wl_FM_Tag_EOL) != 0);



  DlgAddCtrl( dlg, DLG_CheckBox, "",fpos,Dlg_PosOffset | 1,0,0, 3007 ,0, "");
  DlgAddCtrl( dlg, Dlg_CheckBox,"Blank line before", dlg_posoffset | 5, Dlg_PosOffset,0,0, 3047,0, "");
  DlgSetInt( dlg, 3007, (Flags & _wl_FM_Tag_BL_Bol) != 0);


  DlgAddCtrl( dlg, DLG_CheckBox, "",fpos,Dlg_PosOffset | 1,0,0, 3008 ,0, "");
  DlgAddCtrl( dlg, Dlg_CheckBox,"Blank line after", dlg_posoffset | 5, Dlg_PosOffset,0,0, 3048,0, "");
  DlgSetInt( dlg, 3008, (Flags & _wl_FM_Tag_BL_Eol) != 0);

  DlgAddCtrl( dlg, DLG_CheckBox, "",fpos,Dlg_PosOffset | 1,0,0, 3009 ,0, "");
  DlgAddCtrl( dlg, Dlg_CheckBox,"End paragraph", dlg_posoffset | 5, Dlg_PosOffset,0,0, 3048,0, "");

  DlgSetInt( dlg, 3009, (Flags & _wl_FM_Tag_EndPar) != 0);

  DlgSetInt( dlg, 3045, (Flags & _wl_FM_xTag_Bol) != 0);
  DlgSetInt( dlg, 3046, (Flags & _wl_FM_xTag_EOL) != 0);
  DlgSetInt( dlg, 3047, (Flags & _wl_FM_xTag_BL_Bol) != 0);
  DlgSetInt( dlg, 3048, (Flags & _wl_FM_xTag_BL_Eol) != 0);
  DlgSetInt( dlg, 3049, (Flags & _wl_FM_xTag_EndPar) != 0);





  DlgAddCtrl( dlg, Dlg_GroupBox, "Versions", 2,Dlg_PosOffset | Dlg_Units | 16, 68, DLG_Units | 27, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Static, "HTML:",3,Dlg_PosOffset | 1,0,0, -1,0, "");
  DlgAddCtrl( dlg, DLG_Text, parse_str("HTMLV=", tstr),DLG_PosOffset + 8,DLG_PosOffset,5,0, 3010,0, "/ML=32");

  DlgAddCtrl( dlg, DLG_Static, "Netscape:",Dlg_PosOffset | 7,Dlg_PosOffset,0,0, -1,0, "");
  DlgAddCtrl( dlg, DLG_Text, parse_str("NSV=", tstr),DLG_PosOffset + 11,DLG_PosOffset,5,0, 3011,0, "/ML=32");

  DlgAddCtrl( dlg, DLG_Static, "IExplorer:",Dlg_PosOffset | 7,Dlg_PosOffset,0,0, -1,0, "");
  DlgAddCtrl( dlg, DLG_Text, parse_str("IEV=", tstr),DLG_PosOffset + 10,DLG_PosOffset,5,0, 3012,0, "/ML=32");

  DlgAddCtrl( dlg, DLG_Static, "Mosaic:",Dlg_PosOffset | 7,Dlg_PosOffset,0,0, -1,0, "");
  DlgAddCtrl( dlg, DLG_Text, parse_str("MOV=", tstr),DLG_PosOffset + 9,DLG_PosOffset,5,0, 3013,0, "/ML=32");


  //DlgAddctrl(dlg, Dlg_PushButton, "Tag help", 2, 13, Dlg_StanBtnWidth, 0, 4000, 0, "/R=12/M=wl_TagDbHelp"  );

  //DlgAddCtrl(dlg, Dlg_Static, "A&ttributes:", 1, 5, 0,DLG_Units | 7, -1, 0, "");


  create_window;
  file_name = GetLongName(GetUserPath() + "_WLHTML.DB");
  window_attr = 0x81;

  int acount = parse_int("ATTR=", tstr );
  int jx;
  for(jx = 1; jx <= acount; jx++)
  {
    put_line(Parse_Str("A" + str(jx) + "=", tstr ));
    down;
  }

  tof;
  while(find_text("/",0,0))
  {
    del_char;
    if(cur_char != "/")
      text("");
    right;
  }

  tof;
  file_changed = false;
  nw = window_id;
  nwfn = file_name;

  switch_win_id( tw );

  int res = db( nwfn, "", _Headers, "WLHTMLEDIT.HDR",
      "Edit HTML Tag Info", 'Edit Tag Attribute', "!WLEDITDATA",
      1,
      '/BMP=BT_HTML_173/NSF=1/NDF=1/NDH=1/PRE=TBB'+
      '/MOVE=1'+
      '/NOALPHA=1'+
     // '/EMAC=SELECTCMD' +
      '/BTNSIDE=2/ABT=&Ok/CBT=Cancel/ADF=4/ADH=' + str(dlg) +
      "/H=" + HlpGetFileName( g_wlHtmlHelp ) + "^<" +
      DlgGetStr( Dlg, 3001 ) + ">"
      );

  refresh = false;
  switch_win_id(nw);

  if(return_int)
  {
    acount = 0;
    tof;
    tstr = "";
    while(!at_eof)
    {
      ++acount;
      while(find_text("/", 1, 0))
      {
        text("/");
        right;
      }

      goto_col(1);
      while(find_text("", 1, 0))
      {
        del_char;
        text("/");
      }
      tstr += "A" + str(c_line) + "=" + get_line;
      down;
      goto_col(1);
    }

    flags = 0;

    match = DlgGetInt( dlg, 3002 );
    switch ( match)
    {
      case 2 :
        flags |= _wl_FM_Tag_MatchReq;
        break;

      case 3 :
        flags |= _wl_FM_Tag_MatchOpt;
        break;
    }

    indstyle = DlgGetInt( dlg, 3004 );
    switch ( indstyle )
    {
      case 2 :
        flags |= _wl_FM_Tag_Indent;
        break;

      case 3 :
        flags |= _wl_FM_Tag_IndentIgn;
        break;
    }

    if(DlgGetInt( dlg, 3003 ))
      flags |= _wl_FM_Tag_NewLevel;

    if(DlgGetInt( dlg, 3005 ))
      flags |= _wl_FM_Tag_Bol;

    if(DlgGetInt( dlg, 3006 ))
      flags |= _wl_FM_Tag_Eol;

    if(DlgGetInt( dlg, 3007 ))
      flags |= _wl_FM_Tag_BL_Bol;

    if(DlgGetInt( dlg, 3008 ))
      flags |= _wl_FM_Tag_BL_Eol;

    if(DlgGetInt( dlg, 3009 ))
      flags |= _wl_FM_Tag_EndPar;

    if(DlgGetInt( dlg, 3045 ))
      flags |= _wl_FM_xTag_Bol;

    if(DlgGetInt( dlg, 3046 ))
      flags |= _wl_FM_xTag_Eol;

    if(DlgGetInt( dlg, 3047 ))
      flags |= _wl_FM_xTag_BL_Bol;

    if(DlgGetInt( dlg, 3048 ))
      flags |= _wl_FM_xTag_BL_Eol;

    if(DlgGetInt( dlg, 3049 ))
      flags |= _wl_FM_xTag_EndPar;

    tstr =
        "TAG=" +
    DlgGetStr( dlg, 3001 ) +

        "MT=" + str(flags) +

        "DESC=" + DlgGetStr( dlg, 3051 ) +
        "CH=" + DlgGetStr( dlg, 3052 ) +

        "HTMLV=" +
    DlgGetStr( dlg, 3010 ) +
        "NSV=" +
    DlgGetStr( dlg, 3011 ) +
        "IEV=" +
    DlgGetStr( dlg, 3012 ) +
        "MOV=" +
    DlgGetStr( dlg, 3013 ) +
        "ATTR=" + str(acount) + tstr;

    set_global_str(parse_str("/GLO=",mparm_str), tstr);
  }

  DlgKill(dlg);

  Set_Global_Str("!WLEDITDATA","");
  delete_window;
  switch_win_id( tw );
  return_int = 1;
}
