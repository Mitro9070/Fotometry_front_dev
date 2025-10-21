macro_file Dialog;
/******************************************************************************
														 Multi-Edit Macro File
															 01-May-97  14:44

	Function: Macros to generate dialogs

	$Header: /MEWIN32/SRC/DIALOG.S 74    3/11/98 3:51p Johnp $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
#define _NoMewTools_

#include Win32.sh
#include Messages.sh
#include Comctlx.sh
#include MewLib32.sh
#include Mew.sh
#include Mew_Dlgs.sh
#include Dialog.sh
#include MewList2.sh
#include MewTree.sh
#include MewHelp.sh
#include FPrompt.sh
#include Colors.sh
#include ResWin.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif

global {
  int RetStrCount "~RetStrCount";
}


int DlgCreate( int &Dlg )
/******************************************************************************
															 Multi-Edit Macro
															 01-May-97  14:57

	Function: Creates a dialog handle
	Entry   : int Dlg		- A variable to hold the dialog handle
	Exit    : int				- The dialog handle or zero if the function failed
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	struct DlgCtrl Ctrl;

	str MStr;

	Dlg = Menu_Create;

	Ctrl.CtrlType = 255;
	Ctrl.C 				= 0;
	Ctrl.R 				= 0;
	Ctrl.Cw 			= 0;
	Ctrl.Ch 			= 0;
	Ctrl.X 				= 0;
	Ctrl.Y 				= 0;
	Ctrl.W 				= 0;
	Ctrl.H 				= 0;
	Ctrl.uX 			= 0;
	Ctrl.uY 			= 0;
	Ctrl.uW 			= 0;
	Ctrl.uH 			= 0;
	Ctrl.WHandle 	= 0;
	Ctrl.Id 			= 0;

	Struct_To_Str( MStr, Ctrl );
	Menu_Set_Item( Dlg, 1, "", "", MStr, 0, 0, 0 );

	return ( 1 );

}  // DlgCreate

void DlgSaveRetStr( M )
/******************************************************************************
															 Multi-Edit Macro
															 01-May-97  14:57

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  if ( M ) {
    --RetStrCount;
    Return_Str = Global_Str( "~RETSTR_" + str( RetStrCount ) );
    Set_Global_Str( "~RETSTR_" + str( RetStrCount ), "" );
  }
  else {
    Set_Global_Str( "~RETSTR_" + str( RetStrCount ), Return_Str );
    ++RetStrCount;
  }
}  // DlgSaveRetStr


int DlgFindRemovedCtrl( dlg ) trans2
{
  int c = menu_count(dlg);
  int jx = 1;
  while(jx < c)
  {
    ++jx;
    if(menu_item_int(dlg,jx,1) == dlg_Removed )
    {
      return(jx);
    }
  }
  return(0);
}


/****************** Multi-Edit VOID Macro Function ***********************

 NAME:         DlgAddCtrl

 DESCRIPTION:  Creates a dialog control

 PARAMETERS:   int dlg        the dialog handle create with DlgCreate
							 int ctrltype   the control type
							 str ctrltitle  the control title
							 int x          the x coordinate or column number
							 int y          the y coordinate or row number
							 int width      the width of the control
							 int height     the height of the control
							 int ctrlid     the identifying number for the control
							 str misc       miscelaneous parameters



*****************************02-08-94 04:04pm*******************************/
int DlgAddCtrl(    int dlg,
									 int ctrltype,
                   str ctrltext[ 1024 ],
									 int x,
									 int y,
									 int width,
									 int height,
									 int ctrlid,
									 int flags,
									 str misc
							 )
{
	int count = menu_count(dlg);
	str mstr = menu_item_str( dlg, count, 3 );

	int xs= x & 0xffff0000,
			ys= y & 0xffff0000,
			ws = width & 0xffff0000,
			hs = height & 0xffff0000;

	x &= 0xffff;
	y &= 0xffff;
	width &= 0xffff;
	height &= 0xffff;

	struct DlgCtrl ctrl, prevctrl;

	if( count > 1)
		Str_To_struct( prevctrl, mstr );
	else
	{
		prevctrl.c = 0;
		prevctrl.r = 0;
		prevctrl.cw = 0;
		prevctrl.ch = 0;
		prevctrl.x = 0;
		prevctrl.y = 0;
		prevctrl.w = 0;
		prevctrl.h = 0;
		prevctrl.ux = 0;
		prevctrl.uy = 0;
		prevctrl.uw = 0;
		prevctrl.uh = 0;
	}

  int newitemnum = count + 1;

  if(flags & dlgf_UseOldCtrl)
  {
    int t = DlgFindRemovedCtrl(dlg);
    if(t)
    {
      newitemnum = t;
    }
  }

	ctrl.x = 0;
	ctrl.y = 0;
	ctrl.w = 0;
	ctrl.h = 0;
	ctrl.whandle = 0;

	if(!(xs & DLG_Units ))
	{
		x = (x * DLG_Units_Per_Col);
		if(!(xs & (DLG_PosOffset | DLG_NegOffset)))
			x = (x - DLG_Units_Per_Col) + 1;
	}

	if(!(ys & DLG_Units ))
	{
		y = (y * DLG_Units_Per_Line);
		if(!(ys & (DLG_PosOffset | DLG_NegOffset)))
			y = (y - DLG_Units_Per_Line) + 1;
	}

	if( xs & DLG_PosOffset )
	{
		x = x + prevctrl.ux;
	}
	else
	if( xs & DLG_NegOffset )
	{
		if(prevctrl.ux)
			x=prevctrl.ux - x;
	}

	if( ys & DLG_PosOffset )
	{
		y = y + prevctrl.uy;
	}
	else
	if( ys & DLG_NegOffset )
	{
		if(prevctrl.uy)
			y = prevctrl.uy - y;
	}

	if(!(ws & DLG_Units ))
	{
		width = width *  4;
	}

	if(!(hs & DLG_Units ))
	{
		if(height != 0)
			height = (height *  DLG_Units_Per_Line) - 1;
	}


	ctrl.c  = (x / DLG_Units_Per_Col) + 1;
	ctrl.r  = (y / DLG_Units_Per_Line) + 1;

	ctrl.ux = x;
	ctrl.uy = y;

	ctrl.cw = width / DLG_Units_Per_Col;
	ctrl.ch = (height + 1) / DLG_Units_Per_Line;

	ctrl.uw = width;
	ctrl.uh = height;

	ctrl.id = ctrlid;
	ctrl.ctrltype = ctrltype;
	ctrl.flags = flags;
	ctrl.whandle  = 0;

	struct_To_Str( mstr, ctrl );
  menu_set_item( dlg, newitemnum, misc, ctrltext, mstr, ctrltype, 0, ctrlid );
	return(1);
}

		// Gets the X and Y coordinates of a control in dlg units
void DlgGetXY(  int dlg,
								int ctrlid,
								int &x,
								int &y )
{
	int jx = 1, id, count = menu_count(dlg);
	struct DlgCtrl ctrl;

	while( jx <= count )
	{
		if( ((id = menu_item_int(dlg,jx,3)) & 0xffff) == ctrlid)
		{
			str tstr = menu_item_str(dlg,jx,3);
			Str_to_Struct( ctrl,tstr );
			x = ctrl.ux;
			y = ctrl.uy;
			return();
		}
		++jx;
	}
	return();
}

		// Gets the column and row coordinates of a control in dlg units
void DlgGetCR(  int dlg,
								int ctrlid,
								int &c,
								int &r )
{
	int jx = 1, id, count = menu_count(dlg);
	struct DlgCtrl ctrl;

	while( jx <= count )
	{
		if( ((id = menu_item_int(dlg,jx,3)) & 0xffff) == ctrlid)
		{
			str tstr = menu_item_str(dlg,jx,3);
			Str_to_Struct( ctrl,tstr );
			c = ctrl.c;
			r = ctrl.r;
			return();
		}
		++jx;
	}
	return();
}

/****************** Multi-Edit INTEGER Macro Function ***********************

 NAME:         DlgGetInt

 DESCRIPTION:  Gets the integer value for a dialog control

 PARAMETERS:   struct Dlgstruct dlg    the dialog handle
							 int ctrlid     the control id

 RETURNS:      The integer value

*****************************02-08-94 03:27pm*******************************/
int DlgGetInt( int dlg, int ctrlid )
{
	int jx = 1, id, count = menu_count(dlg);

	while( jx <= count )
	{
		if( ((id = menu_item_int(dlg,jx,3)) & 0xffff) == ctrlid)
		{
			return( menu_item_int(dlg,jx,2));
		}
		++jx;
	}
	return(0);
}

/******************** Multi-Edit STR Macro Function *************************

 NAME:         DlgGetStr

 DESCRIPTION:  Gets the string value for a dialog control

 PARAMETERS:   int dlg    the dialog handle
							 int ctrlid     the control id

 RETURNS:      The string value

*****************************02-08-94 03:27pm*******************************/
str DlgGetStr( int dlg, int ctrlid )
{
	int jx = 1, id, count = menu_count(dlg);

	while( jx <= count )
	{
		if( ((id = menu_item_int(dlg,jx,3)) & 0xffff) == ctrlid)
		{
			return( menu_item_str(dlg,jx,2));
		}
		++jx;
	}
	return("");
}

/******************** Multi-Edit VOID Macro Function ************************

 NAME:         DlgSetInt

 DESCRIPTION:  Sets the integer value of the specified dialog control


*****************************02-08-94 04:11pm*******************************/
void DlgSetInt( int dlg, int ctrlid, int value )
{
	int jx = 1, id;

	while( jx <= menu_count(dlg) )
	{
		if( ((id = menu_item_int(dlg,jx,3)) & 0xffff) == ctrlid)
		{
			menu_set_int( dlg, jx, 2, value );
			return( );
		}
		++jx;
	}
	return( );
}

/******************** Multi-Edit VOID Macro Function ************************

 NAME:         DlgSetStr

 DESCRIPTION:  Sets the string value of the specified dialog control


*****************************02-08-94 04:11pm*******************************/
void DlgSetStr( int dlg, int ctrlid, str value[max_line_length] )
{
	int jx = 1, id;

	while( jx <= menu_count(dlg) )
	{
		if( ((id = menu_item_int(dlg,jx,3)) & 0xffff) == ctrlid)
		{
			menu_set_str( dlg, jx, 2,value );
			return( );
		}
		++jx;
	}
	return( );
}

/******************** Multi-Edit VOID Macro Function ************************

 NAME:         DlgKill

 DESCRIPTION:  Deletes a dialog structure from memory

 PARAMETERS:   int dlg    the dialog handle


*****************************02-08-94 03:29pm*******************************/
void DlgKill( int dlg )
{
	menu_delete( dlg );
	dlg = 0;
}


str DlgFitFileName( str fn, int w  )
/********************************************************************
													 Multi-Edit Macro
													 12/14/95 11:42AM

	Function: Fits a filename into a specified width.

						 copyright 1995 by American Cybernetics, Inc.
***********************************************************************/
{
	str Result = fn;

	int line_height = 0, font_height = 0, font_width = 0, dfont = 0;

	Get_MEW_Dlg_Metrics( 0, line_height, font_height, font_width, dfont );

	if(w & DLG_UNITS)
	{
		w=((w&0xffff) * 4) / font_width;
	}
	else
	{
		w=(w&0xffff) * font_width;
	}

	ZShortenPath( result, 255, 0, dfont, w );

	return ( Result );

}  // DlgFitFileName

int GetDefaultButton( int w )
{
	int r = SendMessage( w, dm_GetDefId , 0, 0 );
	if( (r >> 16) == dc_HasDefId )
	{
		return( r & 0xFFFF );
	}
	return(0);
}

int SetDefaultButton( int w, int id )
{
	int def_id = GetDefaultButton( w );
	if(def_id == id)
	{
		return( 1 );
	}
	if ( def_id != 0 )
	{
		// Reset the current default push button to a regular button.
    SendDlgItemMessage(w, def_id, BM_SETSTYLE, BS_PUSHBUTTON, TRUE);
	}
	// Update the default push button's control ID.
	SendMessage(w, DM_SETDEFID, id, 0);

	// Set the new style.

  SendDlgItemMessage(w, id, BM_SETSTYLE, BS_DEFPUSHBUTTON, TRUE);


	RedrawWindow( GetDlgItem( w, id ), 0,0, rdw_Invalidate );

	if(def_id != 0)
		RedrawWindow( GetDlgItem( w, def_id ), 0,0, rdw_Invalidate | rdw_UpdateNow );
	return( 1 );
}

str Set_Bitmap( str bitmap_str, int parent )
{
    DlgSaveRetStr( false );
    rm("DB /LT=Select bitmap/F=BUTTONS.DB/HF=" + _Headers + "/HPT=BUTTONS.HDR/LO=1/NDH=1/NDF=1/FV=" + bitmap_str);
		if(return_int)
		{
			bitmap_str = return_str;
		}
    DlgSaveRetStr( true );
		return( bitmap_str );
}

str Set_KeyCode( str key_str, int parent, str title[80], int flags )

{
		str  tstr;
		int kwin, bwin, twin = GetFocus( );
		int line_height = 0, font_height = 0, font_width = 0, dfont = 0;
		struct tmsg msg;

		if(title == "")
		{
			title = "Press Key to Assign";
		}
		kwin = Create_MEW_Dlg( title, "", parent,0);
		Get_MEW_Dlg_Metrics( kwin, line_height, font_height, font_width, dfont );


		int cancel_pos = 9;
		int button_row = 1;

		if( !(flags & SK_NoCurrentAssign ))
		{
			button_row = 3;
			bwin = Create_MEW_Ctrl( "STATIC", "Current assignment:",
									ws_child | ws_visible,
									4,
									4,
									font_width * 23,
									font_height + 1,
									kwin,1100,
									app_handle,  0
								);



			bwin = Create_MEW_Ctrl( "STATIC", "" ,
									ws_child | ws_visible | ss_blackframe,
									4,
									6 + font_height,
									font_width * 29,
									line_height + 2,
									kwin,1101,
									app_handle,  0
								);

			tstr = Make_Key_Name( Make_Word( parse_int("/K1=",key_str),
																			 parse_int("/K2=",key_str)));
			bwin = Create_MEW_Ctrl( "STATIC", tstr,
									ws_child | ws_visible,
									6,
									9 + font_height,
									font_width * 27,
									font_height + 1,
									kwin,1102,
									app_handle,  0
								);

		}
		else
		{
			bwin = Create_MEW_Ctrl( "STATIC", "" ,
									ws_child | ws_visible | ss_blackframe,
									2,
									1,
									font_width * 29,
									1,
									kwin,1101,
									app_handle,  0
								);

		}

		if( !(flags & SK_NoDelete))
		{
			cancel_pos = 20;
			bwin = Create_MEW_Ctrl( "BUTTON", "Delete",
									ws_child | bs_pushbutton | ws_visible,
									2,
									line_height * button_row,
									font_width * 10,
									line_height + 2,
									kwin,1002,
									app_handle,  0
								);
		}
		bwin = Create_MEW_Ctrl( "BUTTON", "Cancel",
								ws_child | bs_defpushbutton  | bs_pushbutton | ws_visible,
								font_width * cancel_pos,
								line_height * button_row,
								font_width * 10,
								line_height + 2,
								kwin,1001,
								app_handle,  0
							);
		ShowWindow( kwin, sw_show );
		SetFocus( bwin );
	kloop:
		if( peekmessage( &msg, 0, 0, 0, 0 ))
		{
			if(( msg.message == WM_KEYDOWN ) || ( msg.message == WM_SYSKEYDOWN))
			{
				if( check_key )
				{
					if(!(		( key1 == VK_SHIFT )
								||( key1 == VK_CONTROL)
								||( key1 == VK_MENU)
								||( key1 == VK_CAPITAL)
						))
					{
						call create_keycode;
            int jx;   // Lets double up Slashes for the parse_Str
            if ( jx = xpos( "/", tstr, 1))
            {
              tstr = Str_Ins ("/", tstr, jx);
            }
						key_str = "/KL=" + tstr + "/K1=" + str(key1) + "/K2=" + str(key2);
						return_int = TRUE;
						goto kdone;
					}
				}
			}
			else
			{
				if ( getmessage( &msg,0,0,0) )
				{
          if((msg.hwnd == parent) && (msg.message == WM_MEW_DLGRETURN))
					{
						if( (msg.wparam & 0xffff) == 1001 ) {
							goto kcancel;
						}
						if( (msg.wparam & 0xffff)  == 1002 ) {
							key_str = "";
							goto kcancel;
						}
					}
					if( !IsDialogMessage( kwin, &msg) )
					{
							translatemessage( &msg );
							dispatchmessage( &msg );
					}
				}
			}
		}
		goto kloop;
kdone:

kcancel:
		Destroy_Mew_Dlg( kwin );
		SetFocus( twin );

	return( key_str );


create_keycode:
	{
		if((key1 == 0) && (key2 == 0))
		{
			tstr = '';
		}
		else
		{
			tstr = make_key_name( make_word( key1, key2 ) );
		}
	}
	ret;
}

int DlgStaticBitmapProc( int &retval, int window, message, wparam, lparam, str parms ) no_break
{
	int retval = 0;
	int result = 0;
	switch(message)
	{
		case wm_Paint :
		{
			struct TPaintStruct PI;
      BeginPaint( Window, &PI );
      if(parse_int("/SCOLOR=", parms))
      {
        SetBkColor( pi.hdc, menu_item_int( parse_int("/DLG=", parms), parse_int("/IX=", parms), 2));
        ExtTextOut( pi.hdc, &pi.left, &pi.top, eto_Opaque, &pi.left, "", 0, 0 );
        DrawEdge(pi.hdc, &pi.left, bdr_raisedinner,bf_rect);
      }
      else
      {
        struct TRECT tr;
        tr.left=0;
        tr.top=0;
        tr.bottom=0;
        tr.right=0;
        DrawBitmapBkColorRes(
            PI.hDC,
            parse_str("/BM=", parms),
            0,
            0,
            0x10,
            0,
            0
            );
      }
			EndPaint( Window, &PI);
			Result = 1;
			break;
		}
	}
	return(result);
}

int DlgCreateBitmapStatic( int parent, str name, int x, int y, int id )
{
    int result=0;
		struct TBitmap TB;
		int thn,ohn;
		int extrahandle, extraflags;

		int DC = GetDC( Frame_Handle );
    thn = FetchBitmap( 0, name );
    if(thn)
    {
      ohn = SelectObject( DC, thn );
      GetObject( thn, 24, &TB );
      SelectObject(DC,ohn);
      if(copy(name,1,1) != '~')
        DeleteObject(thn);

      ReleaseDC( Frame_Handle, DC );

      result = Create_MEW_Ctrl( "STATIC", "",
                  ws_visible | ws_child,
                  x,
                  y,
                  TB.BMWidth,
                  TB.BMHeight,
                  parent,id,
                  app_handle,  0
                );
      SubClass_With_Macro( result, "DlgStaticBitmapProc",
          "/BM=" + name);
    }
	 return(result);
}

#define _TC_COUNT  "~_TCCOUNT_"
#define _TC_ITEM   "~_TCITEM_"
#define _TC_MAP    "~_TCMAP_"

#define _dlg_Help  "~_DLG_HELP"

int BuildSubDlg( int Dlg, int C_Parm, struct DlgCtrl &Ctrl )
{
  str tstr2[1000];
  int dlg2 = 0;
  int main_dlg = DlgGetWHandle( dlg );
  str mstr = menu_item_str( dlg, c_parm, 1 );


  if(!IsWindow(ctrl.whandle))
  {
    ctrl.whandle = parse_int( "/WH=", mstr );
    if(!ctrl.whandle)
    {
      return_str = "";
      dlg2 = parse_int("/DLG=", mstr);
      if(!dlg2)
      {
        tstr2 = parse_str("/BM=", mstr );
        if(!svl(tstr2))
          return(0);

        DlgCreate(dlg2);

        rm(tstr2 + " /M=1/DLG=" + str(dlg2) + "/TC=" + str(GetDlgItem(main_dlg, parse_int("/TC=", mstr))));
        var_remove_str("/DLG=", mstr );
        mstr = "/DLG=" + str(dlg2) + mstr;
      }

      struct DlgCtrl ctrl2;
      tstr2 = menu_item_str( dlg2, 1, 3 );
      Str_To_Struct( ctrl2, tstr2 );
      if(!ctrl2.whandle)
      {
        ctrl.whandle = DlgBuild( dlg2, 'TP_DIALOG', parse_str("/H=", return_str),
                "/PDLG=" + str(dlg) +
                "/TC=" + str(GetDlgItem(main_dlg, parse_int("/TC=", mstr)))
                + '/PARENT=' + str(main_dlg) + return_str, dlg_template | dlg_TabSubDlg | dlg_nocenter | dlg_nopardisable );

        SetWindowText(ctrl.whandle, menu_item_str(dlg,c_parm,2));
      }
      else
      {
        ctrl.whandle = ctrl2.whandle;
      }
      var_remove_str("/WH=", mstr );
      mstr = "/WH=" + str(ctrl.whandle) + mstr;
      menu_set_str(dlg, c_parm,1,mstr );
    }
  }
  SetParent(ctrl.whandle, main_dlg );

  int tc = parse_int("/TC=",mstr);
  if(tc)
  {
    int jx = GetDlgItem(main_dlg, tc);
    int jy = parse_int("/TN=", mstr );

    Set_Global_Str( _TC_ITEM + hex_str(jx) + "#" + str(jy), Global_Str(_TC_ITEM + hex_str(jx) + "#" + str(jy)) + "/DLG=" + str(dlg2) + "/WH=" + str( ctrl.whandle)
              + "/H=" + parse_str("/H=", return_str));
  }

  return(true);
}

int DlgPrepareSubDlg( int dlg, c_parm, struct dlgctrl &ctrl )
{
  int tc = parse_int("/TC=",menu_item_str( dlg, c_parm, 1 ));
  int tn = -1;
  struct TC_ITEM tcitem;
  struct DLGCTRL tctrl;
  int main_dlg = DlgGetWHandle( dlg );

  if(tc)
  {
    int jx = GetDlgItem(main_dlg, tc);
    int jy =Global_Int( _TC_COUNT + hex_str(jx) );

    DlgGetStruct(dlg, DlgIdtoSeq(dlg, tc), tctrl );

    Tn = ++Jy;
    Set_Global_Int( _tc_Count + Hex_Str( Jx ), Jy );
    Set_Global_Str( _tc_Item + Hex_Str( Jx ) + "#" + Str( Jy ),
        "/ID=" + Str( Ctrl.Id ) + "/#=" + Str( C_Parm ) );

    Menu_Set_Str( Dlg, C_Parm, 1, "/TN=" + Str( Tn ) +
        Menu_Item_Str( Dlg, C_Parm, 1 ) );

    str tstr2 = menu_item_str(dlg,c_parm,2) + '|0';

    tcitem.mask = TCIF_TEXT | TCIF_PARAM | TCIF_IMAGE;
    tcitem.lpReserved1 = 0;
    tcitem.lpReserved2 = 0;
    tcitem.pszText = &tstr2 + 4;
    tcitem.iimage = -1;
    tcitem.lparam  = jy;
    // make_message( str(tcitem.lparam) + " " + str(global_int(_TC_COUNT + hex_str(jx))));

    str tstr = parse_str("/IM=", menu_item_str( dlg, c_parm, 1 ));
    int tb;

    if(tctrl.extrahandle)
    {
      if ( tstr != "") {
        tb = fetchbitmap(0, tstr);
        //tb = GetBitmapBkColor( tstr, MEWBTN_RT_RESNAME );
        if(tb)
        {

          tcitem.iimage = ImageList_AddMasked( tctrl.extrahandle,tb, 0xc0c0c0);
          DeleteObject(tb);
        }
      }
    }


    SendMessage( jx, TCM_INSERTITEM, tn, &tcitem );
  }

  return(tn);
}

int DlgAddSubDlg( int dlg, str title, int id, int flags, str parms )
{
  DlgAddCtrl( dlg, DLG_SubDlg, title, 0,  0, 0, 0, id, flags, parms);

  int c_parm = DlgIdToSeq(dlg, id );

  struct DlgCtrl ctrl;
  str mstr = menu_item_str( dlg, c_parm , 3);
  Str_To_struct( ctrl, mstr );

  int result = DlgPrepareSubDlg( dlg, c_parm, ctrl );

  Struct_To_Str( mstr, ctrl );
  menu_set_str(dlg, c_parm, 3, mstr);
  return( result );
}



void DlgSetUpDownRange( int spinwin, minint, maxint )
/********************************************************************
                                                     Multi-Edit Macro
                                                       3/11/98 2:16:M

  Function: Sets the min/max of an updown control

                          copyright 1995 by American Cybernetics, Inc.
***********************************************************************/
{
  int cv1, cv2;

  CommonControl_Version( cv1, cv2 );
  if(( cv1 > 4) || ((cv1 = 4) && (cv2 > 70)))
  {
    SendMEssage(spinwin, UDM_SETRANGE32, minint, maxint);

  }
  else
  {
    if(maxint > 0x7fff)
        maxint = 0x7fff;
    if(minint < -32766)
        minint = -32766;

    SendMEssage(spinwin, UDM_SETRANGE, 0, make_long(maxint, minint));
  }

}  // DlgSetUpDownRange

int DlgBuild( int dlg,
							str title[80],
							str helpindex [80],
              str misc,
							int flags
							)
{
    str   MStr,
          c_str1[32]
          ;


		int   t_refresh = Refresh,
					field_count,    /* The number of fields */
					jx, jy, jz,
          tt = 0, tw,
					ll,             /* Temp label length */
					protect,        /* field protect status */
					C_Parm,         /* The parm string being worked on */
					old_win = cur_window,
					parent_window = parse_int("/PARENT=", misc ),
					Display_Lines = 0,
					result = 0,
					xmenu_count,
          xmenu_start,
					dialog_done = FALSE,
          is3d = (GetMajorVersion32 >= 4),
					unique_id = 0xFFF0
          ;

			if(!parent_window)
			{
				parent_window = frame_handle;
			}

			int main_dlg, origin_x, origin_y;

			int line_height = 0, font_height = 0, font_width = 0, dfont = 0;
			int jx1;

      int def_btn_id = 0, xo = 0,yo = 0;

			struct DlgCtrl ctrl;

			str tstr[max_line_length],tstr2;
      int xstyle, old_tt, th, dstr, yofs, title_length, icon_id;

			str class[40] = "", history_str[32];
			real T_Real;


      mstr = global_str( parse_str("/RPOS=", misc ) );
      if(mstr == "")
      {
        mstr = misc;
      }
      xo = parse_int("/XPOS=", mstr );
      yo = parse_int("/YPOS=", mstr );

      if(xo || yo)
      {
        flags |= DLG_NOCENTER;
      }

			mstr = menu_item_str(  dlg, 1, 3 );
			str_to_struct( ctrl, mstr );

			if( ctrl.whandle == 0)
			{
        if(flags & dlg_MaximizeBtn)
        {
          if(!(flags & dlg_Template))
          {
            ctrl.whandle = Create_MEW_Dlg( 'MAX_DIALOG', helpindex, parent_window, flags | dlg_Template);
            SetWindowText( ctrl.whandle, title );
            goto _built;
          }
        }
				ctrl.whandle = Create_MEW_Dlg( title, helpindex, parent_window, flags);
			}
    _built:
			main_dlg = ctrl.whandle;
			origin_x = ctrl.x;
			origin_y = ctrl.y;

			struct_to_str( mstr, ctrl );
			menu_set_str(  dlg, 1, 3, mstr );

      if (( xo != 0) || (yo != 0))
      {  // when using these flags, you must use the DLG_NOCENTER flag also.
        SetWindowPos(main_dlg, 0, xo,yo, 0, 0, SWP_NOSIZE | SWP_NOZORDER);
      }
			Get_MEW_Dlg_Metrics( main_dlg, line_height, font_height, font_width, dfont );

			int dc;

			call get_our_dc;

			refresh = false;
			working;

			Return_Int = False;
			field_count = 0;

				/* Get the count of the fields */
			field_count = menu_count(dlg);

			tt = 1000;
			C_Parm = 2;
			while(  (C_Parm <= field_count)  ) {
				MStr = menu_item_str( dlg,  C_Parm, 3);
				Str_To_struct( ctrl, mstr );

				mstr = menu_item_str( dlg, c_parm, 1 );
				tstr = menu_item_str( dlg, c_parm, 2 );

				if( ctrl.id == -1 )
				{
					ctrl.id = unique_id;
					--unique_id;
				}

				if( !ctrl.id )
					ctrl.id = 100 + c_parm;

				class = "STATIC";
				xstyle  = 0;


				old_tt = tt;
				tt = ctrl.ctrltype;


				switch ( tt )
				{
					case DLG_Keycode :
					case DLG_MacroBtnStr :
					case DLG_Static :
					case DLG_BitmapStatic :
					case DLG_GroupBox :
					case DLG_BlackFrame :
					case DLG_GreyFrame :
					case DLG_WhiteFrame :
            break;

          case Dlg_SelectColor :
					case Dlg_BitmapBtn :
					case DLG_PushButton :
            xstyle = xstyle | ws_tabstop;
            break;

					case DLG_RadioButton :
					case DLG_CheckBox :
					case DLG_3State :
            tstr = shorten_str(tstr);
            if( old_tt != tt ) {
              xstyle |= ws_group;
              if( tt != 12)
              {
                xstyle = xstyle | ws_tabstop;
              }
            }
            break;

					default:
            xstyle |= ws_tabstop + ws_group;
				}


        if(ctrl.uw == 0)
        {
          switch ( tt )
          {
            case DLG_BitmapStatic :
            case DLG_BitmapBtn :
            break;

            default:
              jx = svl(tstr);
              if( title_length = xpos("&", tstr, 1 ) )
              {
                tstr2 = Str_Del( tstr, title_length, 1 );
                --jx;
                title_length = (GetTextExtent( dc, tstr2, jx) AND 0xFFFF) + 1;
              }
              else
              {
                title_length = (GetTextExtent( dc, tstr, jx) AND 0xFFFF) + 1;
              }

              if(( tt > 3) && ((tt != DLG_ListBox ) || (tt != Dlg_TreeList))) {
                ctrl.w = title_length;
                switch ( tt )
                {
                  case Dlg_SelectColor:
                  case DLG_PushButton   :
                      ctrl.w += font_width + font_width;
                      break;

                  case DLG_RadioButton  :
                  case DLG_CheckBox     :
                  case DLG_3State :
                      ctrl.w += 18;
                }
              }
              else {
                ctrl.w=(jx + 1 ) * font_width;
                if(title_length > ctrl.w)
                  ctrl.w=title_length;
              }
          }
          ctrl.uw = (ctrl.w / font_width) * 4;
        }
        else
        {
          ctrl.w = ((ctrl.uw * font_width) / 4);
        }

				dstr = 1;
				yofs = 0;
				history_str = '';

				ctrl.x=((ctrl.ux * font_width ) / 4) + 5 + origin_x;
				ctrl.y=((ctrl.uy * font_height) / 8) + 5 + origin_y;

				if(ctrl.uh == 0)
				{
					switch ( tt )
					{
						case DLG_BitmapStatic :
						case DLG_BitmapBtn :
							break;

            case DLG_SelectColor:
						case DLG_PushButton :
							ctrl.uh = DLG_DefBtnHeight;
							break;

						case DLG_ListBox :
            case Dlg_Treelist :
							break;

						case DLG_Static :
							ctrl.ch = 1;
							ctrl.uh = DLG_Units_Per_Row;
							break;


						default:
							ctrl.ch = 1;
							ctrl.uh = DLG_Units_Per_Line - 1;
					}
				}

				if(!ctrl.h)
				{
					switch ( tt )
					{
						case DLG_ListBox :
            case Dlg_TreeList :
              if(ctrl.uh != 0)
                ctrl.h = ((ctrl.uh * font_height) / 8) + 5;
              break;

						default:
							if(ctrl.uh > 0)
								ctrl.h = ((ctrl.uh * font_height) / 8) + 1;
					}
				}

				if(  (tt != 17) && (tt != 18)  ) {
					switch(tt) {
					case DLG_Text :
					case DLG_Integer :
					case DLG_RealNumber :
						history_str = parse_str("/HISTORY=",mstr);
						if(history_str != "")
						{
							class = "COMBOBOX";
							xstyle |= cbs_dropdown | cbs_autohscroll;
							ctrl.ch = parse_int('/#=', global_str(history_str));
							if ( ctrl.ch > 10 )
							{
								ctrl.ch = 10;
								xstyle |= ws_vscroll;
							}
							++ctrl.ch;
              ctrl.h = (font_height * ctrl.ch) + (font_height * 2);
						}
						else
						{
							class = "EDIT";
							xstyle |= ws_border | (ctrl.flags >> 16);


              if(is3d)
              {
                --ctrl.x;
                --ctrl.y;
                ctrl.h+=2;
                ctrl.w+=2;
              }

              if (ctrl.flags & DLGF_Es_HScrollBar) {
                xstyle |= WS_HSCROLL;
              }

							if( !(xstyle & es_multiline) )
							{
								xstyle |= es_autohscroll;
							}
							else
							{
								xstyle |= ws_vscroll;
							}
						}

						if( tt == DLG_Integer )
						{
							tstr = str( menu_item_int( dlg, c_parm, 2 ));
						}
						else
						{
							tstr = menu_item_str( dlg, c_parm, 2 );
						}
						call create_ctrl;

						if ( ctrl.flags & DLGF_GetTextFromWin )
						{
							jx = parse_int("/WID=", mstr );
							if( switch_win_id(jx))
							{
								tof;
								str_block_begin;
								eof;
								int bhandle;
								TextToBuffer( bhandle, 0xffff, FALSE );
								int tptr = GlobalLock( bhandle );
								SendMessage( ctrl.whandle, WM_SETTEXT, 0, tptr );
								GlobalUnlock( bhandle );
								GlobalFree( bhandle );
								Switch_Window( Old_Win );
							}
						}

						int max_len = parse_int("/ML=", mstr );
						if(!max_len)
							max_len = ctrl.cw;

						if(max_len)
						{
							if(class == "COMBOBOX")
							{
								SendMessage (ctrl.whandle, CB_LIMITTEXT, max_len, 0);
							}
							else
							{
								SendMessage (ctrl.whandle, EM_LIMITTEXT, max_len, 0);
							}
						}

						if( tt == DLG_Integer )
						{
                int minint = 0 - 0x7fffffff;
                int maxint = 0x7FFFffff;
								if( xpos("/MAX=", mstr,1 ) )
									var_parse_int( "/MAX=", mstr, maxint );
								if( xpos("/MIN=", mstr,1 ) )
									var_parse_int( "/MIN=", mstr, minint );


								int spinwin = CreateWindowEx (0, "msctls_updown32", "",
												 WS_CHILD | WS_VISIBLE | UDS_SETBUDDYINT | UDS_WRAP | UDS_ARROWKEYS | UDS_NOTHOUSANDS,
												 ctrl.x + ctrl.w - 3, ctrl.y, 6, ctrl.h - 2,
												 main_dlg, unique_id, app_handle, 0);

							 SendMessage (spinwin, UDM_SETBUDDY, ctrl.whandle, 0);

               DlgSetUpDownRange( spinwin, minint, maxint );
               menu_set_str(dlg, c_parm,1,menu_item_str(dlg,c_parm,1) + "/SPINWIN=" + str(spinwin) );
								 --unique_id;
						}
						break;

					case DLG_Choice :
						{
							class = "COMBOBOX";
							xstyle |= cbs_dropdown | cbs_dropdownlist;
							call create_ctrl;

							int c_choice = menu_item_int( dlg,c_parm, 2 );
							int res;
							if(  (C_Choice < 1)  ) {
								C_Choice = 1;
							}
							tstr = menu_item_str( dlg, c_parm, 2 );
							int jx1 = 1;
							int jx2 = 1;
							int count = 0;
						loop:
							jx1 = xpos( '(', tstr, jx1 + 1 );
							if(  jx1 != 0  ) {
								if(  copy(tstr, jx1 + 1, 1) == '('  ) {
									tstr = str_del( tstr, jx1, 1);
									goto loop;
								}
								++count;
								jy = xpos( ')', tstr, jx1 + 1);
								// helpstr = copy( tstr, jx1 + 1, jy - jx1 - 1 );
								mstr = copy( tstr, jx2, jx1 - jx2 );
								res = 0;
								if(  svl(mstr) > 0  ) {
									if(  str_char( mstr, svl(mstr) ) == '|254'  ) {
										mstr = copy(mstr, 1, svl(mstr) - 1 );
										res = 1;
									}
								}
								SendDlgItemMessageStr( main_dlg, ctrl.id, cb_addstring, 0, mstr);
								jx2 = jy + 1;
								goto loop;
							}
              SetWindowPos( ctrl.whandle, 0,0,0, ctrl.w, line_height + (count * font_height) + 2, SWP_NOMOVE | SWP_NOZORDER );
							SendDlgItemMessage( main_dlg, ctrl.id, cb_setcursel, c_choice - 1, 0);
							MStr = menu_item_str( dlg,  C_Parm, 3);
						}
						break;

					case DLG_MacroBtnStr :
					case DLG_Keycode :
						//yofs = -2;
						class = "EDIT";
						xstyle = xstyle | ws_border | es_nohidesel;
						if ( tt == DLG_Keycode )
						{
							tstr = menu_item_str( dlg, c_parm, 2 );
							key1 = parse_int("/K1=", tstr );
							key2 = parse_int("/K2=", tstr );
							call create_keycode;
						}
						else
						{
							tstr = menu_item_str( dlg, c_parm, 2 );
						}
						ctrl.w -= (font_width * 3) + (font_width / 2) - 4;


						int bwin =  Create_MEW_Ctrl( "BUTTON", "...",
															WS_VISIBLE | WS_CHILD | BS_PUSHBUTTON | WS_TABSTOP,
															ctrl.x + ctrl.w + 2,
															ctrl.y,
															 (font_width * 3) + (font_width / 2), line_height,
															main_dlg,unique_id,
															app_handle,  0
														);

            if(is3d)
            {
              --ctrl.x;
              --ctrl.y;
              ctrl.h+=2;
              ctrl.w+=2;
            }

						call create_ctrl;

						SubClass_With_Macro( bwin, "DlgPopupBtnProc", "/HN=" + str( ctrl.whandle) );
						SubClass_With_Macro( ctrl.whandle, "DlgPopupProc",
							"/CID=" + str( unique_id ) + "/#=" + str(c_parm) +
							"/K=" + str( tt == DLG_Keycode ) +
							"/FLAGS=" + str (parse_int ("/FLAGS=", mstr)) +
							"/DLG=" + str(dlg) + menu_item_str(dlg,c_parm,1)
							 );
						--unique_id;
						break;


					case DLG_Icon :
            xstyle |= ss_icon;
						ctrl.y += (line_height / 2) - 2;
						class = "STATIC";
						xstyle |= ctrl.flags >> 16;

            if(val(icon_id, tstr) == 0)
            {
              tstr = 'IC_QUESTION';
              call create_ctrl;
              if(ctrl.whandle)
              {
                SendMessage( ctrl.whandle, STM_SETICON, LoadIconInt( 0, icon_id) , 0 );
              }
            }
            else
            {
              call create_ctrl;
            }
						break;


					case DLG_Static :
						class = "STATIC";
						xstyle |= ctrl.flags >> 16;
						call create_ctrl;
						break;


					case DLG_GROUPBOX :
						class = "BUTTON";
						xstyle |= bs_groupbox;
						ctrl.y+=2;
						ctrl.h+=1;
						call create_ctrl;
						break;

					case DLG_BlackFrame :
						xstyle |= ss_blackframe;
						call create_static_frame;
						break;

					case DLG_GreyFrame :
						xstyle |= ss_grayframe;
						call create_static_frame;
						break;

					case DLG_WhiteFrame :
						xstyle |= ss_whiteframe;
						call create_static_frame;
						break;

					case DLG_BlackRect :
						xstyle |= ss_blackrect;
						call create_static_frame;
						break;

					case DLG_GreyRect :
						xstyle |= ss_grayrect;
						call create_static_frame;
						break;

					case DLG_WhiteRect :
						xstyle |= ss_whiterect;
						call create_static_frame;
						break;

          case DLG_OwnerButton :
            class = "BUTTON";
            xstyle = xstyle | BS_OWNERDRAW;
						call create_ctrl;

            break;

					case DLG_BitmapStatic :
						class = "STATIC";
						xstyle |= SS_OWNERDRAW;
						goto _bitmapbtn;

					case DLG_BitmapDefine :
					case DLG_BitmapBtn :
						class = "BUTTON";
						if ( menu_item_int( dlg, c_parm, 2 ) )
						{
							def_btn_id = ctrl.id;
							xstyle |= bs_defpushbutton;
						}
						else if ( ctrl.flags & DLGF_DefButton )
						{
							def_btn_id = ctrl.id;
							xstyle |= bs_defpushbutton;
						}
						else
						{
							xstyle = xstyle | bs_pushbutton;
						}

            xstyle |= bs_ownerdraw;

					_bitmapbtn:
						jx = xpos(" ", tstr,1);
						if(!jx)
						{
							jx = svl(tstr) + 1;
						}
						struct TBitmap TB;
						int thn,ohn;

						//DC = GetDC( Frame_Handle );
      			thn = FetchBitmap( 0, copy(tstr,1,jx-1) );
            if(thn)
            {
              ohn = SelectObject( DC, thn );
              GetObject( thn, 24, &TB );
              SelectObject(DC,ohn);
              ctrl.gw = TB.BMWidth;
              ctrl.gh = TB.BMHeight;
              if(copy(tstr,1,1) == '~')
              {
                ctrl.extrahandle = thn;
                ctrl.ExtraFlags = 0x8000;
              }
              else
              {
                DeleteObject(thn);
                ctrl.extrahandle = FetchResource(&thn, 0, copy(tstr,1,jx - 1), rt_bitmap );
                ctrl.extrahandle = LoadResource(thn, ctrl.extrahandle );
                ctrl.ExtraFlags = 0;
              }
              //ReleaseDC( Frame_Handle, DC );

              menu_set_str(dlg, c_parm,2,copy(tstr,jx+1,255) );
              if(!ctrl.w)
                ctrl.w = TB.BMWidth;
              if(!ctrl.h)
                ctrl.h = TB.BMHeight;

                ctrl.w+=4;
                ctrl.h+=4;
              call create_ctrl;
              if(flags & dlg_TabSubDlg)
              {
                SubClass_With_Macro(ctrl.whandle, "DlgButtonProc", "/OD=1/EH=" + str(ctrl.extrahandle) + "/EF=" + str(ctrl.extraflags) +
                        "/GW=" + str(ctrl.gw) + "/GH=" + str(ctrl.gh) + "/T=" + menu_item_str(dlg,c_parm,2) );
              }
            }
						break;

          case DLG_DirButton :
					case DLG_PushButton  :  /* if button */
						class = "BUTTON";
						if ( menu_item_int( dlg, c_parm, 2 ) )
						{
							def_btn_id = ctrl.id;
							xstyle |= bs_defpushbutton;
						}
						else if ( ctrl.flags & DLGF_DefButton )
						{
							def_btn_id = ctrl.id;
							xstyle |= bs_defpushbutton;
						}
						else
						{
							xstyle = xstyle | bs_pushbutton;
						}

						call create_ctrl;
            if(flags & dlg_TabSubDlg)
            {
              SubClass_With_Macro(ctrl.whandle, "DlgButtonProc", "");
            }
						break;


          case dlg_SelectColor :
          {
              class = "BUTTON";
              if ( ctrl.flags & DLGF_DefButton )
              {
                def_btn_id = ctrl.id;
                xstyle |= bs_defpushbutton;
              }
              else
              {
                xstyle = xstyle | bs_pushbutton;
              }

              call create_ctrl;
              if(flags & dlg_TabSubDlg)
              {
                SubClass_With_Macro(ctrl.whandle, "DlgButtonProc", "");
              }

              ctrl.extrahandle = CreateWindowEx(0,"STATIC", "",
                         ws_child | ws_visible | SS_BLACKFRAME,
                         ctrl.x + ctrl.w + 2, ctrl.y,ctrl.h, ctrl.h,
                         main_dlg, unique_id, app_handle, 0);

             SubClass_With_Macro(ctrl.extrahandle, "DlgStaticBitmapProc", "/SCOLOR=1/DLG=" + str(dlg) + "/IX=" + str(c_parm));


              --unique_id;
            break;
          }
					case DLG_RadioButton :
						if(  menu_item_int( dlg, c_parm, 2 ) > 0  ) {
							var_parse_str( '/G=', mstr, c_str1 );
							if(  svl(c_str1) > 0  ) {
								var_parse_int( '/R=', mstr, ll );
								set_global_int( c_str1, ll );
							}
						}
						class = "BUTTON";
						xstyle = xstyle + bs_autoradiobutton;
						call create_ctrl;
						if( menu_item_int( dlg, c_parm, 2 ) )
							SendDlgItemMessage( main_dlg, ctrl.id, bm_setcheck,1, 0 );
						break;


					case DLG_CheckBox :
						class = "BUTTON";
						xstyle = xstyle + bs_autocheckbox;
						call create_ctrl;
						if( menu_item_int( dlg, c_parm, 2 ) )
							SendDlgItemMessage( main_dlg, ctrl.id, bm_setcheck,1, 0 );
						break;

					case DLG_3State :
						class = "BUTTON";
						xstyle = xstyle + bs_auto3state;
						call create_ctrl;
						SendDlgItemMessage( main_dlg, ctrl.id, bm_setcheck, menu_item_int( dlg, c_parm, 2 ), 0 );
						break;


					case DLG_ListTextBox :
						Display_Lines = parse_int('/DISP#=',MStr);
						switch_window( parse_int('/WIN=', mstr) );
						window_attr =  0x90;

            xmenu_count = 0;
            xmenu_start = 0;
						call calculate_list_field;


						int tdc = dc;

						if(dc != 0)
							call release_our_dc;

						ctrl.whandle = Create_MEW_List( "", cur_window,
										ws_child | ws_visible | ws_border | ws_vscroll | ws_tabstop,
										ctrl.x, ctrl.y, ctrl.w, ctrl.h, main_dlg, ctrl.id);

						goto_col(1);

						var_parse_int ('/INCO=', mstr, jx);
						if ( jx )
						{
							SendMessage (ctrl.whandle, WM_COMMAND, 1000, jx);
						}

						if(tdc != 0)
							call get_our_dc;

						Switch_Window( Old_Win );
						break;

					case DLG_ViewTextBox :
						switch_window( parse_int('/WIN=', mstr) );
						int tdc = dc;

						if(dc != 0)
							call release_our_dc;

						ctrl.whandle = Create_MEW_List( "", cur_window,
										ws_child | ws_visible | ws_vscroll | ws_tabstop | ws_hscroll,
										ctrl.x, ctrl.y, ctrl.w, ctrl.h, main_dlg, ctrl.id);

						if(tdc != 0)
							call get_our_dc;

						Switch_Window( Old_Win );
						break;


					case DLG_ListBox :
						int lflags = ctrl.flags >> 16;
						if(parse_int("/INCO=", mstr))
							lflags |= _LB_FLAG_INCSEARCH;

            switch_window ( parse_int('/WIN=', mstr) );
						window_attr =  0x90;

            xmenu_start = Parse_Int( "/SLINE=", mstr );
            xmenu_count = Parse_Int( "/RECS=", mstr );

						call calculate_list_field;

						if(!ctrl.w)
						{
							ctrl.w = (ll * font_width) + 5;
						}
            jx = xmenu_count;

						if(!ctrl.h)
						{
              if(jx < 5)
                jx = 5;
              if(jx > 20)
                jx = 20;
              ctrl.h = (jx * (font_height + 1)) + 5;
						}

						int tdc = dc;

						if(dc != 0)
							call release_our_dc;

            ctrl.whandle = ListBoxCreate( cur_window, xmenu_start, xmenu_count,
										ctrl.x, ctrl.y, ctrl.w, ctrl.h, ctrl.id,
										lflags, 0, main_dlg,
										menu_item_str( dlg, c_parm, 2 ));

            SendMessage( ctrl.whandle, WM_ML2_SETKEYWCMD, parse_int("/INSWCMD=", mstr) , 0);
            SendMessage( ctrl.whandle, WM_ML2_SETKEYWCMD, parse_int("/DELWCMD=", mstr) , 1);
						jx = parse_int("/HSCROLL=", mstr);
						if(jx)
            {
							SendMessage( ctrl.whandle, lb_SetHorizontalExt, jx * font_width, 0 );
            }

						if(tdc != 0)
							call get_our_dc;

						Switch_Window( Old_Win );
						break;


					case DLG_ViewTextBox :
						break;


					case DLG_SubDlg :
					{
            DlgPrepareSubDlg( dlg, c_parm, ctrl )
            //BuildSubDlg( dlg, c_parm, ctrl )
						break;
					}

					case Dlg_TabBar :
          {
						class = "SysTabControl32";
            xstyle |= tcs_tabs | tcs_multiline;
//            if(ctrl.flags & dlgf_TabbarOwnerDraw)
//            {
              xstyle |= TCS_OWNERDRAWFIXED;
//            }
						call create_ctrl;

            Set_Global_Int( _TC_COUNT + hex_str(ctrl.whandle), 0);
            if(parse_int("/IL=", mstr))
            {
              ctrl.extrahandle = ImageList_Create( 15,15,ILC_MASK, 10, 20 );
              ImageList_SetBkColor( ctrl.extrahandle, -1 /*GETSYSCOLOR(COLOR_BTNTEXT)*/);
              if(ctrl.extrahandle)
              {
                SendMessage( ctrl.whandle, TCM_SETIMAGELIST, 0, ctrl.extrahandle );
              }
            }
            SubClass_With_Macro( ctrl.whandle, "DlgTabProc", "/DLG=" + str(dlg) );
						break;
          }

          case Dlg_TreeList :
            int tflags = ctrl.flags >> 16;
            If (parse_int ("/INCO=", mstr) )
              tflags |= _TREE_FLAG_INCSEARCH;

            switch_window ( parse_int('/WIN=', mstr) );
            window_attr =  0x90;        // make hidden, system

            xmenu_start = Parse_Int( "/SLINE=", mstr );
            xmenu_count = Parse_Int( "/RECS=", mstr );


            //call calculate_list_field;

//            if(!ctrl.w)
//            {
//              ctrl.w = (ll * font_width) + 5;
//            }
            jx = xmenu_count;

						if(!ctrl.h)
						{
              if(jx < 5)
                jx = 5;
              if(jx > 20)
                jx = 20;
              ctrl.h = (jx * (font_height + 1)) + 5;
						}

						int tdc = dc;

						if(dc != 0)
							call release_our_dc;

            ctrl.whandle = Tree_Create ( cur_window, xmenu_start, xmenu_count,
										ctrl.x, ctrl.y, ctrl.w, ctrl.h, ctrl.id,
                    tflags, main_dlg,
										menu_item_str( dlg, c_parm, 2 ));

            if ( Parse_Str ("/SIMG=", mstr) != "") {
              Tree_Images (ctrl.whandle, parse_str ( "/NIMG=", mstr), Parse_Str( "/SIMG=", mstr ), "");
            }
            Tree_SetKeys ( ctrl.whandle, parse_int("/INSWCMD=", mstr), parse_int("/DELWCMD=", mstr), 0);
            Tree_SetEdit ( ctrl.whandle, Parse_Int( "/EDWCMD=", mstr ));

						if(tdc != 0)
							call get_our_dc;

						Switch_Window( Old_Win );
            break;

#ifdef _NoMewTools

					case DLG_BitmapDefine :
					case DLG_BitmapStatic :
					case DLG_BitmapBtn :
						{
							int name_offset = 0,
									oem_flag = 0;
              jx = 0;
							tstr = menu_item_str(dlg, c_parm, 2 );
							jy = xpos(" ", tstr,1);
							if(!jy)
							{
								jy = max_line_length;
							}
							else
							{
								jx |= MEWBTN_TEXTANDBITMAP;
							}
							name_offset = xpos("^",tstr, 1 );
							if(!name_offset || (name_offset > jy))
							{
								name_offset = 1;
							}
							else
							{
								++name_offset;
							}

							tstr = copy(tstr, name_offset, jy - 1 );
              name_offset = 1;

							if (str_char(tstr,1) == "~")
							{
								tstr = copy(tstr, 2,max_line_length);
								oem_flag = 1;
                name_offset = 2;
							}

							if ( menu_item_int( dlg, c_parm, 2 ) )
							{
								def_btn_id = ctrl.id;
								jx |= MEWBTN_DEFPUSHBUTTON;
								xstyle |= bs_defpushbutton;
							}
							else if ( ctrl.flags & DLGF_DefButton )
							{
								def_btn_id = ctrl.id;
								jx |= MEWBTN_DEFPUSHBUTTON;
								xstyle |= bs_defpushbutton;
							}
							else
							{
								xstyle |= bs_pushbutton;
							}
							if ( ctrl.flags & DLGF_BitmapTgl )
							{
								xstyle |= MEWBTN_TOGGLEBUTTON;
							}
							if( tt == DLG_BitmapStatic )
							{
								jx |= MEWBTN_STATICBUTTON | MEWBTN_SIZETOBITMAP;
							}
							else
							{
								jx |= MEWBTN_PUSHBUTTON | MEWBTN_SIZETOBITMAP;
							}

              if( val( name_offset, copy(tstr,name_offset,255) ) != 0 )
							{
								if (oem_flag) {
									ctrl.whandle = BuildMEWComboButton( main_dlg, MEWBTN_RT_WIN31OEM,
													tstr,
													copy(menu_item_str( dlg, c_parm, 2 ),jy + 1,max_line_length),
													xstyle, jx,
													ctrl.id, ctrl.x, ctrl.y, ctrl.w, ctrl.h,
													8,0,
													dfont,
													0,0,0 );
								} else {
									ctrl.whandle = BuildMEWComboButton( main_dlg, MEWBTN_RT_RESNAME,
													copy(menu_item_str( dlg, c_parm, 2 ),1,jy - 1),
													copy(menu_item_str( dlg, c_parm, 2 ),jy + 1,max_line_length),
													xstyle, jx,
													ctrl.id, ctrl.x, ctrl.y, ctrl.w, ctrl.h,
													8,0,
													dfont,
													0,0,0 );
								}
							}
							else
							{
								if (oem_flag) {
                  ctrl.whandle = BuildMEWComboButtonInt( main_dlg, MEWBTN_RT_WIN31OEM,
													name_offset,
													copy(menu_item_str( dlg, c_parm, 2 ),jy + 1,max_line_length),
													xstyle, jx,
													ctrl.id, ctrl.x, ctrl.y, ctrl.w, ctrl.h,
													8,0,
													dfont,
													0,0,0 );
								} else {
									ctrl.whandle = BuildMEWComboButtonInt( main_dlg, MEWBTN_RT_RESID,
													name_offset,
													copy(menu_item_str( dlg, c_parm, 2 ),jy + 1,max_line_length),
													xstyle, jx,
													ctrl.id, ctrl.x, ctrl.y, ctrl.w, ctrl.h,
													8,0,
													dfont,
													0,0,0 );
								}
							}
						}
            break
#endif

					default :
					}
				}

				struct_to_str(tstr, ctrl );
				menu_set_str(dlg, c_parm,3,tstr );

				if( ctrl.flags & DLGF_Disable )
				{
					EnableWindow( ctrl.whandle, false );
					tt = -1;
				}

				if( svl(history_str) > 0)
				{

					int ic = 0;

					mstr = global_str( history_str + str(ic) );
					if( mstr != "" )
					{
						SendDlgItemMessageStr( main_dlg, ctrl.id, cb_addstring, 0, mstr );
					}

					for( ic = parse_int('/#=', global_str(history_str)); ic > 0; ic--)
					{
						mstr = global_str( history_str + str(ic) );

						if( mstr != "" )
						{
							SendDlgItemMessageStr( main_dlg, ctrl.id, cb_addstring, 0, mstr );
						}
					}
					if ( (tt == DLG_Text))
					{
						SetDlgItemText( main_dlg, ctrl.id, menu_item_str( dlg, c_parm, 2 ) );
					}
				}
				menu_set_int( dlg, c_parm, 3, ctrl.id );

        tstr = parse_str( "/SUBCLASS=", menu_item_str(dlg,c_parm,1));
        if(svl(tstr))
        {
          mstr = "";
          if(jx = xpos(" ", tstr, 1))
          {
            mstr = copy(tstr,jx+1,255);
            tstr = copy(tstr,1,jx-1);
          }
          SubClass_With_Macro( ctrl.whandle, tstr, "/DLGHANDLE=" + str(main_dlg) + "/ID=" + str(ctrl.id) + mstr );
        }

				++C_Parm;
			}

		call release_our_dc;

		if(flags & dlg_TabSubDlg)
		{
      mstr = parse_str( "/HOOK=", misc );
      if ( mstr == "" ) {
        mstr = "DlgMessageProc";
        tstr = "";
      } else {
        if (jx = xpos(" ",mstr,1)) {
          tstr = copy(mstr, jx + 1, 255);
          mstr = copy(mstr, 1, jx - 1);
        }
      }
      SubClass_With_Macro(main_dlg, mstr,"/FLAGS=" + str(flags) + "/DLG=" + str(dlg) + tstr +
        "/H=" +  helpindex  + misc);
		}


		if(def_btn_id)
			SetDefaultButton( main_dlg, def_btn_id );

		return( main_dlg );


	get_our_dc:
		dc = GetDc( main_dlg );
		Selectobject( dc, dfont );

		ret;

	release_our_dc:
		ReleaseDC( main_dlg, dc );
		dc = 0;
		ret;

	create_ctrl:
		int tdc = dc;

		if(dc != 0)
			call release_our_dc;
		ctrl.whandle = Create_MEW_Ctrl( class, tstr,
								xstyle,
                ctrl.x,
								ctrl.y,
								ctrl.w,
								ctrl.h,
								main_dlg,ctrl.id,
								app_handle,  0
							);
		if(tdc != 0)
			call get_our_dc;
		ret;

  create_ctrl_int:
		int tdc = dc;

  //  make_message(str(icon_id));
		if(dc != 0)
			call release_our_dc;
    ctrl.whandle = CreateMEWCtrlInt( class, icon_id,
								xstyle,
								ctrl.x,
								ctrl.y,
								ctrl.w,
								ctrl.h,
								main_dlg,ctrl.id,
								app_handle,  0
							);
    if(tdc != 0)
			call get_our_dc;
		ret;


	create_keycode:
		{
			if((key1 == 0) && (key2 == 0))
			{
				tstr = '';
			}
			else
			{
				tstr = make_key_name( make_word( key1, key2 ) );
			}
		}
		ret;

  Calc_Xmenu_Count:
		mark_pos;
		eof;
		xmenu_count = c_line;
		if(  c_col == 1  ) {
			--xmenu_count;
		}
		goto_mark;
		ret;

  Calculate_List_Field:
		mark_pos;
    if ( !xmenu_start)
    {
      xmenu_start = 1;
      tof;
    }
    else
    {
      goto_line (xmenu_start);
    }
    if ( !xmenu_count)
    {
      call calc_xmenu_count;
    }

		ll = 0;
		if( !parse_int("/W=", mstr) ) {
      while(  NOT( at_eof) && (c_line < (xmenu_start + xmenu_count))  ) {
				jx = length(get_line);
				if(  jx > ll  ) {
					ll = jx;
				}
				down;
			}
		}
		goto_mark;

		if(  at_eof  ) {
			goto_col(1);
			if(  at_eof  ) {
				goto_line( c_line - 1 );
			}
		}

		++ll;
		ret;

  Create_Static_Frame:
			class = "STATIC";
			ctrl.x-=2;
			ctrl.w+=2;
			ctrl.y-= (line_height / 3);
			ctrl.h+= ((line_height / 3) * 2) - 2;
			call create_ctrl;
			ret;

}  // DlgBuild

void DlgSetFields( int dlg )
{
	int jx,jy, field_count = menu_count(dlg);
	str mstr[max_line_length];
	struct DlgCtrl ctrl;
	int main_dlg;
	int tr = refresh;
	int tw = cur_window;
	int tv;
	refresh = false;

  DlgSaveRetStr( false );

	mstr = menu_item_str( dlg, 1, 3 );
	str_to_struct( ctrl, mstr );
	main_dlg = ctrl.whandle;

	for( jx = 2; jx <= field_count; jx++ )
	{
		mstr = menu_item_str( dlg, jx, 3 );
		str_to_struct( ctrl, mstr );
		switch ( ctrl.ctrltype )
		{
			case DLG_Text :
			case DLG_RealNumber :
      case DLG_MacroBtnStr :
				if ( ctrl.flags & DLGF_GetTextFromWin )
				{
					//MessageBox(0, 'Starting Text Store', 'Test Begin', mb_ok | mb_iconexclamation | mb_systemmodal );
					jy = parse_int("/WID=", menu_item_str(dlg,jx,1) );
					if( switch_win_id(jy))
					{
						tof;
						str_block_begin;
						eof;
						delete_block;
						int bhandle = GlobalAlloc( gmem_MoveAble, 0xffff );
						if(  bhandle )
						{
							jy = globallock( bhandle );
							if(jy)
							{
								int len = GetDlgItemTextPtr( main_dlg, ctrl.id, jy, 0x7fff );

                // JKP - 9/11/95 4:13PM fixed problem with NT and zero length
//                int len = GetWindowTextLength (ctrl.whandle);
//                if ( len )
//                {
//                  len = sendmessage( ctrl.whandle, WM_GETTEXT, 0xFFFE, jy );
//									if(len == 0)
//									{
//											MessageBox(0, 'Len 3 Failed!', 'Test Error', mb_ok | mb_iconexclamation | mb_systemmodal  );
//									}
//                }
//								else
//								{
//									MessageBox(0, 'Len 2 Failed!', 'Test Error', mb_ok | mb_iconexclamation | mb_systemmodal  );
//								}
								GlobalUnlock( bhandle );
                if ( len )
                {
                  BufferToText( bhandle );
                }
							}
							else
							{
								MessageBox(0, 'Global Unlock 4 Failed!', 'Text Error', mb_ok | mb_iconexclamation | mb_systemmodal  );
							}
							GlobalFree( bhandle );
						}
						else
						{
							MessageBox(0, 'Global Alloc 1 Failed!', 'Text Error', mb_ok | mb_iconexclamation  | mb_systemmodal );
						}
						switch_window( tw );
					}
					else
					{
						MessageBox(0, 'Switch Window 5 Failed!', 'Text Error', mb_ok | mb_iconexclamation | mb_systemmodal  );
					}
				}
				else
				{
					GetDlgItemText( main_dlg, ctrl.id, mstr, max_line_length );
					menu_set_str( dlg, jx, 2, mstr );
				}
				return_str = mstr;
				call do_history;

				break;

			case DLG_Integer :
				GetDlgItemText( main_dlg, ctrl.id, mstr, 1023 );
				tv = 0;
				val( tv, mstr );
				menu_set_int( dlg, jx, 2, tv);
				call do_history;
				break;

      case DLG_Choice : {
        str t_str;
				menu_set_int( dlg, jx, 2,
				SendDlgItemMessage( main_dlg, ctrl.id, cb_getcursel, 0, 0) + 1);
        SendDlgItemMessageStr( main_dlg, ctrl.id, cb_getlbtext, menu_item_int(dlg, jx, 2) - 1, t_str);
        menu_set_str(dlg, jx, 2, t_str);
				break;
      }

			case DLG_RadioButton :
			case DLG_CheckBox :
			case DLG_3State :
				menu_set_int( dlg, jx, 2, IsDlgButtonChecked( main_dlg, ctrl.id ));
				break;

			case DLG_ListTextBox :
				switch_window( parse_int("/WIN=", menu_item_str( dlg, jx, 1 )));
				menu_set_int( dlg, jx, 3, c_line );
				break;

		}
	}

	if (  cur_window != tw )
	{
		switch_window(tw);
	}
	refresh = tr;
  DlgSaveRetStr( true );
	return();

do_history:
	mstr = parse_str("/HISTORY=", menu_item_str( dlg, jx, 1 ) );
	if( mstr != "" )
	{
		rm("HISTORY_LIST /M=1/HISTORY=" + mstr);
	}
	ret;

}



// This macro handles message processing for integer text controls with
// spin buttons.
int DlgSpinProc( int &retval, int window, message, wparam, lparam, str parms ) no_break
{
	int result = 0;
  if( message == WM_GET_SPINWIN )
  {
    result = 1;
    retval = parse_int( "/SPINW=", parms );
  }
  else
	switch(message)
	{
    case WM_SHOWWINDOW :
      ShowWindow( parse_int("/SPINW=", parms), wparam );
      break;

		case WM_VSCROLL :
			str tstr[30];
			int tv = 0;
			int minint,maxint;

			if(getfocus() != window)
				SetFocus(window);

			var_parse_int("/MIN=", parms, minint );
			var_parse_int("/MAX=", parms, maxint );

			GetWindowText( window, tstr, 29 );
			val(tv,tstr);

			switch ( wparam )
			{
				case  SB_LINEUP :
					if( tv < maxint )
						++tv;
					break;

				case  SB_LINEDOWN :
					if(tv > minint )
						--tv;
					break;
			}
			SetWindowText( window, str( tv ) );
      SendMessage( window, EM_SETSEL, 0, -1 );
			result = 1;
			break;
	}
	return(result);
}

int DlgRunStrMacro( int dlg, int window, str cmdline  )
{
	int jx = XPos('/M=', cmdline, 1 );
	if(  jx  ) {
/* Check to see if command line parameters already exist in the macro name.  If
so, don't add a space between macro name and the params we are adding */
		cmdline = Copy(cmdline,jx + 3, 255);
		if(  (XPos(' ',cmdline,1) == 0)  ) {
			cmdline = cmdline + ' ';
		}
    DlgSaveRetStr( false );
		str mstr;
		GetWindowText(window, mstr, 254 );
		return_str = mstr;
		jx = return_int;
		rm(cmdline + "/DLGHANDLE=" + str(window) + "/DATAHANDLE=" + str(dlg) );
		if(  return_int > 0  ) {
			mstr = return_str;
			SetWindowText( window, mstr);
		}
		return_int = jx;
    DlgSaveRetStr( true );
	}
	return(0);
}
 
global
{
	int DlgPopupFocus 		"~DlgPopupFocus";
	int DlgPrevDefaultBtn "~DlgPrevDefaultBtn";
}

int DlgPopupBtnProc( int &retval, int window, message, wparam, int lparam, str parms ) no_break
{
	int result = 0;
//  msglog( 1, "DlgPopupBtnProc", window, message, wparam, lparam  );
	if(message == WM_TRIGGER_POPUP)
	{
		int jx = parse_int("/HN=", parms);
		SetFocus(jx);
		SendMessage( jx, WM_TRIGGER_POPUP, 0, 0 );
		result = 1;
	}
	else
	{
		switch ( message )
		{
			case WM_KILLFOCUS :
				SendMessage(parse_int("/HN=", parms),EM_SETSEL, 0, 0 );
				break;

			case  WM_SETFOCUS :
        SendMessage(parse_int("/HN=", parms),EM_SETSEL, 0, -1 );
				break;
		}
	}
	return(result);
}

int DlgPopupProc( int &retval, int window, message, wparam, lparam, str parms ) no_break
{
	int result = 0;

	if(message == WM_TRIGGER_POPUP)
	{
		if(parse_int("/K=", parms))
		{
			int dlg = parse_int("/DLG=", parms );
			int n 	= parse_int("/#=", parms );

			menu_set_str ( dlg, n, 2,
				Set_Keycode(menu_item_str(dlg,n,2), GetParent(window),
					"", parse_int ("/FLAGS=", parms) ));
			SetWindowText( window, parse_str("/KL=",menu_item_str(dlg,n,2) ));
		}
		else
		{
			DlgRunStrMacro( parse_int("/DLG=", parms), window, parms );
		}
		SetFocus( getDlgItem(getparent(window),parse_int("/CID=", parms)));
    SendMessage( window, EM_SETSEL, 0, -1 );
	}
	else
	{
		//msglog( 1, "DlgPopupProc", window, message, wparam, lparam  );
		switch(message)
    {
      case WM_ENABLE :
        EnableWindow (GetDlgItem (GetParent (window), Parse_Int( "/CID=", parms)), wparam );
        result = 1;
        retval = 0;
        break;

      case WM_SHOWWINDOW :
        if ( !lparam) {                 // Called by ShowWindow
          if ( wparam)
          {
            ShowWindow (GetDlgItem (GetParent (window), Parse_Int( "/CID=", parms)), SW_SHOW)
          }
          else
          {
            ShowWindow (GetDlgItem (GetParent (window), Parse_Int( "/CID=", parms)), SW_HIDE);
          }
        }
        result = 1;
        retval = 0;
        break;

			case WM_SETFOCUS :
				SetFocus( getDlgItem(getparent(window),parse_int("/CID=", parms)));
				result = 1;
				retval = 0;
				break;

			case WM_LBUTTONDOWN :
				SetFocus( getDlgItem(getparent(window),parse_int("/CID=", parms)));
				result = 1;
				retval = 0;
				break;

			case WM_KEYDOWN :
				if( (wparam == vk_space) || (wparam == vk_down))
				{
					PostMessage( getparent(window), WM_COMMAND, parse_int("/CID=", parms ), 0 );
				}
				result = 1;
				retval = 1;
				break;

			case WM_LBUTTONDBLCLK :

				PostMessage( getparent(window), WM_COMMAND, parse_int("/CID=", parms ), 0 );
				result = 1;
				retval = 1;
				break;


			case WM_LBUTTONUP :
			case WM_KEYUP :
			case WM_CUT :
			case WM_COPY :
			case WM_PASTE :
					result = 1;
					retval = 1;
					break;

			case WM_GETDLGCODE :
					retval = 0;
					result = 1;
					break;

		}
	}
	return(result);
}

str double_slashes(str t_str) {
/*******************************************************************************
                                Multi-Edit MACRO

 NAME: double_slashes()

 RETURNS: the converted string

 DESCRIPTION: scans t_str for any slash characters and adds a slash for any
              found.  Useful for building a macro command line from strings
              of unknown value that may have slash characters

 PARAMETERS: t_str is the string to be converted

*******************************************************************************/
  int t_int = 1;

  while (t_int = xpos("/", t_str, t_int)) {
    t_str = str_ins("/", t_str, ++t_int++);
  }
  return(t_str);
}


#define _dlg_Result "~DLG_RES_"

void DlgKillSubDlg( int Dlg, int Res, str Parms )
{
//DebugLog( 1, "DlgKillSubDlg", "Closing %d... %s|", Dlg, Parms );
  str TStr = Parse_Str( "/BM=", Parms );

  if ( Dlg ) {

    int WHandle = DlgGetWhandle( Dlg );

    if ( WHandle ) {
      DlgSetFields( Dlg );

//      str TStr = Parse_Str( "/BM=", Parms );

      if ( Svl( TStr ) ) {
        DlgSaveRetStr( false );
        Rm( TStr + " /M=2/DLG=" + Str( Dlg ) + "/RES=" + Str( Res ) );
        DlgSaveRetStr( true );
      }
      Set_Global_Int( _dlg_Result + Hex_Str( WHandle ), Res );
      Destroy_MEW_Dlg( DlgGetWhandle( Dlg ) );
    }
    DlgKill( Dlg );
  }
  // Special cleanup for ResWin dialogs
  if ( Svl( TStr ) ) {
    Rm( TStr + " /M=3" );
  }
}  // DlgKillSubDlg

void DlgCleanUp( int dlg, window )
{
	int jx,field_count = menu_count(dlg);
	str mstr[max_line_length];
	struct DlgCtrl ctrl;
  Set_Global_Str( _DLG_HELP + str(window), "");

	for( jx = 2; jx <= field_count; jx++ )
	{
		mstr = menu_item_str( dlg, jx, 3 );
		str_to_struct( ctrl, mstr );

		switch ( ctrl.ctrltype )
		{
			case Dlg_BitmapBtn :
				if((Ctrl.ExtraFlags & 0x8000) && Ctrl.ExtraHandle)
					DeleteObject(Ctrl.ExtraHandle);
				break;

      case Dlg_SubDlg :
      {
        DlgKillSubDlg( parse_int("/DLG=", menu_item_str(dlg,jx,1)),
                Global_Int(_DLG_RESULT + hex_str(window)),
                menu_item_str(dlg,jx,1));

//        if(dlg2)
//        {
//          DlgSetFields( dlg2 );
//          str tstr = parse_str("/BM=", menu_item_str(dlg,jx,1));
//          if(svl(tstr))
//          {
//            DlgSaveRetStr( false );
//            rm(tstr + " /M=2/DLG=" + str(dlg2) + "/RES=" + str(Global_Int(_DLG_RESULT + hex_str(window))));
//            DlgSaveRetStr( true );
//          }
//          Set_Global_Int(_DLG_RESULT + hex_str(ctrl.whandle), Global_Int(_DLG_RESULT + hex_str(window)));
//          Destroy_MEW_Dlg( ctrl.whandle );
//          DlgKill(dlg2);
//        }
        break;
      }
      case Dlg_TabBar :
      {
        int jy,tc;
        tc = Global_Int( _TC_COUNT + hex_str(ctrl.whandle));
        for(jy=1;jy<=tc;jy++)
        {
          Set_Global_Str( _TC_ITEM + hex_str(ctrl.whandle) + "#" + str(jy), "");
        }
        Set_Global_Int( _TC_COUNT + hex_str(ctrl.whandle),0);

        break;
      }
		}
	}
}


void DlgShowTabPanel( int Window, TabWin, Num, Hide, str Parms )
/******************************************************************************
															 Multi-Edit Macro
															 22-Aug-97  13:07

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{

  int tid;
  int ofocus = GetFocus();
  struct TC_ITEM tcitem;

  tcitem.mask = TCIF_PARAM;
  sendmessage( tabwin, TCM_GETITEM, num, &tcitem );

  tid = tcitem.lparam;


  int wh = Parse_Int("/WH=", Global_Str( _TC_ITEM + hex_str(tabwin) + "#" + str(tid)));

  if(hide & 1)
  {
    if(wh)
      ShowWindow( wh, SW_HIDE );
  }
  else
  {
    int dlg = parse_int("/DLG=", parms);
    int c_parm = parse_int("/#=", Global_Str( _TC_ITEM + hex_str(tabwin) + "#" + str(tid)));
    if(!wh)
    {
      if(c_parm)
      {
        struct DlgCtrl ctrl;
        str mstr[1024] = menu_item_str( dlg,  C_Parm, 3);
        Str_To_struct( ctrl, mstr );
        BuildSubDlg( dlg, c_parm, ctrl )
        Struct_To_Str( mstr, ctrl );
        menu_set_str(dlg, c_parm, 3, mstr);
        wh=ctrl.whandle;
        SendMessage( wh,wm_command,DLG_WCMD_INIT,0);

      }
    }
    if(wh)
    {
      struct TWINDOWPLACEMENT tr;
      tr.length = sizeof(tr);

      GetWindowPlacement(tabwin,&tr);
      SendMessage(tabwin, TCM_ADJUSTRECT, 0, &tr.RCNormPos_Left);

      tr.flags = 0;
      tr.ShowCmd = SW_SHOWNORMAL;
      SetWindowPlacement(wh, &tr );

      if(hide & 2)
      {
        SetFocus(wh);
      }
      else
      if(hide & 4)
      {
        if(oFocus != tabwin)
            SetFocus(wh);
      }
      else
      {
         if(oFocus == tabwin)
            SetFocus(tabwin);
      }
      str tstr =Parse_Str("/H=", Global_Str( _TC_ITEM + hex_str(tabwin) + "#" + str(tid)));
      if(tstr!="")
      {
        HelpLink_String = tstr;
        SendMessageStr( window, wm_MEW_DlgSetHelp, 0, tstr );
      }
//      else
//      {
//        HelpLink_String =  parse_str("/H=", parms );
//      }
    }
  }
}  // DlgShowTabPanel

int DlgTabNumToId( int Tab_Win, int Tab_num )
{
  struct TC_ITEM tcitem;
  tcitem.mask = TCIF_PARAM;
  SendMessage(Tab_Win, TCM_GETITEM, Tab_Num, &tcitem );
  return(tcitem.lparam);
}

int DlgGetCurrentTabId( int tab_win )
{
  int tc = SendMessage(tab_win, TCM_GETCURSEL, 0, 0 );
  if(tc != -1)
  {
    tc = DlgTabNumToId( tab_win, tc );
  }
  return(tc);
}

int DlgTabIdToNum( int Tab_Win, int Tab_Id )
{
  struct TC_ITEM tcitem;
  int tc = SendMessage(Tab_Win, TCM_GETITEMCOUNT, 0, 0 );
  int jx;
  for(jx = 0;jx < tc;jx++)
  {
    tcitem.mask = TCIF_PARAM;
    SendMessage(Tab_Win, TCM_GETITEM, jx, &tcitem);
    if(tcitem.lparam == tab_id)
    {
      return(jx);
    }
  }
  return(-1);
}

int DlgActivateTab( int Dlg, int Tab_Ctrl, int Tab_Id )
/******************************************************************************
															 Multi-Edit Macro
															 22-Aug-97  12:59

	Function: `description`
	Entry   : `entry`

              Tab_id is the tab identifier, OR the sequential tab number if tab_id & 0x00020000

	Exit    : `exit`
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Main_Dlg = DlgGetWHandle( Dlg );
  int OldTabNo = SendDlgItemMessage( Main_Dlg, tab_ctrl, tcm_GetCurSel, 0, 0 );
  int showflags = 0;
  int is_seq = false;
  int NewTabNo;

  struct TC_ITEM tcitem;

  if(tab_id & 0x00010000)
      showflags = 2;

  if(tab_id & 0x00020000)
      is_seq = true;

  if(tab_id & 0x00040000)
      showflags |= 4;

  tab_id &= 0x0000ffff;



  if ( tab_id > 100 ) {

    int Tx = DlgIdToSeq( Dlg, tab_id );

    if ( Tx ) {
      tab_id = Parse_Int( "/TN=", Menu_Item_Str( Dlg, Tx, 1 ) );
    }
  }

  if(is_seq)
  {
    NewTabNo = tab_id;
  }
  else
  {
    NewTabNo = DlgTabIdToNum( GetDlgItem(main_dlg, tab_ctrl), tab_id );
  }
  if ( OldTabNo != NewTabNo ) {
    int ct = SendDlgItemMessage( main_dlg, tab_ctrl, TCM_GETITEMCOUNT,0, 0);
    if((newTabNo >= ct) || (newTabNo < 0))
       return(0);
		// Hide current panel
    DlgShowTabPanel( Main_Dlg, GetDlgItem( Main_Dlg, tab_ctrl), OldTabNo, true,
				"/DLG=" + Str( Dlg ) );
		// Show new panel
    SendDlgItemMessage( Main_Dlg, tab_ctrl, tcm_SetCurSel, NewTabNo, 0 );

//    make_message(str(showflags));

    DlgShowTabPanel( Main_Dlg, GetDlgItem( Main_Dlg, tab_ctrl ), NewTabNo, showflags,
				"/DLG=" + Str( Dlg ) );
	}
  else
  {
    if(showflags == 2)
    {
      int wh = Parse_Int("/WH=", Global_Str( _TC_ITEM + hex_str(GetDlgItem( Main_Dlg, tab_ctrl )) + "#" + str(tab_id)));
      SetFocus(wh);
    }
  }
  return ( 1 );

}  // DlgActivateTab

int DlgRemoveTab( int ParentDlg, int Tab_Ctrl, int Tab_Id )
{
  int MainWin = DlgGetWHandle( ParentDlg );
  int TabWin = GetDlgItem( MainWin, Tab_Ctrl );

  str TStr[ 1000 ] = Global_Str( _tc_Item + Hex_Str( TabWin ) + "#" + Str( Tab_Id ) );

  int tn = DlgTabIdToNum( tabwin, tab_id );

  g_RwCurrentTab = DlgGetCurrentTabId( TabWin );
  if(tn != -1)
  {
    int dlg;
    SendMessage(tabwin, TCM_DELETEITEM, tn, 0 );
    dlg = parse_int("/DLG=", tstr);
//DebugLog( 1, "DlgRemoveTab", "Closing %d... %s|", Tn, TStr );
//    if(dlg)
//    {

      int cparm = parse_int("/#=", tstr );
      struct dlgctrl ctrl;

      DlgKillSubDlg( dlg, 0, Menu_Item_Str(parentdlg,cparm,1));

      tstr = Menu_Item_Str(parentdlg, cparm, 3 );
      str_to_struct(ctrl, tstr );
      ctrl.whandle = 0;
      ctrl.ctrltype = dlg_Removed;
      struct_to_str(tstr, ctrl );
      Menu_Set_Item( parentDlg, cparm, "", "", tStr, dlg_removed, 0, ctrl.id );
//    }
    --tn;
    if(tn < 0)
        tn = 0;
    DlgActivateTab( parentdlg,tab_ctrl, tn | 0x00020000 );
  }

  Set_Global_Str( _tc_Item + Hex_Str( TabWin ) + "#" + Str( Tab_Id ), "" );
  PostMessage( MainWin, wm_TabRemoved, Tab_Ctrl, Tab_Id );
  return ( True );

}  // DlgRemoveTab

str DlgGetSubDlgInfo( int Dlg, int Window, int TabCtrl, int TabId )
/******************************************************************************
															 Multi-Edit Macro
															 20-Aug-97  13:25

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	str Result;

	int TabWin;

	if ( Dlg ) {
  	Window = DlgGetWHandle( Dlg );
	}
  TabWin = GetDlgItem( Window, TabCtrl );

  if ( TabId == -1 ) {
    TabId = SendMessage( TabWin, tcm_GetCurSel, 0, 0 );
    struct TC_ITEM tcitem;
    tcitem.mask = TCIF_PARAM;
    SendMessage( tabwin, tcm_getitem, TabId, &tcitem );
    TabId = tcitem.lparam;
	}
  Result = Global_Str( _tc_Item + Hex_Str( TabWin ) + "#" + Str( TabId ) );
	return ( Result );

}  // DlgGetSubDlgInfo


int DlgButtonProc( int &retval, int window, message, wparam, lparam, str parms ) no_break
{
  switch ( message ) {
    case BM_SETSTYLE :
      if(parse_int("/OD=", parms))
      {
        return(1);
      }
      break;

    case WM_GETDLGCODE :
        if(parse_int("/OD=", parms))
        {
          if(GetDefaultButton(GetParent(window)) == GetMenu(window))
          {
            retval = DLGC_DEFPUSHBUTTON;
            return(true);
          }
        }
        break;

    case WM_KEYDOWN :
      if(wparam == VK_RETURN)
      {
        SendMessage( window, BM_CLICK, 0, 0 );
      }
      break;

   case WM_SETFOCUS :
      if(parse_int("/OD=", parms))
      {
        SetDefaultButton( Getparent(window), GetMenu(window));
      }
    break;


  }

  return(false);
}

int DlgTabProc( int &retval, int window, message, wparam, lparam, str parms ) no_break
{
  switch ( message ) {
    case wm_command :
      if(( wparam & 0xffff) >= 30100)
      {
        DlgRemoveTab( parse_int("/DLG=", parms), GetDlgCtrlId( window ), (wparam & 0xffff) - 30100 );
      }
      else
      {
        if((wparam & 0xffff) >100)
        {
          PostMessage( GetParent( window ), wm_command, wparam, 0 );
        }
      }
      break;
    break;


  }

  return(false);
}



int DlgMessageProc( int &retval, int window, message, wparam, lparam, str parms ) no_break
{
	int j;
	int result = 0;
	int modeless = parse_int("/M=", parms);
  int destroy_flag = 0;
  struct wm_Command_Struct wms;

	switch(  message )
	{
//    case DM_GETDEFID :
//      if(GetParent(GetFocus()) != window)
//      {
//        str tstr;
//        GetClassName( GetFocus(), tstr, 255);
//        if(caps(tstr) == "BUTTON")
//        {
//          retval = Make_Long( GetMenu(GetFocus()),DC_HASDEFID);
//          result = 1;
//        }
//      }
//      break;

    case wm_showwindow :
      break;

    case WM_SYSKEYDOWN :
    case WM_KEYDOWN :
      switch ( wparam ) {
        case VK_TAB :
        {
          int tc = parse_int("/TC=", parms);
          int p = parse_int("/PDLG=", parms);
          int tw = tc;

          if(!tc)
          {
            int c_parm = 1;
            int dlg;
            Var_Parse_Int( "/DLG=", Parms, Dlg );
            int Field_Count = Menu_Count( Dlg );

            while ( C_Parm <= Field_Count ) {
              switch ( Menu_Item_Int( dlg, c_parm, 1)) {
                case DLG_TabBar :
                {
                  tc = GetDlgItem(window, menu_item_int( dlg, c_parm, 3 ));
                  tw = tc;
                  p = dlg;
                  c_parm = field_count;
                  break;
                }
              }
              ++C_Parm;
            }
          }

          if(tc)
          {
            int ic = SendMessage( tw, TCM_GETITEMCOUNT, 0, 0 );
            int ct = SendMessage( tw, TCM_GETCURSEL, 0, 0 );

            if( GetKeyState( vk_control) & 0xfff0)
            {
              if(GetKeyState( vk_shift) & 0xfff0)
              {
                --ct;
              }
              else
              {
                ++ct;
              }
              if(ct < 0)
                  ct = ic - 1;

              if(ct >= ic)
                  ct = 0;

              DlgActivateTab( p, GetDlgCtrlId(tc), ct | 0x00060000 );
            }
          }
        }
        break;

        case VK_RETURN :
        {
//          messagebeep(0);
          int tx = GetDefaultButton(window);
          if(tx)
          {
//            int tw = DlgGetWHandle(parse_int("/PDLG=", parms));
//            if(!tw)
                tw = window;
            PostMessage(tw, WM_COMMAND, tx, 0 );
            result = 1;
            retval = 0;
          }
          break;
        }
      }

      break;

    case WM_NEWACTIVEMDI:
    {
      call Process_MDIACTIVATE;
      break;
    }

    case WM_ACTIVATE :
      if ( Modeless ) {

        int Dlg = Parse_Int( "/DLG=", Parms );
        int ActiveWindow = Window_Id;

        if ( (WParam & 0xffff) == 0 ) {
          if ( Global_Str( "!DLG_DEACT_MSTR" + Str( Dlg ) ) != "" ) {
            Rm( Global_Str( "!DLG_DEACT_MSTR" + Str( Dlg ) ) + "/DEACTIVE=1" );
            Switch_Win_Id( ActiveWindow );
          }
        }
				else {
          if ( Global_Str( "!DLG_ACT_MSTR" + Str( Dlg ) ) != "" ) {
            Rm( Global_Str( "!DLG_ACT_MSTR" + Str( Dlg ) ) + "/ACTIVE=1" );
            Switch_Win_Id( ActiveWindow );
          }
				}
      }
      break;

    case WM_DESTROY : {
      int dlg = parse_int("/DLG=", parms);
      if( parse_str("/RPOS=", parms) != "")
      {
          struct trect rect;
          GetWindowRect(window, &rect);
          Set_Global_Str( parse_str("/RPOS=", parms), "/XPOS=" + str(rect.left) + "/YPOS=" + str(rect.top));
      }
      if (global_str("!DLG_EXIT_MSTR" + str(dlg)) != "") {
				// run the special exit macro if it exists
        int active_window = window_id;
        str mstr = global_str("!DLG_EXIT_MSTR" + str(dlg));
        Set_global_str("!DLG_EXIT_MSTR" + str(dlg),"");
        RM(mstr + "/EXITDLG=1");
        switch_win_id(active_window);
      }
      Set_Global_Str( "!DLG_DEACT_MSTR" + Str( Dlg ),"" );
      Set_Global_Str( "!DLG_ACT_MSTR" + Str( Dlg ), "" );

      DlgCleanup( dlg,window );
			if ( Modeless ) {
				DlgKill( Parse_Int( "/DLG=", Parms ) );
			}
      Set_Global_Int(_DLG_RESULT + hex_str(window), 0);
			break;
    }

		case WM_NOTIFY :
			call process_notify;
			break;

		case WM_DRAWITEM :
			call process_draw;
			break;

    case wm_Command :
      ParseWmCommand( &wms, WParam, LParam );
      if ( wms.CtrlId > 60000 ) {
        SendDlgItemMessage( Window, wms.CtrlId, wm_Trigger_Popup, 0, 0 );
				call check_active;
        Result = true;
			}
      else {
        switch ( wms.CtrlId ) {
          case DLG_WCMD_INIT :
          {
            Set_Global_Int(_DLG_RESULT + hex_str(window), 0);
            call process_init;
            break;
          }

					case 1 :
					case 998 :
            if(wms.NotifyCode == BN_CLICKED)
						{
            	j = GetDefaultButton( window );
            	if ( j ) {
              	wms.CtrlId = j;
              	wms.CtrlhWnd = GetDlgItem( Window, j );
              	WParam = j;
              	call process_wcmd;
            	}
						}
            break;

					case 2 :
            break;

          default :
            call process_wcmd;
				}
			}
			break;
	}
  if (destroy_flag) {
		DestroyWindow(window);
    RetVal = 0;
    return(1);
  }
	return(result);

	{
// PROCESS_WCMD is the main subroutine inside these scoping braces
// DO NOT call any of the other subroutines inside these braces
// from outside the braces!!!!!!!

	process_wcmd:
		int jx, dlg, field_count, c_parm;
    str mstr,
        xstr = "",
        misc;
    struct DlgCtrl ctrl;

		{
			var_parse_int( "/DLG=", parms, dlg );
			field_count = menu_count(dlg);
			call id_menu_item;
			if ( C_Parm > 0 ) {

        MStr = Menu_Item_Str( Dlg,  C_Parm, 1 );
				Result = True;
				switch ( Ctrl.CtrlType ) {
          case DLG_Text :
          case DLG_Integer :
						if(Parse_Str("/HISTORY=", mstr) != "")
						{
							switch ( wms.NotifyCode ) {
//								case cbn_editupdate :
//								{
//									int c1,c2;

//									GetWindowText(wms.CtrlHwnd, xstr, 255 );
//									SendMessage(wms.CtrlHwnd, CB_GETEDITSEL,&c1,&c2);
//									if((c1 == c2) && (c1 == svl(xstr)))
//								  {
//										jx=SendMessageStr(wms.CtrlHwnd, CB_FINDSTRING, -1, xstr );
//										if(jx != CB_ERR)
//										{
//											SendMessageStr(wms.CtrlHwnd, CB_GETLBTEXT,jx,xstr);
//											SetWindowText(wms.CtrlHwnd, xstr );
//											SendMessage(wms.CtrlHwnd, CB_SETEDITSEL,0, Make_Long(svl(xstr),c1 ));
//										}
//									}

//									break;
//								}
								case cbn_editchange :
									call Process_ChangeMac;
									break;

								case cbn_SetFocus :
									XStr = "/FOCUS=1";

									break;

								case cbn_KillFocus :
									call Process_FocusMac;
									break;
							}
						}
						else
						{
            	switch ( wms.NotifyCode ) {
								case en_Change :
									call Process_ChangeMac;
									break;

								case en_SetFocus :
									XStr = "/FOCUS=1";

								case en_KillFocus :
									call Process_FocusMac;
									break;
            	}
						}
            break;

          case DLG_DirButton :
          case DLG_Checkbox :
					case DLG_3State :
					case Dlg_RadioButton :
          case DLG_PushButton :
            if ( wms.NotifyCode == BN_CLICKED) {
              call Process_ChangeMac;
            }
            if ( Ctrl.CtrlType == DLG_PushButton ) {
              goto Do_Pushbutton;
            }
            else if ( Ctrl.CtrlType == DLG_DirButton ) {
              call Process_DirButton;
            }
            break;

          case dlg_SelectColor :
          {
            //ColorSelectDlg(window, 10);
            menu_set_int( dlg, c_parm, 2, ColorSelectDlg( window,menu_item_int(dlg,c_parm,2)));
            RedrawWindow( ctrl.extrahandle, 0, 0, rdw_invalidate);
            break;
          }


          case DLG_ListBox :
            switch ( wms.NotifyCode ) {
							case lbn_SetFocus :
								XStr = "/FOCUS=1";

							case lbn_KillFocus :
							case lbn_SelChange :

                int Active_Window = Window_Id;
                int Sel_Int = SendMessage( wms.CtrlHwnd, LB_GETCURSEL, 0, 0 );
                int Win_Num = SendMessage( wms.CtrlHwnd, WM_ML2_GETLISTBUF, 0, 0 );

              	if ( Win_Num ) {
                	XStr += "/SELINT=" + Str( Sel_Int ) +
											"/SELSTR=" + Double_Slashes( Get_Line_From_Win( Sel_Int + 1, Win_Num ) );
                  if ( wms.NotifyCode == lbn_SelChange ) {
                		call Process_ChangeMac;
									}
									else {
										call Process_FocusMac;
									}
              	}
            }
            break;

          case DLG_Choice :
            switch ( wms.NotifyCode ) {
							case cbn_SetFocus :
								XStr = "/FOCUS=1";

							case cbn_KillFocus :
            	case cbn_SelChange :

                int Sel_Int = SendMessage(  wms.CtrlHwnd, CB_GETCURSEL, 0, 0 );

                str Sel_Text;

                SendMessageStr( wms.CtrlHwnd, CB_GETLBTEXT, Sel_Int, Sel_Text );
								XStr += "/SELINT=" + Str( Sel_Int ) +
										"/SELSTR=" + Double_Slashes( Sel_Text );
                if ( wms.NotifyCode == cbn_SelChange ) {
									call Process_ChangeMac;
								}
								else {
									call Process_FocusMac;
								}
								break;
            }
            break;

					case DLG_MacroBtnInt :
						call run_int_macro;
						break;

					case DLG_BitmapBtn :

Do_Pushbutton:
						call process_button;
						break;

					case DLG_BitMapDefine :
					{
						menu_set_str(dlg,c_parm,2,
						Set_Bitmap(menu_item_str(dlg,c_parm, 2), window));
						struct TBitmap TB;
						int thn,ohn;

						int DC = GetDC( Frame_Handle );
      			thn = FetchBitmap( 0, menu_item_str(dlg,c_parm,2) );
						ohn = SelectObject( DC, thn );
						GetObject( thn, 24, &TB );
						SelectObject(DC,ohn);
						if(copy(menu_item_str(dlg,c_parm,2),1,1) == '~')
					  {
							ctrl.extrahandle = thn;
							ctrl.ExtraFlags = 0x8000;
						}
						else
						{
							DeleteObject(thn);
							ctrl.extrahandle = FetchResource(&thn, 0, menu_item_str(dlg,c_parm,2), rt_bitmap );
							ctrl.extrahandle = LoadResource(thn, ctrl.extrahandle );
							ctrl.ExtraFlags = 0;
						}
						ReleaseDC( Frame_Handle, DC );

//						ctrl.whandle =
//							ReBuildMEWButton( window, MEWBTN_RT_RESNAME, menu_item_str(dlg,c_parm,2) ,
//											ctrl.whandle,bs_pushbutton, MEWBTN_PUSHBUTTON | MEWBTN_SIZETOBITMAP,
//											ctrl.id,
//											ctrl.x,
//											ctrl.y,
//											0,
//											0 );
//						menu_set_int( dlg, c_parm, 3, make_long(ctrl.id,ctrl.whandle) );

						struct_to_str( mstr, ctrl );
						menu_set_str( dlg, c_parm, 3, mstr );
						call check_active;
						break;
					}
					default:
						result = 0;
				}
			}
			ret;
		}


  Id_Menu_Item:

    int TWParam = WParam & 0xFFFF;

    C_Parm = 1;
		while ( C_Parm <= Field_Count ) {
      if ( Menu_Item_Int( Dlg, C_Parm, 3) == TWParam ) {
				MStr = Menu_Item_Str( Dlg,  C_Parm, 3);
				Str_To_Struct( Ctrl, MStr );
				ret;
			}
      ++C_Parm;
		}
		C_Parm = 0;
		ret;

	process_button:
    int dlg_result = 0;

		mstr = menu_item_str(dlg,c_parm,1);
		if (jx = xpos("/M=", mstr,1)) {     // Run macro
      int no_reactivate = 0;

      if( parse_int("/NRA=",copy(mstr, 1, jx - 1)))
        no_reactivate = 1;

			mstr =  copy(mstr, jx + 3, max_line_length );
			if (xpos(" ", mstr, 1) == 0) {
				mstr = mstr + " ";
			}
			jx = return_int;
      DlgSaveRetStr( false );
			Rm( MStr + "/DLGHANDLE=" + Str( Window ) + "/DATAHANDLE=" + Str( Dlg) +
					"/CTRLID=" + Str( Ctrl.Id ) );

			mstr = menu_item_str(dlg,c_parm,1);
			mstr = copy(mstr,1,xpos("/M=", mstr,1)  - 1);

      if (return_str == "DESTROY_WINDOW") {
        destroy_flag = 1;
      }
      dlg_result = parse_int("/R=", mstr );
      if (modeless) {
        if (xpos("/R=", mstr, 1)) {
          if(dlg_result == 0) {
            destroy_flag = 1;
          }
        }
      }
      if(dlg_result) {
        if(return_int) {
          result = FALSE;
        }
      }

      if(parse_int("/SV=", mstr))
      {
        if(return_int)
        {
          menu_set_str(dlg,c_parm,2, return_str);
        }
      }

			return_int = jx;
      DlgSaveRetStr( true );
      if(!no_reactivate)
        call check_active;
    } else {
      dlg_result = parse_int("/R=", mstr );
      if(dlg_result == 2)
			{
          MewHelp_Context (); // (parse_str("/H=", parms ) );
      } else {
        if ((modeless) && (xpos("/R=", mstr, 1)) && (dlg_result == 0)) {
          return_int = 0;
          destroy_flag = 1;
        } else {
          PostMessage( GetWindow( Window, gw_Owner ) , WM_MEW_DLGRETURN, wparam, lparam );
        }
			}
			result = TRUE;
		}
    Set_Global_Int(_DLG_RESULT + hex_str(window), dlg_result);
		ret;

Process_DirButton:
  {
    mstr = menu_item_str( dlg,  C_Parm, 1);
    jx = parse_int("/SID=", mstr );
    if(jx)
    {
      GetDlgItemText( window, jx, mstr, 254 );
      if(SelectDirectory(window, mstr, "Select Directory", "", 0 ))
      {
        SetDlgItemText( window, jx, mstr );
      }
			SetFocus( GetDlgItem( window,wparam ) );
    }
    ret;
  }

 run_int_macro:
		jx = XPos('/M=',menu_item_str( dlg,  C_Parm, 1  ),1);
		if(  jx  ) {
      int no_reactivate = 0;

      if( parse_int("/NRA=", menu_item_str(dlg, C_Parm, 1)))
        no_reactivate = 1;
	/* Check to see if command line parameters already exist in the macro name.  If
	so, don't add a space between macro name and the params we are adding */
			MStr = Copy(menu_item_str( dlg,  C_Parm, 1  ),Return_Int + 3, 255);
			if(  (XPos(' ',MStr,1) == 0)  ) {
				MStr = MStr + ' ';
			}
			Return_int = menu_item_int( dlg, C_PARM, 2);
			jx = return_int;
			rm(mstr + "/DLGHANDLE=" + str(window) + "/DATAHANDLE=" + str(dlg) );
			if(  return_int > 0  ) {
				menu_set_int( dlg, c_parm, 2, return_int );
			}
			return_int = jx;

      if(!no_reactivate)
      {
        call check_active;
      }
		}
		ret;


Process_ChangeMac:
    if ( Global_Int( "!DLG_UPDATING_CTRL" ) ) {
      ret;
    }
    if ( XPos( "/CHANGEMAC=", MStr, 1 ) ) {
      MStr = Parse_Str( "/CHANGEMAC=", MStr );

RunMac:
      if ( XPos( " ", Mstr, 1 ) == 0 ) {
        MStr += " ";
      }
      Rm( MStr + "/DLGHANDLE=" + Str( Window ) + "/DATAHANDLE=" + Str( Dlg ) +
					"/CTRLID=" + Str( Ctrl.Id ) + XStr );
      Result = Return_Int;
    }
    ret;


Process_FocusMac:
  	if ( Global_Int( "!DLG_UPDATING_CTRL" ) ) {
    	ret;
  	}
  	if ( XPos( "/FOCUSMAC=", MStr, 1 ) ) {
    	MStr = Parse_Str( "/FOCUSMAC=", MStr );
			goto RunMac;
  	}
  	ret;
	}


Check_Active:
		if(!IsWindowEnabled( window ) )
		{
			EnableWindow( window, TRUE );
		}
		if( GetActiveWindow() != window )
		{
			BringWindowToTop( window );
		}
		update_status_line;
		ret;


Process_Draw:
{
  int Dlg;
  int C_Parm  = 1;
  int TWParam = WParam & 0xFFFF;

  str MStr;

  struct DlgCtrl Ctrl;

  Var_Parse_Int( "/DLG=", Parms, Dlg );

  int Field_Count = Menu_Count( Dlg );

  while ( C_Parm <= Field_Count ) {
    if ( Menu_Item_Int( Dlg, C_Parm, 3 ) == TWParam ) {
      MStr = Menu_Item_Str( Dlg,  C_Parm, 3);
      Str_To_Struct( Ctrl, MStr );
      if(ctrl.ctrltype == dlg_TabBar)
      {
        struct TabDraw_Struct tds;

        GetTabDrawStruct( &tds );
        tds.textfont = 0;
        tds.select_textfont = 0;


//        tds.select_bkcolor = -1;
//        tds.select_textcolor = -1;
//        tds.select_textfont = 0;
        tds.select_flags = 0;
//        tds.bkcolor = -1;
//        tds.textcolor = -1;
//        tds.textfont = 0;
        tds.flags = 0;

        TabWindow_TabDraw(lparam,&tds);
      }
      else
      {
        struct TDRAWITEMSTRUCT di;
        CopyMem(lparam, &di, sizeof(di));
        if(GetDefaultButton(window) == ctrl.id)
        {
          di.itemState |= ODS_DEFAULT;
        }
        DrawMEWButton( &di, Ctrl.ExtraHandle, Ctrl.Gw, Ctrl.Gh,
            Menu_Item_Str( Dlg, C_Parm, 2 ), Ctrl.ExtraFlags );
      }
      Result = true;
      RetVal = true;
			ret;
    }
    ++C_Parm;
  }
  ret;
}

Process_Notify:
{

  int Dlg;
  int C_Parm  = 1;
  int TWParam = WParam & 0xFFFF;

  str MStr;

  struct DlgCtrl Ctrl;

  Var_Parse_Int( "/DLG=", Parms, Dlg );

  int Field_Count = Menu_Count( Dlg );

  while ( C_Parm <= Field_Count ) {
    if ( Menu_Item_Int( Dlg, C_Parm, 3 ) == TWParam ) {
			switch ( Menu_Item_Int( dlg, c_parm, 1)) {
				case DLG_TabBar :
				{
					struct NMHDR nm;
          CopyMem( lparam, &nm, sizeof(nm));
					if(nm.code == TCN_SELCHANGING)
					{
						int num = SendMessage( nm.hwndFrom, TCM_GETCURSEL, 0, 0);
						if(num != -1)
						{
              DlgShowTabPanel( window,nm.hwndFrom, num, 1, parms );
						}
					}
					else if(nm.code == TCN_SELCHANGE)
					{
						int num = SendMessage( nm.hwndFrom, TCM_GETCURSEL, 0, 0);
						if(num != -1)
						{
              DlgShowTabPanel( window,nm.hwndFrom, num,0, parms );
						}
            menu_set_int(dlg, c_parm,2, DlgTabNumToId( nm.hwndFrom, num ));
					}
          else if ( nm.code == NM_RCLICK) {

            int pp = GetMessagePos;
            struct TC_HITTESTINFO p;
            p.x =  pp & 0xffff;
            p.y =  pp >> 16;
            p.flags = 0;
            ScreenToClient (nm.hwndFrom, &p);
            int num = SendMessage (nm.hWndFrom,  TCM_HITTEST, 0, &p);

            if(num != -1)
            {
              mstr =  DlgGetSubDlgInfo( 0, Window, GetDlgCtrlId(nm.hWndFrom), DlgTabNumToId(nm.hWndFrom, num) );

              mstr = Menu_Item_Str( dlg, parse_int("/#=", mstr), 1);
              int cm;
              if((cm = parse_int("/CM=", mstr)) || (parse_str("/MENU=", mstr) != ""))
              {


                int menu_handle = CreatePopupMenu();
                if(cm)
                  AppendMenu(menu_handle, MF_STRING, 30100 + DlgTabNumToId(nm.hwndFrom, num), "&Close tab");

                str tstr;

                mstr = parse_str("/MENU=", mstr);
                int jx = 0;
                int jy = 1;
                int id;

                while( true )
                {
                  jx = xpos("(", mstr, jy );
                  if(!jx)
                      break;
                  tstr = copy(mstr, jy, jx - jy );
                  jy = xpos(")", mstr, jx );
                  if(!jy)
                      break;
                  if( val(id, copy(mstr, jx + 1, jy - jx - 1)) == 0)
                  {
                    AppendMenu(menu_handle, MF_STRING, id, tstr);
                  }
                  jy = jy + 1;
                }

                TrackPopupMenu( menu_handle,
                      TPM_LEFTALIGN or TPM_RIGHTBUTTON,
                      pp & 0xffff,
                      pp >> 16,
                      0,
                      nm.hWndFrom,
                      0);

                DestroyMenu(menu_handle);
              }
            }
          }
				}
			}
			ret;
    }
    ++C_Parm;
  }
  ret;
}

Process_MDIACTIVATE:
{

  int Dlg;
  int C_Parm  = 1;
  Var_Parse_Int( "/DLG=", Parms, Dlg );
  int Field_Count = Menu_Count( Dlg );
  int wh;

  while ( C_Parm <= Field_Count ) {
    switch ( Menu_Item_Int( dlg, c_parm, 1)) {
      case DLG_SubDlg :
      {
        wh=parse_int("/WH=", Menu_Item_Str(dlg,c_parm,1));
        if(wh)
          SendMessage(wh, message, wparam, lparam );
      }
    }
    ++C_Parm;
  }
  ret;
}


Process_Init:
  {
    int Dlg;
    int C_Parm  = 1;
    int wh;

    Var_Parse_Int( "/DLG=", Parms, Dlg );
    int Field_Count = Menu_Count( Dlg );

    while ( C_Parm <= Field_Count ) {
      switch ( Menu_Item_Int( dlg, c_parm, 1)) {
        case DLG_SubDlg :
//          wh=parse_int("/WH=", menu_item_str(dlg,c_parm,1));
//          if(wh)
//            SendMessage( wh,wm_command,DLG_WCMD_INIT,0);
//          break;

        case DLG_TabBar :
        {
//          DlgActivateTab(dlg, Menu_Item_Int(dlg, c_parm,3),  menu_item_int(dlg, c_parm,2));
          int tw = GetDlgItem(window,menu_item_int(dlg, c_parm, 3));
          int tc = DlgTabIdToNum(tw, menu_item_int(dlg, c_parm,2));

          if(tc < 0)
              tc = 0;

          SendDlgItemMessage( window, menu_item_int(dlg, c_parm, 3), TCM_SETCURSEL, tc,0);
          DlgShowTabPanel( window,tw, tc, 0, parms);
          break;
        }
      }
      ++C_Parm;
    }
    ret;
  }


}  // DlgMessageProc




int SendMsgToParentDialog( int par, int twn, struct TMsg Msg, int flags )
{
  int result = false;
  str tstr;
  while((twn) && (twn != par)) {
    GetClassName( twn, tstr, 255 );
    if( '#32770' == tstr)
      {
        if(flags & 1) {
          if(IsDialogMessage( twn,&msg))  {
            result = true;
          }
        }

        if(sendmessage(twn, msg.message, msg.wparam, msg.lparam) == 0)  {
          result = true;
        }
        break;
      }
    twn = GetParent(twn);
  }
  return(result);
}


int DlgExecute(  int dlg,
								 int startid,
								 str title[80],
								 str helpindex[80],
								 str misc,
								 int flags
							 )
{
	str MStr;
	str T_Str;
	str Loop_Parm_Str;

	/* The following are special macros that can be optionally specified
   	to run at various stages in this macro.  The terminology used to
   	describe them is intended to be generic and not platform-specific
	*/
	// /DEACTIVEMAC= is a macro to be run if a modeless dialog is deactivated
  str Deactive_MStr = Parse_Str( "/DEACTIVEMAC=", Misc );

	// /ACTIVAEMAC= is a macro to be run if a modeless dialog is activated
	str Active_MStr = Parse_Str( "/ACTIVEMAC=", Misc );

	// /INITMAC= is a macro to be run before the dialog box appears
	str Init_MStr = Parse_Str( "/INITMAC=", Misc );

	// /PRELOOPMAC= is a macro to be run after the dialog box appears and before keystrokes, etc. are accepted
	str PreLoop_MStr = Parse_Str( "/PRELOOPMAC=", Misc );

	/* /LOOPMAC= is a macro to be run during the main execution of dialog box and can be used to intercept an event like a keystroke
   The macro is expected to set value of return int upon exit to
   one of the following values:
          0 = behave normally
          1 = don't run the macro any more
          2 = exit the dialog box
          3 = don't process the event
	*/
	str Loop_MStr = Parse_Str( "/LOOPMAC=", Misc );

	// /EXITMAC= is a macro to be run upon exiting the dialog box
	str Exit_MStr = Parse_Str( "/EXITMAC=", Misc );


	int	t_refresh = Refresh,
			field_count,    /* The number of fields */
			C_Parm,         /* The parm string being worked on */
			old_win = cur_window,
			result = 0,
			dialog_done = FALSE,
			hooked = 0,
			loop_return_int,
			t_int,
			run_loop_mac = 0,
			run_exit_mac = 0,
			message_result
					 ;

			int main_dlg;

			struct DlgCtrl ctrl;

			struct TMsg msg;

      struct TRECT dlg_rect;


		MStr = menu_item_str( dlg,  1, 3);
		Str_To_struct( ctrl, mstr );

		if(!ctrl.whandle) {
			main_dlg = DlgBuild( dlg, title, helpindex, misc , flags );
		} else {
			main_dlg = ctrl.whandle;
		}

		refresh = false;
		working;
		//Var_Parse_Str('/RGS=',MParm_Str, Rgs);

		Set_Global_Int('MENU_LEVEL', Global_Int('MENU_LEVEL') + 1);

			/* Get the count of the fields */
		field_count = menu_count(dlg);


		mstr = parse_str( "/HOOK=", misc );
		if ( mstr == "" ) {
			mstr = "DlgMessageProc";
			t_str = "";
		} else {
			if (t_int = xpos(" ",mstr,1)) {
				t_str = copy(mstr, t_int + 1, 255);
				mstr = copy(mstr, 1, t_int - 1);
			}
			hooked = TRUE;
		}

		Loop_Parm_Str = "/HDLG=" + str(main_dlg) +
                  "/DLGHANDLE=" + str(main_dlg) +
									"/DLG=" + str(dlg) +
                  "/DATAHANDLE=" + str(dlg) +
									"/M=" + str((flags & DLG_Modeless) != 0)  +
									"/H=" +  helpindex  + t_str;

		if ( Svl( Init_Mstr ) ) {
			if ( !XPos( " ", Init_MStr, 1 ) ) {
				Init_MStr += " ";
			}
			Init_Mstr += Loop_Parm_Str;
		}

		if ( Svl( PreLoop_MStr ) ) {
			if ( !XPos( " ", PreLoop_MStr, 1 ) ) {
				PreLoop_MStr += " ";
			}
			PreLoop_Mstr += Loop_Parm_Str;
		}

		if ( Svl( Loop_MStr ) ) {
			if ( !XPos( " ", Loop_MStr, 1 ) ) {
				Loop_MStr += " ";
			}
			Loop_MStr += Loop_Parm_Str;
			Run_Loop_Mac = True;
		}

		if ( Svl( Exit_MStr ) ) {
			if ( !XPos( " ", Exit_MStr, 1 ) ) {
				Exit_MStr += " ";
			}
			Exit_Mstr += Loop_Parm_Str;
			Run_Exit_Mac = True;
		}
    Set_Global_Str("!DLG_EXIT_MSTR" + str(dlg), exit_mstr);

    if ( Svl( Deactive_MStr ) ) {
			if ( !XPos( " ", Deactive_MStr, 1 ) ) {
				Deactive_MStr += " ";
			}
      Deactive_MStr += Loop_Parm_Str;
		}
    Set_Global_Str( "!DLG_DEACT_MSTR" + Str( Dlg ), Deactive_MStr );

    if ( Svl( Active_MStr ) ) {
			if ( !XPos( " ", Active_MStr, 1 ) ) {
				Active_MStr += " ";
			}
      Active_MStr += Loop_Parm_Str;
		}
    Set_Global_Str( "!DLG_ACT_MSTR" + Str( Dlg ), Active_MStr );

		if (svl(init_mstr)) {
			RM(init_mstr);
		}

		SubClass_With_Macro(main_dlg, mstr, "/DLG=" + str(dlg) +
				"/M=" + str((flags & DLG_Modeless) != 0)  +
        "/H=" +  helpindex  + "/RPOS=" + parse_str("/RPOS=", misc) + t_str);

		SendMessage(main_dlg, WM_COMMAND, DLG_WCMD_INIT, 0 );

		refresh =  TRUE;

    if(!(flags & dlg_NoShow))
      ShowWindow( main_dlg, sw_shownormal );

    if ((ctrl.ux != 0) || (ctrl.uy != 0)) {
      GetWindowRect(main_dlg, &dlg_rect);
      MoveWindow(main_dlg, ctrl.ux, ctrl.uy,
            dlg_rect.right - dlg_rect.left,
            dlg_rect.bottom - dlg_rect.top, true);
    }

		update_status_line;

    if(startid != -1)
    {
      msg.wparam = startid;
      call id_menu_item;

      SetFocus(ctrl.whandle);
      switch( ctrl.ctrltype )
      {
        case DLG_Text :
        case DLG_Integer :
        case DLG_Hex :
        case DLG_Realnumber :
                if( parse_str("/HISTORY=",menu_item_str( dlg,  C_Parm, 1)) != "")
                {
                  SendMessage( ctrl.whandle, CB_SETEDITSEL, 0, Make_Long(0, -1) );
                }
                else
                {
                  SendMessage( ctrl.whandle, EM_SETSEL, 0, -1 );
                }
                break;

        case DLG_PushButton :
        case DLG_BitmapBtn :
                SetDefaultButton( main_dlg, ctrl.id );
                break;

      }
    }
		if( flags & DLG_Modeless)
		{
      if (svl(preloop_mstr)) {
        RM(preloop_mstr);
      }
      result = main_dlg;
			goto exit;
		}

    int downer = GetWindow( main_dlg, GW_OWNER );


    /*
    while ( PeekMessage( &msg, 0,WM_MEW_DLGRETURN,WM_MEW_DLGRETURN, PM_REMOVE )) {
// just to get the dialog box drawn
		}
     */
		if (svl(preloop_mstr)) {
			RM(preloop_mstr);
		}


    while (!dialog_done) {
			if (run_loop_mac) {
				loop_return_int = return_int;
				return_int = 0;
				RM(loop_mstr);
				switch (return_int) {
					case 1 : // turn macro off
						run_loop_mac = 0;
						break;
					case 2 : // exit loop
						dialog_done = 1;
					case 3 : // skip loop - use this one with caution
						return_int = loop_return_int;
						goto LOOP_SKIP;
						break;
				}
				return_int = loop_return_int;

//USE A PEEK MESSAGE IF WE ARE RUNNING THE MACRO
				message_result = peekmessage( &msg, 0, 0, 0, PM_REMOVE );
			} else {
				message_result = getmessage( &msg, 0, 0, 0 );
			}
//      if(getmessage( &msg, 0, 0, 0 ))
			if(message_result)
			{
        if ( (msg.message == WM_MEW_DLGRETURN) && (msg.hwnd == downer ))
				{
					if ( ((msg.wparam & 0xffff)  == 1) || ((msg.wparam & 0xffff)   == 998) )
					{
						result = 1;
						break;
					}
					else if((msg.wparam & 0xffff)  == 2 )
					{
						result = 0;
						break;
					}
					else
					{
						call id_menu_item;
						if(c_parm > 0)
						{
							switch ( ctrl.ctrltype )
							{
								case DLG_PushButton :
								case DLG_BitmapBtn :
										mstr = menu_item_str(dlg,c_parm,1);
										if(xpos("/R=",mstr,1))
										{
											var_parse_int("/R=", mstr, result );
											if (result == 2) {
												MewHelp_Context (); //(helpindex);
												break;
											}
										}
										else
										{
											result = ctrl.id;
										}
										dialog_done = TRUE;
										break;
							}
							update_status_line;
						}
					}
          continue;
				}
        else
        if((msg.message == WM_KEYDOWN) && (msg.wparam == VK_TAB)) {
          if(GetKeyState(vk_control) & 0xfff0)  {
            if (SendMsgToParentDialog(main_dlg,msg.hwnd, msg, 1 )) {
              continue;
            }
          }
        }
        else
        if((msg.message == WM_KEYDOWN) && (msg.wparam == VK_RETURN))
        {
          if((GetParent(msg.hwnd) != main_dlg) && (msg.hwnd != main_dlg))
          {
            if (SendMsgToParentDialog(main_dlg,msg.hwnd, msg, 1 )) {
              continue;
            }
          }
        }
	//      else if ((msg.message == WM_KEYDOWN) && (msg.wparam == VK_F1))
	//      {
	//        mewhelp(helpindex);
	//      }
        if( !IsDialogMessage( main_dlg, &msg) )
				{
						translatemessage( &msg );
						dispatchmessage( &msg );
				}
			}
LOOP_SKIP:
		}

	message_exit:
		refresh = false;

		DlgSetFields( dlg );
/*
		if (svl(exit_mstr)) {
			RM(exit_mstr);
		}
*/
	
	big_exit2:
    Destroy_Mew_Dlg(main_dlg);
  /*
    while ( PeekMessage( &msg, 0,WM_MEW_DLGRETURN,WM_MEW_DLGRETURN, PM_REMOVE ))
		{
		}
   */
		goto exit;



	id_menu_item:
		c_parm = 1;
		while( c_parm <= field_count )
		{
			if( menu_item_int( dlg, c_parm, 3) == msg.wparam)
			{
				MStr = menu_item_str( dlg,  C_Parm, 3);
				Str_To_struct( ctrl, mstr );
				ret;
			}
			++c_parm;
		}
		c_parm = 0;
		ret;


	



	set_main_dlg:
		EnableWindow( main_dlg, TRUE );
		BringWindowToTop( main_dlg );
		ret;


	get_help:
		ret;

	

	EXIT:
		if(  ((result == 0) & (Parse_Int('/VA=',misc) == True))  ) {
	/* Verify abort */
			RM('VERIFY /S=1/H=' + parse_str('/H=', mparm_str) +
					'/T=Are you sure you want to cancel these changes?');
			if(  (Return_Int == 0)  ) {
			 // Goto MAIN_LOOP;
			} else {
				Return_Int = 0;
			}
		}

    if( !(flags & dlg_modeless) && (cur_window != old_win) && (parse_int('/NOW=', mparm_str) == 0)  ) {
			switch_window( old_win );
		}

		Set_Global_Int('MENU_LEVEL', Global_Int('MENU_LEVEL') - 1);
		refresh = t_refresh;
	big_exit:

		update_status_line;

	return(result);
}

int DlgGetWhandle(int dlg) {
/*
 This macro is retained for downward compatibilty and is not
 recommended to be used for any new code
*/
	struct DlgCtrl ctrl;

	Str t_str[max_line_length] = menu_item_str(dlg, 1, 3);
	str_to_struct(ctrl, t_str);
	RETURN(ctrl.whandle);
}

void DlgGetStruct(int dlg, m_int, struct DlgCtrl &t_struct) {
/*
 Intended to be called from several macros that follow and not
 externally
*/
	Str t_str[max_line_length] = menu_item_str(dlg, m_int, 3);
	str_to_struct(t_struct, t_str);
	RETURN();
}
void DlgSetStruct(int dlg, m_int, struct DlgCtrl &t_struct) {
/*
 Intended to be called from several macros that follow and not
 externally
*/
  Str t_str[max_line_length];
  struct_to_str(t_str,t_struct);
  menu_set_str(dlg, m_int, 3,t_str);
	RETURN();
}



int DlgGetId(int dlg, seq_num) {
/*******************************************************************************
                                Multi-Edit MACRO

 NAME: DlgGetId()

 RETURNS: The control id corresponding to the "array index" for a dialog control

 PARAMETERS: dlg - The dialog data handle (not the Windows handle)
            seq_num - The "array index" of the menu item data structure for the
                      desired control.

*******************************************************************************/
	struct DlgCtrl ctrl;
	DlgGetStruct(dlg, seq_num, ctrl)
	RETURN(ctrl.id);
}

int DlgIdToSeq(int dlg, ctrl_id) {
/*******************************************************************************
                                Multi-Edit MACRO

 NAME: DlgIdToSeq()

 RETURNS: The "array index" of the menu item data structure corresponding to the
          to ctrl_id

 PARAMETERS: dlg - The dialog data handle (not the Windows handle)
            ctrl_id - The control id of the control

*******************************************************************************/
	int field_count = menu_count(dlg),
			jx;
	struct DlgCtrl ctrl;

	for( jx = 2; jx <= field_count; jx++ ) {
    DlgGetStruct(dlg, jx, ctrl);
    if (ctrl.id == ctrl_id) {
			RETURN(jx);
		}
	}
	RETURN(0);
}

void DlgSetFocus( int Dlg, int CtrlId ) {
/******************************************************************************
															 Multi-Edit Macro
															 24-Jul-95  10:21

  Function: Set the input focus to CtrlId.
  Entry   : int Dlg				- The dialog data handle ( not the Windows handle )
						int CtrlId		- The control id number
  Exit    : None

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/

	struct DlgCtrl Ctrl;

  DlgGetStruct( Dlg, 1, Ctrl );
  if ( Ctrl.WHandle ) {
    SetFocus( GetDlgItem( Ctrl.WHandle, CtrlId ) );
  }
}  // DlgSetFocus

void DlgSetActiveWindow( int Dlg ) {
/******************************************************************************
															 Multi-Edit Macro
															 24-Jul-95  00:06

  Function: Makes the dialog window for Dlg the active window.
  Entry   : int Dlg				- The dialog data handle ( not the Windows handle )
	Exit		: None

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/

	struct DlgCtrl Ctrl;

	DlgGetStruct( Dlg, 1, Ctrl );
	if ( Ctrl.WHandle ) {
		SetActiveWindow( Ctrl.WHandle );
	}
}  // DlgSetActiveWindow

void DlgEnableCtrl( int Dlg, int CtrlId, int Enable ) {
/******************************************************************************
															 Multi-Edit Macro
															 24-Jul-95  10:15

  Function: Enables or Disables an existing dialog control for input.
  Entry   : int Dlg   		- The dialog data handle ( not the Windows handle )
						int CtrlId		- The control id number
						int Enable		- True to enable control, False to disable control.
  Exit    : None

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/

	struct DlgCtrl Ctrl;

  DlgGetStruct( Dlg, 1, Ctrl );
  if ( Ctrl.WHandle ) {
    EnableWindow( GetDlgItem( Ctrl.WHandle, CtrlId), Enable );
  }
}  // DlgEnableCtrl

int DlgCtrlIsEnabled( int Dlg, int CtrlId ) {
/******************************************************************************
															 Multi-Edit Macro
															 24-Jul-95  10:56

  Function: Used to determine if a control is active and can receive input
  Entry   : int Dlg				- The dialog data handle ( not the Windows handle )
						int CtrlId		- The control id number
  Exit    : int
							True				- Control is enabled
							False				- Contorl is not enabled

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/

	struct DlgCtrl Ctrl;

	int Result = 0;

  DlgGetStruct( Dlg, 1, Ctrl );
  if ( Ctrl.WHandle ) {
    Result = IsWindowEnabled( GetDlgItem( Ctrl.WHandle, CtrlId ) );
  }
  return ( Result );

}  // DlgCtrlIsEnabled

void DlgUpdateCtrl( int Dlg, int Ctrl_Id, int Seq_Int ) {
/*******************************************************************************
                                Multi-Edit MACRO

 NAME: DlgUpdateCtrl()

 RETURNS: Nothing

 DESCRIPTION: Updates a control from the data in its associated menu_item data
              structure

 PARAMETERS: dlg - The dialog data handle (not the Windows handle)
            ctrl_id - The control id of the control
            seq_int - If 0, ctrl_id will be used to find the correct menu_item.
                      if it is non-zero, it is expected to have the value of the
                      menu item.  The value 0 is most often used.

 *******************************************************************************/

  int T_Int;

	struct DlgCtrl Ctrl;

  Set_Global_Int( "!DLG_UPDATING_CTRL", 1 );

  if ( Seq_Int < 2 ) {
    if ( !( Seq_Int = DlgIdToSeq( Dlg, Ctrl_Id ) ) ) {
      Set_Global_Int( "!DLG_UPDATING_CTRL", 0 );
      return ( );
    }
  }
  DlgGetStruct( Dlg, Seq_Int, Ctrl );
  switch ( Ctrl.CtrlType ) {
    case dlg_Text :
    case dlg_Static :
      if ( Ctrl.Flags & dlgf_es_MultiLine) {
        T_Int = Window_Id;
        if ( Switch_Win_Id( Parse_Int( "/WID=", Menu_Item_Str( Dlg, Seq_Int, 1 ) ) ) ) {
          Tof;
          Str_Block_Begin;
          Eof;
          int bhandle;
          TextToBuffer(bhandle, 0xffff, FALSE);
          int tptr = GlobalLock(bhandle);
          SendMessage(ctrl.whandle, WM_SETTEXT, 0, tptr);
          GlobalUnlock(bhandle);
          GlobalFree(bhandle);
          switch_win_id(t_int);
        }
      }
			else {
        str t_str = menu_item_str(dlg, seq_int, 2);
        SendMessageStr(ctrl.whandle, WM_SETTEXT, 0, t_str);
      }
      break;

    case DLG_Integer : {
      str t_str[10] = str(menu_item_int(dlg, seq_int, 2));
      SendMessageStr(ctrl.whandle, WM_SETTEXT, 0, t_str);
      break;
    }
    case DLG_Checkbox :
		case DLG_3State :
      SendMessage(ctrl.whandle, BM_SETCHECK, menu_item_int(dlg, seq_int, 2), 0);
      break;

    case DLG_Choice :
      T_Int = Menu_Item_Int( Dlg, Seq_Int, 2 );
      if ( T_Int > 0 ) {
        --T_Int;
      }
      SendMessage( Ctrl.WHandle, cb_SetCurSel, T_Int, 0 );
      break;

    case DLG_ViewTextBox :
      RedrawWindow(ctrl.whandle , 0, 0, rdw_Invalidate );
      break;

    case DLG_ListTextBox :
    case DLG_ListBox :
      if (t_int = SendMessage(ctrl.whandle, WM_ML2_GETLISTBUF, 0 ,0)) {
        int active_window = window_id, is_empty;
        int start_line, rec_count;

        switch_window (t_int);
        start_line = SendMessage (ctrl.whandle, WM_ML2_GETSTARTREC, 0, 0);
        mark_pos;
        if ( start_line == 1)
        {
          tof;
          is_empty = at_eof;
          eof;
          if (c_col == 1) {
            up;
          }
        }
        else
        {
          goto_line (start_line);
          is_empty = at_eof;
          if ( find_text ("\x0C", 0, 0))
          {
            up;
          }
          else
          {
            eof;
            if (c_col == 1) {
              up;
            }
          }
        }
        ListSetCount(ctrl.whandle, c_line);
        goto_mark;
        if (!is_empty) {
          SendMessage(ctrl.whandle, LB_SETCURSEL ,c_line - 1 ,0);
        }
        switch_win_id (window_id);
      }
      break;
  }
  Set_Global_Int("!DLG_UPDATING_CTRL", 0);
  Return();
}

void DlgInsertText(int Dlg, ctrl_id, str t_str) {
/*******************************************************************************
                                Multi-Edit MACRO

 NAME: DlgInsertText()

 RETURNS: Nothing

 DESCRIPTION: Inserts the text in t_str into a Dlg_text type control

 PARAMETERS: dlg - The dialog data handle (not the Windows handle)
            ctrl_id - The control id of the control
            t_str - the string to insert

 *******************************************************************************/
	struct DlgCtrl ctrl;
  int index;

  DlgGetStruct(dlg, DlgIdToSeq(dlg, Ctrl_id), ctrl);
  switch (ctrl.ctrltype) {
    case DLG_Text :
      for (index = 1; index <= Svl(t_str); ++index) {
        SendMessage(ctrl.whandle, WM_CHAR, ascii(str_char(t_str, index)), 0);
      }
      break;
  }
}

void DlgChoice2Win( int Dlg, int CtrlId ) {
/******************************************************************************
															 Multi-Edit Macro
															 24-Jul-95  10:52

  Function: Puts all the choices in a dlg_Choice type control into the current
						MEW window
  Entry   : int Dlg				- The dialog data handle ( not the Windows handle )
						int CtrlId		- The control id number
  Exit    : None

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/

	struct DlgCtrl Ctrl;

  DlgGetStruct( Dlg, DlgIdToSeq( Dlg, CtrlId ), Ctrl );
  if ( Ctrl.CtrlType == dlg_Choice ) {

    int Index = SendMessage( Ctrl.WHandle, cb_GetCount, 0, 0 );
    int SelInt = SendMessage( Ctrl.WHandle, cb_GetCurSel, 0, 0 ) + 1;

    str TStr;

    for ( --Index; Index >= 0; --Index ) {
      SendMessageStr( Ctrl.WHandle, cb_GetLbText, Index, TStr );
      if ( !At_Eof ) {
        Cr;
        Up;
      }
      Put_Line( TStr );
    }
    Goto_Line( SelInt );
  }
}  // DlgChoice2Win

void DlgWin2Choice( int Dlg, int CtrlId ) {
/******************************************************************************
															 Multi-Edit Macro
															 24-Jul-95  10:46

  Function: Updates a dlg_Choice type control from line of text in the current
						MEW window.

  Entry   : int Dlg				- The dialog data handle ( not the Windows handle )
						int CtrlId		- The control id number
  Exit    : None

							 Copyright (C) 1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/

	struct DlgCtrl Ctrl;

  int Index = 0;
	int SelInt;

  str TStr;

  DlgGetStruct( Dlg, DlgIdToSeq( Dlg, CtrlId ), Ctrl );
  if ( Ctrl.CtrlType == dlg_Choice ) {
		// delete current list
		SendMessage( Ctrl.WHandle, cb_ResetContent, 0, 0 );
    SelInt = C_Line - 1;
    Tof;
    while ( !At_Eof ) {
      TStr = Get_line( );
      SendMessageStr( Ctrl.WHandle, cb_AddString, 0, TStr );
      Down;
    }
    SendMessage( Ctrl.WHandle, cb_SetCurSel, SelInt, 0 );
  }
}  // DlgWin2Choice

void DlgGetCtrlPos( int Dlg, int Ctrl_Id, int &X, int &Y ) {
/*******************************************************************************
                                Multi-Edit MACRO

 NAME: DlgGetCtrlPos()

 RETURNS: Nothing, but sets the value of the parameters x and y

 DESCRIPTION: Used to get the screen coordinates of a control in a dialog box

 PARAMETERS: dlg - The dialog data handle (not the Windows handle)
            ctrl_id - The control id of the control
            x, y - these 2 are set to the coordinates

 *******************************************************************************/

  struct TPoint Tp;
	struct DlgCtrl Ctrl;

  int hDlg;

  DlgGetStruct( Dlg, 1, Ctrl );
  hDlg = Ctrl.WHandle;

  DlgGetStruct( Dlg, DlgIdToSeq( Dlg, Ctrl_Id ), Ctrl );
  Tp.X = Ctrl.X;
  Tp.Y = Ctrl.Y;
  ClientToScreen( hDlg, &Tp );
  X = Tp.X;
  Y = Tp.Y;

} // DlgGetCtrlPos

void DlgSetPos( int dlg, x, y) {
/*******************************************************************************
                                Multi-Edit MACRO

 NAME:  DlgSetPos

 RETURNS:

 DESCRIPTION:
        Allows the user to set the postion of a dialog box.  This
        can only be used after a DlgCreate() and its corresponding
        DlgExecute()

 PARAMETERS: dlg - The dialog data handle (not the Windows handle)
            x, y - the x and y coordinates in pixels

 *******************************************************************************/

  struct DlgCtrl ctrl;
	str mstr;

  mstr = Menu_Item_Str(dlg, 1, 3);
  Str_To_Struct(ctrl, mstr);

  ctrl.ux = x;
  ctrl.uy = y;

  Struct_To_Str( mstr, ctrl );
  Menu_Set_Str( dlg, 1, 3, mstr );
}

int DlgGetHandle( int Dlg, int CtrlId )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jan-96  14:01

  Function: Return the Windows handle for CtrlId
  Entry   : int Dlg     - Data dialog handle
            int CtrlId  - Control Id

  Exit    : int         - The Windows handle for CtrlId

               Copyright (C) 1996 by American Cybernetics, Inc.
********************************************************************( ldh )***/
{
  struct DlgCtrl Ctrl;

  DlgGetStruct( Dlg, DlgIdToSeq( Dlg, CtrlId ), Ctrl );
  return ( Ctrl.WHandle );

}  // DlgGetHandle

		     /*
int DlgBuildFromHdr( int dlg, str headerfile, str headertitle )
{
	int result = false;
	int tw = window_id;
	int tr = refresh;

	int tp, l, c, x, y, w, ht,ml,qk,min;

	int dbv;
	str dbf;
	str tstr[2048];



	refresh = false;

	if(LocateDbPage(headerfile, headertitle, 0))
	{
		down;
		goto_col(1);
		while(!at_eof && (cur_char != "\f"))
	  {
			if((cur_char != "@") && !at_eol)
			{
				 tstr = Get_Line;
				 var_parse_int( "/TP=", tstr, tp );
				 var_parse_int( "/L=", tstr, l );
				 var_parse_int( "/C=", tstr, c );
				 var_parse_int( "/X=", tstr, x );
				 var_parse_int( "/Y=", tstr, y );
				 var_parse_int( "/W=", tstr, w );
				 var_parse_int( "/HT=", tstr, ht );
				 var_parse_int( "/ML=", tstr, ml );
				 var_parse_int( "/QK=", tstr, qk );
				 var_parse_int( "/MIN=", tstr, min );
				 var_parse_int( "/DBV=", tstr, dbv );
				 var_parse_str( "/DBF=", tstr, dbf );

			}
			down;
			goto_col(1);
		}
	}
	SwitchWindow(tw);
	refresh = tr;
	return(result);
}
					 */