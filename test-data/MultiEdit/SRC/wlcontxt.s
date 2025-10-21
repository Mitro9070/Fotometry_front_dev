macro_file wlcontxt;

#include win32.sh
#include messages.sh
#include colordlg.sh
#include commdlg.sh
#include mewlib32.sh
#include mew.sh
#include mesys.sh
#include metools.sh
#include meutil.sh
#include menus.sh
#include dialog.sh
#include project.sh
#include fprompt.sh
#include weblair.sh
#include wlparse.sh
#include wltags.sh
#include wlformat.sh
#include MewHelp.sh


#define _wl_ColorString "/BLACK=000000/OLIVE=808000/TEAL=008080/RED=FF0000/BLUE=0000FF/MAROON=800000/NAVY=000080/GRAY=808080/LIME=00FF00/FUCHSIA=FF00FF/WHITE=FFFFFF/GREEN=008000/PURPLE=800080/SILVER=C0C0C0/YELLOW=FFFF00/AQUA=00FFFF"
#define _CURSOR_MARK "~~xCx~~"
#define _END_MARK "~~xEx~~"


global
{
  int g_wl_SetColor "!g_wl_SetColor";
  int g_wl_graphiccount;
  int g_wl_graphicy;
  int g_wl_EditAttribCount;
}
prototype wlcontxt
{
  int Wl_EditDialog ( struct _wl_HtmlContext ctx );
}

int wl_ColorBox ( int &color ) trans2
{
  int orm = refresh,
      result,
      tempint,
      tc = ((color & 0x0000ff) << 16) |
           ((color & 0xff0000) >> 16) |
           ((color & 0x00ff00)),
      count = 5;

  struct TChooseColor hcrec;
  struct TColorRec cprec;

  cprec.template  = "WLCOLOR";
  for ( int jx = 0; jx < 16; jx++ )
	{
    cprec.customcolors[jx] = 0;
	}

  hcrec.lstructsize = 22;
  hcrec.hWndOwner = frame_handle;
  hcrec.HInstance = app_handle;
  hcrec.RGBResult = tc;
  hcrec.Flags = CC_ENABLETEMPLATE |CC_FULLOPEN | CC_SHOWHELP;
  hcrec.lpCustColors    = &cprec.customcolors;
  hcrec.lCustData = 0;
  hcrec.lpfnHook = 0;
  hcrec.lpTemplateName  = &cprec.template;

  g_wl_SetColor = tc;

  result = HookColorPromptWithMacro( &hcrec, "wl_ColorCustomHook");
  if(result)
  {
    color = hcrec.RGBResult;
    color = ((color & 0x0000ff) << 16) |
           ((color & 0xff0000) >> 16) |
           ((color & 0x00ff00));

  }
  g_wl_SetColor = 0;
  return(result);
}

int wl_ParseColor( str tstr ) trans2
{
  int color = 0;
  tstr = caps(remove_space(tstr));
  if(copy(tstr,1,1) == "#")
  {
    tstr = copy(tstr,2,255);
    color = wl_HexVal( tstr );
  }
  else
  {
    if( val(color,tstr) != 0)
    {
      tstr = parse_str("/" + tstr + "=", _wl_ColorString);
      color = wl_HexVal(tstr);
    }
  }
  return(color);
}

void wl_EditSetChooseColor(    int dlghandle = parse_int("/DLGHANDLE=",mparm_str),
                               int datahandle = parse_int("/DATAHANDLE=", mparm_str),
                               int id = parse_int("/ID=", mparm_str) ) trans2
{
  str tstr;
  int color,oldcolor;

  GetDlgItemText(dlghandle, id, tstr,255 );
  color = wl_ParseColor( tstr );

  oldcolor = color;
  if(wl_ColorBox(color))
  {
    if(color != oldcolor)
    {
      tstr = hex_str(color);
      if(svl(tstr) < 6)
        tstr = copy("000000", 1, 6 - svl(tstr)) + tstr;
      SetDlgItemText( dlghandle,id, "#" + tstr )
      SendDlgItemMessage( dlghandle, id - 2, BM_SETCHECK, 1,0 );
      RedrawWindow(GetDlgItem( dlghandle, id + 1), 0, 0, RDW_INVALIDATE );
    }
  }
  return_int = 0;
}


int wl_ColorButtonProc ( int &retval, int ctrl, int message, int wparam, int lparam, str parms ) No_Break trans2

{
  int result = 0;

  switch ( message )
	{
  //  case WM_ERASEBKGND :
   //   result = 1;
   //   break;

    case WM_PAINT :
      str colorstr;
      int brush, dc,color, pbg,pbw;
      struct TRect tr;
      struct TRect r1;
      struct TPaintStruct pi;

      SendDlgItemMessageStr( GetParent( ctrl ), parse_int("/ID=", parms) - 1, wm_gettext, 250, colorstr );
      color = wl_ParseColor( colorstr );
      color = ((color & 0x0000ff) << 16) |
          ((color & 0xff0000) >> 16) |
          ((color & 0x00ff00));

      dc = BeginPaint(ctrl, &pi);

      brush = CreateSolidBrush ( color );

//      pbg = CreatePen( PS_SOLID, 1, GetSysColor(COLOR_BTNSHADOW  ) );
//      pbw = CreatePen( PS_SOLID, 1, GetSysColor(COLOR_BTNHIGHLIGHT  ) );

      GetClientRect(ctrl, &r1);

      DrawEdge( pi.hdc, &r1, BDR_RAISEDINNER, BF_RECT );

//      SelectObject(pi.hdc,pbw);
//      MoveTo(pi.hdc, r1.left, r1.top );
//      LineTo(pi.hdc,r1.right,r1.top );
//      LineTo(pi.hdc,r1.right,r1.bottom );
//      LineTo(pi.hdc,r1.right-1,r1.bottom);
//      SelectObject(pi.hdc,pbg);
//      LineTo(pi.hdc,r1.left,r1.bottom );
//      LineTo(pi.hdc,r1.left,r1.top );

      if((colorstr != "") && (IsDlgButtonChecked(GetParent(ctrl), parse_int("/ID=", parms) - 3)))
      {
        r1.left += 2;
        r1.top += 2;
        r1.right -= 1;
        r1.bottom -= 1;

        FillRect(pi.hdc, &r1, brush);
      }

      EndPaint(ctrl, &pi);
      DeleteObject( brush );
//      DeleteObject(pbg);
//      DeleteObject(pbw);
      break;
	}
	return (result);
}


int wl_ColorCustomHook( int dlg, int message, int wparam, int lparam, struct tChooseColor hcrec ) trans2
{
  int result = 0;

  switch ( message )
  {
		case WM_INITDIALOG :
      Subclass_With_Macro (GetDlgItem (dlg, COLOR_RED),  "wl_RGBCtrlProc", "");
      Subclass_With_Macro (GetDlgItem (dlg, COLOR_GREEN),  "wl_RGBCtrlProc", "");
      Subclass_With_Macro (GetDlgItem (dlg, COLOR_BLUE),  "wl_RGBCtrlProc", "");
      g_SetRGB = RegisterWindowMessage(SETRGBSTRING);
      SendMessage(dlg, g_SetRGB, 0, g_wl_SetColor);
     // g_CurColItem = 1;
      //SendDlgItemMessage(dlg, COLOR_HTMLBACK, BM_SETCHECK, 1, 0);
      break;

      /*
    case WM_COMMAND :
      switch ( wparam )
      {
        case COLOR_HTMLOK :
          sendmessage(dlg, WM_SYSCOMMAND, SC_CLOSE, 0);
          return(0);
      }
      break;
       */

  }
  return(result);
}

#define _WL_EDITCOLUMN ec
#define _wl_COLUMN_WIDTH 40
#define _wl_EDITTEXTWIDTH ( _WL_COLUMN_WIDTH - 5 )
#define _WL_GRAPHICCOLUMN (_WL_EDITCOLUMN + _wl_COLUMN_WIDTH )

int wl_ColorSelectSC ( int &retval, int ctrl, int message, int wparam, int lparam, str parms ) No_Break
{
  int result = 0;

  switch ( message )
	{
    case WM_PAINT :
      {

        break;
      }
	}
	return (result);

}

//#define bmpdatastr

void wl_DestroyImage( int ctrl ) trans2
{
  int image = parse_int("/IMG=",Global_str("~WL_BMP" + hex_str(ctrl)));
  int pal = parse_int("/P=",Global_str("~WL_BMP" + hex_str(ctrl)));

  set_global_str("~WL_BMP" + hex_str(ctrl),"");

  if(image)
    DeleteObject(image);

  if(pal)
    DeleteObject(pal);

}



import dword Gif_ReadGraphicFile( asciiz n ) mewimage 'GIF_ReadGraphicFile';
import dword Bmp_WriteGraphicFile( asciiz n, dword h ) mewimage 'BMP_WriteGraphicFile';
import dword Dither256( dword h ) mewimage 'Dither256';
import dword Jpg_ReadGraphicFile( asciiz n ) jpglib32 'ReadGraphicFile';

int MewConvertToBmp( str infile, str outfile, int dither )
{
  int result=0;
  int i1=0,i2=0;
    switch ( caps(get_extension(infile)) ){
      case 'GIF' :
            i1 = Gif_ReadGraphicFile( infile );
            break;

      case 'JPG' :
      case 'JPEG' :
            i1 = JPG_ReadGraphicFile( infile );
            break;
    }


    if(i1)
    {
      i2 = i1;

      // Dithering not working for some reason
//      i2 = Dither256( i1 );
//      GlobalFree(i1);
    }

    if(i2)
    {
      Bmp_WriteGraphicFile( outfile, i2 );
      GlobalFree(i2);
      result=true;
    }
    return(result);

}

//import dword Jpg_ReadGraphicFile( asciiz n ) JpgLib32 'ReadGraphicFile';

void wl_SetNewBitmap( int dlg, int id, int setp ) trans2
{
  int image=0, h, w, pal,r;
  int ctrl = GetDlgItem( dlg, id + 6);
  str fn,tn = "",on = "", s[20] = "";

	struct WIN32_FIND_DATA 	New_Fd;
  struct DOS_FIND_DATA 		Old_Fd;

  int Find_Handle;
  int reduce = 0;

  wl_DestroyImage( ctrl );

  GetDlgItemText( dlg, id + 2, fn, 255);
  if(fn != "")
  {

    fn=wl_XlateUrl(fn, 1, "");

    Find_Handle = FindFirstFile( fn, &New_Fd, &Old_Fd );
    if ( Find_Handle ) {

      FindClose(find_handle);

      on = truncate_path(fn);


      fn = GetShortName(fn);

      int DC = GetDC(0);      // set up color reduction
      reduce = (GetDeviceCaps(DC, BITSPIXEL) <= 8);

      ReleaseDC(0, DC);


//      switch ( caps(get_extension(fn)) ){
//        case 'GIF' :
//             image = Gif_ReadGraphicFile( fn );
//      }


//      int i2 = image;
//      image = Dither256( i2 );
//      DeleteObject(i2);

      reduce = true;
      if((caps(get_extension(fn)) != "BMP") || (reduce))
      {
        tn = TempFileName("_mew_.bmp");
        if(!MewConvertToBmp( fn, tn, reduce ))
        {
          goto error_out;
//          if(reduce)
//          {
//            if(MewConvertToBmp( fn, tn, 1 ))
//            {
//              goto error_out;
//            }
//          }
        }
        fn = GetShortName(tn);
      }

      Image = loadbitmapfile( fn, ctrl, &w,&h,&pal,&r);

      if(tn != "")
      {
        del_file(tn);
        error_level = 0;
      }

      Set_Global_Str( "~WL_BMP" + hex_str(ctrl), "/IMG=" + str(image) + "/W=" + str(w) + "/H=" + str(h) +
          "/P=" + str(pal ));

   error_out:
      int twin = GetDlgItem( dlg, id + 8);
      struct trect tr;

      GetClientRect( twin, &tr );


      real rx;

      rx = real_i(old_fd.size) / 1024.0;
      if(old_fd.size < (1024 * 10))
      {
        s=rstr(rx,1,1) + "k";
      }
      else
      {
        s=remove_space(rstr(rx,10,0)) + "k";
      }

      //on = DlgFitFileName(on, tr.right);
      SetDlgItemText(dlg, id + 8,str(w) + "x" + str(h) + " " + s );


      if(setp)
      {
        int bid = 1000,jx;
        tn = parse_str("/S=", global_str( "^wl_EditCtrl" + str(id)));
        fn = caps(parse_str("/H=", tn));
        on = caps(parse_str("/W=", tn));

        if(fn != "")
        {
          for ( jx=0; jx<g_wl_EditAttribCount; jx++  )
          {
            if(caps(parse_str("/N=",global_str( "^wl_EditCtrl" + str(bid)))) == fn)
            {
              SetDlgItemText(dlg, bid+2, str(h));
            }
            if(caps(parse_str("/N=",global_str( "^wl_EditCtrl" + str(bid)) ))== on)
            {
              SetDlgItemText(dlg, bid+2, str(w));
            }
            bid+=10;
          }
        }
      }
      RedrawWindow( ctrl, 0, 0, RDW_INVALIDATE );
    }
  }
}

int wl_GraphicProc ( int &retval, int ctrl, int message, int wparam, int lparam, str parms ) No_Break trans2
{
  int result = 0;

  switch ( message )
	{
    case WM_DESTROY :
      {
        wl_DestroyImage( ctrl );
      }
      break;

    case WM_PAINT :
      {
          if((Global_str("~WL_BMP" + hex_str(ctrl)) == ""))
          {
            wl_SetNewBitmap( parse_int("/DLGHANDLE=", parms), parse_int("/ID=", parms) - 6, false);
          }
          int image, pal;

          image = parse_int("/IMG=",Global_str("~WL_BMP" + hex_str(ctrl)));

          pal = parse_int("/P=",Global_str("~WL_BMP" + hex_str(ctrl)));
          int w = parse_int("/W=",Global_str("~WL_BMP" + hex_str(ctrl)));
          int h = parse_int("/H=",Global_str("~WL_BMP" + hex_str(ctrl)));
          int x = 0;
          int y = 0;

          struct TPaintStruct pi;
          struct trect tr;
          int nw,nh,memdc, shrink1 = 0,shrink2 = 0;
          int r,t = 0;


          if (Image != 0)
          {
            make_message("cool");
            BeginPaint (ctrl, &pi);
            GetClientRect( ctrl, &tr );
            --tr.right;
            --tr.bottom;


            int brs = CreateSolidBrush(GetSysColor(COLOR_BTNFACE ));

            FillRect(pi.hdc,&tr, brs );

            DeleteObject(brs);

            nw = w;
            nh = h;
            if(nw > tr.right)
            {
              shrink2 = 100 - (((nw - tr.right) * 100) / nw);
              nw = tr.right;
              nh = ((nh * shrink2) / 100);
            }
            if(nh > tr.bottom)
            {
              shrink2 = 100 - (((nh - tr.bottom) * 100) / nh);
              nh = tr.bottom;
              nw = ((nw * shrink2) / 100);
            }


            if(nh < tr.bottom)
            {
              y = (tr.bottom / 2) - (nh / 2);
            }
            if(nw < tr.right)
            {
              x = (tr.right / 2) - (nw / 2);
            }

            //make_message( str(x) + " " + str(y));

            MemDC = CreateCompatibleDC(pi.hDC);
            int OldBitmap = SelectObject(MemDC, Image);


            SelectPalette(pi.hdc, pal, True);
            SelectPalette(MemDC, pal, True);
            SetStretchBltMode (pi.hdc, STRETCH_DELETESCANS);
            StretchBlt (pi.hdc, x, y,
              nw, nh,
              MemDC, 0, 0, w, h, SRCCOPY);
            //BitBlt(pi.hdc, 0, 0, W, H, MemDC, 0, 0, SRCCopy);
            SelectObject(MemDC, OldBitmap);
            DeleteDC(MemDC);
            EndPaint( ctrl, &pi);
          }
//          //return(1);
        break;
      }
	}
	return (result);

}

global
{
  str last_graphic_path;
}


int wl_ChooseGraphic( str &fn ) trans2
{
  int result;
  int flags = 0;
  str tpath[1000] = fprompt_last_path;

  if(last_graphic_path == "")
  {
    last_graphic_path = AddTrailingSlash(g_RootPath) + "*.gif *.jpg";
  }

  if(fn == "")
  {
    fn = last_graphic_path;
  }
  else
  {
    fn=wl_XlateUrl( fn, 1, "" );
  }

  fprompt_last_path = last_graphic_path;
  result = FileNamePrompt( fn,      // The variable to store the filename
                      "Select Graphic File",    // [80] the title of the dialog
                      "GFXFILEHISTORY",  // [20] the name of the history list
                      "",     // [80] help index
                      flags   // Misc flags(see defines)
											);
  if(result)
  {
    fn=wl_XlateUrl( fn, 0, "" );
  }

  last_graphic_path = fprompt_last_path;
  fprompt_last_path = tpath;
  return(result);

}

void wl_LaunchGraphicEdit(     int dlghandle = parse_int("/DLGHANDLE=",mparm_str),
                               int datahandle = parse_int("/DATAHANDLE=", mparm_str),
                               int id = parse_int("/ID=", mparm_str)
                            ) trans2
{
  str fn;
  GetDlgItemText( dlghandle, id, fn, 255 );
  Launch_HelperApp(fn, True, True);
  return_int = 0;
}

void wl_EditSetChooseGraphic(  int dlghandle = parse_int("/DLGHANDLE=",mparm_str),
                               int datahandle = parse_int("/DATAHANDLE=", mparm_str),
                               int id = parse_int("/ID=", mparm_str)
                            ) trans2
{
  str fn;
  GetDlgItemText( dlghandle, id, fn, 255 );
  if(wl_ChooseGraphic(fn))
  {
    SetDlgItemText( dlghandle,id, fn );
    wl_SetNewBitmap( dlghandle, id - 2, true);
  }
  return_int = 0;
}

#define _wl_PREVIEW_WIDTH (160)
#define _wl_PREVIEW_HEIGHT (_wl_PREVIEW_WIDTH / 3)

void wl_BuildEditSet( str parms, struct _wl_HtmlContext ctx, int dlg, int vpos, int &hpos) trans2
{
  str n[40] = Shorten_Str(parse_str("/N=", parms));
  int t = Parse_int( "/T=", parms );
  str tstr,tstr2;
  int jx,jy,count, ic;
  int ec = ctx.attribwidth + 12 + vpos;
  int baseid = parse_int("/ID=", parms );

  set_global_str( "^wl_EditCtrl" + str(baseid),parms);

  switch ( t )
  {
    case _wl_ATTR_SEPERATOR :
//      DlgAddCtrl( dlg, DLG_BlackRect, "", vpos,DLG_Units | ( ((hpos - 1) * 12) + 6), 70, DLG_Units | 1, -1, 0, "");
      hpos+=8;
      break;

    case _wl_ATTR_GRAPHIC :
      jy = g_wl_graphicy;

      DlgAddCtrl( dlg, DLG_CheckBox, n, _WL_GRAPHICCOLUMN, DLG_Units | jy, 0, 0,baseid,0, "" );
      DlgSetInt(dlg, baseid, wl_GetHtmlContextValue( ctx, n, tstr));

      jy+=12;

      DlgAddCtrl( dlg, DLG_Text, tstr, _WL_GRAPHICCOLUMN,  DLG_Units | jy, DLG_Units | _WL_PREVIEW_WIDTH, 0,baseid + 2,0, "/ML=260" );

      jy+=14;


      DlgAddCtrl( dlg, DLG_Static, "", _WL_GRAPHICCOLUMN,  DLG_Units | jy,
        DLG_Units | _wl_PREVIEW_WIDTH,
        DLG_Units | _wl_PREVIEW_HEIGHT, baseid + 6, 0, "/SUBCLASS=wl_GraphicProc" );

      DlgAddCtrl( dlg, DLG_WhiteRect, "", _WL_GRAPHICCOLUMN, DLG_Units |  jy + 2,
        DLG_Units | _wl_PREVIEW_WIDTH + 1,
        DLG_Units | _wl_PREVIEW_HEIGHT - 4, -1, 0, "" );

      jy+=_wl_PREVIEW_HEIGHT;

      DlgAddCtrl( dlg, DLG_PushButton, "Browse" , DLG_PosOffset, Dlg_PosOffset | DLG_Units | _wl_PREVIEW_HEIGHT, 10, DLG_Units | 10,baseid + 4,0, "/M=wl_EditSetChooseGraphic /ID=" + str(baseid + 2) );
      DlgAddCtrl( dlg, DLG_PushButton, "Edit" , DLG_PosOffset | (10), Dlg_PosOffset, 9, DLG_Units | 10,baseid + 5,0, "/NRA=1/M=wl_LaunchGraphicEdit /ID=" + str( baseid + 2) );
      DlgAddCtrl( dlg, DLG_Static,"",
          Dlg_PosOffset | 10, DLG_PosOffset, 20, 0, baseid + 8, 0, "");

      jy += 24;

      g_wl_graphicy = jy;


      ++g_wl_GraphicCount;
      Set_Global_Int( "!wlGraphicID" + str(g_wl_GraphicCount), baseid);
      break;


    default:
      DlgAddCtrl( dlg, DLG_CheckBox, n, vpos, DLG_Units | hpos, 0, 0,baseid,0, "" );
      DlgSetInt(dlg, baseid, wl_GetHtmlContextValue( ctx, n, tstr));

      switch ( t )
      {
        case _WL_ATTR_FILE :
        case _WL_ATTR_FONT :
        case _WL_ATTR_TEXT :
                DlgAddCtrl( dlg, DLG_Text, tstr  , _WL_EDITCOLUMN, Dlg_PosOffset, _WL_EDITTEXTWIDTH, 0,baseid + 2,0, "/ML=500" );
                break;


        case _WL_ATTR_FONTSIZE :
                DlgAddCtrl( dlg, DLG_Integer, "", _WL_EDITCOLUMN, Dlg_PosOffset, 10, 0,baseid + 2,0, "" );
                jx = xpos("+", tstr,1);
                if(jx)
                {
                  tstr = str_del(tstr,jx,1);
                  jx = 1;
                }
                else
                {
                  jx = xpos("-", tstr,1);
                  if(jx)
                  {
                    tstr = str_del(tstr,jx,1);
                    jx = 2;
                  }
                }
                val(ic,tstr);
                DlgSetInt( dlg, baseid+2, ic);
                DlgAddCtrl( dlg, DLG_RadioButton,"+",_WL_EDITCOLUMN + 14, Dlg_PosOffset, 0, 0, baseid + 4, 0, "" );
                DlgSetInt( dlg, baseid + 4, (jx == 1));
                DlgAddCtrl( dlg, DLG_RadioButton,"-",Dlg_PosOffset + 6, Dlg_PosOffset, 0, 0, baseid + 5, 0, "" );
                DlgSetInt( dlg, baseid + 5, (jx == 2));
                DlgAddCtrl( dlg, DLG_RadioButton,"Absolute",Dlg_PosOffset + 6, Dlg_PosOffset, 0, 0, baseid + 6, 0, "" );
                DlgSetInt( dlg, baseid + 6, (jx == 0));
                break;

        case _WL_ATTR_IPERCENT :
                DlgAddCtrl( dlg, DLG_Integer, "", _WL_EDITCOLUMN, Dlg_PosOffset, 10, 0,baseid + 2,0, "" );
                jx = xpos("%", tstr,1);
                if(jx)
                {
                  tstr = str_del(tstr,jx,1);
                }
                val(ic,tstr);
                DlgSetInt( dlg, baseid+2, ic);
                DlgAddCtrl( dlg, DLG_CheckBox,"%",_WL_EDITCOLUMN + 14, Dlg_PosOffset, 0, 0, baseid + 4, 0, "" );
                DlgSetInt( dlg, baseid + 4, (jx != 0));
                break;


        case _WL_ATTR_URL :
                DlgAddCtrl( dlg, DLG_Text, tstr,
                  _WL_EDITCOLUMN, Dlg_PosOffset, _WL_EDITTEXTWIDTH, 0,
                  baseid + 2, 0, "/ML=260" );
                DlgAddCtrl ( dlg, DLG_PushButton, "...",
                  Dlg_PosOffset + _WL_EDITTEXTWIDTH + 1,  Dlg_PosOffset, 0, 0,
                  baseid + 4, 0, "/M=WL_UrlDatabase /UI=1/ID=" + str (baseid + 2));
                break;

        case _WL_ATTR_COLOR :
                DlgAddCtrl( dlg, DLG_Text, tstr  , _WL_EDITCOLUMN, Dlg_PosOffset, 15, 0,baseid + 2,0, "/ML=40/HISTORY=!WL_COLORLIST/xSUBCLASS=wl_ColorSelectSC" );
                DlgAddCtrl( dlg, DLG_Static, "", Dlg_PosOffset + 16,  Dlg_PosOffset | Dlg_Units , 5, DLG_Units | 10, baseid + 3, 0, "/SUBCLASS=wl_ColorButtonProc");
                DlgAddCtrl( dlg, DLG_PushButton, "..." , DLG_PosOffset + 6, Dlg_PosOffset | DLG_Units | 1, 0, DLG_Units | 9,baseid + 4,0,
                    "/M=wl_EditSetChooseColor /ID=" + str(baseid + 2) );
                break;

        case _WL_ATTR_INTEGER :
                DlgAddCtrl( dlg, DLG_Integer, "", _WL_EDITCOLUMN, Dlg_PosOffset, 10, 0,baseid + 2,0, "/ML=40" );
                val(ic,tstr);
                DlgSetInt( dlg, baseid+2, ic);
                break;


        case _WL_ATTR_CHOICE :
                Var_Parse_Str( "/S=", parms, tstr2);
                tstr = caps(tstr);
                jy = 1;
                jx = 0;
                count = 0;
                ic = 0;
                while(jx < svl(tstr2))
                {
                  jx = xpos(",", tstr2,jy);
                  if(!jx)
                    jx = svl(tstr2) + 1;

                  ++count;
                  if( tstr == Caps(Copy(tstr2,jy, jx - jy)))
                  {
                    ic=count;
                  }
                  tstr2 = Str_Ins( "()", Str_Del(tstr2,jx,1), jx );
                  jx += 2;
                  jy = jx;
                }
                DlgAddCtrl( dlg, DLG_Choice, tstr2, _WL_EDITCOLUMN, Dlg_PosOffset, 20, 0,baseid+2,0, "" );
                DlgSetInt( dlg, baseid + 2, ic);
                break;


      }
      hpos+=12;
  }

}

void wl_SetEditValue( str parms, struct _wl_HtmlContext ctx, int dlg ) trans2
{
  str n[40] = Shorten_Str(parse_str("/N=", parms));
  int baseid = parse_int("/ID=", parms ),
      f=0;
  str tstr;

  if(DlgGetInt( dlg,baseid))
  {
    switch ( Parse_Int( "/T=", parms ) )
    {
      case _WL_ATTR_SEPERATOR :
        break;

      case _WL_ATTR_TEXT :
      case _WL_ATTR_URL :
      case _WL_ATTR_GRAPHIC :
      case _WL_ATTR_COLOR :
      case _WL_ATTR_FONT :
      case _WL_ATTR_FILE :
              wl_SetHtmlContextValue( ctx, n, DlgGetStr( dlg, baseid + 2  ), _WL_QUOTED);
              break;

      case _WL_ATTR_CHOICE :
              wl_SetHtmlContextValue( ctx, n, DlgGetStr( dlg, baseid + 2  ), 0);
              break;

      case _WL_ATTR_FONTSIZE :
              tstr = Str(DlgGetInt(dlg, baseid + 2));
              if(DlgGetInt(dlg,baseid + 4))
              {
                tstr = "+" + tstr;
                f|=_WL_QUOTED;
              }
              else if(DlgGetInt(dlg,baseid + 5))
              {
                f|=_WL_QUOTED;
                tstr = "-" + tstr;
              }
              wl_SetHtmlContextValue( ctx, n, tstr,f);
              break;

      case _WL_ATTR_IPERCENT :
              tstr = Str(DlgGetInt(dlg, baseid + 2));
              if(DlgGetInt(dlg,baseid + 4))
              {
                tstr+="%";
                f|=_WL_QUOTED;
              }
              wl_SetHtmlContextValue( ctx, n, tstr,f);
              break;

      case _WL_ATTR_INTEGER :
              wl_SetHtmlContextValue( ctx, n, Str(DlgGetInt( dlg, baseid + 2  )),0);
              break;

      default:
              wl_SetHtmlContextValue( ctx, n, "",_WL_TOGGLE);

    }
  }
  else
  {
    if((Parse_Int( "/T=", parms )!= _WL_ATTR_SEPERATOR) && (n!=""))
      wl_RemoveHtmlContextValue( ctx, n );
  }
}

int wl_ContextEditProc(int &retval, int window, message, wparam, lparam, str parms) trans2
{
  int jx;
  switch ( message )
  {
    case WM_DESTROY :
      {
        for(jx=1;jx<=g_wl_GraphicCount;jx++)
          Set_Global_Int( "!wlGraphicID" + str(jx), 0);
      }
      break;

    case WM_ACTIVATEAPP :
      if(wparam)
      {
        for(jx=1;jx<=g_wl_GraphicCount;jx++)
        {
          wl_SetNewBitmap( window, Global_Int( "!wlGraphicID" + str(jx)),false);
        }
      }
      break;
    case WM_COMMAND :
      {
        str ctrlstr = global_str( "^wl_EditCtrl" + str(wparam - 2));

        if(svl(ctrlstr))
        {
          switch ( Parse_Int( "/T=", ctrlstr ))
          {
            case _WL_ATTR_TEXT :
            case _WL_ATTR_URL :
            case _WL_ATTR_GRAPHIC :
            case _WL_ATTR_FONT :
            case _WL_ATTR_FILE :
            case _WL_ATTR_FONTSIZE :
            case _WL_ATTR_IPERCENT :
            case _WL_ATTR_INTEGER :
                    if( (lparam >> 16 ) == en_change)
                    {
                      GetWindowText( lparam & 0xffff, ctrlstr, 250 );
                      if(ctrlstr == "")
                      {
                        SendDlgItemMessage( window, wparam - 2, bm_setcheck, 0, 0 );
                      }
                      else
                      {
                        SendDlgItemMessage( window, wparam - 2, bm_setcheck, 1, 0 );
                      }
                    }
                    break;

            case _WL_ATTR_COLOR :
                    if(( (lparam >> 16 ) == cbn_selchange) ||
                        (((lparam >> 16))== cbn_editchange))
                    {
                      switch ( lparam >> 16 )
                      {
                        case cbn_selchange :
                          SendMessageStr( lparam & 0xffff, cb_getlbtext,
                            SendMessage( lparam & 0xffff, cb_getcursel, 0,0),
                            ctrlstr );
                          break;

                        case cbn_editchange :
                          GetWindowText( lparam & 0xffff, ctrlstr, 250 );
                          break;
                      }

                      if(ctrlstr == "")
                      {
                        SendDlgItemMessage( window, wparam - 2, bm_setcheck, 0, 0 );
                      }
                      else
                      {
                        SendDlgItemMessage( window, wparam - 2, bm_setcheck, 1, 0 );
                      }
                      RedrawWindow(GetDlgItem( window, wparam + 1), 0, 0, RDW_INVALIDATE );
                    }
                    break;

            case _WL_ATTR_CHOICE :
                    if( ( lparam >> 16 ) == cbn_selchange)
                    {
                      GetWindowText( lparam & 0xffff, ctrlstr, 250 );
                      if(shorten_str(ctrlstr) == "")
                      {
                        SendDlgItemMessage( window, wparam - 2, bm_setcheck, 0, 0 );
                      }
                      else
                      {
                        SendDlgItemMessage( window, wparam - 2, bm_setcheck, 1, 0 );
                      }
                    }
                    break;

            default:
          }

        }
      }
      break;
  }
  return(DlgMessageProc(retval, window, message, wparam, lparam, parms));
}

int wl_EditDialog ( struct _wl_HtmlContext ctx ) trans2
{
  int tr = refresh;
  int dlg;
  int result = 0;
  int jy,tx,jx;
  int vpos = 1;

  str tstr;

  refresh = false;

  if ( ctx.flags & _WL_HASATTRIBS )
  {
    Set_Global_Str("!WL_COLORLIST","/#=16");
    Set_Global_Str("!WL_COLORLIST1","Black");
    Set_Global_Str("!WL_COLORLIST2","Olive");
    Set_Global_Str("!WL_COLORLIST3","Teal");
    Set_Global_Str("!WL_COLORLIST4","Red");
    Set_Global_Str("!WL_COLORLIST5","Blue");
    Set_Global_Str("!WL_COLORLIST6","Maroon");
    Set_Global_Str("!WL_COLORLIST7","Navy");
    Set_Global_Str("!WL_COLORLIST8","Gray");
    Set_Global_Str("!WL_COLORLIST9","Lime");
    Set_Global_Str("!WL_COLORLIST10","Fuchsia");
    Set_Global_Str("!WL_COLORLIST11","White");
    Set_Global_Str("!WL_COLORLIST12","Green");
    Set_Global_Str("!WL_COLORLIST13","Purple");
    Set_Global_Str("!WL_COLORLIST14","Silver");
    Set_Global_Str("!WL_COLORLIST15","Yellow");
    Set_Global_Str("!WL_COLORLIST16","Aqua");

    g_wl_GraphicCount = 0;
    g_wl_graphicy = 0;
    DlgCreate(dlg);

    DlgAddCtrl( dlg, DLG_BitmapStatic, 'BT_HTML_158', 1,  1, 0, 0, -1, 0, "");
    DlgAddCtrl( dlg, DLG_Static, parse_str("DESC=",global_str("@WL:" + ctx.tag_name)), 8,  DLG_Units|4, 0, 0, -1, 0, "");
    vpos+=18;

    for(jx=1;jx<=ctx.attribcount;jx++)
    {
      wl_BuildEditSet( global_str( ctx.attribname + str(jx)), ctx, dlg, 2, vpos )
    }

    g_wl_EditAttribCount = ctx.attribcount;

    if(!ctx.attribcount)
    {
      DlgAddCtrl( dlg, DLG_Static, "There are no parameters for this tag", Dlg_PosOffset,  Dlg_PosOffset, 0, 0, -1, 0, "");
    }

    Set_Highlight( ctx.start_line, ctx.start_col,
        ctx.end_line, ctx.end_col + 1);

    jx = vpos;
    g_wl_GraphicY-=12;
    if(g_wl_GraphicCount)
    {
      jy = g_wl_GraphicY;
      if(jy > jx)
      {
        jx = jy - 18;
      }
      else
      {
        jy = jx + 18;
      }
      DlgAddCtrl( dlg, DLG_BlackFrame, "", ctx.attribwidth + 12 + _WL_COLUMN_WIDTH, 1,DLG_Units | _wl_PREVIEW_WIDTH + 16,
        DLG_Units | jy, -1, 0, "");

    }

    DlgAddCtrl( dlg, DLG_PushButton, "Ok", 1, DLG_Units | (jx + 8), DLG_StanBtnWidth,0,110,DLGF_DefButton, "/R=1" );
    DlgAddCtrl( dlg, DLG_PushButton, "Cancel", Dlg_PosOffset | (Dlg_StanBtnWidth + 1), DLG_PosOffset, DLG_StanBtnWidth,0,111,0, "/R=0" );
    DlgAddCtrl( dlg, DLG_PushButton, "&Help", ctx.attribwidth + _WL_COLUMN_WIDTH, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=2" );

    result = DlgExecute( dlg, 1000,"Edit <" + ctx.tag_name + "> Tag",
             HlpGetFileName( g_wlHtmlHelp ) + "^<" + ctx.tag_name + ">",
             "/HOOK=wl_ContextEditProc", 0 );

    for(jx = 1; jx<=ctx.attribcount; jx++ )
    {
      set_global_str( "^wl_EditCtrl" + parse_str("/ID=",Global_Str( ctx.attribname + str(jx))),"");
    }

    if (result)
    {
      for(jx = 1; jx<=ctx.attribcount; jx++ )
      {
        wl_SetEditValue( Global_Str( ctx.attribname + str(jx)), ctx, dlg );
      }
    }
    DlgKill(dlg);
    Set_Highlight( ctx.start_line, ctx.start_col,
        ctx.end_line, ctx.end_col + 1);
    Set_Global_Str("!WL_COLORLIST","");
    for(jx = 1;jx<=16;jx++)
      Set_Global_Str("!WL_COLORLIST" + str(jx),"");
  }
  return ( result);
}


void wl_EditContextLow( struct _wl_HtmlContext ctx ) trans2
/********************************************************************
                                                     Multi-Edit Macro
                                                      5/29/96 10:40PM

  Function: Edit the html tag under the cursor
********************************************************************/
{
  goto_mark;
  mark_pos;
  refresh = TRUE;
  Set_Highlight( ctx.start_line, ctx.start_col,
      ctx.end_line, ctx.end_col + 1);
  // redraw;
  refresh = false;

  switch ( caps(ctx.tag_name) )
  {
    case '!' :
        if(wl_FindHtmlContextValue( ctx, 'CCID'))
        {
          // curstring is a common code section
          set_global_int('!html_owinid', window_id);
          rm('html^wl_SetCommonCode /CCID='+wl_ParseHtmlContextValue( ctx ));
        }
        break;

    default :
        wl_EditDialog(ctx);
        break;
  }
}





void wl_ContextHelp( ) trans2
/********************************************************************
                                                     Multi-Edit Macro
                                                      5/29/96 10:40PM

  Function: Get help for the html tag under the cursor
********************************************************************/
{
  int tr = refresh;
  struct _wl_HtmlContext ctx;
  str curstring;
  refresh = false;
  push_undo;
  mark_pos;
  if( wl_GetHtmlContext(ctx,0) )
  {
    switch ( caps(ctx.tag_name) )
    {
      case '!--BEGIN' :
      case '!--END' :
          rm("MEWHELP /H=WEBLAIR^Common Code Manager");
          break;

       default:
          wl_TagHelp( ctx.tag_name );
    }
    wl_ReleaseHtmlContext(ctx);
  }
  else
  {
    Rm( "MewHelp /H=" + HlpGetFileName( g_wlHtmlHelp ) + "^" );
  }
  goto_mark;
  pop_undo;
  refresh = tr;
}



void wl_EditContext( ) trans2
/********************************************************************
                                                     Multi-Edit Macro
                                                      5/29/96 10:40PM

  Function: Edit the html tag under the cursor
********************************************************************/
{
  int tr = refresh;
  int no_mark = 0;
  struct _wl_HtmlContext ctx;
  str curstring;
  refresh = false;

  push_undo;
  mark_pos;
  if( wl_GetHtmlContext(ctx,0) )
  {
    switch ( caps(ctx.tag_name) )
    {
      case '!' :
      case '!--BEGIN' :
      case '!--END' :
          if(wl_FindHtmlContextValue( ctx, 'CCID'))
          {
            // curstring is a common code section
            curstring = wl_ParseHtmlContextValue( ctx );
            set_global_int('!html_owinid', window_id);
            rm('html^wl_SetCommonCode /CCID='+curstring);
            pop_mark;
            no_mark = 1;
          }
          break;

       default:
          if(!(( parse_int("/NA=", mparm_str) ) &&  (ctx.attribcount == 0)))
          {
            wl_EditContextLow( ctx );
          }
    }
    if ( parse_int("/EOT=", mparm_str))
    {
      cursor_to_line( ctx.end_line );
      goto_col(ctx.end_col + 1);
      pop_mark;
      mark_pos;
    }
    wl_ReleaseHtmlContext(ctx);
  }
  if(!no_mark)
    goto_mark;

  pop_undo;
  refresh = tr;
}

void wl_Template() trans2
{
  left;
  rm("WL_EditContext /NA=1/EOT=1");
}



str wl_TagCase( str tn, int tx ) trans2
{
  str tstr = tn;
  if (( tx & _wl_FM_TagNames_ProperCase ) == _wl_FM_TagNames_ProperCase )
  {
    if(copy(tn,1,1) == "/")
    {
      tstr = caps(copy(tn,1,2)) + lower(copy(tn,3,max_line_length));
    }
    else
    {
      tstr = copy(caps(tn),1,1) + lower(copy(tn,2,max_line_length));
    }
  }
  else
  if( tx & _wl_FM_TagNames_LowerCase )
  {
    tstr = lower(tn);
  }
  else
  if ( tx & _wl_FM_TagNames_UpperCase )
  {
    tstr = caps(tn);
  }
  return(tstr);
}



void wl_CreateTag( str tn= parse_str("/T=", mparm_str),
                   int edit_tag = parse_int("/E=", mparm_str),
                   int force_end_tag = parse_int("/FE=", mparm_str),
                   int leave_cursor = parse_int("/C=", mparm_str ),
                   str attributes = parse_str("/A=", mparm_str)) trans2
{
  int tr=refresh;
  refresh = false;
  if(!g_wl_TagListSet)
    wl_LoadTagList();

  if ( g_wl_TagListSet )
  {
    str astr[max_line_length] = global_str("@WL:" + tn);
    int tx = parse_int("MT=", astr );
    int tbs = block_stat;
    int tpb = persistent_blocks;
    int ti = insert_mode;
    int ttc,ttl,tc,fwc,tl;
    int tis = indent_style;
    int t_c_row = c_row;

    int ecl = 0,ecc = 0;

    push_undo;
    block_off;
    block_stat = tbs;

    indent_style = 1;
    insert_mode = TRUE;
    persistent_blocks = true;

    if(astr != "")
    {
      marking = false;
      mark_pos;

			if(tbs == 2)
			{
				if(block_line1 != block_line2)
				{
					make_message("Can't expand tags around multi-line columnar block.");
					beep;
					goto done;
				}
				tbs = 3;
				block_stat = 3;
			}

      if((Shorten_Str(Get_Line) == "") && !tbs )
      {

      }
      else
      {
        while((c_line > 1) && (shorten_str(get_line) == ""))
        {
          up;
        }
        first_word;
        fwc = c_col;
      }
      set_indent_level;
      goto_mark;
      tc = block_col1;
      ttc = c_col;
      if(!tbs)
      {
        block_col1 = c_col;
      }
      text( _CURSOR_MARK );

      if(!tbs)
      {
        block_col2 = c_col - 1;
        block_line1 = c_line;
        block_line2 = c_line;
        block_stat = 3;
      }

      if(tbs == 3)
      {
        if( c_line == block_line1)
        {
          block_col1 = tc;
        }
        if(c_line == block_line2)
        {
          if(c_col > block_col2)
          {
            block_col2 = c_col - 1;
          }
        }
      }


      // Do closing tag
      if( (tx & _wl_FM_Tag_MatchReq) || ((tx & _wl_FM_Tag_MatchOpt) && (tbs || force_end_tag)))
      {
        mark_pos;
        goto_line(block_line2);
        if(tbs == 1)
        {
          eol;
          cr;
        }
        else
        {
          goto_col(block_col2);
          right;
          if(tx & _wl_FM_XTag_BOL)
          {
//            if(!tbs)
//            {
//              cr;
//            }
//            else
            {
              tc = c_col;
              if(shorten_str(get_line) != "")
              {
                first_word;
                if(tc != c_col)
                {
                  goto_col(tc);
                  cr;
                }

                else
                  goto_col(tc);
              }
            }
          }
        }

        text( "</" + wl_TagCase( tn, g_wl_Format_Flags ) + ">");
        if(tx & _wl_FM_xTag_Eol)
        {
          if(!at_eol)
          {
            cr;
          }
        }
        text(_END_MARK);

        ecl = c_line;
        ecc = c_col;
        goto_mark;
      }

      // Do opening tag

      goto_line(block_line1);

      if(tbs == 1)
      {
        goto_col(1);
        cr;
        up;
        goto_col(fwc);
        ++t_c_row;
        ++ecl;
        //++block_line1;
      }
      else
      {
        first_word;
        tc = c_col;

        if(get_line == "")
          tc = block_col1;

        goto_col(block_col1);

        if( tx & _wl_FM_Tag_Bol )
        {
          if(tc != c_col)
          {
            cr;
            ++t_c_row;
            ++ecl;
          }
        }
      }
      ttl = c_line;
      ttc = c_col;
      if(attributes != "")
      {
        text( "<" + wl_TagCase( tn, g_wl_Format_Flags ) + " " + attributes + ">");
      }
      else
      {
        text( "<" + wl_TagCase( tn, g_wl_Format_Flags ) + ">");
      }


      if((tx & _wl_FM_Tag_Eol))
      {
        if(tbs != 1)
        {
          cr;
          ++t_c_row;
          ++ecl;
        }
        else
        {
          down;
          first_word;
        }
        if(tx & _wl_FM_Tag_Indent)
        {
//          if(!tbs)
//          {
//            tab_right;
//          }
//          else
          {
            IndBlk(0, 0,"/NEM=1");
          }
        }
      }


      if( edit_tag )
      {
        goto_line(ttl);
        goto_col(ttc);
        struct _wl_HtmlContext ctx;
        if( wl_GetHtmlContext(ctx,0) )
        {
          if(ctx.attribcount)
          {
            if (wl_EditDialog(ctx) == 0) {
            }
          }
          wl_ReleaseHtmlContext(ctx);
        }
      }

      if(ecl)
      {
        mark_pos;
        goto_line(ecl);
        goto_col(1);
        if(find_text(_END_MARK,0,0))
        {
          for(tc=1;tc<=length(_END_MARK);tc++)
            del_char;

          ecl = c_line;
          ecc = c_col;
        }
        goto_mark;
      }

      mark_pos;
      goto_col(1);
      if(find_text(_CURSOR_MARK,0,0))
      {
        pop_mark;
        for(tc=1;tc<=length(_CURSOR_MARK);tc++)
          del_char;

        MEW_Set_C_Row( cur_window,t_c_row );
      }
      else
      {
        goto_mark;
      }


      if((leave_cursor == 1) && (ecl))
      {
        while(c_line < ecl)
          down;
        goto_col(ecc);
      }


     // goto_line(block_line1);
     // goto_col(block_col1);

    }
  done:
    persistent_blocks = tpb;


    block_stat = tbs;
    insert_mode = ti;
  done2:
    indent_style = tis;
    pop_undo;
    redraw;
  }
  refresh=tr;
}

void wl_ContextMenu( int menu = Parse_Int("/MENUHANDLE=",mparm_str) ) trans2
/********************************************************************
                              Multi-Edit Macro
                                6/3/96 5:22PM

  Function: Processes the right-mouse-button menu for Weblair specifc stuff
********************************************************************/
{
  struct _wl_HtmlContext ctx;

  int tr = refresh;
  str tstr,tstr2;
  int t,j;

  refresh = false;
  if((cur_char == "<") || (GetStatusAtCursor & 0x11))
  {
    mark_pos;
    if( wl_GetHtmlContext(ctx,0) )
    {
      goto_mark;
      //refresh = false;
      tstr2 = "WLContext";
      tstr = wcmdmapname;
      CreateMenuFromDBEx(tstr, tstr2, MENU_Popup | MENU_InsertAtTop, menu );

      t = Global_Int("!wlHelpWcmd");
      call process_menu;

      t = Global_Int("!wlContextWcmd");
      call process_menu;

      wl_ReleaseHtmlContext(ctx);

      refresh = TRUE;

      Set_Highlight( ctx.start_line, ctx.start_col,
          ctx.end_line, ctx.end_col + 1);
      goto done;
    }
    else
    {
      pop_mark;
    }
  }


  tstr2 = "WLContext";
  tstr = wcmdmapname;
  CreateMenuFromDBEx(tstr, tstr2, MENU_Popup | MENU_InsertAtTop, menu );
  DeleteMenu( menu, Global_Int("!wlHelpWcmd"), MF_BYCOMMAND );
  DeleteMenu( menu, Global_Int("!wlContextWcmd"), MF_BYCOMMAND );

done:
  refresh = tr;
  return();

process_menu:
  {
    if(t)
    {
      GetMenuString(menu, t, tstr, 255, MF_BYCOMMAND);
      j = xpos("<HTML>",tstr,1);
      if(j)
      {
        switch ( caps(ctx.tag_name) )
        {
          case '!' :
          case '!--BEGIN' :
          case '!--END' :
                if(wl_FindHtmlContextValue( ctx, 'CCID'))
                {
                  // curstring is a common code section
                  tstr2 = shorten_str(wl_ParseHtmlContextValue( ctx ));
                  tstr = Str_Ins("common code \"" + tstr2,Str_Del(tstr,j,11) + "\"", j );
                }
                else
                {
                  tstr = Str_Ins("common code",Str_Del(tstr,j,11), j );
                }

                break;

          default:
              tstr = Str_Ins(ctx.tag_name,Str_Del(tstr,j+1,4), j + 1 );
        }
        DeleteMenu(menu, t, MF_BYCOMMAND);
        InsertMenu(menu, 0, MF_BYPOSITION | MF_STRING, t, tstr );
      }
    }
    ret;
  }


}  // wl_ContextMenu

void WL_MouseDblClick( int flags = parse_int("/F=", mparm_str)) trans2
{
  struct _wl_HtmlContext ctx;

  int tr = refresh;
  str tstr;
  int t,j;
  int o_block_stat = block_stat;
  return_int = 0;

  refresh = false;
  if(GetStatusAtCursor & 0x11)
  {
    mark_pos;
    if( wl_GetHtmlContext(ctx,0) )
    {
      goto_mark;
      Set_Highlight( ctx.start_line, ctx.start_col,
          ctx.end_line, ctx.end_col + 1);

      right;
      left;
      if((ctx.flags & _WL_HASMATCH) &&
          (block_line1 == ctx.start_line) &&
          (block_line2 == ctx.end_line) &&
          (block_col1 == ctx.start_col) &&
          (block_col2 == ctx.end_col) /*&&
          (o_block_stat == 3)*/)
      {
        mark_pos;
        mark_pos;
        goto_line(ctx.end_line);
        goto_col(ctx.end_col + 1);
        if (wl_MatchTag(1, 1, "/" + ctx.tag_name))
        {
          block_line1 = ctx.start_line;
          block_col1 = ctx.start_col;
          block_line2 = c_line;
          block_col2 = c_col;
          //goto_mark;
          block_stat = 3;
          redraw;
        }
        else
        {
          goto_mark;
        }
      }
      else
      {
        block_line1 = ctx.start_line;
        block_line2 = ctx.end_line;
        block_col1 = ctx.start_col;
        block_col2 = ctx.end_col;
        block_stat = 3;
      }

      wl_ReleaseHtmlContext(ctx);
      return_int = 1;
    }
    else
    {
      pop_mark;
    }
  }
  refresh = tr;
}  // WL_MouseDblClick
