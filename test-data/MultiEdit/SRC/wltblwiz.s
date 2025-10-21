macro_file wltblwiz;

#include weblair.sh
#include project.sh
#include wltblwiz.sh
#include wlurlmgr.sh
#include dbtools.sh
#include mewhelp.sh
#include dialog.sh
#include win32.sh
#include messages.sh

#define _frame_x  14
#define _frame_y  2
#define _frame_h  8
#define _frame_w  61
#define _text_x   15
#define _text_y   2
#define _text_w   _frame_w - 2
#define _button_y ( _frame_y + _frame_h + 1 )
#define _button_x ( (_frame_x + _frame_w) -  35 )
#define _title    "WebLair Table Wizard"



void wl_TableWizard(int usedef = parse_int('/UD=', mparm_str))
/********************************************************************
                                                       Multi-Edit Macro
                                                        2/20/96 12:57PM

  Function: Creates HTML tables
  Entry   : usedef = 1 if you want to create an instant table from the current
            table template
            usedef = 2 if you just want to bring up the table wizard apprentice
  Exit    : none

  by Aaron J. Hutton copyright © 1996 American Cybernetics, Inc
***********************************************************************/
{
  int dlg,result;
  str tstr;
  int on_step1;
  int done = 0;
  int table_columns = g_wltcol,
      table_rows = g_wltrow,
      table_border = g_wltbdr,
      table_width = g_wltwid,
      table_width_type = g_wltwtp,
      cellpadding = g_wltcp,
      cellspacing = g_wltcs,
      caption_placement = g_wltcapp,
      column_headers = g_wltchd,
      h_align = g_wlthal,
      v_align = g_wltval,
      caption_disable;
  str table_caption = g_wltcap;

  push_undo;
  if ( usedef == 1 )
  {
    done = 1;
    goto exit;
  }
  if ( usedef == 2 )
  {
    goto Table_Helper;
  }

step1:
  on_step1 = DLGF_Disable;
  call create_base;
  DlgAddCtrl( dlg, DLG_Static, "This and the following dialogs will step you through everything necessary to create an HTML table.",
                          _text_x, _text_y, _text_w, 3,-1,0, "" );

  DlgAddCtrl( dlg, DLG_Static, "First, enter the dimensions (number of rows and columns) you would like your new table to have:",
                          _text_x, _text_y + 2, _text_w, 3,-1,0, "" );

  DlgAddCtrl( dlg, DLG_Static, "Table Columns:", _text_x,  _text_y + 4, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Integer, '', _text_x + 15,  _text_y + 4, 7, 1, 1000, 0, "");
  DlgAddCtrl( dlg, DLG_Static, "Table Rows:", _text_x + 30, _text_y + 4, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Integer, '', _text_x + 42, _text_y + 4, 7, 1, 1005, 0, "");
  DlgSetInt(dlg, 1000, table_columns);
  DlgSetInt(dlg, 1005, table_rows);

	DlgAddCtrl( dlg, Dlg_Static, "If you would like your table to have a border, check below.", _text_x, _text_y + 6, 0, 0, -1, 0, "");
	DlgAddCtrl( dlg, Dlg_Checkbox, "Use Border", _text_x, _text_y + 7, 0, 0, 1010, 0, ""):
	DlgSetInt(dlg, 1010, table_border);

  result = DlgExecute( dlg, 111,_title, h_tblwiz1, "", 0 );
  table_columns = DlgGetInt(dlg, 1000);
  table_rows = DlgGetInt(dlg, 1005);
	table_border = DlgGetInt(dlg, 1010);
  DlgKill(dlg);
  switch ( result )
  {
  case 0 :
    goto exit;
  }
  on_step1 = 0;

step2:
  done = 0;
  call create_base;
	DlgAddCtrl( dlg, Dlg_Static, "Your table can have a caption (title), if you so desire.", _text_x, _text_y, _text_w, 0, -1, 0, "");
	DlgAddCtrl( dlg, Dlg_Static, "Table Caption:", _text_x, _text_y + 1, 0, 0, -1, 0, "");
	DlgAddCtrl( dlg, Dlg_Text, table_caption, _text_x + 15, _text_y + 1, 20, 1, 1000, 0, "");

	DlgAddCtrl( dlg, Dlg_Static, "Also, each column in your table can have a column heading, which you can use to label each column.",
							_text_x, _text_y + 3, _text_w, 2, -1, 0, "");
	DlgAddCtrl( dlg, Dlg_Checkbox, "Use Column Headings", _text_x, _text_y + 5, 0, 0, 1005, 0, "");
	DlgSetInt(dlg, 1005, caption_placement);

  result = DlgExecute( dlg, 111,_title, h_tblwiz2, "", 0 );
	table_caption = dlggetstr(dlg, 1000);
	caption_placement = dlggetint(dlg, 1005);
  DlgKill(dlg);
  switch ( result )
  {
  case 0 :
    goto exit;
  case 10 :
    goto step1;
  }

step3:
  done = 1;
  call create_base;
  DlgAddCtrl( dlg, DLG_Static, "You're done!  WebLair has all the information it needs to create your table for you.  Press the "+
                          "FINISH button below to insert your new table into your HTML file.",
                          _text_x, _text_y, _text_w, 5,-1,0, "" );
  result = DlgExecute( dlg, 113,_title, h_tblwiz3,"", 0 );
  DlgKill(dlg);
	switch ( result )
	{
		case 0 :
			done = 0;
			goto exit;
			break;
		case 20 :
			goto exit;
			break;
		case 10 :
			goto step2;
			break;
	}

step4:

	done = 0;
	call create_base;
  DlgAddCtrl( dlg, DLG_Static, "You may set up a table to have a width, which can either be an absolute width in pixels, "+
                          "or a percentage of document width.  If you do not specify a width, the table will be auto-sized.",
                          _text_x, _text_y, _text_w, 5,-1,0, "" );

	DlgAddCtrl( dlg, Dlg_Static, "Also, the border of your table can have a varying width.  Border width is given in pixels.  "+
													"A table with a border width of zero has no border.", _text_x, _text_y + 2, _text_w, 2, -1, 0, "");

  DlgAddCtrl( dlg, DLG_Static, "&Border width:", _text_x + 4, _text_y + 4, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Integer, "", _text_x + 16, Dlg_PosOffset, 5, 1, 1010, 0, "");
  if ( table_border >= 0 )
  {
    DlgSetInt(dlg, 1010, table_border);
  }
  else
  {
    DlgSetInt(dlg, 1010, 0);
  }

  DlgAddCtrl( dlg, DLG_Static, "&Table width:", _text_x + 30, Dlg_PosOffset, 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Integer, "", _text_x + 42, Dlg_PosOffset, 5, 1, 1015, 0, "");
  DlgAddCtrl( dlg, DLG_GroupBox, "Width Type:", _text_x + 30, dlg_PosOffset + (dlg_units | 12), 20, dlg_units | 30, -1, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Document %", _text_x + 33, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1020, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Pixels", _text_x + 33, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1025, 0, "");
  if ( table_width_type )
  {
    DlgSetInt(dlg, 1020, 1);
    DlgSetInt(dlg, 1015, table_width);
  }
  else
  {
    DlgSetInt(dlg, 1025, 1);
    DlgSetInt(dlg, 1015, table_width);
  }
  result = DlgExecute( dlg, 113,_title, h_tblwiz4,"", 0 );
  table_width = dlggetint(dlg, 1015);
  table_width_type = dlggetint(dlg, 1020);
  table_border = dlggetint(dlg, 1010);
  DlgKill(dlg);
	switch ( result )
	{
  	case 0 :
    	goto exit;
  	case 10 :
    	goto step3;
	}

step5:
	call create_base;
  DlgAddCtrl( dlg, DLG_Static, "Cellspacing and cellpadding are special settings for those who really want to tweak the look "+
                          "of their table.  These settings control space between cells and between cells and their borders, respectively.",
                          _text_x, _text_y, _text_w, 5,-1,0, "" );

  DlgAddCtrl( dlg, DLG_Static, "Cell&spacing:", _text_x, _text_y + (dlg_units | 37), 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Integer, '', _text_x + 12,  _text_y + (dlg_units | 37), 7, 1, 1000, 0, "");
  DlgAddCtrl( dlg, DLG_Static, "Cell&padding:", _text_x + 25, _text_y + (dlg_units | 37), 0, 0, -1, 0, "");
  DlgAddCtrl( dlg, DLG_Integer, '', _text_x + 37, _text_y + (dlg_units | 37), 7, 1, 1005, 0, "");
  DlgSetInt(dlg, 1000, cellspacing);
  DlgSetInt(dlg, 1005, cellpadding);

  DlgAddCtrl( dlg, DLG_Static, "If you're going to give your table a caption, you can place the caption at either the top "+
                               "or the bottom of the table.", _text_x, _text_y + 4, _text_w, 2, -1, 0, "");
  if (!length(table_caption))
  {
    caption_disable = dlgf_disable;
  }
  else
  {
    caption_disable = 0;
  }
  DlgAddCtrl( dlg, DLG_GroupBox, "Caption Placement:", _text_x, _text_y + (Dlg_Units | 74), 20, Dlg_Units | 29, -1, caption_disable, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Top", _text_x + 2, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1020, caption_disable, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Bottom", _text_x + 2, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1025, caption_disable, "");
  if ( caption_placement )
  {
    DlgSetInt(dlg, 1020, 1);
    DlgSetInt(dlg, 1025, 0);
  }
  else
  {
    DlgSetInt(dlg, 1020, 0);
    DlgSetInt(dlg, 1025, 1);
  }

  result = DlgExecute( dlg, 111,_title, h_tblwiz5, "", 0 );
  cellspacing = DlgGetInt(dlg, 1000);
  cellpadding = DlgGetInt(dlg, 1005);
  DlgKill(dlg);
  switch ( result )
  {
  case 0 :
    goto exit;
  case 10 :
    goto step4;
  }

step6:
  call create_base;
  DlgAddCtrl( dlg, DLG_Static, "Cells in your table can be configured to have specific horizontal and vertical alignment.  Horizontally, "+
                          "cells can be left, center, or right aligned.  Vertically, they can be top, middle, bottom, or baseline aligned.",
                          _text_x, _text_y, _text_w, 5,-1,0, "" );

  //DlgAddCtrl( dlg, DLG_Static, "A table vertically aligned to the baseline (insert obscure explanation here) ",
  //                        _text_x, _text_y + 2, _text_w, 5,-1,0, "" );

  DlgAddCtrl( dlg, DLG_GroupBox, "Horizontal Alignment:", _text_x + 3,  _text_y + 3, 22, Dlg_Units | 44, -1, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Left", _text_x + 6, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1000, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Right", _text_x + 6, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1005, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Center", _text_x + 6, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1010, 0, "");

  switch ( h_align )
  {
    case 1 :
      DlgSetInt(dlg, 1000, 1);
      break;
    case 2 :
      DlgSetInt(dlg, 1005, 1);
      break;
    case 3 :
      DlgSetInt(dlg, 1010, 1);
      break;
  }

  DlgAddCtrl( dlg, DLG_GroupBox, "Vertical Alignment:", _text_x + 30, _text_y + 3, 22, Dlg_Units | 44, -1, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Top", _text_x + 33, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1020, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Bottom", _text_x + 33, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1025, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "&Middle", _text_x + 33, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1030, 0, "");
  DlgAddCtrl( dlg, DLG_RadioButton, "B&aseline", _text_x + 33, Dlg_PosOffset + (DLG_Units | 9), 0, 0, 1035, 0, "");

  switch ( v_align )
  {
    case 1 :
      DlgSetInt(dlg, 1020, 1);
      break;
    case 2 :
      DlgSetInt(dlg, 1025, 1);
      break;
    case 3 :
      DlgSetInt(dlg, 1030, 1);
      break;
    case 4 :
      DlgSetInt(dlg, 1035, 1);
      break;
  }
  result = DlgExecute( dlg, 111,_title, h_tblwiz6, "", 0 );
  if ( DlgGetInt(dlg, 1000) )
  {
    h_align = 1;
  }
  else if ( DlgGetInt(dlg, 1005) )
  {
    h_align = 2;
  }
  else
  {
    h_align = 3;
  }
  if ( DlgGetInt(dlg, 1020) )
  {
    v_align = 1;
  }
  else if ( DlgGetInt(dlg, 1025) )
  {
    v_align = 2;
  }
  else if ( DlgGetInt(dlg, 1030) )
  {
    v_align = 3;
  }
  else
  {
    v_align = 4;
  }
  DlgKill(dlg);
  switch ( result )
  {
  case 0 :
    goto exit;
  case 10 :
    goto step5;
  }

step7:
  done = 2;
  call create_base;
  DlgAddCtrl( dlg, DLG_Static, "That completes the advanced section of the Table Wizard.  WebLair has all the information it needs to create your table for you.  Press the "+
                          "FINISH button below to insert your new table into your HTML file.",
                          _text_x, _text_y, _text_w, 5,-1,0, "" );
  result = DlgExecute( dlg, 113,_title, "", "", 0 );
  DlgKill(dlg);
	switch ( result )
	{
		case 0 :
			done = 0;
			break;
	}

exit:
  if ( done )
  {
    int orm = refresh,
        oim = insert_mode,
        jx,
        jy,
        line = c_line,
        col = c_col;
    str table_line;
    refresh = 0;
    insert_mode = 1;
    if ( c_col != 1 )
    {
      cr;
    }
    table_line='<TABLE';
    if ( table_border >= 0 )
    {
      table_line += ' BORDER="'+str(table_border)+'"';
    }
    if ( table_width )
    {
      if ( table_width_type )
      {
        table_line += ' WIDTH="'+str(table_width)+'%"';
      }
      else
      {
        table_line += ' WIDTH="'+str(table_width)+'"';
      }
    }
    if ( (cellspacing == 1) || (cellspacing >= 3) || (cellspacing == 0) )
    {
      table_line += ' CELLSPACING="'+str(cellspacing)+'"';
    }
    if ( (cellpadding == 0) || (cellpadding >= 2) )
    {
      table_line += ' CELLPADDING="'+str(cellpadding)+'"';
    }
    table_line += '>';
    text(table_line); rm('cr'); indent;

    if ( table_caption != '' )
    {
      table_line = '<CAPTION';
      if ( caption_placement = 0 )
      {
        table_line += ' ALIGN=BOTTOM>'+table_caption+'</CAPTION>';
      }
      else
      {
        table_line += '>'+table_caption+'</CAPTION>';
      }
      text(table_line); rm('cr');
    }

    if ( column_headers )
    {
      text('<TR>'); rm('cr'); indent;
      for ( jx=1; jx <= table_columns; jx++ )
      {
        text('<TH>`header '+str(jx)+'`</TH>');
        rm('cr');
      }
      undent;
      text('</TR>'); rm('cr');
    }

    for ( jy=1; jy <= table_rows; jy++ )
    {
      text('<TR>'); rm('cr'); indent;
      for ( jx=1; jx<= table_columns; jx++ )
      {
        text('<TD>`column '+str(jx)+' data`</TD>');
        rm('cr');
      }
      undent;
      text('</TR>'); rm('cr');
    }
    undent;
    text('</TABLE>');
    goto_line(line);
    goto_col(col);

    g_wltcol = table_columns;
    g_wltrow = table_rows;
    g_wltbdr = table_border;
    g_wltwid = table_width;
    g_wltwtp = table_width_type;
    g_wltcp = cellpadding;
    g_wltcs = cellspacing;
    g_wltcapp = caption_placement;
    g_wltchd = column_headers;
    g_wlthal = h_align;
    g_wltval = v_align;
    g_wltcap = table_caption;
    wl_SaveConfig();

Table_Helper:
    if ( global_int('!html_tblwiz_apphwnd') != 0 ) {
      DlgSetActiveWindow( global_int('!html_tblwiz_apphwnd') );
      return ( );
    }
    set_global_int('!html_tblwiz_curhwnd', window_handle);
    DlgCreate(dlg);
    set_global_int('!html_tblwiz_apphwnd', dlg);
    DlgAddCtrl( dlg, DLG_PushButton, "Add Row", 1, 1, 11, 1, 1000, 0, "");
    DlgAddCtrl( dlg, DLG_PushButton, "Add Cell", 15, 1, 11, 1, 1005, 0, "");
    DlgAddCtrl( dlg, DLG_PushButton, "Add Column", 30, 1, 11, 1, 1010, 0, "");
    DlgExecute(dlg, 1000, "Table Wizard Apprentice", h_tblwizapp, "/HOOK=wl_table_wiz_app_proc", Dlg_Modeless | Dlg_NoParDisable);

    insert_mode = oim;
    refresh = orm;
  }
  pop_undo;
  return();

create_base:
  DlgCreate(dlg);
  DlgAddCtrl( dlg, DLG_BitmapStatic, "BMP_TABLEWIZ", 2, 3, 0,0,-1,0, "" );
  DlgAddCtrl( dlg, DLG_BlackFrame, "", _frame_x, _frame_y, _frame_w, _frame_h, -1, 0, "" );

  if(done == 1)
  {
    DlgAddCtrl( dlg, DLG_PushButton, "< &Back", _button_x - 14, _button_y, DLG_StanBtnWidth,0,110,on_step1, "/R=10" );
    DlgAddCtrl( dlg, Dlg_PushButton, "&Advanced >", Dlg_PosOffset + 12, _button_y, Dlg_StanBtnWidth + 3, 0, 111, 0, "/R=1");
    DlgAddCtrl( dlg, DLG_PushButton, "&Finish", DLG_PosOffset + 15, _button_y, DLG_StanBtnWidth,0,113,0, "/R=20" );
		DlgAddCtrl( dlg, Dlg_PushButton, "&Cancel", Dlg_PosOffset + 12, _button_y, Dlg_StanBtnWidth,0,112,0, "/R=0");
  }
  else if ( done == 2 )
  {
    DlgAddCtrl( dlg, DLG_PushButton, "&Finish", _button_x + 12, _button_y, DLG_StanBtnWidth,0,113,0, "/R=20" );
		DlgAddCtrl( dlg, Dlg_PushButton, "&Cancel", Dlg_PosOffset + 12, _button_y, Dlg_StanBtnWidth,0,112,0, "/R=0");
  }
  else
  {
    DlgAddCtrl( dlg, DLG_PushButton, "< &Back", _button_x, _button_y, DLG_StanBtnWidth,0,110,on_step1, "/R=10" );
    DlgAddCtrl( dlg, DLG_PushButton, "&Next >", DLG_PosOffset + 11, DLG_PosOffset, DLG_StanBtnWidth,0,111,DLGF_DefButton, "/R=1" );
    DlgAddCtrl( dlg, DLG_PushButton, "Cancel", DLG_PosOffset + 14, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=0" );
  }
  ret;
}


int wl_table_wiz_app_proc(int &retval, int window, message, wparam, lparam, str parms)
{
  int jx, jy, oim = insert_mode, orm=refresh;
  str table_line;
  switch ( message )
  {
    case WM_DESTROY :
      set_global_int('!html_tblwiz_apphwnd', 0);
      set_global_int('!html_tblwiz_curhwnd', 0);
      break;
    case WM_COMMAND :
      switch ( wparam )
      {
        case 1000 :                     // Add Row
          refresh = 0;
          insert_mode = 1;
          mark_pos;
          goto_col(1);
          first_word;
          if ( find_text('<TR', 20, _Backward) )
          {
            pop_mark;
            call BuildNewRow;
          }
          else
          {
            int dlg,result;

            DlgCreate(dlg);

            DlgAddCtrl( dlg, DLG_Icon, "IC_QUESTION2", 1, 1, 0,0,100,0, "" );
            DlgAddCtrl( dlg, DLG_Static, "Please specify number of columns to create:", 8, 2, 61, 2,101,0, "" );
            DlgAddCtrl( dlg, DLG_Integer, str(g_wltcol), 50, 2, 5,0,1000,0, "" );
            DlgAddCtrl( dlg, DLG_PushButton, "OK", 8, 4, DLG_StanBtnWidth,0,110,0, "/R=1" );
            DlgAddCtrl( dlg, DLG_PushButton, "&Cancel", 20, DLG_PosOffset, DLG_StanBtnWidth,0,111,0, "/R=0" );
            DlgAddCtrl( dlg, DLG_PushButton, "&Help", 35, DLG_PosOffset, DLG_StanBtnWidth,0,112,0, "/R=2" );

            result = DlgExecute( dlg, 110, "Apprentice Query", "","", 0 );
            jx = dlggetint(dlg, 1000);
            DlgKill(dlg);
            goto_mark;
            if ( result )
            {
              call BuildNewRow2;
            }
          }
          setfocus(global_int('!html_tblwiz_curhwnd'));
          insert_mode = oim;
          refresh = orm;
          break;
        case 1005 :                     // Add Cell
          refresh = 0;
          insert_mode = 1;
          mark_pos;
          if ( xpos('<TR', get_line, 1) )
          {
            eol;
            rm('cr');
            wl_TagExpansion('TD');
            pop_mark;
          }
          else if ( xpos('</TR', get_line, 1) )
          {
            up;
            eol;
            rm('cr');
            wl_TagExpansion('TD');
            pop_mark;
          }
          else if ( !find_text('<TR', 0, _Backward) )
          {
            eol;
            rm('cr');
            wl_TagExpansion('TR');
            wl_TagExpansion('TD');
            pop_mark;
          }
          else
          {
            goto_mark;
            eol;
            rm('cr');
            wl_TagExpansion('TD');
          }
          setfocus(global_int('!html_tblwiz_curhwnd'));
          insert_mode = oim;
          refresh = orm;
          break;
        case 1010 :                     // Add Column
          int found_data = 0, jx = 0;
          refresh = 0;
          insert_mode = 1;
          mark_pos;
          find_text('<TABLE', 0, _Backward);
          do
          {
            if (find_text('<TR', 0, 0))
            {
              found_data = 1;
              jx = c_line;
              find_text('</TR', 0, 0);
              if ( find_text('</TH', c_line-jx+1, _Backward) )
              {
                eol;
                rm('cr');
                wl_TagExpansion('TH');
              }
              else
              {
                up;
                eol;
                rm('cr');
                wl_TagExpansion('TD');
              }
              find_text('</TR', 0, 0);
              forward_till('>');
            }
            else
            {
              find_text('</TABLE', 0, 0);
            }
          } while ( !find_text('</TABLE', 1, 0) );
          if ( !found_data )
          {
            rm('messagebox /T=Apprentice message/M=No rows to add columns to!');
          }
          goto_mark;
          setfocus(global_int('!html_tblwiz_curhwnd'));
          insert_mode = oim;
          refresh = orm;
          break;
      }
      break;
  }
  return(DlgMessageProc(retval, window, message, wparam, lparam, parms));

BuildNewRow:
  jx = 0;
  first_word;
  while ( get_word(' >') != '</TR'  )
  {
    first_word;
    while ( get_word(' >') == '<TD' )
    {
      jx++;
    }
    down;
    first_word;
  }
BuildNewRow2:
  eol;
  rm('cr');
  text('<TR>'); rm('cr'); indent;
  for ( jy=1; jy <= jx; jy++ )
  {
    text('<TD>`column '+str(jy)+' data`</TD>');
    rm('cr');
  }
  undent;
  text('</TR>');
  ret;

}