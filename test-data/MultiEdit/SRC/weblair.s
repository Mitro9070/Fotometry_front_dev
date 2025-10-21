// $HEADER: $
macro_file WEBLAIRX;

#include win32.sh
#include messages.sh
#include colordlg.sh
#include commdlg.sh

#include mew.sh
#include mewlib32.sh
#include metools.sh
#include dbtools.sh
#include meutil.sh
#include winexec.sh
#include fprompt.sh
#include mewhelp.sh
#include dialog.sh
#include stddlgs.sh
#include mewlist2.sh
#include template.sh
#include language.sh
#include c.sh

#include weblair.sh
//#include wltblwiz.sh
#include wlurlmgr.sh
#include wlbrsmgr.sh
#include webrowse.sh
#include wlparse.sh
#include project.sh

void HelperApp_Configure ()
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/15/96 1:39PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int orm = refresh;
  refresh = 0;

  RM("DB /F=" + _ConfigFile+ "/LT=Helper Applications/HF=" + _Headers +
      '/HPT=HELPER.HDR/DPT=HELPER.DB');

  refresh = orm;
}


str Wl_Getassocinfo ( str srchdata=parse_str('/NAME=', mparm_str),
                      int instruct=parse_int('/INS=', mparm_str))
/********************************************************************
                                                       Multi-Edit Macro
                                                         1/5/96 2:59PM

  Function: Querys weblair.db for the directory or pathname associated with
 the passed string.
  Entry   : srchdata (/NAME=)     string you want to search for an association to.
            instruct (/INS=)      0 if you are passing a localdir name and want the html linkdir back
                                  1 if you are passing the html linkdir and want the localdir back
  Exit    : returns the string found in the association list.  Returns null if no association found.

 by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  str searchfield;
  int tempint,
      tempint3=0,
      tempint2=0,
      orgwin = window_id,
      orm = refresh,
      firstrec = 0,
      numrecs = 0,
      notfound = 1,
      jx = 0,
      flags;
  refresh = 0;
  if ( instruct )
    searchfield = 'LNK';
  else searchfield = 'LOC';

  if ( srchdata != '' )
  {
    flags = _dbf_NoDelWin;
    tempint = dbGetRecord(g_CurPrjName, _PRJ_ASSOCIATEPAGE, searchfield, srchdata, tempint3, flags, '');
    switch ( tempint )
    {
      case _NoError :
        if ( instruct )
        {
          srchdata=copy(srchdata, 6, (xpos('', srchdata, 2 ) - 6));
        }
        else
        {
          srchdata=copy(srchdata, (xpos('LNK=', srchdata, 0)+5), (length(srchdata)-xpos('LNK=', srchdata, 0)+4));
        }
        break;

      default :
        srchdata = '';
    }
  }
  else
  {
    dbGetPage(g_CurPrjName, _PRJ_ASSOCIATEPAGE, firstrec, numrecs);
    while ( notfound && (jx < numrecs) )
    {
      flags = _dbf_NoDelWin | _dbf_NoSwitchWin;
      dbgetrecord('', _PRJ_ASSOCIATEPAGE, '', srchdata, firstrec, flags, '');
      if ( instruct )
      {
        if ( !xpos('LNK=', srchdata, 1) )
        {
          notfound = 0;
          srchdata=copy(srchdata, 6, (xpos('', srchdata, 2 ) - 6));
        }
        else
        {
          jx++;
          firstrec++;
        }
      }
      else
      {
        if ( !xpos('LOC=', srchdata, 1) )
        {
          notfound = 1;
          srchdata=copy(srchdata, (xpos('LNK=', srchdata, 0)+5), (length(srchdata)-xpos('LNK=', srchdata, 0)+4));
        }
        else
        {
          jx++;
          firstrec++;
        }
      }
    }
    if(notfound)
        srchdata = '';

  }
  switch_win_id(orgwin);
  refresh = orm;
  return(srchdata);
}

str Wl_XlateUrl (str inputname = parse_str('/INAME=', mparm_str),
                 int instruct  = parse_int('/INS=', mparm_str),
                 str extension = parse_str('/EXT=', mparm_str))
/********************************************************************
                                                     Multi-Edit Macro
                                                        1/5/96 3:25PM

  Function: Translates a URL path to a local dir path or vice versa
  Entry   : inputname = path and filename of local file or URL to translate
            instruct  = 0 to translate a local filename into a URL
                        1 to translate a URL into a local filename
            extension = the extension you want tacked on the end of the
                        translated url
  Exit    : returns the translated string

 by John Perona copyright © 1997 American Cybernetics, Inc
***********************************************************************/
{
  str fname, retstr [ 260];
  int jx;
  int orm = refresh;

  refresh = 0;
  if ( !instruct )
  {
    fname = truncate_path(inputname);
    if ( extension != "")
    {
      fname = truncate_extension(fname) + extension;
    }
    inputname = get_path(inputname);
    if (inputname == "")
      inputname = g_RootPath;

    inputname=fexpand(inputname);
    refresh = orm;
    retstr = wl_GetAssocInfo(inputname, 0);
    if ( retstr == '' )
    {
      g_RootPath = AddTrailingSlash(g_RootPath);
      if ( caps(copy(inputname, 1, length(g_RootPath))) == caps(g_RootPath))
      {
        retstr = copy(inputname, length(g_RootPath) + 1, 500 );
        retstr = Translate (retstr, "/", "\\");
      }
      else
      {
        return( inputname + fname);
      }
    }
    return ( retstr + fname);
  }
  else
  {
    int lenlnkstr,
        jx = 0;
    if (extension=="")
    {
      extension = get_extension(inputname);
      if (extension != "")
      {
        extension = "." + extension;
      }
    }
    inputname = truncate_extension(inputname);
    lenlnkstr = length(inputname);
    do
    {
      jx = xpos("/", inputname, jx);
    } while ( xpos("/", inputname, ++jx) );

    fname = copy(inputname, jx, (lenlnkstr-jx+1)) + extension;
    inputname = str_del( inputname, jx, (lenlnkstr-jx+1));
    refresh = orm;
    retstr = wl_GetAssocInfo(inputname, 1);
    if ( retstr == '' )
    {

      inputname = Translate ( inputname, "\\", "/");
      if ( copy ( inputname, 1, 1) == "\\")
      {
        inputname = str_del (inputname, 1, 1);
      }

      return( AddTrailingslash(g_RootPath) + inputname + fname);
    }
    return(addtrailingslash(retstr)+fname);
  }
}

void Wl_Loadhtmlfile (str fname=parse_str('/FNAME=', mparm_str),
                   str ancpos=parse_str('/POS=', mparm_str))
/********************************************************************
                                                       Multi-Edit Macro
                                                         1/5/96 3:05PM

  Function: Gets the text under the cursor, attempts to search for that
 text in the HTML association list, and attempts to load the associated file.
  Entry   : fname = the url of the html file to load
            ancpos = the name anchor to go to once the file is loaded.
  Exit    : none

<IMG SRC="star.gif"> <A HREF="/products/evolve.html"> <B> EVOLVE for Windows

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int orm = refresh,
      orgwin = window_id;
  refresh = 0;

  fname = wl_XlateUrl(fname, 1, '');
  if ( fname == '' )
  {
    RM('messagebox /T=No Association Found!/M=No association found for this URL link.'+
       '  Please associate a local path with this URL path to use this feature.');
    switch_win_id(orgwin);
  }
  else
  {
    if ( !(file_exists(fname)) )
    {
      fname += 'l';
    }
    return_str = fname;
    rm("LDFILES /NRL=1/LC=1/DE=1");
    if ( ancpos != '' )
    {
      tof;
      find_text('< @A @NAME @= @"'+ancpos, 0, _RegExp);
    }
  }
  refresh = orm;
}


int Wl_Matchtag (int noshow = parse_int('/NS=', mparm_str),
                int slashtag = parse_int('/SF=', mparm_str),
                str tag = parse_str('/TAG=', mparm_str))
/********************************************************************
                                                       Multi-Edit Macro
                                                        3/19/96 6:22PM

  Function: Performs the actual tag matching for HTML
  Entry   : noshow = 1 if you want the found tag highlighted
            slashtag = 1 if we're searching forward for the matching tag
            tag = the search string to find
  Exit    : 1 if matching tag was found
            0 if matching tag was not found

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int slashfound,
      searchflags = _RegExp,
      found = 0,
      startline,
      startcol,
      jx = 0;
  if ( !slashtag )
  {
    searchflags = searchflags | _Backward;
  }
  while ( find_text(tag, 0, searchflags) )
  {
    slashfound = xpos('/', found_str, 1);
    if ( (slashtag == 1) && !slashfound )
    {
      jx++;
      right;
    }
    else if ( (slashtag == 0) && slashfound )
    {
      jx++;
      left;
    }
    else if ( jx != 0 )
    {
      jx--;
      if ( slashtag )
      {
        right;
      }
      else left;
    }
    else
    {
      found = 1;
      break;
    }
    if ( (c_line == 1) && (c_col == 1) )
    {
      break;
    }
  }
  if ( found && !noshow )
  {
    pop_mark;
    startline = c_line;
    startcol = c_col;
    goto_line(search_end_line);
    goto_col(search_end_col);
    set_highlight(startline, startcol, c_line, c_col);
    redraw;
  }
  else
  {
    goto_mark;
  }
  return(found);
}



void Wl_Htmlmatch (int srchmethod = parse_int('/SM=', mparm_str))
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/12/96 11:11AM

  Function: Performs construct matching for HTML
  Entry   : srchmethod = 0 if you just want to find the current tag
 ONLY THE ABOVE SRCHMETHOD WORKS, THE OTHERS NEED FURTHER DEVELOPMENT
                         1 to search from the current cursor position
                           onward checking all tags
                         2 to search the whole file, checking all tags
  Exit    : none

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  str owd = word_delimits,
      tag;
  int orm = refresh,
      slashtag;
  refresh = 0;
  word_delimits = '<> =".';

  if ( srchmethod != 0 )
  {
    mark_pos;
    if ( srchmethod == 2 )
    {
      tof;
    }
    while ( find_text('<', 0, 0) )
    {
      call get_tag;
      call find_tag;
    }
    goto_mark;
    make_message('Tag matching complete.');
  }
  else
  {
    right;
    word_left;
    while ( cur_char != '<' )
    {
      left;
    }
    word_right;
    call get_tag;
    call find_tag;
  }
  word_delimits = owd;
  refresh = orm;
  return();

get_tag:
  tag = get_word('<> =".');
  mark_pos;
  if ( XPos( '/', tag, 1 ) )
  {
    slashtag = 0;
    tag = '<.@'+str_del(tag, 1, 1)+'.@($^)@.@>';
    do
    {
      left;
    } while ( cur_char != '<' );
    left;
  }
  else
  {
    slashtag = 1;
    tag = '<.@'+tag+'.@($^)@.@>';
  }
ret;

find_tag:
  if (wl_MatchTag(srchmethod, slashtag, tag))
  {
    if ( !srchmethod )
    {
      make_message('Matching tag found');
    }
    else
    {
      make_message('Matching...');
    }
  }
  else
  {
    if ( !srchmethod )
    {
      rm('messagebox /T=HTML Error!/M=No matching tag was found./B=1');
    }
    else
    {
      beep;
      word_left;
      left;
      str_block_begin;
      right;
      make_message('put dialog here showing that '+get_word('<> =".')+' was not found?');
      right;
      block_end;
      read_key;
      block_off;
    }
  }
ret;
}


void Wl_Saveconfig()
/********************************************************************
                                                       Multi-Edit Macro
                                                        2/20/96 12:57PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

  Copyright © 1997 American Cybernetics, Inc
***********************************************************************/
{
  int oldim = insert_mode,
      infostart,
      numrecs,
      oldrecs,
      tempint,
      globtype,
      hdrwin,
      orgwinid = window_id;
  str tempstr,gn[32];

  insert_mode = 1;
  infostart = 0;
  numrecs   = 0;
  DBGetPage (_Headers, 'WLCONFIG.HDR', infostart, numrecs);
  goto_line (infostart);
  block_begin;
  goto_line (infostart + numrecs - 1);
  block_end;
  hdrwin  = cur_window;

  infostart = 1;
  oldrecs   = 0;
  DBGetPage (_ConfigFile, 'HTMLINFO.CFG', infostart, oldrecs);
	if ( oldrecs > 0) {
  	goto_line ( infostart + oldrecs - 1);
  	block_begin;
  	goto_line ( infostart);
  	block_end;
  	delete_block;
	}
	else {
		goto_line ( infostart);
	}
  window_copy (hdrwin);

  goto_line(infostart);
  do
  {
    goto_col(1);
    tempstr = get_word('=');
    if ( tempstr == '/GS' )
    {
      gn = parse_str('/GS=', get_line);
      put_line('/GS=' + gn + '=' + global_str(gn));
      globtype = 1;
    }
    else
    {
      gn = parse_str('/GI=', get_line);
      put_line('/GI=' + gn + '=' + str(global_int(gn)));
      globtype = 0;
    }
    down;
  } while ( --numrecs > 0 );
  save_file;

  WL_SaveBrowserInfo ();
  switch_win_id(orgwinid);
  insert_mode = oldim;
}

void Wl_Htmlcontext()
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/15/96 1:51PM

  Function: Gets what's under the cursor and attempts to perform
 various actions with it, including loading URL's, modifying common
 code sections, etc.
  Entry   : none
  Exit    : none

***********************************************************************/
{
  struct _wl_HtmlContext ctx;

  str curstring,
      nameanchor = '';

  int tempint,
      orgwinid = window_id;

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
            orgwinid = 0;
          }
          break;

     default:
          if(wl_FindHtmlContextValue( ctx, 'HREF'))
          {
          do_launch:
            curstring = wl_ParseHtmlContextValue(ctx);
            if ( XPos( '.htm', curstring, 1 ) )
            {
              // curstring is an HTML URL
              if ( xpos('#', curstring, 1) )    // If the URL has an name anchor specified...
              {
                tempint = xpos('#', curstring, 1);
                nameanchor = copy(curstring, (tempint+1), (length(curstring)-tempint));
                curstring = copy(curstring, 1, (tempint-1));
              }
              wl_LoadHtmlFile(curstring, nameanchor);
              orgwinid = window_id;
            }
            else
            {
              Launch_HelperApp( curstring, True, True );
            }
          }
          else
          if(wl_FindHtmlContextValue( ctx, 'SRC'))
          {
            goto do_launch;
          }
          break;

    }
    switch_win_id(orgwinid);
    wl_ReleaseHtmlContext( ctx );
  }
}

void wl_TagExpansion(str tag=parse_str('/TAG=', mparm_str));
/********************************************************************
                                                       Multi-Edit Macro
                                                         2/2/96 8:13AM

  Function: Turns refresh off for tag expansion, making it faster and
 eliminating the problem of the expansion macro not redrawing the screen.
  Entry   : tag = the name of the weblair template you want expanded
  Exit    : none

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int orm = refresh;
  refresh = 0;
  rm('template^tmpbuttonexpand /S=WEBLAIR/N='+tag);
  refresh = orm;
}


int wl_HexVal(str istr)
/********************************************************************
                                                       Multi-Edit Macro
                                                         2/9/96 3:01PM

  Function: Converts a string hex value to an integer.  For example,
 Hex_Str will convert 'A' to 10.  Supports multiple digits (tested up to
 6 hex digits).
  Entry   : istr = the string representation of a hex number to be converted
  Exit    : returns an integer containing the converted string

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  str cchar[1];
  int cdigit, result = 0;
  istr = caps(istr);
  while ( length (istr) > 0 )
  {
    cchar = str_char(istr, 1);
    cdigit = ascii(cchar);
    if ( (cdigit >= 48) && (cdigit <= 57) )
    {
      cdigit = cdigit - 48;
    }
    else if ( (cdigit >= 65) && (cdigit <= 70) )
    {
      cdigit = cdigit - 55;
    }
    else
    {
      return(-1);
    }
    istr = str_del(istr, 1, 1);
    result = ((result << 4) + cdigit);
  }
  return(result);
}

int wl_HTMLColorCustomHook( int dlg, int message, int wparam, int lparam, struct tChooseColor hcrec )
{
  int result = 0;

  switch ( message )
  {
		case WM_INITDIALOG :
      Subclass_With_Macro (GetDlgItem (dlg, COLOR_RED),  "wl_RGBCtrlProc", "");
      Subclass_With_Macro (GetDlgItem (dlg, COLOR_GREEN),  "wl_RGBCtrlProc", "");
      Subclass_With_Macro (GetDlgItem (dlg, COLOR_BLUE),  "wl_RGBCtrlProc", "");
      Subclass_with_macro (GetDlgItem (dlg, COLOR_HTMLSAMP), "wl_SampCtrlProc", "");
      g_SetRGB = RegisterWindowMessage(SETRGBSTRING);
      SendMessage(dlg, g_SetRGB, 0, g_RGBBack);
      g_CurColItem = 1;
      SendDlgItemMessage(dlg, COLOR_HTMLBACK, BM_SETCHECK, 1, 0);
      break;
    case WM_COMMAND :
      switch ( wparam )
      {
        case COLOR_HTMLBACK :
          SendMessage(dlg, g_SetRGB, 0, g_RGBBack);
          g_CurColItem = 1;
          break;
        case COLOR_HTMLTEXT :
          SendMessage(dlg, g_SetRGB, 0, g_RGBText);
          g_CurColItem = 2;
          break;
        case COLOR_HTMLLINK :
          SendMessage(dlg, g_SetRGB, 0, g_RGBLink);
          g_CurColItem = 3;
          break;
        case COLOR_HTMLVLNK :
          SendMessage(dlg, g_SetRGB, 0, g_RGBVLnk);
          g_CurColItem = 4;
          break;
        case COLOR_HTMLALNK :
          SendMessage(dlg, g_SetRGB, 0, g_RGBALnk);
          g_CurColItem = 5;
          break;
        case COLOR_HTMLOK :
          int count = 5, oim = insert_mode;
          str srchstr, tempstr;
          insert_mode = 1;
          tof;
          find_text('<body', 0, 0);
          goto_line(search_end_line);
          goto_col(search_end_col);
          mark_pos;
          while ( count > 0 )
          {
            switch ( count )
            {
              case 5 :
                srchstr = 'ALINK=';
                break;
              case 4 :
                srchstr = 'VLINK=';
                break;
              case 3 :
                srchstr = 'LINK=';
                break;
              case 2 :
                srchstr = 'TEXT=';
                break;
              case 1 :
                srchstr = 'BGCOLOR=';
                break;
            }
            if ( find_text(' '+srchstr, 5, 0) )
            {
              goto_line(search_end_line);
              goto_col(search_end_col);
              str_block_begin;
              forward_till_not('0123456789ABCDEF"#');
              block_end;
              delete_block;
              tempstr = hex_str(((global_int('!HTMLRGB'+srchstr) & 0xFF0000) >> 16) | (global_int('!HTMLRGB'+srchstr) & 0x00FF00) | ((global_int('!HTMLRGB'+srchstr) & 0x0000FF) << 16));
              while ( length(tempstr) < 6 )
              {
                tempstr = '0'+tempstr;
              }
              text('"#'+tempstr+'"');
              goto_mark;
              mark_pos;
            }
            else
            {
              goto_mark;
              mark_pos;
              block_off;
              tempstr = hex_str(((global_int('!HTMLRGB'+srchstr) & 0xFF0000) >> 16) | (global_int('!HTMLRGB'+srchstr) & 0x00FF00) | ((global_int('!HTMLRGB'+srchstr) & 0x0000FF) << 16));
              while ( length(tempstr) < 6 )
              {
                tempstr = '0'+tempstr;
              }
              text(' '+srchstr+'"#'+tempstr+'"');
            }
            count--;
          }
          pop_mark;
          insert_mode = oim;
          make_message('<BODY> tag updated.');
          sendmessage(dlg, WM_SYSCOMMAND, SC_CLOSE, 0);
          return(0);
      }
      break;

  }
  return(result);
}

int wl_RGBCtrlProc ( int &retval, int ctrl, int message, int wparam, int lparam, str parms ) No_Break

{
  int result = 0;

	switch ( message )
	{
    case WM_GETTEXT :
      if ( !g_NoGetText )
      {
        InvalidateRect(getdlgitem(getparent(ctrl), COLOR_HTMLSAMP), 0, TRUE);
      }
      break;
	}
	return (result);
}

int wl_SampCtrlProc ( int &retval, int ctrl, int message, int wparam, int lparam, str parms ) No_Break

{
  int result = 0;

  switch ( message )
	{
    case WM_ERASEBKGND :
      result = 1;
      break;
    case WM_PAINT :
      str r,g,b;
      int ir, ig, ib, brush, dc;
      struct TRect tr;
      struct TRect r1;
      struct TPaintStruct pi;

      g_NoGetText += 1;
      GetWindowText(getdlgitem(getparent(ctrl), COLOR_RED), r, 5);
      GetWindowText(getdlgitem(getparent(ctrl), COLOR_GREEN), g, 5);
      GetWindowText(getdlgitem(getparent(ctrl), COLOR_BLUE), b, 5);
      val(ir, r);
      val(ig, g);
      val(ib, b);
      switch ( g_CurColItem )
      {
        case 1 :
          g_RGBBack = ((ib << 16) | (ig << 8) | (ir));
          break;
        case 2 :
          g_RGBText = ((ib << 16) | (ig << 8) | (ir));
          break;
        case 3 :
          g_RGBLink = ((ib << 16) | (ig << 8) | (ir));
          break;
        case 4 :
          g_RGBVLnk = ((ib << 16) | (ig << 8) | (ir));
          break;
        case 5 :
          g_RGBALnk = ((ib << 16) | (ig << 8) | (ir));
          break;
      }
      dc = BeginPaint(ctrl, &pi);
      brush = CreateSolidBrush (g_RGBBack);
      GetClientRect(ctrl, &r1);
      FillRect(pi.hdc, &r1, brush);
      DeleteObject( brush );
      SetBkMode(pi.hdc, TRANSPARENT);
      tr.top = 20;
      tr.left = 10;
      tr.right = 225;
      tr.bottom = 150;
      SetTextColor(dc, g_RGBText);
      DrawText(dc, ColText, -1, &tr, 0);
      tr.top = 50;
      SetTextColor(dc, g_RGBLink);
      DrawText(dc, ColLink, -1, &tr, 0);
      tr.top = 80;
      SetTextColor(dc, g_RGBVLnk);
      DrawText(dc, ColVLnk, -1, &tr, 0);
      tr.top = 110;
      SetTextColor(dc, g_RGBALnk);
      DrawText(dc, ColALnk, -1, &tr, 0);
      EndPaint(ctrl, &pi);
      g_NoGetText -= 1;
      break;
	}
	return (result);
}

void wl_HtmlColors ()
/********************************************************************
                                                       Multi-Edit Macro
                                                        2/8/96 10:41AM

  Function: Gets the colors for the current HTML file from the <BODY>
 tag and then spawns the color manager.  Allows the user to select
 color items for each of the color items, and then updates the <BODY>
 tag with the new colors.
  Entry   : none
  Exit    : none

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int orm = refresh,
      result,
      tempint,
      count = 5;
  str tempstr,
      srchstr;
  push_undo;
  refresh = 0;

  struct TChooseColor hcrec;
  struct TColorRec cprec;

  mark_pos;
  tof;
  find_text('<body', 0, 0);
  while ( count > 0 )
  {
    switch ( count )
    {
      case 5 :
        srchstr = 'BGCOLOR=';
        break;
      case 4 :
        srchstr = 'TEXT=';
        break;
      case 3 :
        srchstr = 'LINK=';
        break;
      case 2 :
        srchstr = 'VLINK=';
        break;
      case 1 :
        srchstr = 'ALINK=';
        break;
    }
    mark_pos;
    if ( find_text(' '+srchstr, 5, 0) )
    {
      goto_line(search_end_line);
      goto_col(search_end_col);
      right;
      tempstr = get_word(' ">|9');
      tempint = xpos('"', tempstr, 0);
      while ( tempint )
      {
        tempstr = str_del(tempstr, tempint, 1);
        tempint = xpos('"', tempstr, 0);
      }
      tempint = xpos('#', tempstr, 0);
      while ( tempint )
      {
        tempstr = str_del(tempstr, tempint, 1);
        tempint = xpos('#', tempstr, 0);
      }
      tempint = wl_HexVal(tempstr);
      if ( tempint >= 0 )
      {
        set_global_int('!HTMLRGB'+srchstr, (((tempint & 0xFF0000) >> 16) | (tempint & 0x00FF00) | ((tempint & 0x0000FF) << 16)));
      }
    }
    else
    {
      set_global_int('!HTMLRGB'+srchstr, -1);
    }
    goto_mark;
    count--;
  }

  g_NoGetText = 0;
  if ( g_RGBBack == -1 )
  {
    g_RGBBack = 0xC0C0C0;
  }
  if ( g_RGBText == -1 )
  {
    g_RGBText = 0x000000;
  }
  if ( g_RGBLink == -1 )
  {
    g_RGBLink = 0xEE0055;
  }
  if ( g_RGBVLnk == -1 )
  {
    g_RGBVLnk = 0x8B1A55;
  }
  if ( g_RGBALnk == -1 )
  {
    g_RGBALnk = 0x8B1A55;
  }

  cprec.template  = "HTMLCOLORS";
  for ( int jx = 0; jx < 16; jx++ )
	{
    cprec.customcolors[jx] = 0;
	}

  hcrec.hWndOwner = frame_handle;
  hcrec.HInstance = app_handle;
  hcrec.RGBResult = 0;
  hcrec.Flags = CC_ENABLETEMPLATE |CC_FULLOPEN | CC_SHOWHELP;
  hcrec.lpCustColors    = &cprec.customcolors;
  hcrec.lCustData = 0;
  hcrec.lpfnHook = 0;
  hcrec.lpTemplateName  = &cprec.template;

  result = HookColorPromptWithMacro( &hcrec, "wl_HTMLColorCustomHook");
  goto_mark;
  refresh = orm;
  pop_undo;
}

void wl_Text2Html()
/********************************************************************
                                                       Multi-Edit Macro
                                                        2/12/96 3:22PM

  Function: Takes a plain text document and converts it into an HTML
     document.  The converter assumes a blank line for paragraph breaks.
  Entry   : none
  Exit    : none

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int oim = insert_mode,
      notfound = 1,
      orm = refresh,
      dlg,
      result,
      brlimit;
  str tempstr,
      title,
      extension = ".HTML";
  refresh = 0;
  insert_mode = 1;
  push_undo;

  DlgCreate(dlg);
  DlgAddCtrl( dlg, DLG_Static, "Do not break lines extending past column:", 2,  1, 0, 0, 1000, 0, "");
  DlgAddCtrl( dlg, DLG_Integer, "40", 43,  Dlg_PosOffset, 5, 1, 1005, 0, "");
  DlgAddCtrl( dlg, DLG_Static, "Title of HTML document:", 2,  Dlg_PosOffset | 1, 0, 0, 1010, 0, "");
  DlgAddCtrl( dlg, DLG_Text, "", 27,  Dlg_PosOffset, 30, 1, 1015, 0, "");
  DlgAddCtrl( dlg, DLG_PushButton, "OK", 2,  Dlg_PosOffset | 2, Dlg_StanBtnWidth, 1, 2000, 0, "");
  DlgAddCtrl( dlg, DLG_PushButton, "Cancel", 15,  Dlg_PosOffset, Dlg_StanBtnWidth, 1, 2005, 0, "");
  DlgAddCtrl( dlg, DLG_PushButton, "Help", 30,  Dlg_PosOffset, Dlg_StanBtnWidth, 1, 2010, 0, "");
  result = DlgExecute( dlg, 2000, "WebLair Text to HTML converter", h_wl_Text2Html, "", 0);
  tempstr = DlgGetStr(dlg, 1005);
  val( brlimit, tempstr );
  title = DlgGetStr(dlg, 1015);
  DlgKill(dlg);

  if ( result )
  {
    DlgCreate(dlg);

    DlgAddCtrl( dlg, DLG_Icon, "IC_QUESTION", 1, 1, 0,0,100,0, "" );
    DlgAddCtrl( dlg, DLG_Static, "WebLair will now attempt to convert the current file into an HTML document.  Are you sure you want to continue?", 8, 2, 60, 2,101,0, "" );
    DlgAddCtrl( dlg, DLG_PushButton, "&Yes", 8, 4, DLG_StanBtnWidth,0,110,0, "/R=1" );
    DlgAddCtrl( dlg, DLG_PushButton, "&No", 20, DLG_PosOffset, DLG_StanBtnWidth,0,111,0, "/R=0" );

    result = DlgExecute( dlg, 110,"Start Conversion?", "","", 0 );
    DlgKill(dlg);
    if ( result )
    {
      tof;
      make_message('Replacing ampersands...');
      while ( find_text('&', 0, 0) )
      {
        replace('\&amp;');
      }
      tof;
      make_message('Replacing quotes...');
      while ( find_text('"', 0, 0) )
      {
        replace('\&quot;');
      }
      tof;
      make_message('Replacing "<" signs...');
      while ( find_text('<', 0, 0) )
      {
        replace('\&lt;');
      }
      tof;
      make_message('Replacing ">" signs...');
      while ( find_text('>', 0, 0) )
      {
        replace('\&gt;');
      }
      tof;
      make_message('Adding paragraph breaks...');
      while ( find_text('^$', 0, _RegExp) )
      {
        notfound = 1;
        while ((find_text('[^ \t]', 0, _RegExp)) && notfound)
        {
          text('<P>');
          notfound = 0;
        }
        down;
        goto_col(1);
      }
      tof;
      make_message('Adding line breaks...');
      while ( !at_eof )
      {
        eol;
        if ( c_col < brlimit )
        {
          mark_pos;
          find_text('[^ /t][^ /t][^ /t]', 0, _RegExp);
          goto_mark;
          if ( found_str != '<P>'  )
          {
            text('<BR>');
          }
        }
        down;
      }
      tof;
      text('<HTML>'); cr;
      text('<HEAD>'); cr;
      text('<TITLE>'+title+'</TITLE>'); cr;
      text('</HEAD>'); cr;
      text('<BODY>'); cr;
      eof;
      cr;
      text('</BODY>');
      file_name = truncate_extension(file_name) + extension;
      rm('EXTSETUP');
      make_message('Conversion complete.');
    }
  }
  pop_undo;
  insert_mode = oim;
  refresh = orm;
}

int wl_Enabled()
{

  return( (Caps(Parse_Str("LS=", Global_Str("." + Get_Extension(file_name)))) == "HTML"));
}

int wl_Disabled()
{

	return( !(Caps(Parse_Str("LS=", Global_Str("." + Get_Extension(file_name)))) == "HTML"));
}

void wl_CloseParen() trans2
{
  if(GetStatusAtCursor & 0x8000)
  {
    LangCloseParen("C","");
  }
  else
  {
    text(")");
  }
}

void wl_CloseBrace() trans2
{
  if(GetStatusAtCursor & 0x8000)
  {
    rm("C^CCloseBrace");
  }
  else
  {
    text("}");
  }
}

void wl_FileInit() trans2
{
	WL_SetupBrowser ();
	struct tCProperties rCP;

	CGetProperties( rCP );

	if ( rCP.Options & _c_opt_ParenHi ) {
    Key_To_Window( Ascii( ")" ), "wl_CloseParen" );  // ")" key
	}

	if ( rCP.Options & ( _c_opt_BraceHi | _c_opt_BraceAdj ) ) {
    Key_To_Window( Ascii( "}" ), "wl_CloseBrace" );  // "}" key
	}
  CInitMatch();
  if(caps(Get_Extension(file_name)) != "HTC")
    _wl_BrowserEvent(0);
}  // wl_FileInit


void Wl_Init()
/********************************************************************
                                                       Multi-Edit Macro
                                                        1/24/96 2:50PM

  Function: Initialization for Web Lair global variables
  Entry   : none
  Exit    : none

   Copyright © 1997 American Cybernetics, Inc
***********************************************************************/
{
  int infostart,
      records,
      tempint,
      globtype,
      orgwinid = window_id,
      orm = refresh;
  str tempstr;
  refresh = 0;

  if ( dbGetPage( _ConfigFile, 'HTMLINFO.CFG', infostart, records) == _NoError)
  {
    goto_line(infostart);
    do
    {
      goto_col(1);
      tempstr = get_word('=');
      if ( tempstr == '/GS' )
        globtype = 1;
      else
        globtype = 0;
      right;
      tempstr = get_word('=');
      right;
      if ( globtype )
      {
        set_global_str(tempstr, get_word('|13|10'));
      }
      else
      {
        val(tempint, get_word('|13|10'));
        set_global_int(tempstr, tempint);
      }
      down;
    } while ( --records > 0 );
  }
  else {
    g_WlHighLight = 1;
  }

	//WL_SetupBrowser ( );
  WL_LoadBrowserInfo ();
  SetHtmlHighlighting( g_wlHighlight );

  switch_win_id(orgwinid);


  // Let's init sub languages (JavaScript)
  rm("SET_SYNTAX_PARMS /LANG=JAVASCRIPT/REINIT=1");
  Tmp_Init_All( "JAVASCRIPT", 0 );

  // Let's init sub languages (VBScript)
  rm("SET_SYNTAX_PARMS /LANG=VBSCRIPT/REINIT=1");
  Tmp_Init_All( "VBSCRIPT", 0 );

  error_level = 0;

  refresh = orm;
  return();
}


void Wl_Updatebrowser(  int connect = Parse_Int( "/CONNECT=", mparm_str),
                        int flags   = Parse_Int( "/FLAGS=", mparm_str),
                        int manual  = Parse_Int( "/AUTO=", mparm_str ) )
/********************************************************************
                              Multi-Edit Macro
                               3/18/96 5:44PM

  Function: Update the configured web browser with the current file.
  Entry   :  None
  Exit    :  None

                Copyright 1996 by American Cybernetics, Inc.
***********************************************************************/
{
  int res = 0;

  for ( int jx = 1; jx <= MAX_BROWSERS; jx++ )
  {
    if ( Global_Int (BROWSE_ACTIVE + str(jx)))
    {
      str url = file_name;
      if (  caps(Global_Str (BROWSE_NAME + str(jx))) == NETSCAPE_NAVIGATOR )
      {
        url = Translate ( url, "\\", "/" );

        int jy = XPos( ":", url, 1 );
        if ( jy )                             // replace the drive : with |
        {
          url = Str_Ins ("|", Str_Del (url, jy, 1), jy);
        }
        url = str_ins ("///", url, 1);
      }
      else if (caps(Global_Str (BROWSE_NAME + str(jx))) == INTERNET_EXPLORER )
      {
        url = str_ins ("//", url, 1);
      }
      url = str_ins ("file:", url, 1);
      if( Webrowse_UpdateURL (jx, connect, -1, url, flags))
      {
        res = TRUE;
      }

      if ( (manual != 0) && (g_BrowserToTop != 0))
      {
        Webrowse_ToTop (jx, connect, -1);
      }
    }
  }
  g_wl_BrowserAvail = res;
}  // wl_UpdateBrowser

void wl_TagHelp( str tagname = parse_str("/H=", mparm_str) ) trans2
{
  MewHelp( HlpGetFileName( g_wlHtmlHelp ) + "^<" + tagname + ">");
}

void Wl_Configure (  ) Trans2
/********************************************************************
                                                     Multi-Edit Macro
                                                        7/3/96 4:13PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                         copyright 1995 by American Cybernetics, Inc.
********************************************************************/
{

  int dlg = parse_int("/DLG=", mparm_str);
  int m   = parse_int("/M=", mparm_str);
  int res = parse_int("/RES=", mparm_str);

  switch ( m ) {
    case 0 :
      call _BuildCtrls;
      call _EndDlg;
      DlgKill( dlg );
      return_int = 0;
      break;

    case 1 :
      call _BuildCtrls;
      break;

    case 2 :
      call _EndDlg;
      break;
  }

  return();

_BuildCtrls:
  int bw = 36, bh = DLG_Units | DLG_Units_Line_Half;
  if(!dlg)
    DlgCreate( dlg );

  DlgAddCtrl( dlg, DLG_BitmapStatic, "WL_SETUP_WIZ",
      DLG_Units | 1, DLG_Units | 1, 0, 0,
      -1, 0, "" );

  DlgAddCtrl( dlg, DLG_GroupBox, "Options",
      12, 1, 37, 4,
      -1, 0, "" );
  DlgAddCtrl( dlg, DLG_CheckBox, "&Enhanced HTML highlighting",
      Dlg_PosOffset + 1,  Dlg_PosOffset + 1, 0, 0,
      1000, 0, "");
  DlgSetInt(dlg,1000, g_wlHighlight );


  DlgAddCtrl( dlg, DLG_BitmapBtn, "BT_HTML_143 Helper &Apps",
      12,  Dlg_PosOffset + 5, bw, bh,
      5000, 0, "/M=HelperApp_Configure");
  DlgAddCtrl( dlg, DLG_BitmapBtn, "BT_HTML_154 &Browser Manager",
      Dlg_PosOffset,  Dlg_PosOffset + 2, bw, bh,
      5001, 0, "/M=wl_BrowserManager");
  DlgAddCtrl( dlg, DLG_BitmapBtn, "BT_HTML_172 HTML Tag &Database",
      Dlg_PosOffset,  Dlg_PosOffset + 2, bw, bh,
      5002, 0, "/M=wl_Edithtmldatalist");

  if ( m == 0)
  {
    DlgAddCtrl( dlg, DLG_PushButton, "OK",
        39 - ((DLG_StanBtnWidth + 1) * 2), DLG_PosOffset + 2, DLG_StanBtnWidth, 0,
        2001, DLGF_DefButton, "/R=1");
    DlgAddCtrl( dlg, DLG_PushButton, "Cancel",
        39 - (DLG_StanBtnWidth + 1), DLG_PosOffset, DLG_StanBtnWidth, 0,
				2000, 0, "/R=0");
    DlgAddCtrl( dlg, DLG_PushButton, "&Help",
        39, DLG_PosOffset, DLG_StanBtnWidth, 0,
        2002, 0, "/R=2");
    res = DlgExecute( dlg, 1000, "WebLair Configuration", "WebLair^Configure", "", 0 );
  }
  ret;

_EndDlg:
  if ( res )
  {
    g_wlHighlight     = DlgGetInt( dlg, 1000 );

    Wl_Saveconfig();
    SetHtmlHighlighting( g_wlHighlight );
    Redraw;
    New_Screen;
  }
  ret;
}  // wl_Configure