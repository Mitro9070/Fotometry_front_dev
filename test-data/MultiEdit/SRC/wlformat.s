macro_file wlformat;

#include win32.sh
#include messages.sh
#include mew.sh
#include dialog.sh
#include metools.sh
#include weblair.sh
#include wlparse.sh
#include wltags.sh
#include wlformat.sh

#define _wl_fmessage 1


#define _wl_FM_Format 1

void wl_ReformatLevel( int m = parse_int("/M=", mparm_str) ) trans2
{
  str tstr[max_line_length];
  str tag_stack[max_line_length] = "";
  int tag_pos = 0;
  int tag_find_flags = 0;
  int tag_at_bol;
  str tag_info[80];
  str attrname[80];


  str tn[32];

  int tis = indent_style;
  int tins = insert_mode;
  indent_style = 0;

  insert_mode = 1;

  int in_size = 2;
  int in_level = 0;
  int end_level = 0;


  int tag_tr;
  int tag_td;
  int tc;
  int need_indent = false;

  int format_flags = g_wl_Format_Flags;

  int next_tag_found;
  int tx,tx2,jx;
  struct _wl_HtmlContext ctx;

  call next_tag;
  working;
  while(next_tag_found)
  {
    if( wl_GetHtmlContext(ctx, _WL_GC_NOGETPARMS ))
    {
      tn = caps(ctx.tag_name);


      switch ( tn )
      {
        case '!--END' :
          call Process_Tag_Name;
          tx = parse_int("MT=",Global_Str("@WL:!--BEGIN"));
          tn='/!--BEGIN';
          goto _do_endtag;
          break;

        case '!--BEGIN' :
          goto _do_process;
          break;

        default:
          if(str_char(tn,1) == "!")
          {
            if(copy(tn,2,2) == "--")
            {
              goto _Skip_Process;
              break;
            }
          }
          _do_process:
          call Process_Tag_Name;
          call process_attributes;
          _skip_process:

          if(str_char(tn,1) == "/")
          {
            tx = parse_int("MT=",Global_Str("@WL:" + copy(ctx.tag_name,2,32)));
           _do_endtag:
            tx2 = (0xFFFF0000 & tx) >> 12;

            call set_tag;

            need_indent = false;
            tag_find_flags = 0;
            tn = copy(tn,2,32);
            call find_tag_in_stack;

            if(tag_pos)
            {
                if(tx & _wl_FM_Tag_NewLevel)
                {
                  in_level = parse_int("/L=", tag_info);
                  if(tag_at_bol)
                    need_indent = true;
                  call truncate_stack_at_tag;
                }
                else
                {
                  if(tx & _wl_FM_Tag_Indent)
                  {
                    if(in_level > 0)
                    {
                      --in_level;
                      if(tag_at_bol)
                        need_indent = TRUE;
                    }
                  }
                  call remove_tag_from_stack;
                }
            }
            if(need_indent)
              call indent_line;
          }
          else
          {
            if(copy(tn,1,3) != "!--")
            {
              tx = ctx.tag_flags;
              tx2 = tx;
              call set_tag;

              if(tx & _wl_FM_Tag_MatchOpt )
              {
                call set_indent_nomatch;
              }
              else
              {
                if(!(tx & (_wl_FM_Tag_MatchReq | _wl_FM_Tag_MatchOpt)))
                {
                  if ( tx & _wl_FM_Tag_Indent )
                  {
                    call set_indent_nomatch;
                  }
                }
              }

              if(tx & (_wl_FM_Tag_MatchReq | _wl_FM_Tag_MatchOpt | _wl_FM_Tag_Indent))
              {
                call add_tag_to_stack;
              }

              if(tx & _wl_FM_Tag_Indent)
              {
                ++in_level;
              }
            }
          }

      }


      wl_ReleaseHtmlContext(ctx);
    }


    right;
    call next_tag;
  }

  #ifdef _wl_fmessage
  make_message("Formatting complete.  " + str(c_line) + " lines formatted.");
  #endif

  insert_mode = tins;
  indent_style = tis;
  return();



add_tag_to_stack:
  tag_stack = "/N=" + tn + "/L=" + str( in_level ) + "/X=" + str(tx) + tag_stack;
  ret;

find_tag_in_stack:
  {
    tag_pos = 0;

    do
    {
      tag_pos = xpos("", tag_stack, tag_pos + 1 );
      if(!tag_pos)
        break;

      call get_tag_in_stack;

      if(parse_str("/N=", tag_info) == tn)
      {
        break;
      }
      if(tag_find_flags & 1)
      {
         if(parse_int("/X=", tag_info) & _wl_FM_Tag_NewLevel)
         {
            tag_pos = 0;
            break;
         }
      }

    } while( TRUE );
  }
  ret;

get_tag_in_stack:
  {
    int ix2;
    if(tag_pos)
    {
      ix2 = xpos("", tag_stack, tag_pos + 1);
      if ( !ix2 )
      {
        ix2 = svl(tag_stack) + 1;
      }
      tag_info = copy(tag_stack, tag_pos + 1, ix2 - tag_pos - 1);
    }
  }
  ret;

remove_tag_from_stack:
  {
    if(tag_pos)
      tag_stack = str_del(tag_stack, tag_pos, svl(tag_info) + 1 );
  }
  ret;


truncate_stack_at_tag:
  {
    if(tag_pos)
      tag_stack = str_del(tag_stack, 1, tag_pos + svl(tag_info) );
  }
  ret;


set_indent_nomatch:
  {
    tag_find_flags = 1;
    call find_tag_in_stack;
    if(tag_pos)
    {
      in_level = parse_int("/L=",tag_info);
      if( !(GetStatusAtCursor & 0x8000) )
      {
        call truncate_stack_at_tag;
        call indent_line;
      }
    }
  }
  ret;


next_tag:
  {
    next_tag_found = false;
  _nt_again:
    if(!at_eof)
    {
      if( GetStatusAtCursor & 0x8000 )
      {
        down;
        home;
        goto _nt_again;
      }
      if(find_text("<", 1, 0 ))
      {
        if( GetStatusAtCursor & 0x8010 )
        {
          right;
          goto _nt_again;
        }
        right;
        next_tag_found = TRUE;
      }
      else
      {
        #ifdef _wl_fmessage
        make_message( str(c_line) + " lines formatted...");
        #endif
        _nl_again:
        down;
        first_word;
        if(!at_eof)
        {
          if(at_eol)
            goto _nl_again;
          if( !(GetStatusAtCursor & 0x8000) )
          {
            call indent_line;
            call wrap_up;
          }
          first_word;
          goto _nt_again;
        }
      }
    }
  }
  ret;

wrap_up:
  if( !(GetStatusAtCursor & 0x8000) )
  if(( format_flags & _wl_FM_Wrap_Enabled) && (m & _wl_FM_Format) )
  {
    int fwc;
    mark_pos;
    first_word;
    fwc = c_col;
    eol;
    while(!at_eof && ((c_col < right_margin) || (GetStatusAtCursor & 0x11)))
    {
      down;
      if( shorten_str(get_line) == "")
      {
        up;
        break;
      }
      if( GetStatusAtCursor & 0x8000 )
      {
        up;
        break;
      }

      up;
      del_char;
      tc = c_col;
      forward_till_not(" \t\xFF");
      jx = c_col;
      goto_col(tc);
      del_chars(jx - tc);
      if(!at_eol && !xpos(cur_char, " \xFF\t<",1))
      {
        text(" ");
      }
      eol;
    }
  //  goto_mark;
  //  ret;
    goto_col(right_margin );
    if(!at_eol)
    {
      if((cur_char != "<") && (GetStatusAtCursor & 0x11))
      {
        if(!find_text(">",1,0))
        {
          eol;
        }
        else
        {
          right;
          if(!at_eol)
          {
            cr;
          }
        }
      }
      else
      {
        while(c_col > fwc)
        {
          if((c_col <= right_margin) && (xpos(cur_char, ">< \t\xFF", 1)))
          {
            if(cur_char != "<")
            {
              right;
              if(!( format_flags & _wl_FM_Wrap_Break_Tags))
              {
                if( GetStatusAtCursor & $11 )
                {
                  left;
                  left;
                  continue;
                }
              }
            }
            if(!at_eol)
            {
              cr;
            }
            break;
          }
          else
          {
            left;
          }
        }
      }
    }
 _wrap_done:
    goto_mark;
  }
  ret;


indent_line:
  if( !(GetStatusAtCursor & 0x8000) )
  if(( format_flags & _wl_FM_Indenting ) && (m & _wl_FM_Format))
  {
    int tc = c_col;
    int il;
    need_indent = false;
    tstr = "";
    first_word;
    il = in_level * in_size;
    if( c_col != (il + 1) )
    {
      if(c_col < (il + 1))
      {
        tc = tc + ((il + 1) - c_col);
      }
      else
      {
        tc = tc - (c_col - (il + 1));
      }
      pad_str( tstr, il, ' ' );
      put_line( tstr + Copy( Get_Line, c_col, max_line_length ));
    }
    goto_col(tc);
  }
  ret;


process_tag_name:
  if(m & _wl_FM_Format)
  {
    if (( Format_Flags & _wl_FM_TagNames_ProperCase ) == _wl_FM_TagNames_ProperCase )
    {
      if(copy(ctx.tag_name,1,1) == "/")
      {
        tstr = copy(tn,1,2) + lower(copy(ctx.tag_name,3,max_line_length));
      }
      else
      {
        tstr = copy(tn,1,1) + lower(copy(ctx.tag_name,2,max_line_length));
      }
    }
    else
    if( Format_Flags & _wl_FM_TagNames_LowerCase )
    {
      tstr = lower(ctx.tag_name);
    }
    else
    if ( Format_Flags & _wl_FM_TagNames_UpperCase )
    {
      tstr = tn;
    }
    else
    {
      ret;
    }

    goto_col( ctx.start_col );
    right;
    del_chars( svl(tn));
    text(tstr);
  }
  ret;

process_attributes:
  if(m & _wl_FM_Format)
  {
    if( format_flags & _wl_FM_Attr_formatcase)
    {
      mark_pos;
      goto_line(ctx.start_line);
      goto_col(ctx.start_col + svl(tn));

      forward_till(" \t>");
      while(!at_eof && (cur_char != ">"))
      {
        call skip_blank_space;
        tc = c_col;

        attrname = get_word("= \t>");
        tstr = attrname;

        if (( Format_Flags & _wl_FM_Attr_ProperCase ) == _wl_FM_Attr_ProperCase )
        {
          if(copy(tstr,1,1) == "/")
          {
            tstr = caps(copy(attrname,1,2)) + lower(copy(attrname,3,max_line_length));
          }
          else
          {
            tstr = caps(copy(attrname,1,1)) + lower(copy(attrname,2,max_line_length));
          }
        }
        else
        if( Format_Flags & _wl_FM_Attr_LowerCase )
        {
          tstr = lower(attrname);
        }
        else
        if ( Format_Flags & _wl_FM_Attr_UpperCase )
        {
          tstr = caps(attrname);
        }

        if(tstr != attrname)
        {
          goto_col(tc);
          del_chars( svl(tstr));
          text(tstr);
        }
        forward_till_not("= \t");
        call skip_blank_space;
        if(cur_char == '"')
        {
          right;
          while(!at_eof && (GetStatusAtCursor & 0x10))
          {
            Forward_Till('"');
            right;
            if(at_eol)
            {
              down;
              goto_col(1);
            }
          }
        }
        else
        {
          Forward_Till(" \t>");
        }
      }
      goto_mark;

    }
  }
  ret;


set_Tag:
  {
    if(m & _wl_FM_Format)
    {
      if(tx2 & _wl_Fm_Tag_Eol)
      {
        goto_line(ctx.end_line);
        goto_col(ctx.end_col + 1);
        if(!at_eol)
        {
          cr;
        }
        if(tx2 & _wl_Fm_Tag_Bl_Eol)
        {
          mark_pos;
          down;
          if(shorten_str(get_line) != "")
          {
            goto_col(1);
            set_indent_level;
            cr;
          }
          goto_mark;
        }
      }


      goto_line(ctx.start_line);

      first_word;
      set_indent_level;
      tc = c_col;
      goto_col(ctx.start_col);
      tag_at_bol = (tc == c_col);

      if(tx2 & _wl_FM_Tag_Bol)
      {
        if(!tag_at_bol)
        {
          cr;
        }
        tag_at_bol = true;
        if((tx2 & _wl_Fm_Tag_Bl_Bol) && (c_line > 1))
        {
          mark_pos;
          up;
          if(shorten_str(get_line) != "")
          {
            eol;
            cr;
          }
          goto_mark;
        }
      }
    }
    //call indent_line;
  }
  ret;


skip_blank_space:
  while( !at_eof && xpos(cur_char, " \t\xFF",1))
  {
    forward_till_not(" \t\xFF");
    if(at_eol)
    {
      down;
      first_word;
    }
  }
  ret;


}



int wl_FormatDialog() trans2
{
  int dlg,result;
  int bw = 30, bh = DLG_Units | DLG_Units_Line_Half;
  int strstart = 6;
  int tr = refresh;
  int flags = g_wl_Format_Flags;
  int jx;

  int format_btn_flags = DLGF_DefButton;

  int apply_btn_flags = 0;

  refresh = false;


  if(wl_Disabled())
  {
    format_btn_flags = DLGF_Disable;
    apply_btn_flags = DLGF_DefButton;

  }

  DlgCreate(dlg);

  DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_HTML_171", DLG_Units | 1, DLG_Units | 1, 0,0,-1,0, "" );


  DlgAddCtrl( dlg, DLG_GroupBox, "Indenting", 10,  1, 24, 3, -1, 0, "");

  DlgAddCtrl( dlg, DLG_CheckBox, "Indenting enabled", Dlg_PosOffset | 1,  Dlg_PosOffset | 1, 0, 0, 1000, 0, "");
  DlgSetInt(dlg,1000, (flags & _wl_FM_Indenting) != 0 );


  DlgAddCtrl( dlg, DLG_GroupBox, "Right margin wrap", 36,  1, 24, 3, -1, 0, "");

  DlgAddCtrl( dlg, DLG_CheckBox, "Wrap Enabled", Dlg_PosOffset | 1,  Dlg_PosOffset | 1, 0, 0, 2000, 0, "");
  DlgSetInt(dlg,2000, (flags & _wl_FM_Wrap_Enabled) != 0 );

  DlgAddCtrl( dlg, DLG_CheckBox, "Break tags", Dlg_PosOffset,  Dlg_PosOffset | 1, 0, 0, 2001, 0, "");
  DlgSetInt(dlg,2001, (flags & _wl_FM_Wrap_Break_Tags) != 0 );


  if((flags & _wl_FM_TagNames_ProperCase) == _wl_FM_TagNames_ProperCase)
    jx = 4;
  else
  if(flags & _wl_FM_TagNames_LowerCase)
    jx = 2;
  else
  if(flags & _wl_FM_TagNames_UpperCase)
    jx = 3;
  else
    jx = 1;

  DlgAddCtrl( dlg, DLG_GroupBox, "Capitalization", 10, Dlg_PosOffset | Dlg_Units | 14, 50, Dlg_Units | 38,-1,0, "" );
  DlgAddCtrl( dlg, DLG_Static, "Tag names:", Dlg_PosOffset + 1,  Dlg_PosOffset + 1, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Choice, "Ignore()Lowercase()Uppercase()Propercase()", Dlg_PosOffset | 19,  Dlg_PosOffset, 20, 0, 3001, 0, "");
  DlgSetInt( dlg, 3001, jx );

  if((flags & _wl_FM_Attr_ProperCase) == _wl_FM_Attr_ProperCase)
    jx = 4;
  else
  if(flags & _wl_FM_Attr_LowerCase)
    jx = 2;
  else
  if(flags & _wl_FM_Attr_UpperCase)
    jx = 3;
  else
    jx = 1;

  DlgAddCtrl( dlg, DLG_Static, "Attributes names:", 11,  Dlg_PosOffset + 1, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Choice, "Ignore()Lowercase()Uppercase()Propercase()", Dlg_PosOffset | 19,  Dlg_PosOffset, 20, 0, 3002, 0, "");
  DlgSetInt( dlg, 3002, jx );


//  DlgAddCtrl( dlg, DLG_CheckBox, "&", Dlg_PosOffset + 1,  Dlg_PosOffset + 1, 0, 0, 1000, 0, "");
//  DlgSetInt(dlg,1000, g_wlHighlight );


  DlgAddCtrl( dlg, DLG_PushButton, "Format", 10, DLG_PosOffset + 2, DLG_StanBtnWidth,0,110,format_btn_flags, "/R=1" );
  DlgAddCtrl( dlg, DLG_PushButton, "Apply", DLG_PosOffset | Dlg_StanBtnWidth + 1, DLG_PosOffset, DLG_StanBtnWidth,0,110,apply_btn_flags, "/R=10" );
  DlgAddCtrl( dlg, DLG_PushButton, "Cancel", DLG_PosOffset | Dlg_StanBtnWidth + 2, DLG_PosOffset, DLG_StanBtnWidth,0,111,0, "/R=0" );
  DlgAddCtrl( dlg, DLG_PushButton, "&Help", 50, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=2" );

  result = DlgExecute( dlg, 110,"HTML Formatting", "WebLair^HTML Formatting","", 0 );
  if ( result )
  {
    flags = 0;
    if(DlgGetInt(dlg,1000))
      flags |= _wl_FM_Indenting;
    if(DlgGetInt(dlg,2000))
      flags |= _wl_FM_Wrap_Enabled;
    if(DlgGetInt(dlg,2001))
      flags |= _wl_FM_Wrap_Break_Tags;

    switch ( DlgGetInt(dlg, 3001 ))
    {
      case 2 :
        flags |= _wl_FM_TagNames_LowerCase;
        break;

      case 3 :
        flags |= _wl_FM_TagNames_UpperCase;
        break;

      case 4 :
        flags |= _wl_FM_TagNames_ProperCase;
        break;

    }

    switch ( DlgGetInt(dlg, 3002 ) )
    {
      case 2 :
        flags |= _wl_FM_Attr_LowerCase;
        break;

      case 3 :
        flags |= _wl_FM_Attr_UpperCase;
        break;

      case 4 :
        flags |= _wl_FM_Attr_ProperCase;
        break;

    }

    g_wl_Format_Flags = flags;


    wl_SaveConfig();
  }
  DlgKill(dlg);
  if(result == 1)
  {
    wl_FormatHtml( 1 );
  }
  refresh = tr;
  return(result);
}  // wl_Configure



void wl_FormatHtml( int m = parse_int("/M=", mparm_str) ) trans2
/********************************************************************
  by Todd M. Johnson  8/27/96 4:42PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

********** (c)1996 by American Cybernetics, Inc. *******************/
{

  if(!g_wl_TagListSet)
    wl_LoadTagList();

  int tr = refresh;

  if(wl_enabled())
  {

    refresh = false;

    push_undo;

    mark_pos;
    tof;

    wl_ReformatLevel(m);

    refresh = tr;
    goto_mark;
    pop_undo;
  }

}  // wl_FormatHtml




void wl_SmartIndent( )
/********************************************************************
  by Todd M. Johnson  10/7/96 9:54AM

  Function: Automatic indenting for HTML
  Entry   : `entry`
  Exit    : `exit`

********** (c)1996 by American Cybernetics, Inc. *******************/
{
  struct _wl_HtmlContext ctx;
  int il = 0;
  int tr = refresh;
  int im = insert_mode;

  refresh = false;

  mark_pos;
  first_word;
  while((c_line > 1) && at_eol)
  {
    up;
    first_word;
  }
  set_indent_level;

  if( wl_GetHtmlContext(ctx, _WL_GC_NOGETPARMS ))
  {
    goto_line(ctx.start_line);
    first_word;
    if(ctx.tag_flags & _wl_FM_Tag_Indent)
    {
      insert_mode = false;
      tab_right;
      insert_mode = im;
      set_indent_level;
    }
    wl_ReleaseHtmlContext(ctx);
  }

  goto_mark;
  refresh = tr;
  cr;
}  // wl_HTMLIndent