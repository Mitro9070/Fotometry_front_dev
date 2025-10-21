Macro_file Colors;

#ifdef _Mew32_
	#include Win32.sh
	#include Messages.sh
	#include MewLib32.sh
#else
	#include windows.sh
	#include mewlib.sh
#endif

#include Colors.sh
#include Mew.sh
#include MeTools.sh
#include Mew_Dlgs.sh
#include Dialog.sh
#include Mewlist2.sh
#include CommDlg.sh
#include ColorDlg.sh
#include MewHelp.sh
#include stddlgs.sh

#define maxTemplateLen  32
#define maxColors       64
#define numBasicColors  48
#define numCustomColors 16
#define numColorsRow    8

#define _co_Basic       720
#define _co_Custom      721
#define _co_TName       751
#define _co_SaveTName   752
#define _co_DelTName    753
#define _co_Bold        760
#define _co_Italic      761
#define _co_NoDisplay   765
#define _co_UseFont     766
#define _co_UseColor    767
#define _co_ListStatic  755
#define _co_Syntax      780
#define _co_SyntaxLine  781
#define _co_ColorList   790
#define _co_DefineNew   791
#define _co_Help        792


#define co_id_Help     1038

// Color Control Messages
#define wm_co_SetFg     0x601
#define wm_co_SetBg     0x602
#define wm_co_AddCustom 0x603
#define wm_co_End       0x604

// Color Control Notification Messages
#define con_Notify      1

// Record Constant Strings for DB
#define NAME_REC      "NAME="
#define FG_REC        "/FC="
#define BG_REC        "/BC="
#define ATTR_REC      "/AT="
#define FONT_REC      "/FT="
#define TEXT_REC      "/TX="
#define IDX_REC       "INDEX="
#define FLAGS_REC     "FLAGS="
#define REALFG_REC    "RFG="
#define REALBG_REC    "RBG="
#define REALATTR_REC  "RAT="

#define co_HelpLink "Colors, Configuring"
#define ca_HelpLink "Custom Colors"

#define dbFile      _configFile
#define colorPage   "COLORS.DB"
#define customPage  "CUSTOMRGB.DB"

#define col_Off     0x0001
#define col_Use     0x0002
#define col_Fonts   0x0004


global {
	int ColorsChanged   "~ColorsChanged";
	int ColorBuf        "@ColorBuf";
	int ColorFGindex    "@ColorFGIndex";
	int ColorBGIndex    "@ColorBGIndex";
	int FBIndex         "~CustomIndex";

	str GColorInfo      "@GColorInfo";
	str ColorTemplate   "@ColorTemplate";
  str ColorNormal     "@ColorNormal";
}

struct TColorInfo {
  int RGBValues[ maxColors ];
}

struct TColorRec {
  Asciiz  Template[ 32];
  int     CustomColors[ numCustomColors ];
}

void ShowStruct( int Window, struct TColorInfo CInfo )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:19

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str TStr[ 1024 ];

  for ( int Jx = 0; Jx < maxColors; Jx += 4 ) {
    TStr += Hex_Str( CInfo.RGBValues[ Jx ] ) + "  ";
    TStr += hex_str( CInfo.RGBValues[ Jx + 1 ] ) + "  ";
    TStr += hex_str( CInfo.RGBValues[ Jx + 2 ] ) + "  ";
    TStr += hex_str( CInfo.RGBValues[ Jx + 3 ] ) + "\n";
	}
  MessageBox( Window, TStr, "ColorValues", mb_OK );

}  // ShowStruct

int ColorCustomHook(
    int     Dlg,
    int     Message,
    int     WParam,
    int     LParam,
    struct  TChooseColor ChRec
    ) no_break
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:19

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Result = 0;

  switch ( Message ) {

    case wm_InitDialog :
		{
      struct TRect R1;
      struct TRect R2;

      GetWindowRect( GetDlgItem( GetParent( Dlg ), _co_Custom ), &R1 );
      GetWindowRect( Dlg, &R2 );

      int X = R1.Left - ( R2.Right - R2.Left ) - GetSystemMetrics( sm_CxFrame );

      GetClientRect( GetParent( Dlg ), &R1 );
      ClientToScreen( GetParent( Dlg ), &R1 );

      int Y = R1.Top;

      MoveWindow( Dlg, X, Y, R2.Right - R2.Left, R2.Bottom - R2.Top, true );
			break;
		}

    case wm_Activate :
		{
      if ( WParam ) {
        HelpLink_String = ca_HelpLink;
			}
      else {
				HelpLink_String = "";
			}
			break;
		}

    case wm_Command :
		{
      struct WM_Command_Struct WMS;
      ParseWmCommand( &WMS, WParam, LParam );

			switch ( WMS.CtrlId ) {
        case CO_ID_HELP :
          MewHelp_Context( );
          Result = 1;
					break;

        case COLOR_ADD :
				{
          int Rgb;
          int Error;

          Rgb  = GetDlgItemInt( Dlg, color_Red, Error, false );
          Rgb |= GetDlgItemInt( Dlg, color_Green, Error, false ) << 8;
          Rgb |= GetDlgItemInt( Dlg, color_Blue, Error, false )  << 16;

          SendMessage( GetParent( Dlg ), wm_co_AddCustom, 0, Rgb );
          Result = 1;
				}
			}
		}
	}
  return ( Result );

}  // ColorCustomHook

void AddCustomColor(
    int Parent = Parse_Int( "/DLGHANDLE=", MParm_Str ),
    str GStr   = Parse_Str( "/GL=", MParm_Str )
    )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:24

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int TWin_Id;
  int Result;
  int TRefresh = Refresh;

  struct TChooseColor ChRec;
  struct TColorRec    CpRec;
  struct TColorInfo   CInfo;

  str TStr[ 1024 ] = Global_Str( GStr );

  Str_To_Struct( CInfo, TStr );
  Refresh = false;

  CpRec.Template  = "COLORCUSTOM";
  for ( int Jx = 0; Jx < numCustomColors; Jx++ ) {
    CpRec.CustomColors[ Jx ] = CInfo.RGBValues[ numBasicColors + Jx ];
	}

  ChRec.lStructsize     = sizeof (ChRec);
  ChRec.hWndOwner       = Parent;
  ChRec.HInstance       = App_Handle;
  ChRec.RGBResult       = CpRec.CustomColors[ 0 ];
  ChRec.Flags           = cc_EnableTemplate | cc_ShowHelp | cc_FullOpen | cc_RGBInit;
  ChRec.lpCustColors    = &CpRec.CustomColors;
  ChRec.lCustData       = 0;
  ChRec.lpfnHook        = 0;
  ChRec.lpTemplateName  = &CpRec.Template;

  Result = HookColorPromptWithMacro( &ChRec, "ColorCustomHook" );

  Refresh = TRefresh;
  return ( );

}  // AddCustomColor

int GetAttrLineFont( int Attr, str &ExStr )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:27

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Font,
      NFont,
      BFont,
      IFont,
      IBFont;

  Get_Window_Font_Handle( 0, NFont, BFont, IFont, IBFont );

  ExStr = "";
  Font = NFont;
  switch ( Attr & mewStyle ) {

  case mewBold :
    if ( !BFont) {
      ExStr = "/SB=1";
    }
    else {
      Font = BFont;
    }
    break;

  case mewItalic :
    Font = IFont;
    break;

  case mewStyle :
    Font = IBfont;
  }
  return ( Font );

}  // GetAttrLineFont

void SetListAttrs( int Dlg, int MeBuf )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:30

  Function: `description`

  Entry   : int Dlg
            int MeBuf     ME window num, if 0 then set default table

  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Index;
  int Fg;
  int Bg;
  int Attr;
	int bFlag = 0;

  str TStr;

  int LBuf = SendDlgItemMessage( Dlg, _co_ColorList, wm_ML2_GetListBuf, 0, 0 );
  int OBuf = Cur_Window;

  Switch_Window( LBuf );
  Tof;

  while ( !At_Eof ) {
    TStr  = Get_Line( );
    Index = Parse_Int( idx_Rec, TStr );
    if ( Index >= 0 ) {
      Fg    = Parse_Int( realFg_Rec, TStr );
      Bg    = Parse_Int( realBg_Rec, TStr );
      Attr  = Parse_Int( realAttr_Rec, TStr );
      Set_Mew_Attr( MeBuf, Index, Fg, Bg, Attr);
		}
    Down;
	}
  Tof;

  struct TRect R;

  GetClientRect( Frame_Handle, &R );
  RedrawWindow( Frame_Handle, &R, 0, rdw_Invalidate | rdw_UpdateNow |
      rdw_AllChildren );
  Switch_Window( OBuf );

}  // SetListAttrs

//
//
// mebuf = me window num, if 0 then set default table
// tname = name of color/attr template
int SetTemplateAttrs (int mebuf, str template)
{
	int oid = window_id;

	int result = 0;
	str dbstr [2048];
	str tstr, recstr;
	int jx;
	int fg, bg, attr;

	template = caps (template);
	if( LocateDbPage( DBFILE, COLORPAGE, FALSE) )
	{
		down;
		while( !at_eof && (cur_char != '|12'))
		{
			dbstr = get_line;
			if (caps(parse_str (NAME_REC, dbstr)) == template)
			{
				call SetColorline;
				result = 1;
			}
			down;
		}
	}
	switch_win_id (oid);
	RedrawWindow (frame_handle, 0, 0, RDW_INVALIDATE);
	return (result);


SetColorLine:
	// Parse out each Color Record
	jx      = Text_Attr;
	recstr  = "NT=";
	call docolor;
	jx      = Highlight_Attr;
	recstr  = "HT=";
	call docolor;
	jx      = Search_Attr;
	recstr  = "ST=";
	call docolor;
	jx      = Page_Attr;
	recstr  = "PT=";
	call docolor;
	jx      = Changed_Attr;
	recstr  = "CT=";
	call docolor;
	jx      = EOF_Attr;
	recstr  = "ET=";
	call docolor;
	jx      = LineNormal_Attr;
	recstr  = "LT=";
	call docolor;
	jx      = LineBlock_Attr;
	recstr  = "LBT=";
	call docolor;
	jx      = LineChanged_Attr;
	recstr  = "LCT=";
	call docolor;
	jx      = Margin_Attr;
	recstr  = "MT=";
	call docolor;

	jx      = Reserved_Attr;
	recstr  = "REST=";
	call docolor;
	jx      = Reserved2_Attr;
	recstr  = "REST2=";
	call docolor;
	jx      = Reserved3_Attr;
	recstr  = "REST3=";
	call docolor;
	jx      = Reserved4_Attr;
	recstr  = "REST4=";
	call docolor;
	jx      = Symbol_Attr;
	recstr  = "SYMT=";
	call docolor;
	jx      = EolComment1_Attr;
	recstr  = "EOL1T=";
	call docolor;
	jx      = EolComment2_Attr;
	recstr  = "EOL2T=";
	call docolor;
	jx      = OpComment1_Attr;
	recstr  = "CMT1T=";
	call docolor;
	jx      = OpComment2_Attr;
	recstr  = "CMT2T=";
	call docolor;
	jx      = Numeric_Attr;
	recstr  = "NUMT=";
	call docolor;
	jx      = String_Attr;
	recstr  = "STRT=";
	call docolor;

	jx      = FC_Different_Attr;
	recstr  = "FCD=";
	call docolor;
	jx      = FC_Inserted_Attr;
	recstr  = "FCI=";
	call docolor;

  jx      = Tag_Reserved_Attr;
  recstr  = "TR=";
	call docolor;
  jx      = Tag_Symbol_Attr;
  recstr  = "TS=";
	call docolor;
  jx      = Tag_Comment_Attr;
  recstr  = "TC=";
	call docolor;
  jx      = Tag_Attribute_Attr;
  recstr  = "TA=";
	call docolor;
  jx      = Tag_Value_Attr;
  recstr  = "TV=";
	call docolor;
//  jx      = Tag_Script_Attr;
//  recstr  = "TRS=";
//	call docolor;
//	ret;

docolor:
	tstr  = parse_str (recstr, dbstr);
	fg    = parse_int (FG_REC, tstr);
	bg    = parse_int (BG_REC, tstr);
	attr  = parse_int (ATTR_REC, tstr);
  switch ( jx)                          // Fix attributes that may not be saved yet
																				// due to additions.
  {
    case Reserved2_Attr :
      if ( !(fg | bg))  Get_Mew_Attr (mebuf, Reserved_Attr, fg, bg, attr);
			break;
    case Reserved3_Attr :
      if ( !(fg | bg))  Get_Mew_Attr (mebuf, Reserved_Attr, fg, bg, attr);
			break;
    case Reserved4_Attr :
      if ( !(fg | bg))  Get_Mew_Attr (mebuf, Reserved_Attr, fg, bg, attr);
			break;
    case Tag_Reserved_Attr :
      if ( !(fg | bg))  Get_Mew_Attr (mebuf, Reserved_Attr, fg, bg, attr);
      break;
    case Tag_Symbol_Attr :
      if ( !(fg | bg))  Get_Mew_Attr (mebuf, Symbol_Attr, fg, bg, attr);
      break;
    case Tag_Comment_Attr :
      if ( !(fg | bg))  Get_Mew_Attr (mebuf, OpComment1_Attr, fg, bg, attr);
      break;
    case Tag_Attribute_Attr :
      if ( !(fg | bg))  Get_Mew_Attr (mebuf, OpComment2_Attr, fg, bg, attr);
      break;
    case Tag_Value_Attr :
      if ( !(fg | bg))  Get_Mew_Attr (mebuf, String_Attr, fg, bg, attr);
      break;
//    case Tag_Script_Attr :
//      if ( !(fg | bg))  Get_Mew_Attr (mebuf, Tag_Reserved_Attr, fg, bg, attr);
//      if ( !(fg | bg))  Get_Mew_Attr (mebuf, Reserved_Attr, fg, bg, attr);
//      break;
  }
	Set_Mew_Attr (mebuf, jx, fg, bg, attr);
	ret;
}

void InitColorList( str TName, int Buf )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:34

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str DbStr[ 2048 ];

  TName = Caps( TName );

  Set_Global_Str( "TEMPLATE_HISTORY", "/#=0/HL=256" );
  if ( LocateDbPage( dbFile, colorPage, true ) ) {
    Down;
    while ( !At_Eof && ( Cur_Char != "\f" ) ) {
      DbStr = Get_Line( );
      Return_Str = Parse_Str( name_Rec, DbStr );
      if ( Caps( Return_Str ) == TName ) {
        Set_Global_Str( "TEMPLATE_HISTORY0", Return_Str );
      }
      else {
        Rm( "HISTORY_LIST /M=1/HISTORY=TEMPLATE_HISTORY" );
      }
      Down;
		}
	}
  if ( Buf < 0 ) {
    Return_Str = "NONE";
    Rm( "HISTORY_LIST /M=1/HISTORY=TEMPLATE_HISTORY" );
  }
}  // InitColorList

void KillColorList( )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:36

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Jy = Parse_Int( "/#=", Global_str( "TEMPLATE_HISTORY" ) );

  for ( int Jx = 0; Jx <= Jy; Jx++ ) {
    Set_Global_Str( "TEMPLATE_HISTORY" + Str( Jx ), "" );
  }
  Set_Global_Str( "TEMPLATE_HISTORY", "" );

}  // KillColorList

void Setup1ColorList (int dlg, str tname)
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:36

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int oid = window_id;
	str dbstr [2048];
	str name;
	int bfound = 0;
	int jx, flags;
  str tstr, txstr, recstr;
	int fg, bg, font;
	int attr;

	tname = caps(tname);

  if( LocateDbPage( DBFILE, COLORPAGE, FALSE) )
	{
		down;
		while( !at_eof && (cur_char != '|12'))
		{
			dbstr = get_line;
			name = parse_str (NAME_REC, dbstr);
			if (caps(name) == tname)
			{
				jx = SendDlgItemMessageStr (dlg, _CO_TNAME, CB_FINDSTRINGEXACT, -1, name);
				SendDlgItemMessage (dlg, _CO_TNAME, CB_SETCURSEL, jx, 0);
				call Setlist;
				bfound = True;
			}
			down;
		}
	}
	if ( !bFound )
	{
		dbstr = "";
		call setlist;
	}

	switch_win_id (oid);
	return ();


SetList:
	// Get Default fonts and switch to list buffer for setup
  // Fonts_Get (0, nfont, bfont, ifont);


	int lbuf = SendDlgItemMessage (dlg, _CO_COLORLIST, WM_ML2_GETLISTBUF, 0 ,0);
	int obuf = cur_window;
	switch_window (lbuf);
	tof;

	// Parse out each Color Record
	put_line("@þ=Editing" + IDX_REC + str(-1));
	down;
	flags   = COL_FONTS;
	jx      = Text_Attr;
	recstr  = "NT=";
	txstr   = "Normal Text";
	call DoListLine;
	jx      = Highlight_Attr;
	recstr  = "HT=";
	txstr   = "Highlight Text";
	call DoListLine;
	jx      = Search_Attr;
	recstr  = "ST=";
	txstr   = "Search Highlight Text";
	call DoListLine;
	flags   = COL_FONTS | COL_OFF;
	jx      = Page_Attr;
	recstr  = "PT=";
	txstr   = "Page Break Text";
	call DoListLine;
	jx      = Changed_Attr;
	recstr  = "CT=";
	txstr   = "Changed Text";
	call DoListLine;
	jx      = EOF_Attr;
	recstr  = "ET=";
	txstr   = "End of File";
	call DoListLine;
	jx      = LineNormal_Attr;
	recstr  = "LT=";
	txstr   = "Current Line Text";
	call DoListLine;
	jx      = LineBlock_Attr;
	recstr  = "LBT=";
	txstr   = "Current Line in Block Text";
	call DoListLine;

	flags   = COL_OFF;
	jx      = LineChanged_Attr;
	recstr  = "LCT=";
	txstr   = "Line Changed Marker";
	call DoListLine;

	flags   = COL_OFF;
	jx      = Margin_Attr;
	recstr  = "MT=";
	txstr   = "Right Margin Marker";
	call DoListLine;

	put_line("@þ=Syntax Highlighting" + IDX_REC + str(-1));
	down;

	flags   = COL_FONTS | COL_USE;
	jx      = Reserved_Attr;
	recstr  = "REST=";
	txstr   = "Reserved Words 1";
	call DoListLine;
	flags   = COL_FONTS | COL_USE;
	jx      = Reserved2_Attr;
	recstr  = "REST2=";
	txstr   = "Reserved Words 2";
	call DoListLine;
	flags   = COL_FONTS | COL_USE;
	jx      = Reserved3_Attr;
	recstr  = "REST3=";
	txstr   = "Reserved Words 3";
	call DoListLine;
	flags   = COL_FONTS | COL_USE;
	jx      = Reserved4_Attr;
	recstr  = "REST4=";
	txstr   = "Reserved Words 4";
	call DoListLine;
	jx      = Symbol_Attr;
	recstr  = "SYMT=";
	txstr   = "Symbol Text";
	call DoListLine;
	jx      = EolComment1_Attr;
	recstr  = "EOL1T=";
	txstr   = "EOL Comment 1";
	call DoListLine;
	jx      = EolComment2_Attr;
	recstr  = "EOL2T=";
	txstr   = "EOL Comment 2";
	call DoListLine;
	jx      = OpComment1_Attr;
	recstr  = "CMT1T=";
	txstr   = "Open\\Close Comment 1";
	call DoListLine;
	jx      = OpComment2_Attr;
	recstr  = "CMT2T=";
	txstr   = "Open\\Close Comment 2";
	call DoListLine;
	jx      = Numeric_Attr;
	recstr  = "NUMT=";
	txstr   = "Numeric Text";
	call DoListLine;
	jx      = String_Attr;
	recstr  = "STRT=";
	txstr   = "String Text";
	call DoListLine;

	put_line("@þ=File Compare" + IDX_REC + str(-1));
	down;
	flags   = COL_FONTS;
	jx      = FC_Different_Attr;
	recstr  = "FCD=";
	txstr   = "FC Difference";
	call DoListLine;
	jx      = FC_Inserted_Attr;
	recstr  = "FCI=";
	txstr   = "FC Inserted";
	call DoListLine;

  put_line("@þ=Tag Highlighting" + IDX_REC + str(-1));
	down;
  flags   = COL_FONTS | COL_USE;
  jx      = Tag_Reserved_Attr;
  recstr  = "TR=";
  txstr   = "Tag Reserved";
	call DoListLine;
  jx      = Tag_Symbol_Attr;
  recstr  = "TS=";
  txstr   = "Tag Symbol";
	call DoListLine;
  jx      = Tag_Comment_Attr;
  recstr  = "TC=";
  txstr   = "Tag Comment";
	call DoListLine;
  jx      = Tag_Attribute_Attr;
  recstr  = "TA=";
  txstr   = "Tag Attribute";
	call DoListLine;
  jx      = Tag_Value_Attr;
  recstr  = "TV=";
  txstr   = "Tag Value";
	call DoListLine;

//  jx      = Tag_Script_Attr;
//  recstr  = "TRS=";
//  txstr   = "Tag Script";
//	call DoListLine;

  ListSetCount (GetDlgItem (dlg, _CO_COLORLIST), c_line-1);
  RedrawWindow (GetDlgItem (dlg, _CO_COLORLIST), 0, 0, RDW_INVALIDATE);
  SendDlgItemMessage  (dlg, _CO_COLORLIST, LB_SETCURSEL, 1, 0);
	switch_window (obuf);
	ret;

DoListLine:
	tstr  = parse_str (recstr, dbstr);

	fg    = parse_int (FG_REC, tstr);
	bg    = parse_int (BG_REC, tstr);
	attr  = parse_int (ATTR_REC, tstr);

	if ( (fg == 0) && (bg == 0) && (attr == 0) )
	{
		Get_Mew_Attr (0, jx, fg, bg, attr);
	}

  put_line( IDX_REC     + str (jx) +
            FLAGS_REC   + str (flags) +
            REALFG_REC  + str (fg) +
            REALBG_REC  + str (bg) +
            REALATTR_REC + str (attr) +
            "C="       +
            TEXT_REC    + txstr);

  if ( jx == Text_Attr )
  {
    ColorNormal = Get_Line;
  }
	down;
	ret;
}

void Setup2ColorList( int Dlg )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:37

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  str TStr[ 2048 ];

  int rattr, attr, flags, fg, bg;

	int lbuf = SendDlgItemMessage (dlg, _CO_COLORLIST, WM_ML2_GETLISTBUF, 0 ,0);
	int obuf = cur_window;
	switch_window (lbuf);
  tof;

  while ( !at_eof )
  {
    tstr = get_line;

    fg    = parse_int (REALFG_REC, tstr);
    bg    = parse_int (REALBG_REC, tstr);
    rattr = parse_int (REALATTR_REC, tstr);
    flags = parse_int (FLAGS_REC, tstr);

    attr = rattr;
    if ( ((rattr & MewUseFont)  == 0 ) && ((flags & COL_USE) != 0))
    {
      attr = parse_int (REALATTR_REC, ColorNormal);
    }
    if ( ((rattr & MewUseColor) == 0 ) && ((flags & COL_USE)  != 0))
    {
      fg  = parse_int (REALFG_REC, ColorNormal);
      bg  = parse_int (REALBG_REC, ColorNormal);
    }

    str exstr;
    int font = GetAttrLineFont (attr, exstr);

    tstr += exstr +
            ATTR_REC  + str (attr) +
            FONT_REC  + str (font) +
            FG_REC  + str(fg) +
            BG_REC  + str(bg);

    put_line (tstr);
    down;
  }
  Switch_Window( OBuf );

}  // Setup2ColorList

void SetupColorList( int Dlg, str TName )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:38

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  Setup1ColorList( Dlg, TName );
  Setup2ColorList( Dlg );

}  // SetupColorList

void SaveColorList (int dlg, str templatename)
{
	str dbstr[2048];
	str tstr, txstr;
	int fg, bg, attr;
	int jx;

	int lbuf = SendDlgItemMessage (dlg, _CO_COLORLIST, WM_ML2_GETLISTBUF, 0 ,0);
	int obuf = cur_window;
	switch_window (lbuf);

	// Parse out each Color Record
	dbstr   = NAME_REC + templatename;

	jx      = Text_Attr;
	txstr  = "NT=";
	call DoDBRec;
	jx      = Highlight_Attr;
	txstr  = "HT=";
	call DoDBRec;
	jx      = Search_Attr;
	txstr  = "ST=";
	call DoDBRec;
	jx      = Page_Attr;
	txstr  = "PT=";
	call DoDBRec;
	jx      = Changed_Attr;
	txstr  = "CT=";
	call DoDBRec;
	jx      = EOF_Attr;
	txstr  = "ET=";
	call DoDBRec;
	jx      = LineNormal_Attr;
	txstr  = "LT=";
	call DoDBRec;
	jx      = LineBlock_Attr;
	txstr  = "LBT=";
	call DoDBRec;
	jx      = LineChanged_Attr;
	txstr  = "LCT=";
	call DoDBRec;
	jx      = Margin_Attr;
	txstr  = "MT=";
	call DoDBRec;

	jx      = Reserved_Attr;
	txstr  = "REST=";
	call DoDBRec;
	jx      = Reserved2_Attr;
	txstr  = "REST2=";
	call DoDBRec;
	jx      = Reserved3_Attr;
	txstr  = "REST3=";
	call DoDBRec;
	jx      = Reserved4_Attr;
	txstr  = "REST4=";
	call DoDBRec;
	jx      = Symbol_Attr;
	txstr  = "SYMT=";
	call DoDBRec;
	jx      = EolComment1_Attr;
	txstr  = "EOL1T=";
	call DoDBRec;
	jx      = EolComment2_Attr;
	txstr  = "EOL2T=";
	call DoDBRec;
	jx      = OpComment1_Attr;
	txstr  = "CMT1T=";
	call DoDBRec;
	jx      = OpComment2_Attr;
	txstr  = "CMT2T=";
	call DoDBRec;
	jx      = Numeric_Attr;
	txstr  = "NUMT=";
	call DoDBRec;
	jx      = String_Attr;
	txstr  = "STRT=";
	call DoDBRec;

	jx      = FC_Different_Attr;
	txstr  = "FCD=";
	call DoDBRec;
	jx      = FC_Inserted_Attr;
	txstr  = "FCI=";
	call DoDBRec;

  jx      = Tag_Reserved_Attr;
  txstr  = "TR=";
  call DoDBRec;
  jx      = Tag_Symbol_Attr;
  txstr  = "TS=";
  call DoDBRec;
  jx      = Tag_Comment_Attr;
  txstr  = "TC=";
  call DoDBRec;
  jx      = Tag_Attribute_Attr;
  txstr  = "TA=";
  call DoDBRec;
  jx      = Tag_Value_Attr;
  txstr  = "TV=";
  call DoDBRec;
//  jx      = Tag_Script_Attr;
//  txstr  = "TRS=";
//  call DoDBRec;

	templatename = caps(templatename);
	// Search for existing value
	if( LocateDbPage( DBFILE, COLORPAGE, TRUE ) )
	{
		down;
		while( !at_eof && (cur_char != '|12'))
		{
			if (caps (parse_str(NAME_REC, get_line)) == templatename)
			{
				goto putColorRec;
			}
			down;
		}
	}

	int tInsert = insert_mode;
	insert_mode = TRUE;
	goto_col (1);
	cr;
	up;
	insert_mode = tInsert;

PutColorRec:
	put_line (dbstr);
	switch_window (obuf);
	return ();


DoDBRec:
	tof;
	while (!at_eof || (cur_char == '|12'))
	{
		tstr  = get_line;
		down;
		if (parse_int (IDX_REC, tstr) == jx)
		{
      fg    = parse_int (REALFG_REC, tstr);
      bg    = parse_int (REALBG_REC, tstr);
      attr  = parse_int (REALATTR_REC, tstr);

			dbstr = dbstr + txstr + FG_REC + str(fg) + BG_REC + str(bg) + ATTR_REC  + str(attr);
			break;
		}
	}
	ret;

}

void RemoveColorList (int dlg, str templatename)
{
	int owin = cur_window;

	templatename = caps (templatename);
	if( LocateDbPage( DBFILE, COLORPAGE, FALSE ) )
	{
		down;
		while( !at_eof && (cur_char != '|12'))
		{
			if (caps(parse_str(NAME_REC, get_line)) == templatename)
			{
				del_line;
				break;
			}
			down;
		}
	}
	switch_window (owin);
}

void LoadCustomColors (struct TColorInfo cinfo)
{
	int bDefault = True;
	int jx, jy;
	str tstr[2048];

	int owin = cur_window;

	if( LocateDbPage( DBFILE, CUSTOMPAGE, FALSE ) )
	{
		down;
		if ( !at_eof && (cur_char != '|12'))
		{
			tstr = get_line;
			for ( jx = 0; jx < NUMCUSTOMCOLORS; jx++ )
			{
				jy = Parse_Int ("" + str (jx) + "=", tstr);
				if (!jy)
				{
					jy = 0xffffff;
				}
				cinfo.RGBValues[NUMBASICCOLORS + jx] = jy;
			}
			bDefault = False;
		}
	}
	if (bDefault)
	{
		for ( jx = 0; jx < NUMCUSTOMCOLORS; jx++ )
		{
			cinfo.RGBValues[NUMBASICCOLORS + jx] = 0xffffff;
		}
	}
	switch_window (owin);
}

void SaveCustomColors (struct TColorInfo cinfo)
{
	int jx;
	str tstr[2048];

	int owin = cur_window;

	if( LocateDbPage( DBFILE, CUSTOMPAGE, TRUE ) )
	{
		down;
		tstr = "";
		for ( jx = 0; jx < NUMCUSTOMCOLORS; jx++ )
		{
			tstr = tstr + "" + str (jx) + "=" + str (cinfo.RGBValues[NUMBASICCOLORS + jx]);
		}
		goto_col (1);
		if (cur_char == '|12'  )
		{
			int tInsert = insert_mode;
			insert_mode = TRUE;
			cr;
			up;
			insert_mode = tInsert;
		}
		put_line(tstr);
	}
	switch_window (owin);
}


void ShowCurrentAttr (int dlg)
{
	str tstr;
	int rgb, attr;
	int bFG;
	int flags;

	int lbuf  = SendDlgItemMessage (dlg, _CO_COLORLIST, WM_ML2_GETLISTBUF, 0, 0);
	int index = SendDlgItemMessage (dlg, _CO_COLORLIST, LB_GETCURSEL, 0, 0);

	int obuf = cur_window;
	switch_window (lbuf);
	goto_line (index + 1);
	tstr  = get_line;
	index = parse_int (IDX_REC, tstr);
	if ( index >= 0 )
	{
    SendMessage (dlg, WM_CO_SETFG, 0, parse_int (REALFG_REC, tstr));
    SendMessage (dlg, WM_CO_SETBG, 0, parse_int (REALBG_REC, tstr));

		int bold    = 0;
		int italic  = 0;
		int normal  = 1;

    attr  = parse_int  (REALATTR_REC, tstr);
    flags = parse_int  (FLAGS_REC, tstr);
		if ( (flags & COL_FONTS) == 0 )
		{
			EnableWindow (GetDlgItem (dlg, _CO_BOLD), FALSE);
			EnableWindow (GetDlgItem (dlg, _CO_ITALIC), FALSE);
		} else {
			if ( attr & MEWBOLD )
			{
				bold    = 1;
			}
			if ( attr & MEWITALIC )
			{
				italic  = 1;
			}
			EnableWindow (GetDlgItem (dlg, _CO_BOLD), TRUE);
			EnableWindow (GetDlgItem (dlg, _CO_ITALIC), TRUE);
		}
		SendDlgItemMessage (dlg, _CO_BOLD,   BM_SETCHECK, bold, 0);
		SendDlgItemMessage (dlg, _CO_ITALIC, BM_SETCHECK, italic, 0);

		normal = 0;
		if ( (flags & COL_OFF) == 0 )
		{
			EnableWindow (GetDlgItem (dlg, _CO_NODISPLAY), FALSE);
		} else {
			EnableWindow (GetDlgItem (dlg, _CO_NODISPLAY), TRUE);
			if ( attr & MEWBLANK )
				normal = 1;
		}
		SendDlgItemMessage (dlg, _CO_NODISPLAY, BM_SETCHECK, normal, 0);

		normal = 0;
		bold   = 0;
		if ((flags & COL_USE) == 0 )
		{
			EnableWindow (GetDlgItem (dlg, _CO_USECOLOR), FALSE);
			EnableWindow (GetDlgItem (dlg, _CO_USEFONT), FALSE);
		}
		else
		{
			EnableWindow (GetDlgItem (dlg, _CO_USECOLOR), TRUE);
			EnableWindow (GetDlgItem (dlg, _CO_USEFONT),  TRUE);
			if ( attr & MEWUSECOLOR )
				normal = 1;
			if ( attr & MEWUSEFONT )
				bold   = 1;
		}
		SendDlgItemMessage (dlg, _CO_USECOLOR, BM_SETCHECK, normal, 0);
		SendDlgItemMessage (dlg, _CO_USEFONT,  BM_SETCHECK, bold, 0);
	}
	switch_window (obuf);
}

void SetCurrentAttr (int dlg, struct TColorInfo cinfo)
{
  str tstr[2048], cstr, exstr;
  int rattr, attr, flags, fg, bg;
  int font;

	int lbuf  = SendDlgItemMessage (dlg, _CO_COLORLIST, WM_ML2_GETLISTBUF, 0, 0);
	int index = SendDlgItemMessage (dlg, _CO_COLORLIST, LB_GETCURSEL, 0, 0) + 1;


	int obuf = cur_window;
	switch_window (lbuf);
	goto_line (index);
	cstr = get_line;

	index = parse_int (IDX_REC, cstr);

	if ( index >= 0 )
	{

		tstr  = IDX_REC + str (parse_int (IDX_REC, cstr))
              + FLAGS_REC + str (parse_int (FLAGS_REC, cstr));

		if ( ColorFGIndex >= 0 )
		{
      tstr += REALFG_REC + str (cinfo.RGBValues[ColorFGIndex]);
		}
		if ( ColorBGIndex >= 0 )
		{
      tstr += REALBG_REC + str (cinfo.RGBValues[ColorBGIndex]);
		}

    rattr = 0;
		if ( isDlgButtonChecked (dlg, _CO_BOLD) )
		{
      rattr |= MEWBOLD;
		}
		if ( isDlgButtonChecked (dlg, _CO_ITALIC) )
		{
      rattr |= MEWITALIC;
		}
		if ( isDlgButtonChecked (dlg, _CO_NODISPLAY) )
		{
      rattr |= MEWBLANK;
		}
		if ( isDlgButtonChecked (dlg, _CO_USECOLOR) )
		{
      rattr |= MEWUSECOLOR;
		}
		if ( isDlgButtonChecked (dlg, _CO_USEFONT) )
		{
      rattr |= MEWUSEFONT;
		}
    tstr += REALATTR_REC + str (rattr);

    fg    = parse_int (REALFG_REC, tstr);
    bg    = parse_int (REALBG_REC, tstr);
    flags = parse_int (FLAGS_REC, tstr);

    attr = rattr;
    if ( ((rattr & MewUseFont)  == 0 ) && ((flags & COL_USE) != 0))
    {
      attr = parse_int (REALATTR_REC, ColorNormal);
    }
    if ( ((rattr & MewUseColor) == 0 ) && ((flags & COL_USE)   != 0))
    {
      fg  = parse_int (REALFG_REC, ColorNormal);
      bg  = parse_int (REALBG_REC, ColorNormal);
    }

    str exstr;
    int font = GetAttrLineFont (attr, exstr);

    tstr += "C=" + exstr +
            ATTR_REC  + str (attr) +
            TEXT_REC  + parse_str(TEXT_REC, cstr) +
            FONT_REC  + str(font) +
            FG_REC  + str(fg) +
            BG_REC  + str(bg);

		put_line (tstr);
    if ( parse_int (IDX_REC, tstr) == Text_Attr )
    {
      ColorNormal = tstr;
    }
		ColorsChanged = TRUE;
	}
	switch_window (obuf);
	str nstr;
	GetWindowText (GetDlgItem (dlg, _CO_TNAME), nstr, MAXTEMPLATELEN);

  if ((nstr != "") && (nstr != "NONE"))
	{
		EnableWindow (GetDlgItem (dlg, _CO_SAVETNAME), TRUE);
	}

	RedrawWindow (GetDlgItem (dlg, _CO_COLORLIST), 0, 0, RDW_INVALIDATE);

}

int FindColorPos (int ctrl, int point)
{
	struct TRect r;

	int ncolors;
	if ( GetDlgCtrlId(ctrl) == _CO_BASIC )
	{
		ncolors = NumBasicColors;
	}
	else
	{
		ncolors = NumCustomColors;
	}

	GetClientRect (ctrl, &r);

	int xx = (point & $ffff);
	int yy = (point >>16);

	int xSize = (r.right - r.left) / NumColorsRow;
	int ySize = (r.bottom - r.top) / (ncolors / NumColorsRow);

	int xSpace = GetSystemMetrics (SM_CXFRAME);
	int ySpace = GetSystemMetrics (SM_CYFRAME);

	int xExtra = (((r.right - r.left) % NumColorsRow) + xSpace) / 2;
	int yExtra = (((r.bottom - r.top) % (ncolors / NumColorsRow)) + ySpace) / 2;

	int x = (xx - xExtra) / xSize;
	int y = (yy - yExtra) / ySize;
	if ( ((xx-xExtra) < 0) || ((yy-yExtra) < 0) )
		return (-1);

	if (( xx < ((((x + 1) * xSize) - xSpace) + xExtra)) && (yy < ((((y+1) * ySize) - ySpace) + yExtra)))
	{
		if ( GetDlgCtrlID (ctrl) == _CO_BASIC )
		{
			return (x + (y * NumColorsRow));
		}
		else
		{
			return (x + (y * NumColorsRow) + NumBasicColors);
		}
	}
	else
	{
		return (-1);
	}
}
void PaintColorPos (int ctrl, int dc, int index, struct TColorInfo cinfo)
{
	struct  TRect r;

	if ( index >= 0 )
	{
		int ncolors;
		if ( GetDlgCtrlId(ctrl) == _CO_BASIC )
		{
			ncolors = NumBasicColors;
		}
		else
		{
			ncolors = NumCustomColors;
		}

		int madedc = False;
		if ( dc == 0 )
		{
			dc      = GetDC (ctrl);
			madedc  = True;
		}
		GetClientRect (ctrl, &r);

    int xSize = (r.right - r.left) / NumColorsRow;
    int ySize = (r.bottom - r.top) / (ncolors / NumColorsRow);


		SelectObject (dc, GetStockObject (BLACK_PEN));

		int brush     = CreateSolidBrush (cinfo.RGBValues [index]);
		int oldBrush  = SelectObject (dc, brush);

		int jindex = index;
		if ( index >= NumBasicColors )
		{
			jindex = index - NumBasicColors;
		}
		int xSpace = GetSystemMetrics (SM_CXFRAME);
		int ySpace = GetSystemMetrics (SM_CYFRAME);

    int xExtra = (((r.right - r.left) % NumColorsRow) + xSpace) / 2;
    int yExtra = (((r.bottom - r.top) % (ncolors / NumColorsRow)) + ySpace) / 2;

		int x = ((jindex % NumColorsRow) * xSize) + xExtra;
		int y = ((jindex / NumColorsRow) * ySize) + yExtra;


		Rectangle (dc, x, y, x + xSize - xSpace, y + ySize - ySpace);

		str stxt[3] = "";

		if ( (index == ColorFGIndex) && (index == ColorBGIndex))
		{
			stxt = "BF";
		} else if (index == ColorFGIndex)
		{
			stxt = "FG";
		} else if (index == ColorBGIndex)
		{
			stxt = "BG";
		}

		if ( stxt != "")
		{
			SetBkMode (dc, TRANSPARENT);

			SetTextColor (dc, cinfo.RGBValues[index] ^ $c0c0c0);
			// Center the Indicator text
      r.left    = x;
      r.top     = y;
      r.right   = x + xSize - xSpace;
      r.bottom  = y + ySize - ySpace;

      int temp = 0;
			jindex = GetTextExtent (dc, stxt, 2);
      x = r.left + (((xSize - xSpace) - (jindex & $ffff))  / 2);
      y = r.top  + (((ySize - ySpace) - (jindex >> 16))  / 2);

      ExtTextOut( DC, X, Y, eto_Clipped, &R, STxt, 2, 0 );
		}

		SelectObject (dc, oldBrush);
		DeleteObject (brush);
		if ( madedc )
		{
			ReleaseDC (ctrl, dc);
		}
	}
}

int ColorCtrlProc ( int &retval, int ctrl, int message, int wparam, int lparam, str parms ) No_Break

{
	int     result = 0;
	struct  TPaintStruct ps;
  struct  TColorInfo    cinfo;

	switch ( message )
	{
		case WM_LBUTTONDOWN :
		case WM_RBUTTONDOWN :
		{
			int index = FindColorPos (ctrl, lParam);
			if ( index >= 0 )
			{
        str tstr[1024] = Global_Str (parse_str ("/GL=", parms));
				str_to_struct (cinfo, tstr);

				if ( message == WM_LBUTTONDOWN )
				{
					SendMessage (GetParent(ctrl), WM_CO_SETFG, 0, cinfo.RGBValues[index]);
				}
				else
				{
					SendMessage (GetParent(ctrl), WM_CO_SETBG, 0, cinfo.RGBValues[index]);
				}
        SendMessage (GetParent (ctrl), WM_COMMAND, (CON_NOTIFY << 16) | GetDlgCtrlID (ctrl), ctrl);
			}
			result = 1;
			break;
		}
		case WM_ERASEBKGND :
		{
			retval = 1;
			result = 1;
			break;
		}
		case WM_PAINT :
		{
      str tstr[1024] = Global_Str (parse_str ("/GL=", parms));
			str_to_struct (cinfo, tstr);

			int jx;
			int ji;
			if ( GetDlgCtrlID (ctrl) == _CO_BASIC )
			{
				ji = 0;
				jx = NumBasicColors;
			}
			else
			{
				ji = NumBasicColors;
				jx = MaxColors;
			}

			int dc = BeginPaint (ctrl, &ps);
			for (ji = ji; ji < jx; ji++ )
			{
				PaintColorPos (ctrl, dc, ji, cinfo);
			}
			EndPaint (ctrl, &ps);

			result = 1;
			break;
		}
	}
	return (result);
}

void SaveTemplate (int dlg = parse_int ("/DLGHANDLE=", mparm_str));
{
	str nstr;
	GetWindowText (GetDlgItem(dlg, _CO_TNAME), nstr, MAXTEMPLATELEN);
  if (( nstr != "") && (nstr != "NONE") )
	{
		int sel = SendDlgItemMessageStr (dlg, _CO_TNAME, CB_FINDSTRINGEXACT, -1, nstr);
		if ( sel == CB_ERR)
		{
			sel = SendDlgItemMessageStr( dlg, _CO_TNAME, CB_ADDSTRING, 0, nstr);
		}
		SendDlgItemMessage (dlg, _CO_TNAME, CB_SETCURSEL, sel, 0);

		SaveColorList (dlg, nstr);
		ColorTemplate = nstr;
		ColorsChanged = FALSE;
	}
  EnableWindow (GetDlgItem (dlg, _CO_SAVETNAME), FALSE);
}

void DeleteTemplate (int dlg = parse_int ("/DLGHANDLE=", mparm_str))
{
	str nstr;
	GetWindowText (GetDlgItem(dlg, _CO_TNAME), nstr, MAXTEMPLATELEN);
  if ( nstr != "NONE" )
  {
    int sel = SendDlgItemMessageStr (dlg, _CO_TNAME, CB_FINDSTRINGEXACT, -1, nstr);
    if ( sel != CB_ERR)
    {
      SendDlgItemMessage ( dlg, _CO_TNAME, CB_DELETESTRING, sel, 0);
      SendDlgItemMessage ( dlg, _CO_TNAME, CB_SETCURSEL, -1, 0);
      SetWindowText (GetDlgItem (dlg, _CO_TNAME), "");
    }
    RemoveColorList (dlg, nstr);
    ColorTemplate = "";
  }

  EnableWindow (GetDlgItem (dlg, _CO_DELTNAME), FALSE);
}


int CheckSaved( int Dlg )
/******************************************************************************
                               Multi-Edit Macro
                               27-Jun-97  12:06

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{

  int Flag = 1;

  if ( ColorsChanged ) {

    int MDlg;

    DlgCreate( MDlg );
    DlgAddCtrl( MDlg, dlg_Icon, str(IDI_EXCLAMATION), 1, 1, 0, 0, 1101, 0, "");
    DlgAddCtrl( MDlg, dlg_Static, "You have not saved changes to a template"
			+ "\r\nchanges are valid for this session only.",
      8, 1,
      45, 2,
      1100,  0, "" );
    DlgAddCtrl( MDlg, dlg_PushButton, "OK",
      2, 4,
      dlg_StanBtnWidth, 0,
      1, dlgf_DefButton, "/R=1" );
    DlgAddCtrl (mdlg, DLG_PushButton, "Cancel",
      dlg_StanBtnWidth + 4, dlg_PosOffset,
      dlg_StanBtnWidth, 0,
      2, 0, "/R=0" );

    Flag = DlgExecute( MDlg, 1, "Warning", co_HelpLink, "", 0 );
    DlgKill( MDlg );
	}
  return ( Flag );

}  // CheckSaved

int ColorPromptProc(
    int &RetVal,
    int Dlg,
    int Message,
    int WParam,
    int LParam,
    str Parms
    ) no_break
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:45

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Result = 0;

  struct TColorInfo CInfo;

	//if ( global_int ("@TEST") )
	//{
	//  msglog (5, "Color", dlg, message, wparam, lparam);
	//}

  switch ( Message ) {
    case WM_CO_ADDCUSTOM :
		{
      int Jx;

      str TStr[ 1024 ] = Global_Str( Parse_Str( "/GL=", Parms ) );

      Str_To_Struct( CInfo, TStr );

      for ( Jx = numBasicColors; Jx < maxColors; Jx++ ) {
        if ( CInfo.RGBValues[ Jx ] == 0xffffff ) {
          CInfo.RGBValues[ Jx ] = LParam;
          PaintColorPos( GetDlgItem( Dlg, _co_Custom ), 0, Jx, CInfo );
					break;
				}
			}
      if ( Jx == maxColorS ) {
				if ( FBIndex == 1 )
					jx = ColorFGIndex;
				else if ( FBIndex == 2 )
					jx = ColorBGIndex;
				cinfo.RGBValues[jx] = lParam;
				PaintColorPos (GetDlgItem (dlg, _CO_CUSTOM), 0, jx, cinfo);
			}
			struct_to_str (tstr, cinfo);
      Set_Global_Str (parse_str ("/GL=", parms), tstr);
      result = 1;
			break;
		}

    case WM_CO_SETFG :
    case WM_CO_SETBG :
		{
      str tstr [1024] = Global_Str (parse_str ("/GL=", parms));
			str_to_struct (cinfo, tstr);

			int newindex;
			int newctrl;
			int oldctrl;
			int oldindex;

      for ( newindex = 0; newindex < MaxColors; newindex++ ) {
				if (lparam == cinfo.RGBValues[newindex]  )
					break;
			}
			if ( newindex == MaxColors ) newindex = -1;

      if ( message == WM_CO_SETFG ) {
				oldindex = ColorFGIndex;
				ColorFGIndex = newindex;
				if ( ColorFGIndex > 47 ) FBIndex = 1;
			}
      else {
				oldindex = ColorBGIndex;
				ColorBGIndex = newindex;
				if ( ColorBGIndex > 47 ) FBIndex = 2;
			}

      if ( oldindex < NumBasicColors ) {
				oldctrl = GetDlgItem (dlg, _CO_BASIC);
			}
      else {
				oldctrl = GetDlgItem (dlg, _CO_CUSTOM);
			}

      if ( newindex < NumBasicColors ) {
				newctrl = GetDlgItem (dlg, _CO_BASIC);
			}
      else {
				newctrl = GetDlgItem (dlg, _CO_CUSTOM);
			}
			PaintColorPos (oldctrl, 0, oldindex, cinfo);
			PaintColorPos (newctrl, 0, newindex, cinfo);

      result = 1;
			break;
		}
    case wm_Command :
		{
      str TStr[ 1024 ] = Global_Str( Parse_Str( "/GL=", Parms ) );
      Str_To_Struct( CInfo, TStr );

      struct WM_Command_Struct WMS;
      ParseWmCommand( &WMS, WParam, LParam );
			switch ( WMS.CtrlId ) {

        case dlg_WCmd_Init :
          SendDlgItemMessage ( dlg, _CO_TNAME, CB_LIMITTEXT, MAXTEMPLATELEN, 0);

          if ( ColorBuf ) {
            EnableWindow (GetDlgItem (dlg, _CO_SYNTAX), FALSE);
            EnableWindow (GetDlgItem (dlg, _CO_SYNTAXLINE), FALSE);
          }
          else {
            SendDlgItemMessage (dlg, _CO_SYNTAX,      BM_SETCHECK, keyword_highlighting, 0);
            SendDlgItemMessage (dlg, _CO_SYNTAXLINE,  BM_SETCHECK, !keyword_cline_override, 0);
          }
          EnableWindow (GetDlgItem (dlg, COLOR_MIX), TRUE);
          EnableWindow (GetDlgItem (dlg, _CO_SAVETNAME), FALSE);

          if (( ColorTemplate == "") || (ColorTemplate == "NONE")) {
            EnableWindow (GetDlgItem (dlg, _CO_DELTNAME), FALSE);
          }

          SetupColorList  (dlg, ColorTemplate);
          ShowCurrentAttr (dlg);
          break;

        case _CO_CUSTOM :
        case _CO_BASIC :
					switch ( WMS.NotifyCode ) {
            case con_Notify :
              SetCurrentAttr( Dlg, CInfo );
					}
					break;

        case _CO_COLORLIST :
					switch ( WMS.NotifyCode ) {

            case lbn_SelChange :
              ShowCurrentAttr( Dlg );
							break;
					}
					break;

        case _CO_BOLD :
        case _CO_ITALIC :
        case _CO_NODISPLAY :
        case _CO_USEFONT :
        case _CO_USECOLOR :
          SetCurrentAttr( Dlg, CInfo );
					break;

        case _CO_TNAME :

          str NStr;

          int Sel;
					switch ( WMS.NotifyCode ) {

            case cbn_SelChange :
              Sel = SendDlgItemMessage( Dlg, _co_TName, cb_GetCurSel, 0, 0 );
              if ( Sel != cb_Err ) {
                SendDlgItemMessageStr( Dlg, _co_TName, cb_GetLBText, Sel, NStr );
							}
              SetupColorList( Dlg, NStr );
              ColorTemplate = NStr;
              if ( ColorTemplate != "NONE" ) {
                EnableWindow( GetDlgItem( Dlg, _co_DelTName ), true );
              }
              else {
                EnableWindow( GetDlgItem( Dlg, _co_DelTName ), false );
              }
              EnableWindow( GetDlgItem( Dlg, _co_SaveTName ), false );
              break;

            case cbn_EditChange :
							GetWindowText (GetDlgItem (dlg, _CO_TNAME), nstr, MAXTEMPLATELEN);
              if (( nstr != "") && (nstr != "NONE") ) {
								sel = SendDlgItemMessageStr  (dlg, _CO_TNAME, CB_FINDSTRINGEXACT, -1, nstr);
                if ( sel == CB_ERR ) {
									EnableWindow (GetDlgItem (dlg, _CO_DELTNAME), FALSE);
                }
                else {
									EnableWindow (GetDlgItem (dlg, _CO_DELTNAME), TRUE);
								}
								EnableWindow (GetDlgItem (dlg, _CO_SAVETNAME), TRUE);
							}
              else {
								EnableWindow (GetDlgItem (dlg, _CO_DELTNAME), FALSE);
								EnableWindow (GetDlgItem (dlg, _CO_SAVETNAME), FALSE);

							}
					}
					break;

        case ID_OK :
        case ID_CANCEL :
          if ( WMS.CtrlId == id_Ok ) {

            int TRefresh = Refresh;

            Refresh = false;
            if ( CheckSaved( Dlg ) != 0 ) {
              SaveCustomColors( CInfo );
              if ( !ColorBuf ) {
                Keyword_Highlighting    =  SendDlgItemMessage( Dlg, _CO_SYNTAX, BM_GETCHECK, 0, 0);
                Keyword_CLine_Override  = !SendDlgItemMessage( Dlg, _CO_SYNTAXLINE, BM_GETCHECK, 0, 0);
                SetListAttrs( Dlg, colorBuf);
							}
							New_Screen;
						}
            else {
              Result = 1;
            }
            Refresh = true;
					}
          else {
            SetFocus( GetDlgItem( Dlg, id_Cancel ) );
					}
					break;
			}
			break;
		}
		break;
	}
  if ( !Result ) {
    Result = DlgMessageProc( RetVal, Dlg, Message, WParam, LParam, Parms );
  }
  return ( Result );

}  // ColorPromptProc

void InitColorValues( int Dlg, struct TColorInfo CInfo )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:44

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	// Setup color tables
	cinfo.RGBValues[0] = 0x8080ff;
	cinfo.RGBValues[1] = 0x80ffff;
	cinfo.RGBValues[2] = 0x80ff80;
	cinfo.RGBValues[3] = 0x80ff00;
	cinfo.RGBValues[4] = 0xffff80;
	cinfo.RGBValues[5] = 0xff8000;
	cinfo.RGBValues[6] = 0xc080ff;
	cinfo.RGBValues[7] = 0xff80ff;

	cinfo.RGBValues[8]  = 0x0000ff;
	cinfo.RGBValues[9]  = 0x00ffff;
	cinfo.RGBValues[10] = 0x00ff80;
	cinfo.RGBValues[11] = 0x40ff00;
	cinfo.RGBValues[12] = 0xffff00;
	cinfo.RGBValues[13] = 0xc08000;
	cinfo.RGBValues[14] = 0xc08080;
	cinfo.RGBValues[15] = 0xff00ff;

	cinfo.RGBValues[16] = 0x404080;
	cinfo.RGBValues[17] = 0x4080ff;
	cinfo.RGBValues[18] = 0x00ff00;
	cinfo.RGBValues[19] = 0x808000;
	cinfo.RGBValues[20] = 0x804000;
	cinfo.RGBValues[21] = 0xff8080;
	cinfo.RGBValues[22] = 0x400080;
	cinfo.RGBValues[23] = 0x8000ff;

	cinfo.RGBValues[24] = 0x000080;
	cinfo.RGBValues[25] = 0x0080ff;
	cinfo.RGBValues[26] = 0x008000;
	cinfo.RGBValues[27] = 0x408000;
	cinfo.RGBValues[28] = 0xff0000;
	cinfo.RGBValues[29] = 0xa00000;
	cinfo.RGBValues[30] = 0x800080;
	cinfo.RGBValues[31] = 0xff0080;

	cinfo.RGBValues[32] = 0x000040;
	cinfo.RGBValues[33] = 0x00407f;
	cinfo.RGBValues[34] = 0x004000;
	cinfo.RGBValues[35] = 0x404000;
	cinfo.RGBValues[36] = 0x800000;
	cinfo.RGBValues[37] = 0x400000;
	cinfo.RGBValues[38] = 0x400060;
	cinfo.RGBValues[39] = 0x800040;

	cinfo.RGBValues[40] = 0x000000;
	cinfo.RGBValues[41] = 0x008080;
	cinfo.RGBValues[42] = 0x408080;
	cinfo.RGBValues[43] = 0x808080;
	cinfo.RGBValues[44] = 0x808040;
	cinfo.RGBValues[45] = 0xc0c0c0;
	cinfo.RGBValues[46] = 0x400040;
	cinfo.RGBValues[47] = 0xffffff;

  LoadCustomColors( CInfo );

	ColorFGIndex = -1;
	ColorBGIndex = -1;

}  // InitColorValues

int CreateColorDialog( str tname,int dlg, int Buf )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:41

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int T;
  int NFont;

  struct TTextMetric Tm;

	// Get Text sizes
  Get_Window_Font_Handle( 0, NFont, T, T, T );

  int Dc    = GetDC( Frame_Handle );
  int SObj  = SelectObject( Dc, NFont );

  GetTextMetrics( Dc, &Tm );
  SelectObject( Dc, SObj );
  ReleaseDC( Frame_Handle, Dc );

  int OWin = Cur_Window;

  Create_Window;

	// Create the list box
  DlgAddCtrl( Dlg, dlg_ListBox, "C=/T=5/W=100/H=" + Str( Tm.TmHeight ),
      1, 5,
      40, dlg_Units | 123,
      _co_ColorList,
      dlgf_LBPtr | dlgf_lb_ScrollBar | dlgf_LBIncSearch | dlgf_lb_NoDblClick,
      "/WIN=" + Str( Cur_Window ) );

  DlgAddCtrl (dlg, DLG_Static,    "Basic Colors:",
      42,  5, 35,  1, 35, 0, "");
  DlgAddCtrl (dlg, DLG_WhiteFrame, "",
      DLG_PosOffset, Dlg_PosOffset + 1, 35,  6,
      -1, 0, "");
  DlgAddCtrl (dlg, DLG_OwnerButton, "",
      DLG_Units | DLG_PosOffset, DLG_Units | DLG_PosOffset, DLG_Units + 140, DLG_Units + 72,
      _CO_BASIC, 0, "/SUBCLASS=ColorCtrlProc //GL=@GColorInfo");

  DlgAddCtrl (dlg, DLG_Static,    "Custom Colors:",
      Dlg_PosOffset, DLg_Units | Dlg_PosOffset + 75, 35,  1,
      -1, 0, "");
  DlgAddCtrl (dlg, DLG_WhiteFrame, "",
      Dlg_PosOffset, DLG_PosOffset + 1, 35,  2,
      -1, 0, "");
  DlgAddCtrl (dlg, DLG_OwnerButton, "",
      DLG_Units | DLG_PosOffset, DLG_Units | DLG_PosOffset, DLG_Units + 140, DLG_Units + 24,
      _CO_CUSTOM, 0, "/SUBCLASS=ColorCtrlProc //GL=@GColorInfo");

  DlgAddCtrl (dlg, DLG_PushButton, "&Define...",
       79, DLG_Units | (150), 0, 0,
       _CO_DEFINENEW, 0, "/M=AddCustomColor /GL=@GColorInfo");



  DlgAddCtrl (dlg, DLG_GroupBox,  "Control",
      79, 5, 15,  4,
      -1, 0, "");
  DlgAddCtrl (dlg, DLG_CheckBox,  "&Off",
      Dlg_PosOffset + 1, Dlg_PosOffset + 1, 13,  1,
      _CO_NODISPLAY, 0, "");
  DlgAddCtrl (dlg, DLG_CheckBox,  "Use &Color",
      Dlg_PosOffset, Dlg_PosOffset + 1, 13,  1,
      _CO_USECOLOR, 0, "");
  DlgAddCtrl (dlg, DLG_CheckBox,  "Use &Font",
      Dlg_PosOffset, Dlg_PosOffset + 1, 13,  1,
      _CO_USEFONT, 0, "");
  DlgAddCtrl (dlg, DLG_GroupBox,  "Font Style",
      Dlg_NegOffset | 1, DLG_PosOffset | Dlg_Units | 18, 15,  3,
      -1, 0, "");
  DlgAddCtrl (dlg, DLG_CheckBox,  "&Bold",
      Dlg_PosOffset + 1, Dlg_PosOffset + 1, 10,  1,
      _CO_BOLD, 0, "");
  DlgAddCtrl (dlg, DLG_CheckBox,  "&Italic",
      Dlg_PosOffset    , Dlg_PosOffset + 1, 10,  1,
      _CO_ITALIC, 0, "");
  DlgAddCtrl (dlg, DLG_GroupBox,  "Syntax Highlighting",
      42,  1, 35,  DLG_Units | 40,
      -1, 0, "");
  DlgAddCtrl (dlg, DLG_CheckBox,  "O&n",
      Dlg_PosOffset + 1,  DLG_PosOffset + 1, 33,  1,
      _CO_SYNTAX, 0, "");
  DlgAddCtrl (dlg, DLG_CheckBox,  "Override Current &Line",
      DLG_PosOffset,  DLG_PosOffset + 1, 33,  1,
      _CO_SYNTAXLINE, 0, "");
  DlgAddCtrl (dlg, DLG_PushButton, "OK",
       61, 16, DLG_StanBtnWidth, 0,
       ID_OK, DLGF_DEFBUTTON, "/R=1");
  DlgAddCtrl (dlg, DLG_PushButton, "Cancel",
       DLG_PosOffset + DLG_StanBtnWidth + 1, Dlg_PosOffset, DLG_StanBtnWidth, 0,
       ID_CANCEL, 0, "/R=0");
  DlgAddCtrl (dlg, DLG_PushButton, "&Help",
       DLG_PosOffset + DLG_StanBtnWidth + 2, DLG_PosOffset, DLG_StanBtnWidth, 0,
       _CO_HELP, 0, "/R=2");

  DlgAddCtrl (dlg, DLG_GroupBox, "Color Templates",
       1, 1, 40, DLG_Units | 40,
       -1, 0, "");

  DlgAddCtrl (dlg, DLG_Text, "",
       DLG_PosOffset + 1, Dlg_PosOffset + 1, 38, 1,
       _CO_TNAME, 0, "/HISTORY=TEMPLATE_HISTORY/ML=80");
  DlgAddCtrl (dlg, DLG_PushButton, "&Save",
       Dlg_PosOffset + 6, DLG_Units + Dlg_PosOffset + 15, DLG_StanBtnWidth, 1,
       _CO_SAVETNAME, 0, "/M=SaveTemplate");
  DlgAddCtrl (dlg, DLG_PushButton, "&Remove",
      Dlg_PosOffset + DLG_StanBtnWidth + 4, Dlg_PosOffset, DLG_StanBtnWidth, 1,
      _CO_DELTNAME, 0, "/M=DeleteTemplate");

  InitColorList( TName, Buf );

  Switch_Window( OWin );

  return ( Dlg );

}  // CreateColorDialog

int SelectColors( int Parent, str &TemplateName, int Buf )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  15:03

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Result    = 0;
  int TRefresh  = Refresh;
  int Twin_Id   = Window_Id;

  struct TColorInfo CInfo;
  struct TMsg      Msg;

  Refresh = false;
	//Set_global_int ("@TEST", 0);

  int DlgData;

  DlgCreate(dlgData);

  CreateColorDialog(templatename, dlgdata, Buf );
  int Dlg     = DlgBuild( DlgData, "Color Setup", co_HelpLink, "", 0 );

  if ( Dlg ) {
    ColorTemplate  = TemplateName;
    ColorBuf       = Buf;
    InitColorValues( Dlg, CInfo );

    str TStr[ 1024 ];

    Struct_To_Str( TStr, CInfo );
    GColorInfo = TStr;

//    Subclass_With_Macro( GetDlgItem( Dlg, _co_Basic ), "ColorCtrlProc",
//        "/GL=@GColorInfo" );
//    Subclass_With_Macro( GetDlgItem( Dlg, _co_Custom ), "ColorCtrlProc",
//        "/GL=@GColorInfo" );

    Result = DlgExecute( DlgData, _co_ColorList, "Color Setup", co_HelpLink,
                "/HOOK=ColorPromptProc //GL=@GColorInfo", 0 );

    TStr = GColorInfo;
    Str_To_Struct( CInfo, TStr );
    TemplateName = ColorTemplate;

    int Jx = SendDlgItemMessage( Dlg, _co_ColorList, wm_ML2_GetListBuf, 0, 0 );

    KillColorList( );
    DlgKill( DlgData );
    Switch_Window( Jx );
    Delete_Window;
	}
	HelpLink_String = "";

  ColorNormal   = "";
  ColorBuf      = 0;
  ColorFGindex  = 0;
  ColorBGIndex  = 0;
  ColorTemplate = "";

  Refresh = TRefresh;
  Switch_Win_Id( TWin_Id );
  return ( Result );

}  // SelectColors

void SetupDefColors( int Parent = Parse_Int( "/DLGHANDLE=", MParm_Str ) )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  15:01

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( !Parent ) {
    Parent = Frame_Handle;
	}

  str TName;

  if ( ColorsChanged ) {
    TName = "";
  }
  else {
    TName = DefaultColor;
	}

  if ( SelectColors( Parent, TName, 0 ) ) {
    Set_Global_Int( "Setup_Changed", Global_Int( "Setup_Changed" ) | 0x01 );
    if ( TName != DefaultColor ) {
      DefaultColor = TName;
		}
	}
  Return_Int = 0;

}  // SetupDefColors

void SetupCustColors( int Parent = Parse_Int( "/DLGHANDLE=", MParm_Str ) )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jun-97  14:39

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`
  Author  :

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( !Parent ) {
    Parent = Frame_Handle;
	}

  str TName = Return_Str;

  if ( SelectColors( Parent, TName, -1 ) ) {
    Return_Int = 1;
    Return_Str = TName;
	}
  else {
    Return_Int = 0;
  }
}  // SetupCustColors


int ColorSelectDlg( int parent, int color ) trans2
/********************************************************************
                              Multi-Edit Macro
                                8/1/97 3:46PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{

  int jx;

  struct TChooseColor cc;
  struct TColorRec    crec;
  struct TColorInfo   cinfo;

  LoadCustomColors (CInfo);
  for ( int Jx = 0; Jx < numCustomColors; Jx++ ) {
    CRec.CustomColors[ Jx ] = CInfo.RGBValues[ numBasicColors + Jx ];
	}

  cc.lStructSize = sizeof (cc);
  cc.hWndOwner   = parent;
  cc.hInstance   = 0;
  cc.rgbResult   = color;
  cc.lpCustColors = &crec.CustomColors;
  cc.Flags       = CC_RGBINIT | CC_SHOWHELP;
  cc.lCustData   = 0;
  cc.lpfnHook    = 0;

  if (ChooseColor ( &cc)) {
    for ( int Jx = 0; Jx < numCustomColors; Jx++ ) {
      CInfo.RGBValues[ numBasicColors + Jx ] = CRec.CustomColors[ Jx ];
    }
    SaveCustomColors ( CInfo);

    color = cc.rgbResult;
  }

  return(color);


}  //  ColorSelectDlg