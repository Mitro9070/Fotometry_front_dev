macro_file MewTree;

#include win32.sh
#include messages.sh
#include comctlx.sh
#include mew.sh
#include mew_dlgs.sh
#include mewtree.sh

struct TAscii
{
  ASCIIZ  s [1024];
}


int Tree_Create  ( int window,            // The edit buffer/window number
									 int startline,         // The starting line in the buffer
									 int count,             // The number of lines
									 int x, y, w, h,        // Position and size in pixels
									 int id,                // Ctrl id
                   int flags,             // Flag bits.
									 int parent,            // Parent window
									 str disp_str           // display string
									 )
{
  int tWindow     = cur_window;
  int tRefresh    = refresh;

  int width = w, auto_width = (w == 0), _flags = 0, xoffset = 2;

  int xstyle = ws_visible | ws_border |
              TVS_HASLINES |
              TVS_HASBUTTONS |
              TVS_LINESATROOT |
              TVS_EDITLABELS |
              TVS_SHOWSELALWAYS |
              TVS_DISABLEDRAGDROP;

	int line_height = 0, font_height = 0, font_width = 0, dfont = 0;

  Refresh = false;

  switch_window ( window );

	window_attr |= 0x8080;

  Get_Mew_Dlg_Metrics ( 0, line_height, font_height, font_width, dfont );
  int tree_handle = TreeList_Create ( disp_str,
          window,
					xstyle,
          x, y, w, h,
          parent,
          id);

  if(tree_handle)
	{
		int disp_height = font_height + 1;

    SendMessage(tree_handle, WM_SETFONT, dfont, 0 );

//    SendMessage(list_hwnd , WM_ML2_SETDIMENSIONS, 0, disp_height);


		if(startline <= 0)
		{
			startline = 1;
		}

    SendMessage( tree_handle, WM_TREE_SETBUF, window, startline - 1);
    Tree_Initialize ( tree_handle, count );


    If ((!auto_width) && (!w) )
		{
      auto_width = True;
			w = 50;
		}

    Tree_SetFlags ( tree_handle, flags);

    struct TRect rcDlg;

		if(auto_width)
		{
      GetWindowRect (tree_handle, &rcDlg);

			h = rcDlg.bottom - rcDlg.top + 1;

			if(( count * disp_height ) > (h - 4))
			{
				w += GetSystemMetrics( SM_CXVSCROLL ) + 2;
			}

      SetWindowPos( tree_handle, 0,
                      0, 0, w, h,
                      SWP_NOMOVE | SWP_NOZORDER
                  );
		}


    // SendMessage( tree_handle, WM_ML2_SETCARET, 1, c_line - startline );
    ProcessMsgQueue( 10 );
	}
  switch_window (tWindow);
  refresh = tRefresh;
  return ( tree_handle );

}

void Tree_SetFlags( int tree_handle, int flags)
/********************************************************************
                              Multi-Edit Macro
                                9/9/97 3:58PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  int _flags = 0;

  if ( flags & _TREE_FLAG_INCSEARCH )
  {
    _flags |= 1;
  }
  if ( flags & _TREE_FLAG_PTR )
  {
    _flags |= 2;
  }
  if ( flags & _TREE_FLAG_NODBLCLICK )
  {
    _flags |= 8;
  }

  SendMessage( tree_handle, WM_TREE_SETFLAGS, _flags, 0);
}  // Tree_SetFlags


void Tree_SetItemLabel( int tree_handle, int item_handle, str item_string )
/********************************************************************
                              Multi-Edit Macro
                               10/20/97 1:48PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{

  struct TAscii   zstr;
  struct TTVItem  tree_item;

  tree_item.mask  = TVIF_TEXT;
  tree_item.hItem = item_handle;
  zstr.s = item_string;
  tree_item.pszText     = &zstr.s;
  tree_item.cchTextMax  = Length (zstr.s);
  SendMessage ( tree_handle, TVM_SETITEM, 0, &tree_item);
}  // Tree_SetItemLabel

int Tree_IsItemSelected( int tree_handle, int item_handle )
{
  struct TTVItem tree_item;

  tree_item.mask      = TVIF_STATE;
  tree_item.state     = 0;
  tree_item.statemask = TVIS_SELECTED;
  tree_item.hItem     = item_handle;
  SendMessage ( tree_handle, TVM_GETITEM, 0, &tree_item);
  return ( tree_item.state != 0);
}

void Tree_SetKeys( int tree_handle, int inscmd, int delcmd, int retcmd )
/********************************************************************
                              Multi-Edit Macro
                               9/9/97 12:54PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{

  SendMessage( tree_handle, WM_TREE_SETKEYWCMD, inscmd, 0);
  SendMessage( tree_handle, WM_TREE_SETKEYWCMD, delcmd, 1);
  SendMessage( tree_handle, WM_TREE_SETKEYWCMD, retcmd, 2);
}  // Tree_SetKeys

void Tree_SetEdit( int tree_handle, int editcmd )
/********************************************************************
                              Multi-Edit Macro
                               10/16/97 3:47PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{

  SendMessage ( tree_handle, WM_TREE_SETEDIT, editcmd, 0);

}  // Tree_SetEdit

void Tree_EditItem ( int tree_handle, int item_handle)
{
  SendMessage ( tree_handle, TVM_EDITLABEL, 0, item_handle);
}

void Tree_SetMacroProc( int tree_handle, str MacroStr )
/******************************************************************************
                               Multi-Edit Macro
                               26-Jan-96  14:14

  Function: Attach a translate macro to a listbox control.
  Entry   : int hListBox  - The listbox Windows handle
            str MacroStr  - The macro command line

               Copyright (C) 1997 by American Cybernetics, Inc.
********************************************************************( jkp )***/
{
  if ( tree_handle ) {
    SendMessageStr( tree_handle, WM_TREE_SETMACROPROC, 0, MacroStr );
  }
}

void Tree_Traverse( int tree_handle, int item_handle, str op_macro )
/********************************************************************
                              Multi-Edit Macro
                               9/30/97 11:21PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{
  do {
    if ( Tree_ItemHasChildren ( tree_handle, item_handle)) {
      Tree_Traverse ( tree_handle, Tree_GetChild ( tree_handle, item_handle), op_macro);
    }
    int nitem_handle = Tree_GetNextSibling ( tree_handle, item_handle);
    if ( !XPos( " ", op_macro, 1 )) {
      op_macro = op_macro + " ";
    }
    rm ( op_macro +  "/TREE=" + str (tree_handle) + "/ITEM=" + str (item_handle));
    item_handle = nitem_handle;
  } while (item_handle);
}  // Tree_Traverse


void _Tree_ItemsCount ( int tree_handle = Parse_Int( "/TREE=", mparm_str ),
                        int item_handle = Parse_Int( "/ITEM=", mparm_str ),
                        str count       = Parse_Str( "/COUNT=", mparm_str )
                      )
{
  if ( Tree_IsItemSelected ( tree_handle, item_handle)) {
    Set_Global_Int ( count, Global_Int (count) + 1);
  }
}

int Tree_NumItemsSelected( int tree_handle )
/********************************************************************
                              Multi-Edit Macro
                               10/1/97 3:37PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{

  Tree_Traverse ( tree_handle, Tree_GetRoot ( tree_handle), "_Tree_ItemsCount /COUNT=" + str (tree_handle));
  int result = Global_Int (str (tree_handle));
  Set_Global_Int ( str ( tree_handle), 0);

  return ( Result );

}  // Tree_NumItemsSelected

int Tree_GetItemSelected( int tree_handle )
/********************************************************************
                              Multi-Edit Macro
                               9/10/97 4:57PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  return ( SendMessage (tree_handle, TVM_GETNEXTITEM, TVGN_CARET, 0));
}  // Tree_GetItemSelected


int Tree_SelectItem( int tree_handle, int item )
/********************************************************************
                              Multi-Edit Macro
                                9/2/97 4:37PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  Return (SendMessage (tree_handle, TVM_SELECTITEM, TVGN_CARET, item));
}  // Tree_SelectItem

int Tree_GetItemLine( int tree_handle, int item_handle )
/********************************************************************
                              Multi-Edit Macro
                               9/10/97 12:31PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{

  Return (SendMessage (tree_handle, WM_TREE_GETLINE, 0, item_handle));

}  // Tree_GetItemLine

int Tree_GetItemRect( int tree_handle, int item_handle, struct TRect item_rect )
/********************************************************************
                              Multi-Edit Macro
                               9/29/97 9:45PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

copyright 1997 by American Cybernetics, Inc.
                                 John Perona
*****************************************************************JKP***/
{
  item_rect.left    = item_handle; //item_handle;
  item_rect.right   = 0;
  item_rect.top     = 0;
  item_rect.bottom  = 0;

  return (SendMessage (tree_handle, TVM_GETITEMRECT, 1, &item_rect));

}  // Tree_GetItemRect

int Tree_SetBuf( int tree_handle, int window, int start )
/********************************************************************
                              Multi-Edit Macro
                                9/2/97 4:56PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{
  int Result = SendMessage (tree_handle, WM_TREE_SETBUF, window, start);
  return ( Result );

}  // Tree_SetBuf

void Tree_SetIndent( int tree_handle, int ind )
/********************************************************************
                              Multi-Edit Macro
                                9/4/97 3:25PM

  Function: Set indent level for each level
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{

  SendMessage (tree_handle, TVM_SETINDENT, ind, 0);

}  // Tree_SetIndent
int Tree_GetIndent( int tree_handle )
/********************************************************************
                              Multi-Edit Macro
                                9/4/97 3:25PM

  Function: Get the Tree indent level
  Entry   : `entry`
  Exit    : `exit`

                copyright 1997 by American Cybernetics, Inc.
*****************************************************************JKP***/
{

  return ( SendMessage (tree_handle, TVM_GETINDENT, 0, 0));

}  // Tree_GetIndent

void Tree_GetStartCount( int tree_handle, int &start_line, int &count )
/********************************************************************
                              Multi-Edit Macro
                               8/20/96 3:46PM

  Function: Gets start line for the tree view record window and the number
              of records.
  Entry   : int hListBox  - The treeview windows handle
            int start_line  - a variable reference to hold start line
            int count       - a variable reference to hold number of records.
  Exit    : `exit`

                Copyright 1997 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  start_line = SendMessage (tree_handle, WM_TREE_GETSTARTREC, 0, 0);
  count      = SendMessage (tree_handle, TVM_GETCOUNT, 0, 0);
}  // Tree_GetStartCount

int Tree_ItemHasChildren( int tree_handle, int item_handle )
/********************************************************************
                              Multi-Edit Macro
                               9/30/97 5:10PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{
  struct TTVItem tree_item;

  tree_item.mask      = TVIF_CHILDREN;
  tree_item.hItem     = item_handle;
  tree_item.cChildren = 0;
  SendMessage ( tree_handle, TVM_GETITEM, 0, &tree_item);
  return ( tree_item.cChildren );

}  // Tree_ItemHasChildren

int Tree_GetRoot( int tree_handle )
/********************************************************************
                              Multi-Edit Macro
                               9/30/97 4:44PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{

  return ( SendMessage ( tree_handle, TVM_GETNEXTITEM, TVGN_ROOT, 0) );

}  // Tree_GetRoot


int Tree_GetNextSibling( int tree_handle, int item_handle )
/********************************************************************
                              Multi-Edit Macro
                               9/30/97 5:07PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/

{
  return ( SendMessage ( tree_handle, TVM_GETNEXTITEM, TVGN_NEXT, item_handle ));

}  // Tree_GetNextSibling

int Tree_GetChild( int tree_handle, int item_handle )
/********************************************************************
                              Multi-Edit Macro
                               9/30/97 5:13PM

  Function: `description`
  Entry   : `entry`
  Exit    : `exit`


********************************************************************/
{

  return ( SendMessage ( tree_handle, TVM_GETNEXTITEM, TVGN_CHILD, item_handle)  );

}  // Tree_GetChild
