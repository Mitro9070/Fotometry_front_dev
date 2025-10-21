Macro_File Block;

#include block.sh
#include dialog.sh
#include stddlgs.sh
#include MeTools.sh

int FillBlock ( int Flags = Parse_Int( "/FLAGS=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Fills or inserts a columnar block with a character or series of
             characters. Will prompt for a character sequence.

   Entry   :

   Exit    : none

********************************************************************( mpb )***/

   int SavCol     = C_col,
       SavRefresh = Refresh,
       SavPBlocks = Persistent_Blocks;

   return_int = false; // assume nothing
   block_end;

   if ( ( 3 == block_stat ) ) {
      if( !ConvertBlock( _NoLine ) ) {
         return( false );
      }

   }

   if ( !( 2 == Block_Stat ) ) { // If a column block not marked
         if ( !( Flags & _NoMsg ) ) {
            beep;
            Make_Message( message8 );
         }
         return( return_int );
   }

      int dlg;
      str PText;

      if( !( Block_Col2 - block_Col1 ) ) {
         Flags = Flags | Dlgf_Disable;
      }

      DlgCreate( dlg );

//      DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_ED_104", // need a bitmap here
//         1, 1,
//         0, 0,
//         BlockFill_bitmap, 0, "" );

      DlgAddCtrl( dlg, Dlg_Static, "Fill &character(s):",
         10, 1,
         0, 0,
         EnterCharacter_title_ctrl, 0, "" );

      DlgAddCtrl( dlg, DLG_Text, "",
         Dlg_PosOffset | 16, Dlg_PosOffset,
         15, 0,
         BlockFilltext_ctrl, 0, "/ML=255" );

      DlgAddCtrl( dlg, DLG_Checkbox, "Fill &entire width of marked block",
         1, Dlg_PosOffset | 1,
         0, 0,
         FillEntireBlock_ctrl, Flags,"" );

      DlgAddCtrl( dlg, DLG_Checkbox, "Fill &white space only",
         Dlg_PosOffset, Dlg_PosOffset | 1,
         0, 0,
         FillWhiteSpaceOnly_ctrl, 0,"/CHANGEMAC=_UpdateCtrlWhiteSpace" );

      if( Flags & Dlgf_Disable ) {
         DlgSetInt( dlg, FillEntireBlock_ctrl, 1 );
      }

      DlgAddCtrl( dlg, DLG_Checkbox, "I&nsert text at starting column",
         Dlg_PosOffset, Dlg_PosOffset | 1,
         0, 0,
         InsertTextAtStartCol_ctrl, 0,"/CHANGEMAC=_UpdateCtrlWSandFEW" );

      DlgAddCtrl( Dlg, dlg_PushButton, "Help",
         4, dlg_PosOffset | 1,
         dlg_StanBtnWidth, 0,
         id_std_Help, 0, "/R=2" );

      DlgAddCtrl( dlg, Dlg_PushButton, 'Cancel',
         Dlg_PosOffset | 12, Dlg_PosOffset,
         dlg_StanBtnWidth, 0,
         Cancel_ctrl, 0, '/R=0' );

      DlgAddCtrl( dlg, Dlg_PushButton, '&Fill',
         Dlg_PosOffset | 12, Dlg_PosOffset,
         Dlg_StanBtnWidth, 0,
         OK_ctrl, Dlgf_DefButton, '/R=1' );


      if( DlgExecute( dlg, BlockFilltext_ctrl, BlockFill_title_ctrl, '',
                       "/RPOS=" + _g_BFLDlgPos, 0 ) ) {

         PText = DlgGetStr( dlg, BlockFilltext_ctrl );
         if( PText == "" ) {
            return_int = 2;
            goto exit;
         }
         if ( DlgGetInt( dlg, FillEntireBlock_ctrl ) ) {
            While( svl( PText ) <= ( Block_Col2 - Block_Col1 + 1 ) ) {
               PText += PText;
            }
         PText = copy( PText, 1, ( Block_Col2 - Block_Col1 + 1 ) );
         }

         persistent_blocks = true;
         refresh = false;
         mark_pos;
         push_undo;

         if(DlgGetInt( dlg, InsertTextAtStartCol_ctrl ) ) {
            _FillBlockInsert( PText );

            if( !( Flags & _NoMsg ) ) {
               Make_Message( Message10 );
            }
         }

         else if(DlgGetInt( dlg, FillWhiteSpaceOnly_ctrl ) ) {
            FillWhiteSpace( PText);
               if( !( Flags & _NoMsg ) ) {
                  Make_Message( Message10 );
               }
         }

         else if( ( _FillEng( PText ) ) &&
               !( Flags & _NoMsg ) ) {
               Make_Message( Message10 );
         }

         goto_mark;
         pop_undo;
         Persistent_Blocks = SavPBlocks;
         Refresh           = SavRefresh;
         redraw;

      }
      else {
         return_int = 2; // ESC was pressed
      }

EXIT:
      DlgKill( dlg );
      return( return_int );

} // FillBlock


int FillDown ( int Flags = Parse_Int( "/FLAGS=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Fills the marked blocks below with text from the first line in
             the marked block.

   Returns : Return_Int

   Exit    : Returns false if Fill failed
                     true if Fill performed successfully

********************************************************************( mpb )***/

   int SavCol     = C_col,
       SavRefresh = Refresh,
       SavPBlocks = Persistent_Blocks;

   return_int=false; // assume nothing
   block_end;

   if ( ( 3 == block_stat ) ) {
      if( !ConvertBlock( 0 ) ) {
         return( false );
      }

   }

   if ( ( 2 == block_stat ) &&
      !( block_line2-block_line1 ) ) {
         if ( !( Flags & _NoMsg ) ) {
               beep;
               make_message( Message1 );
         }
        return( return_int );
   }

   persistent_blocks = true;
   refresh = false;
   mark_pos;
   push_undo;

      if ( 1 == block_stat ) {
         goto_line( block_line1 );
         _FillEng( get_line )
      }


      if ( 2 == block_stat ) {
         goto_line( block_line1 );
         _FillEng( ( copy( get_line, block_col1, block_col2 - block_col1 + 1 ) ) )
      }

   if ( ( return_int ) &&
         !( Flags & _NoMsg ) ) {
      Make_Message( Message4 );
   }

   else {
      if ( !( Flags & _NoMsg ) ) {
      beep;
      Make_message(Message1);
      }
   }

EXIT:
      goto_mark;
      pop_undo;
      Persistent_Blocks = SavPBlocks;
      Refresh           = SavRefresh;
      redraw;
return( return_int );

} // FillDown


int FillUp ( int Flags = Parse_Int( "/FLAGS=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Opposite of FillDown. Fills the marked blocks above with text from
             the last line in the marked block.

   Returns : Return_Int

   Exit    : Returns False if Fill failed
                     True if Fill performed successfully

********************************************************************( mpb )***/

   int SavCol     = C_col,
       SavRefresh = Refresh,
       SavPBlocks = Persistent_Blocks;

   return_int = false; // by default assume nothing
   block_end;

   if ( ( 3 == block_stat ) ) {
      if( !ConvertBlock( 0 ) ) {
         return( false );
      }
   }

   if ( ( 2 == block_stat ) &&
        !( block_line2-block_line1 ) ) {
            if ( !( Flags & _NoMsg ) ) {
                  beep;
                  make_message( Message1 );
            }
      return( return_int );
   }

   persistent_blocks = true;
   refresh = false;
   mark_pos;
   push_undo;

      if ( 1 == block_stat ) {
         goto_line( block_line2 );
         _FillEng( get_line )
      }

      if ( 2 == block_stat ) {
         goto_line( block_line2 );
         _FillEng( ( copy( get_line, block_col1, block_col2 - block_col1 + 1 ) ) )
      }

   if ( ( return_int ) &&
      !( Flags & _NoMsg ) ) {
      Make_Message( Message6 );
   }

   else {
      if ( !( Flags & _NoMsg ) ) {
         beep;
         Make_message(Message1);
      }
   }

EXIT:
      goto_mark;
      pop_undo;
      Persistent_Blocks = SavPBlocks;
      Refresh           = SavRefresh;
      redraw;
return( return_int );

} // FillUp


int FillSeries ( int Flags = Parse_Int( "/FLAGS=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Will enumerate the first occurrence of a number on each line of
             a marked block of text using values obtained from the first and
             second lines. If the first number is 20 then numbering continues
             upward from that number applying an increment based on the difference
             between the first and second numbers. For example, when the first line
             begins with 20 and the next is 21 then subsequent lines are
             numbered 22, 23, 24, and so on. If the second line begins with 22,
             however, subsequent lines are numbered 24, 26, 28, and so on.
             If "/M=1" is omitted from the command line then a dialog will show
             allowing custom increment and start values.

   Returns : Return_Int

   Entry   : _NoDlg   bypass dialog

   Exit    : Returns False if Fill failed
                     True if Fill performed successfully

********************************************************************( mpb )***/


   int SavCol     = C_col,
       SavRefresh = Refresh,
       SavPBlocks = Persistent_Blocks;

   int Ival1,
       Ival2,
       increment,
       active_line = 0,
       Places = 0;

   str Sval1,
       Sval2;

 block_end;

if ( ( 3 == block_stat ) ) {
      if( !ConvertBlock( 0 ) ) {
         return( false );
      }
}

if ( ( 0 == block_stat ) or !( block_line2 - block_line1 ) ) {
   if ( !( Flags & _NoMsg) ) {
      beep;
      Make_message( Message1 );
   }
   return( false );
}


   if ( ( ( 1 == block_stat ) or ( 2 == block_stat ) ) && ( block_line2 - block_line1 ) ) {
      refresh = false;
      persistent_blocks = true;

      push_undo;
      mark_pos;
      Sval1 = _GetVal( block_line1 );
      Sval2 = _GetVal( block_line1 + 1 );

      // test and convert for hex by way of the 'h' preceding the value
      if( ( str_char(sval1,1)=="h" ) &&
          ( str_char(sval2,1)=="h" ) ) {
          Flags |= _RepHexEquiv;
          Flags |= _UseHexEquiv;
          sval1 = str_del( sval1, 1, 1 );
          sval2 = str_del( sval2, 1, 1 );
      }

      goto_mark;
      return_int = false; // by default assume nothing

//      if ( ( 0 == svl( sval1 ) ) or ( 0 == svl( sval2 ) ) ) {
      if ( 0 == svl( sval1 ) ) {
//         if ( !( Flags & _NoMsg ) ) {
//         beep;
//         Make_message( Message1 );
//         Flags |= _NoMsg; // kludge
//         }
//       return_int = false;
       goto exit;
      }

      goto_mark;

      val( IVal1, Sval1 );

      if ( 0 == svl( sval2 ) ) {
         Ival2 = Ival1 + 1; // default
      }
      else {
         val( IVal2, Sval2 );
      }

      if ( svl( Sval1 ) != length( str( Ival1 ) ) ) {
         places = svl( Sval1 );
      }

      increment = ( Ival2 - Ival1 );

      if ( ( Flags & _NoDlg ) && ( increment <= 0 ) ) {
         increment = 1;
      }

      if ( increment < 0 ) { // no negative values
         increment = 0;
      }

      if ( Flags & _NoDlg ) {
         if ( Flags & _Cont ) {
            FillDown( _NoMsg );
         }
         _FillSeriesEng( IVal1, Increment, Places, _OnlyInBlock);
         goto exit;
      }


      _FillSeriesDlg( IVal1,
                      Increment,
                      Places,
                      Flags );

      if ( !( return_int) &&
           !( Flags & _NoMsg ) ) {
               make_message( Message2 );
         Flags |= _NoMsg; // kludge
      }

EXIT:
      pop_undo;
      Persistent_Blocks = SavPBlocks;
      Refresh           = SavRefresh;
      redraw;
   }

   if ( ( return_int ) ) {
      if( !( Flags & _NoMsg ) ) {
         Make_Message( Message5 );
      }
      return( return_int );
   }

   if ( !( Flags & _NoMsg ) ) {
      beep;
      Make_message( Message1 );
   }
      return( return_int );

} // FillSeries


void SmartFill {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Evaluates the selected area of text and determines what sensible
             fill concept to apply.

   Entry   : none

   Exit    : none

********************************************************************( mpb )***/

  block_end;

if ( ( 3 == block_stat ) ) {
      if( !ConvertBlock( 0 ) ) {
         return( );
      }
}
      Int Flags = 0;

if( ( block_stat == 0 ) or
    ( ( ( block_line2 - block_line1 + 1 ) == 1 ) &&
      ( block_stat == 1 ) ) ) {
   if ( FillParagraph( 0 ) ) {
      make_message( "FillParagraph was performed." );
      return();
   }
}

if ( ( block_line2 - block_line1 + 1 >= 3 ) ) {
   if ( length( shorten_str( copy( get_line_from_win( block_line1 + 0, cur_window ),
       block_col1, block_col2 - block_col1 + 1 ) ) ) &&
       length( shorten_str( copy( get_line_from_win( block_line1 + 1, cur_window ),
       block_col1, block_col2 - block_col1 + 1 ) ) ) &&
       !length( shorten_str( copy( get_line_from_win( block_line1 + 2, cur_window ),
       block_col1, block_col2 - block_col1 + 1 ) ) ) ) {
         Flags |= _Cont;
   }
}
         if ( !( block_line1 == c_line ) ) {
            if ( FillSeries( ( Flags | _NoDlg | _NoMsg ) ) ) { // FillSeries
               make_message( Message5 );
               return( );
            }
         }

         if ( ( block_line1 == c_line ) &&
              ( ( block_line2 - block_line1 + 1 ) >= 2 ) ) {   // Fillup
            if ( FillUp( _NoMsg ) ) {
               make_message( Message6 );
               return( );
            }
         }


         if ( FillDown( _NoMsg ) ) {                        // filldown
            make_message( Message4 );
            return( );
         }

         if ( FillBlock( _NoMsg ) ) {                       // fillblock
            make_message( Message10 );
            return( );
         }

      if( !( return_int == 2 ) ) {
         beep;
         Make_message( Message1 );
      }
      return( );

} // SmartFill


void Clear {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Performs simple clearing of a marked column or line of text.

   Entry   : none

   Exit    : none

********************************************************************( mpb )***/

  block_end;

   int SavCol     = C_col,
       SavRefresh = Refresh,
       SavPBlocks = Persistent_Blocks;

   if( block_stat == 0 ) {
      beep;
      make_message( Message3 );
      return();
   }

   if( block_stat == 3 ) {
      if( !ConvertBlock( 0 ) ) {
         return( );
      }
   }

   persistent_blocks = true;
   refresh = false;

   mark_pos;
   push_undo;

   if ( _FillEng( "" ) ) {
      make_message( Message7 );
   }

   else {
      beep;
      make_message( Message1 );
   }

EXIT:
      goto_mark;
      pop_undo;
      Persistent_Blocks = SavPBlocks;
      Refresh           = SavRefresh;
      redraw;

} // FillClear


int ConvertBlock ( int Flags = Parse_Int( "/FLAGS=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Will prompt to convert a stream block to a line or column
             style block.

   Entry   : none

   Exit    : True if block was converted
             False if block was not converted or ESC was pressed

********************************************************************( mpb )***/

   return_int = false; // by default assume nothing

   if( !( 3 == block_stat ) ) {
      make_message( "Can only convert stream blocks." );
      return( return_int );
   }

   if( ( Flags & _NoLine ) &&
       ( _g_BLKDntAsk == true ) ) {
      make_message( "This operation only works with column style blocks" );
      beep;
      return(false);
   }

   int SavRefresh = Refresh,
       SavPBlocks = Persistent_Blocks,
           SavBL1 = block_line1,
           SavBL2 = block_line2,
           SavBC1 = block_col1,
           SavBC2 = block_col2;


   refresh = false;
   push_undo;
   Persistent_Blocks = True;

   _ConvertBlockDlg( Flags );

   if( return_int ) {

      mark_pos;
      block_off;
      goto_line( SavBL1 );
      goto_col( SavBC1 );

      if( return_int == 3 ) {
         block_begin;
      }

      if( return_int == 4 ) {
         Col_block_begin;
      }

      goto_line( SavBL2 );
      goto_col( SavBC2 );
      block_end;
      goto_mark;
   }

   Persistent_Blocks = SavPBlocks;
   redraw;
   pop_undo;
   refresh = SavRefresh;
   redraw;

  return( return_int );

} // ConvertBlock


int FillParagraph ( int Style = Parse_Int( "/S=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Will duplicate the currently marked block to the next available line.

   Entry   : /S = 1  duplicate to the next paragraph
                = 2  duplicate to the next blank line

   Exit    :

********************************************************************( mpb )***/

   block_end;

   int SavCol     = C_col,
       SavLine    = C_line - block_Line1,
       SavPBlocks = Persistent_Blocks,
       SavRefresh = Refresh;

      Push_undo;
      refresh = false;
      persistent_blocks = true;

      rm( "Cut /B=0/NM=1/O=" + str( !block_stat ) );

      goto_col( block_col1 );
      down; // kludge
      goto_line( block_line2 + 1 );

      if( Style == 1 ) {
         rm("Next_paragraph");
      }

      if( Style == 2 ) {
         while( ( length( shorten_str( get_line ) ) ) ) {
         down;
         }
      }

      rm( "Paste B=0/A=0/NM=1/O=" + str( !block_stat ) );

      goto_col(SavCol);
      persistent_blocks = SavPBlocks;
      redraw;
      Refresh           = SavRefresh;
      Pop_undo;
      return(true);

} // FillParagraph


void DontAskMeAgain ( int Dlg = Parse_Int( "/DATAHANDLE=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: Used by ConvertBlock to set the default conversion to line blocks.

   Entry   : To clear the "default to line block option", run this macro again.

   Exit    :

********************************************************************( mpb )***/

   if( _g_BLKDntAsk == true ) {
      _g_BLKDntAsk = false;
      return();
   }

   else {
      beep;
      rm("Verify /S=1/T=Are you sure you want to set the default conversion to Line?");

      if( return_int ) {
         _g_BLKDntAsk = true;
         DlgEnableCtrl( Dlg, DontAskMeAgain_ctrl, false );
         DlgEnableCtrl( Dlg, Column_ctrl, false );
         DlgSetInt( Dlg, DontAskMeAgain_ctrl, True );
         DlgUpdateCtrl( Dlg, DontAskMeAgain_ctrl, 0 );
         }

      else {
         DlgSetFields( Dlg );
         DlgSetInt( Dlg, DontAskMeAgain_ctrl, false );
         DlgUpdateCtrl( Dlg, DontAskMeAgain_ctrl, 0 );
         }
   }
} // DontAskMeAgain


void FillWhiteSpace ( str PText = Parse_str( "/S=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************
   by Michael P. Bourque 08/11/97

   Function: A nifty utilty to convert a block of white spaces to the
             series of passed characters.

   Entry   : /S= Passed text

   Exit    :

********************************************************************( mpb )***/

   int SavRefresh = Refresh,
       SavPBlocks = Persistent_Blocks,
       SavInsMode = Insert_mode,
      active_line = block_line1;

   if( block_stat == 3 ) {
      if( !ConvertBlock( _NoLine ) ) {
         return( );
      }
   }

   if( block_stat == 2 ) {

      refresh = false;
      persistent_blocks = true;
      Insert_mode = false;

      Push_undo;
      mark_pos;

      while( active_line <= block_line2 ) {

         goto_line( active_line );
         goto_col( Block_col1 );

            while( C_Col <= block_col2 ) {

               if( ( ascii( cur_char ) == 255 ) or
                  ( cur_char == " " ) ) {
                  text( copy( PText, ( ( c_col - block_col1 + 1) -
                     ( ( c_col - block_col1 ) / svl( PText ) ) ), 1 ) );
               }
               else {
                  right;
               }
            }

      active_line++;
      }

      goto_mark;
      Pop_undo;
      Insert_mode = SavInsMode;
      persistent_blocks = SavPBlocks;
      refresh = SavRefresh;
      redraw;
   }

} // FillWhiteSpace


int Convert_HexStr ( str Hex = Parse_str( "/H=", MParm_Str ) ) {
/****************************Multi-Edit Macro**********************************

   Function: Returns the equivalent of the passed hex string as
             an integer.

   Entry   : /H= Passed hex value.

   Example : /H=0x1FC, or /H=$1FC, or /H=1FC returns 508

   Exit    :

********************************************************************( mpb )***/

int Position = 1,
    Result = 0,
    TInt;

str TChr;

while ( Position <= svl( Hex ) ) {

   TChr = caps( str_char( Hex, Position ) );

   switch ( TChr ) {
      case "A" : TInt = 10; break;
      case "B" : TInt = 11; break;
      case "C" : TInt = 12; break;
      case "D" : TInt = 13; break;
      case "E" : TInt = 14; break;
      case "F" : TInt = 15; break;
       default : val( TInt, TChr );
   }

   switch ( svl( Hex ) - Position )  {
      case 7 : Result += ( TInt * 16 * 16 * 16 * 16 * 16 * 16 * 16 ); break;
      case 6 : Result += ( TInt * 16 * 16 * 16 * 16 * 16 * 16 ); break;
      case 5 : Result += ( TInt * 16 * 16 * 16 * 16 * 16 ); break;
      case 4 : Result += ( TInt * 16 * 16 * 16 * 16 ); break;
      case 3 : Result += ( TInt * 16 * 16 * 16 ); break;
      case 2 : Result += ( TInt * 16 * 16 ); break;
      case 1 : Result += ( TInt * 16 ); break;
      case 0 : Result += ( TInt ); break;
   }

   Position++;
}

return(Result);

} // Convert_HexStr


str _GetVal ( int line ) no_break {
      return_str = "";

      Working;
      goto_line( line );
      goto_col( Block_col1 );

	int TInt;

      forward_till( '0123456789' );

      if ( c_col > block_col2 ) {
         goto exit; }

   right;  // hex mode kludge
	if( xpos(cur_char,'x',1) && !( c_col > block_col2 )) {
	      mark_pos;
		return_str="0";
         while( xpos( cur_char, 'x0123456789AaBbCcDdEeFf', 1 ) && !( c_col > block_col2 ) ) {
         		return_str += cur_char;
         		right;
      	}
      	goto_mark;
      return_str = str( Convert_HexStr( return_str ) );
      return_str = "h" + return_str;
      left; // kludge
      goto exit;
	}
   left; // kludge

      mark_pos;
      while( xpos( cur_char, '0123456789', 1 ) && !( c_col > block_col2 ) ) {
         return_str += cur_char;
         right;
      }
      goto_mark;

EXIT:
      return( return_str );
} // _GetVal

str _Leading ( int value,
                   places ) no_break {

   str zeros = "";

   if ( places > length( str( value ) ) ) {
      pad_str( zeros, places - length( str( value ) ), "0" );
   }

   return( zeros + str( value ) );

} // _Leading

void _FillSeriesEng ( int Start_Value,
                          Increment,
                          Places,
                          Flags ) no_break {

   int index = 0,
       Value,
       Value_len,
       SavInsMode = Insert_mode;

   str FoundValue,
       increment_str,
       HexStr,
       HexId = "";

      Working;
      mark_pos;
      return_int = false;

//      if( Flags & _InsertMode) {
//         goto_line(block_line1);
//         goto_Col(block_col1);
//         text("1 ");
//         FillDown( _NoMsg );
//      }

      goto_line( block_line1 );

      while( ( c_line <= block_line2 ) &&
             !(c_line > lines_in_mem ) ) {

         Value = Start_Value + ( Increment * index );
         FoundValue = _GetVal( c_line );

         if ( !svl( FoundValue ) ) { // nothing found

            if( Flags & _ForceOntoBlock ) {
               FoundValue = _GetVal( c_line - 1 ); // get previous value and position
               down;
               Insert_mode = false; // kludge
               text(increment_str);
               Insert_mode = SavInsMode;
               continue;
            }

            if( ( Flags & _SkipOverEmpty ) ) {
               down;
               continue;
            }

            break;
         }

         Value_len = svl( FoundValue );
         increment_str = _Leading( value, places );  // zero handler


         if( Flags & _OnlyInBlock ) {
            while( ( svl( increment_str ) < Value_len ) && ( 2 == block_stat ) ) {
               increment_str += " ";
            }     // trailing space handler
         }


         while( ( ( c_col + length( increment_str ) - 1 ) > block_col2 ) &&
                  ( Flags & _OnlyInBlock ) &&
                  ( c_col > block_col1 ) ) {

               if( Flags & _ForceOntoBlock ) {
                  back_space;
               }

               else {
                  left;
                     if( cur_char == " ") {
                        del_char;
                     }
                     else {
                        right;
                        break;
                     }
               }
         }

         while( ( ( c_col + length( increment_str ) - 1 ) > block_col2 ) &&
                ( Flags & _OnlyInBlock ) ) {
               increment_str = str_del( increment_str, 1, 1 );
         }

         if ( !( FoundValue == increment_str ) or
               ( Flags & _ForceOntoBlock ) or
              !( Flags & _OnlyInBlock ) or
               ( Flags & _UseHexEquiv ) or
               ( Value_len != svl( increment_str ) ) ) {

            if( Flags & _RepHexEquiv ) {
               while ( xpos(cur_char,"x0123456789AaBbCcDdEeFf",1) ) {
               del_char;
               }
            }

            else {
               del_chars( svl( FoundValue ) );
            }

      if( Flags & _UseHexEquiv ) { // hex handler

//         if( _g_SFUHId ) {
            HexId = "0x";
//         }

         HexStr = HexId + hex_str( value );

         If( Flags & _LCase ) {
            HexStr = translate( HexStr , "abcdef" , "ABCDEF" );
         }

         text( HexStr );
		}
		else {
			text( increment_str );
		}

		return_int = true;
         } // only change if necessary

            down;
            index++;
      }

     goto_mark;

} // _FillSeriesEng


int _FillEng ( Str ReplaceText ) no_break {

   int active_line = 0,
       SavInsMode = Insert_mode;

   str FoundText;

            if ( 1 == block_stat ) {

               while( ( ( block_line1 + active_line ) <= block_line2 ) ) {

                  if ( ( block_line1 + active_line ) > lines_in_mem ) break;
                  goto_line( block_line1 + active_line );

                  if ( !( get_Line == ReplaceText) ) {
                     put_line( ReplaceText );
                     return_int = true;
                  }
               active_line++;
               }
            }


            if ( 2 == block_stat ) {

               insert_mode = false;

               while( svl( ReplaceText ) < ( block_col2 - block_col1 + 1 ) ) {
                  ReplaceText += " ";
               }

               while( ( ( block_line1 + active_line ) <= block_line2 ) ) {
                  if ( ( block_line1 + active_line ) > lines_in_mem ) break;
                  goto_line( block_line1 + active_line );
                  goto_col( block_col1 );
                  FoundText = copy( get_line, block_col1, block_col2 - block_col1 + 1 );

                  while( svl( FoundText ) < ( block_col2 - block_col1 + 1 ) ) {
                     FoundText += " ";
                  }

                  if ( !( FoundText == ReplaceText ) ) {
                     text( ReplaceText );
                     return_int = true;
                  }
               active_line++;
               }
            }

   Insert_mode = SavInsMode;
   return( return_int );

} // _FillEng


void _FillSeriesDlg ( int Start_Value,
                          Increment,
                          Places,
                          Flags ) no_break {

   return_int = false; // by default assume nothing

   int dlg,
       preserve,
       OnlyInBlock,
       PreserveFlag = 0 ,
       AllowOnlyInBlockFlag = 0,
       ForceOntoBlockFlag = 0,
       UseHexEquivalentsFlag = 0;

   str Max;

   DlgCreate( dlg );

//   if ( ( 2 == block_stat ) &&
//       ( 0 == places ) ) { // max value handler
//      pad_str( Max, length( str( Start_Value ) ), "9" );
//   }

//   else {
//      pad_str( Max, 14, "9" );
//   }

   if ( !places ) { // Flags
      PreserveFlag = Dlgf_Disable;
   }

   if ( Flags & _ForceOntoBlock ) { // Flags
      ForceOntoBlockFlag = Dlgf_Disable;
   }

   if ( 2 != block_stat ) { // Flags
      AllowOnlyInBlockFlag = Dlgf_Disable;
   }

//   DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_ED_104", // need a bitmap here
//      1, 1,
//      0, 0,
//      SmartFill_bitmap, 0, "" );

   DlgAddCtrl( dlg, Dlg_Static, "&Start Value",
      5, 1,
      0, 0,
      StartValue_title_ctrl, 0, "" );

   DlgAddCtrl( dlg, Dlg_Integer, "",
      Dlg_PosOffset + 18, Dlg_PosOffset,
      16, 0,
      StartValue_ctrl, 0, "/MIN=0/MAX=99999999999999" );

   DlgSetInt( dlg, StartValue_ctrl, Start_Value );

   DlgAddCtrl( dlg, Dlg_Static, "&Increment",
      5, Dlg_PosOffset | 1,
      0, 0,
      Increment_title_ctrl, 0, "" );

   DlgAddCtrl( dlg, Dlg_Integer, "",
      Dlg_PosOffset + 18, Dlg_PosOffset,
      16, 0,
      Increment_ctrl, 0, "/MIN=0" );

   DlgSetInt( dlg, Increment_ctrl, Increment );


//   DlgAddCtrl( dlg, Dlg_Static, "&Delimiter string",
//      9, Dlg_PosOffset | 1,
//      0, 0,
//      Delimeter_title_ctrl, 0, "" );

//   DlgAddCtrl( dlg, DLG_Text, "",
//      Dlg_PosOffset + 20, Dlg_PosOffset,
//      11, 0,
//      BlockFilltext_ctrl, Dlgf_Disable, "/ML=25" );

   DlgAddCtrl( dlg, DLG_GroupBox, "Options",
      4, 3,
      36, 6,
      GroupBox_title_ctrl, 0, "" );

//   DlgAddCtrl( dlg, DLG_Checkbox, "Insert Mode",
//      6, Dlg_PosOffset |  Dlg_units | 12,
//      0, 0,
//      InsertMode_ctrl, 0, "" );

//   DlgSetInt( dlg, InsertMode_ctrl, (Flags & _InsertMode) );

   DlgAddCtrl( dlg, DLG_Checkbox, "Use &Hexadecimal equivalents",
      6, Dlg_PosOffset |  1,
      0, 0,
      UseHexEquivalents_ctrl, UseHexEquivalentsFlag, "/CHANGEMAC=_UpdateCtrlPLO" );

   DlgSetInt( dlg, UseHexEquivalents_ctrl, (Flags & _UseHexEquiv) );

   DlgAddCtrl( dlg, DLG_Checkbox, "F&orce values onto block",
      Dlg_PosOffset, Dlg_PosOffset | 1,
      0, 0,
      ForceValuesOntoBlock_ctrl, ForceOntoBlockFlag, "/CHANGEMAC=_UpdateCtrlSOEV" );

   DlgSetInt( dlg, ForceValuesOntoBlock_ctrl, (Flags & _ForceOntoBlock) );

   DlgAddCtrl( dlg, DLG_Checkbox, "S&kip over empty values",
      Dlg_PosOffset, Dlg_PosOffset | 1,
      0, 0,
      SkipOverEmptyValues_ctrl, 0, "/CHANGEMAC=_UpdateCtrlFVOB" );

   DlgAddCtrl( dlg,DLG_Checkbox, "&Allow only in block width",
      Dlg_PosOffset, Dlg_PosOffset | 1,
      0, 0,
      AllowOnlyInBlock_ctrl, AllowOnlyInBlockFlag, "" );

   DlgSetInt( dlg, AllowOnlyInBlock_ctrl, ( Block_stat == 2 ) );

   DlgAddCtrl( dlg, DLG_Checkbox, "&Preserve leading zeros",
      Dlg_PosOffset, Dlg_PosOffset | 1,
      0, 0,
      PreserveLeadingZeros_ctrl, PreserveFlag,"" );

   DlgSetInt( dlg, PreserveLeadingZeros_ctrl, places );

//   DlgAddCtrl( dlg, DLG_Checkbox, "&Lowercase",
//      Dlg_PosOffset, Dlg_PosOffset | 1,
//      0, 0,
//      LowerCase_ctrl, 0,"" );

//   DlgAddCtrl( dlg, Dlg_PushButton, 'A&dvanced...',
//      1, Dlg_PosOffset | 1,
//      dlg_StanBtnWidth + 5, 0,
//      Advanced_ctrl, Dlgf_Disable, '/M=_AdvancedDlg' );

   DlgAddCtrl( Dlg, dlg_PushButton, "Settings...",
      1, dlg_PosOffset | Dlg_units | 18,
      dlg_StanBtnWidth + 1, 0,
      id_std_Help, 0, "/M=_FillSeriesSettingsDlg" );

   DlgAddCtrl( Dlg, dlg_PushButton, "Help",
      13, dlg_PosOffset,
      dlg_StanBtnWidth, 0,
      id_std_Help, 0, "/R=2" );

   DlgAddCtrl( dlg, Dlg_PushButton, 'Cancel',
      dlg_PosOffset | dlg_StanBtnWidth + 1, Dlg_PosOffset,
      dlg_StanBtnWidth, 0,
      Cancel_ctrl, 0, '/R=0' );

   DlgAddCtrl( dlg, Dlg_PushButton, '&Fill',
      dlg_PosOffset | dlg_StanBtnWidth + 1, Dlg_PosOffset,
      Dlg_StanBtnWidth, 0,
      OK_ctrl, Dlgf_DefButton, '/R=1' );

   if ( DlgExecute( dlg, OK_ctrl, Fill_title_ctrl, '', "/RPOS=" + _g_FLSRDlgPos, 0 ) ) {

       if( Flags & _RepHexEquiv ) {
         Flags = _RepHexEquiv;
       }

//       else {
//         Flags = 0; // intialize Flags
//       }

       Start_Value = DlgGetInt( dlg, StartValue_ctrl );
         Increment = DlgGetInt( dlg, Increment_ctrl );
          Preserve = DlgGetInt( dlg, PreserveLeadingZeros_ctrl );

       if( DlgGetInt( dlg, UseHexEquivalents_ctrl ) ) {
            Flags |= _UseHexEquiv;
       }

       if( Flags & _InsertMode ) {
         Flags -= _InsertMode;
       }

       if( DlgGetInt( dlg, InsertMode_ctrl ) ) {
            Flags |= _InsertMode;
       }

       if( _g_SFUHex ) {
            Flags |= _LCase;
       }

       if( DlgGetInt( dlg, AllowOnlyInBlock_ctrl ) ) {
            Flags |= _OnlyInBlock;
       }

       if( DlgGetInt( dlg, ForceValuesOntoBlock_ctrl ) ) {
            Flags |= _ForceOntoBlock;
       }

       if( DlgGetInt( dlg, SkipOverEmptyValues_ctrl ) ) {
            Flags |= _SkipOverEmpty;
       }
   _FillSeriesEng( start_value, Increment, ( Places * Preserve ), Flags );
   }

  DlgKill(dlg);

} // _FillSeriesDlg

void _FillSeriesSettingsDlg no_break {

   int dlg;

   DlgCreate( dlg );

   DlgAddCtrl( dlg, DLG_Checkbox, "&Use Lowercase in Hex",
      3, 1,
      0, 0,
      LowerCase_ctrl, 0,"" );

   DlgSetInt( dlg, LowerCase_ctrl, _g_SFUHex );

   DlgAddCtrl( dlg, DLG_Checkbox, "Use 0x for Hex indentifier",
      dlg_PosOffset, dlg_PosOffset | 1,
      0, 0,
      HexIdentity_ctrl, Dlgf_Disable,"" );

//   DlgSetInt( dlg, HexIdentity_ctrl, _g_SFUHId );
   DlgSetInt( dlg, HexIdentity_ctrl, true );

   DlgAddCtrl( Dlg, dlg_PushButton, "Help",
      1, dlg_PosOffset | 2,
      dlg_StanBtnWidth, 0,
      id_std_Help, 0, "/R=2" );

   DlgAddCtrl( dlg, Dlg_PushButton, 'Cancel',
      dlg_PosOffset | dlg_StanBtnWidth + 1, Dlg_PosOffset,
      dlg_StanBtnWidth, 0,
      Cancel_ctrl, 0, '/R=0' );

   DlgAddCtrl( dlg, Dlg_PushButton, '&OK',
      dlg_PosOffset | dlg_StanBtnWidth + 1, Dlg_PosOffset,
      Dlg_StanBtnWidth, 0,
      OK_ctrl, Dlgf_DefButton, '/R=1' );

   if ( DlgExecute( dlg, OK_ctrl, "Settings", '', "/RPOS=" + _g_FLSRDlgPos, 0 ) ) {

         _g_SFUHex = DlgGetInt( dlg, LowerCase_ctrl );
//         _g_SFUHId = DlgGetInt( dlg, HexIdentity_ctrl );

       }

  DlgKill(dlg);

} // _FillSeriesSettingsDlg

int _ConvertBlockDlg ( int Flags = Parse_Int( "/FLAGS=", MParm_Str ) ) no_break {

   return_int = false; // by default assume nothing

   if( _g_BLKDntAsk ) {
      make_message('To shut off auto block conversion, run macro "Block^DontAskMeAgain"');
      return_int = 3;
      goto exit;
   }

   int dlg,
       LineDisable = 0,
       ColDisable = 0,
       DefaultBtn = Line_ctrl;


   if( Flags & _NoLine ){
      LineDisable = Dlgf_Disable;
      DefaultBtn = Column_ctrl;
   }

   else if( ( block_col1 > block_col2 ) or  // handle ambiguous streams
         ( Flags & _NoCol ) ){
         ColDisable = Dlgf_Disable;
         DefaultBtn = Line_ctrl;
      }

   DlgCreate( dlg );

//   DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_HL_100", // need a bitmap here
//      1, 1,
//      0, 0,
//      ConvertBlock_bitmap, 0, "" );

   DlgAddCtrl( dlg, Dlg_Static, "The operation you have chosen does not support stream",
      5, 1,
      0, 0,
      Convert_title_ctrl, 0, "" );

   DlgAddCtrl( dlg, Dlg_Static, "blocks.  Would you like to convert the currently marked block?",
      5, Dlg_units | 9,
      0, 0,
      Convert_title_ctrl, 0, "" );

   DlgAddCtrl( dlg, DLG_Checkbox, "Don't ask me this again. Use Line as the default.",
      8, Dlg_PosOffset | 1,
      0, 0,
      DontAskMeAgain_ctrl, LineDisable,"/CHANGEMAC=DontAskMeAgain" );

   DlgAddCtrl( dlg, Dlg_PushButton, 'Cancel',
      15, Dlg_PosOffset | 1,
      dlg_StanBtnWidth, 0,
      Cancel_ctrl, 0, '/R=0' );

   DlgAddCtrl( Dlg, dlg_PushButton, "&Line",
      Dlg_PosOffset | dlg_StanBtnWidth + 1, dlg_PosOffset,
      dlg_StanBtnWidth, 0,
      Line_ctrl, LineDisable, "/R=3" );

   DlgAddCtrl( dlg, Dlg_PushButton, 'C&olumn',
      Dlg_PosOffset | dlg_StanBtnWidth + 1, Dlg_PosOffset,
      Dlg_StanBtnWidth, 0,
      Column_ctrl, ColDisable, '/R=4' );

  return_int = DlgExecute( dlg, DefaultBtn, ConvertBlock_title_ctrl,
               '', "/RPOS=" + _g_CVDlgPos, 0 );

  if( ( ( return_int == 0 ) &&
      ( _g_BLKDntAsk ) ) ) {
         _g_BLKDntAsk = false;
      }

  DlgKill( dlg );

EXIT:
  return( return_int );

} // _ConvertBlockDlg

void _UpdateCtrlWhiteSpace ( int Dlg = Parse_Int( "/DATAHANDLE=", MParm_Str ) ) {

   DlgSetInt( Dlg, FillWhiteSpaceOnly_ctrl,
      !DlgGetInt( dlg, FillWhiteSpaceOnly_ctrl ) );

   DlgSetInt( Dlg, FillEntireBlock_ctrl,
      DlgGetInt( dlg, FillWhiteSpaceOnly_ctrl ) );

   DlgEnableCtrl( Dlg, FillEntireBlock_ctrl,
      !DlgGetInt( dlg, FillWhiteSpaceOnly_ctrl )  );

   DlgUpdateCtrl( Dlg, FillEntireBlock_ctrl, 0 );

   DlgEnableCtrl( Dlg, InsertTextAtStartCol_ctrl,
      !DlgGetInt( dlg, FillEntireBlock_ctrl ) );

   DlgUpdateCtrl( Dlg, InsertTextAtStartCol_ctrl, 0 );


} // _UpdateCtrlWhiteSpace

void _UpdateCtrlWSandFEW ( int Dlg = Parse_Int( "/DATAHANDLE=", MParm_Str ) ) {

   DlgSetInt( Dlg, InsertTextAtStartCol_ctrl,
       !DlgGetInt( dlg, InsertTextAtStartCol_ctrl ) );

   DlgSetInt( Dlg, FillEntireBlock_ctrl, false );
   DlgEnableCtrl( Dlg, FillEntireBlock_ctrl,
      !DlgGetInt( dlg, InsertTextAtStartCol_ctrl ) );

   DlgUpdateCtrl( Dlg, FillEntireBlock_ctrl, 0 );

   DlgSetInt( Dlg, FillWhiteSpaceOnly_ctrl, false );

   DlgEnableCtrl( Dlg, FillWhiteSpaceOnly_ctrl,
      !DlgGetInt( dlg, InsertTextAtStartCol_ctrl ) );

   DlgUpdateCtrl( Dlg, FillWhiteSpaceOnly_ctrl, 0 );

} // _UpdateCtrlWSandFEW

int _FillBlockInsert ( str PText = Parse_str( "/S=", MParm_Str ) ) no_break {
   goto_line( block_line1 );
      while( c_line <= block_line2 ) {
         goto_col( block_col1 );
         text( PText );
         goto_col( block_col1 );
         down;
      }
   return( true );
} // _FillBlockInsert

void _UpdateCtrlPLO ( int Dlg = Parse_Int( "/DATAHANDLE=", MParm_Str ) ) {

   DlgSetInt( Dlg, UseHexEquivalents_ctrl,
       !DlgGetInt( dlg, UseHexEquivalents_ctrl ) );

   DlgSetInt( Dlg, PreserveLeadingZeros_ctrl, false );

   DlgUpdateCtrl( Dlg, PreserveLeadingZeros_ctrl, 0 );

} // _UpdateCtrlFVOB

void _UpdateCtrlFVOB ( int Dlg = Parse_Int( "/DATAHANDLE=", MParm_Str ) ) {

   DlgSetInt( Dlg, SkipOverEmptyValues_ctrl,
       !DlgGetInt( dlg, SkipOverEmptyValues_ctrl ) );

   DlgSetInt( Dlg, ForceValuesOntoBlock_ctrl, false );
   DlgEnableCtrl( Dlg, ForceValuesOntoBlock_ctrl,
      !DlgGetInt( dlg, SkipOverEmptyValues_ctrl ) );

   DlgUpdateCtrl( Dlg, ForceValuesOntoBlock_ctrl, 0 );

} // _UpdateCtrlFVOB

void _UpdateCtrlSOEV ( int Dlg = Parse_Int( "/DATAHANDLE=", MParm_Str ) ) {

   DlgSetInt( Dlg, ForceValuesOntoBlock_ctrl,
       !DlgGetInt( dlg, ForceValuesOntoBlock_ctrl ) );

   DlgSetInt( Dlg, SkipOverEmptyValues_ctrl, false );
   DlgEnableCtrl( Dlg, SkipOverEmptyValues_ctrl,
      !DlgGetInt( dlg, ForceValuesOntoBlock_ctrl ) );

   DlgUpdateCtrl( Dlg, SkipOverEmptyValues_ctrl, 0 );

} // _UpdateCtrlWSandFEW

Void SelectAll {
/******************************************************************************
															 Multi-Edit Macro

   Function: Marks the entire file as a block. Similar to "Select All" found
             in MS Word.

*************************************************************************** **/

int SavRefresh = Refresh,
    SavPBlocks = Persistent_Blocks;

    persistent_blocks = true;
    refresh = false;
    push_undo;
    mark_pos;

    tof;
    block_begin;
    eof;
    Block_end;

    goto_mark;
    pop_undo;
    Persistent_Blocks = SavPBlocks;
    Refresh = SavRefresh;
    make_Message( "Entire file is marked" );
    redraw;
}