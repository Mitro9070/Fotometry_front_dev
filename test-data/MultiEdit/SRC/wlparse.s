macro_file wlparse;

#include mew.sh
#include weblair.sh
#include wlparse.sh
#include metools.sh
#include wltags.sh

void wl_SkipBlankSpace()
{
  while( !at_eof && xpos(cur_char, " \t\xFF",1))
  {
    forward_till_not(" \t\xFF");
    if(at_eol)
    {
      down;
      first_word;
    }
  }
}

void wl_ReleaseHtmlContext( struct _wl_HtmlContext ctx )
{
  int jx;

  if(ctx.flags & _WL_HASATTRIBS)
  {
    Set_Global_Str( ctx.attribname,"");

    for(jx = 1; jx <= ctx.attribcount; jx++ )
    {
      Set_Global_Str( ctx.attribname + str(jx),"");
    }
  }
}

int wl_GetHtmlContext( struct _wl_HtmlContext ctx, int flags )
/********************************************************************
                                                     Multi-Edit Macro
                                                      5/28/96 3:37PM

  Function: Fills a context structure with information about the
            current html tag

  Entry   : flags   _wl_GC_REGET_END  re-finds the end point
                    _wl_GC_NOGETPARMS

  Exit    : true  if a complete html context was retrieved


********************************************************************/
{

  int Result = false;
  int in_tag = false;
  int tr = refresh;
  int tw = cur_window;
  int base;
  str tstr;

  refresh = false;

  if(!(flags & _wl_GC_NOMARK))
    mark_pos;

  ctx.flags = 0;

  if(flags & _wl_GC_REGET_END )
  {
    goto_line(ctx.start_line);
    goto_line(ctx.end_line);
    goto get_end;
  }

  if( GetStatusAtCursor & 0x11)
  {
    in_tag = true;
  }
  else
  {
    if(GetStatusAtCursor == 0)
    {
      if(cur_char == "<")
      {
        in_tag = true;
      }
    }
  }

  if(!in_tag)
  {
    goto fail_exit;
  }

  while(true)
  {
    if(find_text("<",0,_backward))
    {
      if((GetStatusAtCursor & $10) == 0)
      {
        break;
      }
      if((c_line == 1) && (c_col == 1))
      {
        goto fail_exit;
      }
      left;
    }
    else
    {
      goto fail_exit;
    }
  }

  ctx.start_line = c_line;
  ctx.start_col = c_col;

  right;
  ctx.tag_name = caps(Get_Word( " \t>\"" ));

get_end:
  while(true)
  {
    if(find_text(">",0,0))
    {
      if((GetStatusAtCursor & $11) == 1)
      {
        break;
      }
      right;
    }
    else
    {
      break;
    }
  }

  ctx.end_line = c_line;
  ctx.end_col = c_col;

  if(!g_wl_TagListSet)
    wl_LoadTagList();


  ctx.tag_flags = parse_int("MT=", global_str("@WL:" + ctx.tag_name) );
  if(ctx.flags & (_wl_FM_Tag_Matchreq))
    ctx.flags |= _WL_HASMATCH;

  if(!(flags & _wl_GC_NOMARK))
    goto_mark;
  if(!(flags & (_wl_GC_REGET_END | _wl_GC_NOGETPARMS )))
  {

    if ( g_wl_TagListSet )
    {
      int k;

      str astr[max_line_length] = global_str("@WL:" + ctx.tag_name);

      ctx.attribcount = 0;
      ctx.attribname = "";
      ctx.attribwidth = 0;

      ctx.flags |= _WL_HASATTRIBS;
      base = 1000;
      ++g_wl_HtmlContext_Count;
      ctx.attribname = "!" + str(g_wl_HtmlContext_Count) + _WL_ATTRIBNAME;

      Set_Global_Str(ctx.attribname, astr );




      ctx.attribcount = parse_int("ATTR=", astr);
      int ac = 0;
      while(ac < ctx.attribcount)
      {
        ++ac;
        tstr = parse_str("A" + str(ac) + "=", astr );
        Set_Global_Str( ctx.attribname + str(ac),tstr + "/ID=" + str(base));


        k = Length(Shorten_Str(parse_str("/N=",tstr)));
        if(k > ctx.attribwidth)
          ctx.attribwidth = k;

        base+=10;
      }
    }
  }



  result = true;
  goto exit;

fail_exit:
  if(!(flags & _wl_GC_NOMARK))
    goto_mark;

exit:
  refresh = tr;
  return ( Result );
}  // wl_GetHtmlContext



int wl_FindHtmlContextValue( struct _wl_HtmlContext ctx,
                             str name
                            )
/********************************************************************
                                                     Multi-Edit Macro
                                                       5/29/96 9:37AM

  Function: Finds a context value
  Exit    : Returns true if the value existed


********************************************************************/
{

  int result = false;
  int tr = refresh;

  refresh = false;
  goto_line(ctx.start_line);
  goto_col( ctx.start_col );

  forward_till(" \t>");

  mark_pos;

  while(find_text( "[ \t\xFF]|^" + name + "[= \t\xFF>]|$", ctx.end_line - ctx.start_line + 1,
    _RegExp))
  {
    if(( c_col > ctx.end_col) && (c_line >= ctx.end_line))
    {
      break;
    }

    if(( GetStatusAtCursor & 0x11 ) == 0x01 )
    {
      if( xpos(cur_char, " \t\xFF",1))
      {
        right;
      }
      result = true;
      pop_mark;
      goto exit;
    }
    right;
  }
  goto_mark;
  if(cur_char != ">")
    right;

exit:
  refresh = tr;
  return(result);
}  // wl_FindHtmlContextValue


str wl_ParseHtmlContextValue( struct _wl_HtmlContext ctx )
/********************************************************************
                              Multi-Edit Macro
                               5/29/96 9:51AM

  Function: Parses the value under the cursor
  Exit    : returns the string


********************************************************************/
{

  str Result[max_line_length] = "";
  int tr = refresh;
  refresh = false;

  forward_till(" \t=");
  mark_pos;
  wl_SkipBlankSpace;
  if(cur_char == "=")
  {
    pop_mark;
    right;
    wl_SkipBlankSpace;

    if(cur_char == '"')
    {
      right;
      while(!at_eof && (GetStatusAtCursor & 0x10))
      {
        result += Get_Word('"');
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
      result = Get_Word(" \t>");
    }
  }
  else
  {
    goto_mark;
  }

exit:
  refresh = tr;
  return ( Result );

}  // wl_ParseHtmlContextValue



int wl_GetHtmlContextValue( struct _wl_HtmlContext ctx, str name, str &value )
/********************************************************************
                                                     5/29/96 10:47PM

  Function: Retrieve the specified value
********************************************************************/
{

  int Result = 0;

  if(wl_FindHtmlContextValue(ctx,name))
  {
    Result = 1;
    value = wl_ParseHtmlContextValue(ctx);
  }
  else
  {
    value = "";
  }
  return ( Result );

}  // wl_GetHtmlContextValue


void wl_RemoveHtmlContextValue( struct _wl_HtmlContext ctx, str name )
/********************************************************************
                              Multi-Edit Macro
                               5/29/96 12:59PM

  Function: Deletes a context value

********************************************************************/
{

  int tr = refresh;
  refresh = false;

  int tc,tl;

  push_undo;
  if(wl_FindHtmlContextValue(ctx,name))
  {
    int tbl1 = block_line1,
        tbl2 = block_line2,
        tbc1 = block_col1,
        tbc2 = block_col2,
        tbs = block_stat;

    mark_pos;
    wl_ParseHtmlContextValue(ctx);
    if(!xpos(cur_char," \t",1))
      left;
    tc = c_col;
    tl = c_line;
    goto_mark;
    block_line1 = c_line;
    block_col1  = c_col;
    block_line2 = tl;
    block_col2  = tc;

    block_stat  = 3;
    delete_block;
    if(cur_char == ">")
    {
      left;
      while(xpos(cur_char, " \t\xff",1))
      {
        del_char;
        left;
      }
    }

    block_line1 = tbl1;
    block_line2 = tbl2;
    block_col1 = tbc1;
    block_col2 = tbc2;
    block_stat = tbs;
    // Reset the end point
    wl_GetHtmlContext( ctx, _wl_GC_REGET_END  );
  }

  pop_undo;

  refresh = tr;

}  // wl_RemoveHtmlContextValue


void wl_SetHtmlContextValue( struct _wl_HtmlContext ctx, str name, str v, int flags  )
/********************************************************************
                              Multi-Edit Macro
                               5/29/96 12:59PM

  Function: Sets a context value

********************************************************************/
{

  int tr = refresh;
  refresh = false;

  push_undo;
  mark_pos;

  if(wl_FindHtmlContextValue(ctx,name))
  {
    int tbl1 = block_line1,
        tbl2 = block_line2,
        tbc1 = block_col1,
        tbc2 = block_col2,
        tbs = block_stat;
    int tc,tl;

    mark_pos;

    if( wl_ParseHtmlContextValue(ctx) == v)
    {
      pop_mark;
      goto exit;
    }

    if(!xpos(cur_char,' \t',1))
      left;
    tc = c_col;
    tl = c_line;
    goto_mark;
    block_line1 = c_line;
    block_col1  = c_col;
    block_line2 = tl;
    block_col2  = tc;

    block_stat  = 3;
    delete_block;
    block_line1 = tbl1;
    block_line2 = tbl2;
    block_col1 = tbc1;
    block_col2 = tbc2;
    block_stat = tbs;
  }
  else
  {
    goto_line(ctx.end_line);
    goto_col(ctx.end_col);
  }

  if(c_col > 1)
  {
    left;
    forward_till(" \t\xFF>");
    if(cur_char == ">")
    {
      text(" ");
    }
    else
    {
      right;
    }
  }
  if(flags & _WL_QUOTED)
  {
    Text( name + '="' + v + '"');
  }
  else if(flags & _WL_TOGGLE)
  {
    Text( name );
  }
  else
  {
    Text( name + '=' + v);
  }
  if(!xpos(cur_char," \t\xFF>",1))
  {
    text(' ');
  }

  // Reset the end point
  wl_GetHtmlContext( ctx, _wl_GC_REGET_END  );


exit:

  goto_mark;
  pop_undo;

  refresh = tr;

}  // wl_RemoveHtmlContextValue

void htest()
{
  struct _wl_HtmlContext ctx;
  str t;

  if(wl_GetHtmlContext(ctx,0))
  {
    wl_SetHtmlContextValue(ctx,"SRC","TEST",_WL_QUOTED);
  }
}

int wl_ParseIntValue( str tstr )
{
  int result = 0;

  tstr = caps(remove_space(tstr));
  if(copy(tstr,1,1) == "#")
  {
    tstr = copy(tstr,2,255);
    result = wl_HexVal( tstr );
  }
  else
  {
    val(result,tstr);
  }
  return(result);
}