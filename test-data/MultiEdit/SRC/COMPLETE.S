macro_file Complete;

prototype Complete
{
  void Complete( int M );               // Pass /M= on the commandline
  /********************************************************************
    by Todd M. Johnson  8/20/96 9:33AM

    Function: Performs word completion.  Executing this macro will take
              the word before the cursor and replace it with words in
              the current file that have the original word as a
              prefix. /M=0 causes the search to occur backwards from
              the current cursor position.  /M=1 cause the search to
              occur forwards. Executing this macro again (without
              having moved the cursor or modified the line) will
              cause the NEXT occurrance to be used.  For backwards
              search, once the top of the file has been reached, it
              will wrap to the bottom of the file and continue to
              work its way up. Vice-versa for forward search.  Thus
              you can cycle through every occurance in the file, in
              either direction.

              /M=2 will add additional words that occurred after the
              last completion.

    Entry   : m = 0     search backwards
              m = 1     search forwards

              m = 2     Add words from the previous completion

    Exit    : none

  ********** (c)1996 by American Cybernetics, Inc. *******************/

}

#include mewhelp.sh

global
{
  str g_cp_IndexStr "!g_cp_IndexStr";
  str g_cp_FindStr "!g_cp_FindStr";
  str g_cp_Struct "!g_cp_Struct";
}

structure _Completion_Struct
{
  int StartCol;
  int IndexCol;
  int IndexLine;
  int LastCol;
  int FindCol;
  int FindLine;
}

#define _CP_CONTEXT_IN "[A-Z0-9_\x7F-\xFE]"
#define _CP_CONTEXT_OUT "[^A-Z0-9_\x7F-\xFE]"


void Complete( int m = parse_int("/M=", mparm_str) )
{

  int tr = refresh;
  int sr;
  int tc = c_col;
  int previous_valid;

  int rep_search = false;
  str sstr = g_cp_Struct;

  struct _Completion_Struct cp;

  if(sstr == "")
  {
    cp.LastCol = 0;
    cp.IndexCol = 0;
  }
  else
  {
    Str_To_Struct( cp, sstr );
  }

  refresh = false;

  push_undo;

  call get_previous_valid;

  if(m == 2)
  {
    if(!previous_valid)
    {
      Make_Message( "No valid completion to extend.");
      beep;
      call reset_struct;
      goto exit;
    }

    mark_pos;
    goto_line( cp.FindLine );
    goto_col( cp.FindCol + length(g_cp_FindStr) + 1 );
    sr = Find_Text( _CP_CONTEXT_IN + "+", 1, _RegExp );
    if(!sr)
    {
      eol;
    }
    else
    {
      goto_col(Search_End_Col);
    }
    sstr = Copy(Get_Line, cp.FindCol, c_col - cp.FindCol);
    goto_mark;
    sr = (sstr != g_cp_FindStr);

    if(sr)
    {
      g_cp_FindStr = sstr;
      call InsertFindStr;
      make_message( "Completion extended with \"" + g_cp_FindStr + "\"");
    }
    else
    {
      make_message("No more text to extend.");
      beep;
    }
    goto exit_success;
  }

  if(previous_valid)
    goto skip_get_index;


  call GetIndexStr;
  if(g_cp_IndexStr == "")
  {
    call reset_struct;
    goto exit;
  }

  g_cp_FindStr = "";
  cp.FindCol = cp.IndexCol;
  cp.FindLine = c_line;

skip_get_index:

  mark_pos;

  sstr = "(^|" + _CP_CONTEXT_OUT + ")(" +
    Make_Literal_X( g_cp_IndexStr ) + _CP_CONTEXT_IN + "*)";

  goto_line(cp.FindLine);
  goto_col(cp.FindCol);

Search_Again:
  if ( m ) {
    Right;
    sr = Find_Text( SStr, 0, _RegExp );
  }
  else {
    Left;
//    if ( !At_Eol ) {
//      Left;
//    }
    Find_Text( _CP_CONTEXT_IN, 0, _Backward | _RegExp );
    if ( ( C_Line == 1) && ( C_Col == 1 ) ) {
      Sr = FALSE;
    }
    else {
      Sr = Find_Text( SStr, 0, _Backward | _RegExp );
    }
  }
  if(sr)
  {
    Find_Text( Make_Literal_X( g_cp_IndexStr ) + _CP_CONTEXT_IN + "*" , 1, _RegExp);
    cp.FindCol = c_col;
    cp.FindLine = c_line;

    if(!((cp.FindLine == c_line) && (cp.FindCol == cp.IndexCol)))
    {
      if(g_cp_FindStr == found_str)
        goto search_again;
    }

    g_cp_FindStr = found_str;
  }
  else
  {
    if(!rep_search)
    {
      rep_search = TRUE;
      if(m)
      {
        tof;
      }
      else
      {
        eof;
      }
      goto search_again;
    }
  }

  goto_mark;

  if(sr)
  {
    if((cp.FindLine == c_line) && (cp.FindCol == cp.IndexCol))
    {
      beep;
      make_message("No more completions found.");
    }
    else
    {
      call InsertFindstr;
      make_message( "Completed with \"" + g_cp_FindStr + "\"");
    }
  }
  else
  {
    beep;
    make_message("No completions found. " + g_cp_IndexStr);
  }


exit_success:
  cp.LastCol = c_col;
  struct_to_str( sstr,cp);
  g_cp_Struct = sstr;

exit:
  pop_undo;
  refresh = tr;
  return();

InsertFindstr:
  {
    Goto_Col( cp.IndexCol );
    del_chars( tc - cp.IndexCol );
    text( g_cp_FindStr );
    redraw;

    Set_Highlight(cp.FindLine, cp.FindCol,cp.FindLine, cp.FindCol + length(g_cp_FindStr) );
  }
  ret;

GetIndexStr:
  {
    cp.StartCol = c_col;
    cp.IndexLine = c_line;

    mark_pos;

    Find_Text(_CP_CONTEXT_IN, 1, _RegExp | _Backward );


    if(  Find_Text(_CP_CONTEXT_OUT, 1,_RegExp | _Backward) == 0  ) {
      Goto_Col(1);
    }
    Find_Text(_CP_CONTEXT_IN, 1,_RegExp);

    cp.IndexCol = c_col;

    Goto_Mark;

    g_cp_IndexStr = copy(Get_Line, cp.IndexCol, c_col - cp.IndexCol);
  }
  ret;

get_previous_valid:
  {
    previous_valid = false;
    if (cp.LastCol == c_col)
    {
      if((caps(Copy(get_line, cp.IndexCol, cp.StartCol - cp.IndexCol)) == caps(g_cp_IndexStr)) &&
        (Copy(Get_Line, cp.IndexCol, c_col - cp.Indexcol) == g_cp_FindStr))
      {
        previous_valid = TRUE;
      }
    }
  }
  ret;

reset_struct:
  {
    g_cp_IndexStr = "";
    g_cp_FindStr = "";
    g_cp_Struct = "";

  }
  ret;


}  // Complete