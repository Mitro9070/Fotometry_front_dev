macro_file MEUTIL1;

// LOAD file
// File prompt

#ifdef _Debug_
	#include MsgLog.sh
#endif

#include win32.sh
#include messages.sh
#include mew.sh
#include mewlib32.sh
#include fprompt.sh
#include dialog.sh
#include mewhelp.sh
#include metools.sh
#include dbtools.sh
#include meutil.sh
#include winexec.sh
#include StdDlgs.sh

#include weblair.sh					            // JKP we need to move the functions here somewhere else

#define _FI_LnTerm_CB  1201
#define _FI_HexMode_CB 1202
#define _FI_RecLen_I   1301

#define FILEINF_HELPLINK    "FILE, INFORMATION"
#define RM_HELPLINK         "RUN A MACRO"
#define HC_OPENFILE         "OPEN"
#define HC_LOADFILE         "LOAD"
#define SAVEFILEAS_HELPLINK "SAVE FILE AS"
#define SAVEFILE_HELPLINK   "SAVE"
#define SAVEBLCK_HELPLINK   "SAVE BLOCK"
#define MERGEFILE_HELPLINK  "MERGE"

global  {
  str FISettings;
}
/*******************************************************************************
												MULTI-EDIT MACRO FILE MEUTIL1

File_Prompt       - Standard file load/save prompt dialog box
Loadfile          - Prompted file loading
Savefile          - Prompted file saving
Saveblck          - Prompted block saving
Splice            - Prompted block loading
Filestat          - Displays and allows changes to file name and lock status
CursorLoadFile    - Load file under cursor
Edformat          - Edit the format line
Runmac            - Prompt to run a macro
Repeat            - Repeat any single keystroke

               (C) Copyright 1997 by American Cybernetics, Inc.
*******************************************************************************/
int CheckChanged( ) {
	return ( File_Changed == 0 );
}

	#define	_FPTAG		0x01
	#define _FPTAGSAV 0x02
	#define _FPTAGWIN	0x04

macro File_Prompt trans2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name: FILE_PROMPT

Description:	Creates a FILE dialog box, complete with directory window.

On Entry:			/T=str	Dialog box title
							/H=str	Help index
              /OEM=x
                  0   No Oem Override
                  1   Show Oem Override
              /OEC=x
                  0   Default
                  1   Ansi
                  2   Oem

							/FTO=x
									0  	No filetype override
									1  	Show File Type Override radio buttons
									2   Same as above, but do NOT display the Default setting
							/FTC=x  Current file type
									0  	Default
									1  	MSDOS
									2  	Text
									3  	Binary

							/NHA=1  No History Add.  Use this parameter if you want
											additions to the file history list to be done outside
											of this prompt.

							/TAG=x	File tag type flag (bit fields)
									1		Enable file tagging.
									2 	Enable saving tag list to disk in TAGLST.TMP.
									4		Show tag list window.

							/NFT=1	No file type store in tag.
							/DD=1   No default path in filename if file does not exist
												(Windows only)

							/FLAGS= any additional flags for the FPROMPT common dialog


							RETURN_STR = default file name

On Exit:      RETURN_INT > 0 IF OK was pressed.  2 == Use TAGLST

							RETURN_STR = New file name.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

    str F[ Max_Line_Length ] = Return_Str;

    int Jx    = Parse_Int( "/FTO=", MParm_Str );
    int Flags = _FP_FLAG_RO | _FP_FLAG_CD | Parse_Int( "/FLAGS=", MParm_Str );
		int Tag	  = Parse_Int( "/TAG=", MParm_Str );
		int Result;

		switch ( Jx ) {
			case  1 :
					Flags |= _FP_FLAG_FTO;
					break;

			case  2 :
					Flags |= _FP_FLAG_FTO_ND;
					break;
		}
		if ( Tag ) {
			Flags |= _FP_FLAG_TAG_FILES;
		}
    File_Type_Override = Parse_Int( "/FTC=", MParm_str );
    if ( File_Type_Override ) {
			Flags |= _FP_FLAG_SETFT;
		}
		if ( Parse_Int( "/DD=", MParm_Str ) ) {
			Flags |= _FP_FLAG_DEF_DIR;
		}
    Jx = Parse_Int( "/OEM=",  MParm_Str);
    if ( Jx ) {
      Flags |= _FP_FLAG_OEM;
		}
    OEM_Type_Override = Parse_Int( "/OEC=", MParm_Str );
    if ( OEM_Type_Override ) {
      Flags |= _FP_FLAG_SETOEM;
		}
		Result = FileNamePrompt( F, Parse_Str( "/T=", Mparm_Str), "FILE_HISTORY",
				Parse_Str( "/H=", MParm_Str), Flags );
		File_Prompt_Flags = Flags;
		if ( Result ) {
			if ( Flags & _FP_FLAG_TAGS ) {
				Switch_Win_Id( Result );
				if ( Tag & _FPTAGSAV ) {
          File_Name = TempFileName( "TAGLST.TMP" );
					Save_File;
				}
				Result = 2;
			}
			else {
				Return_Str = F;
				if ( !Parse_Int( "/NHA=", MParm_Str ) ) {
					Rm( "USERIN^History_List /M=1/HISTORY=FILE_HISTORY" );
				}
			}
		}
		Return_Int = Result;

}  // File_Prompt

macro LoadFile trans2 {
/******************************************************************************
															 Multi-Edit Macro
															 28-Aug-95  22:14

  Function: Prompts for and loads a file into the current window.

  Entry   :
            /E=       If 1, indicates macro was called from Edit New File,
                      meaning that a new window will always be created.

						/TAG=x		File tag type flags (bit fields)
									1		Enable file tagging.
									2 	Enable saving tag list to disk in TAGLST.TMP.
									4		Show tag list window.

						/NFT=1		No file type store in tag

            /BC=      Number of boxes currently on screen (DOS ONLY)

  Exit    : Return_Int
							True	-	File loaded
							False	-	No file loaded

							Copyright (C) 1991-1995 by American Cybernectic, Inc.
********************************************************************( ldh )***/

	int Edit_New_File = Parse_Int( "/E=", MParm_Str );
	int NoFileTag 		= Parse_Int( "/NFT=", MParm_Str );
	int Tag;

  int	OrgWin 				 = Window_Id;
	int SavRefresh		 = Refresh;
	int Jx 						 = 1;
	int Open_Read_Only = 0;
//  int WinRedrawOff   = g_WinRedrawOff;
  int Lock           = false;

	str TStr;
	str Help_Str[ 80 ];

	if ( XPos( "/TAG=", MParm_Str, 1 ) ) {
		Tag = Parse_Int( "/TAG=", MParm_Str );
	}
	else {
		Tag = Global_Int( "!FILE_TAG_MODE" );
		if ( !Tag ) {
			Tag = 1;
		}
	}
	Return_Int = false;
	Set_Global_Int( "Load_Count", 0 );

	if ( Edit_New_File ) {
		Edit_New_File = 2;
		Help_Str = "/T=Edit New File/H=" + hc_OpenFile;
	}
	else {
		Help_Str = "/T=Load File Into Current Window/H=" + hc_LoadFile;
	}
	if ( !Edit_New_File && ( Caps( File_Name ) != "?NO-FILE?" ) && !Link_Stat ) {
		Rm( "USERIN^CheckFile" );
		Jx = Return_Int;
	}
	Return_Int = False;
	if ( Jx ) {
		Return_Str = TStr;
    Rm( "File_Prompt /DD=1/FTO=1/OEM=1/NHA=1/WM=1" + Help_Str +
				"/TAG=" + Str( Tag ) + "/NFT=" + Str( NoFileTag ) );
		TStr = Return_Str;
		if ( Return_Int ) {
			// Turn windows redraw off
//      SetWinRedraw( false );
      Lock = LockWindowUpdate( Frame_Handle );
			Tag = 0;
			if ( Return_Int == 2 ) {
				Refresh = False;
				Tag = Window_Id;
				Switch_Win_Id( OrgWin );
			}
			Return_Int = True;
			Error_Level = 0;
			Refresh = True;
			Return_Str = TStr;
      Rm( "LdFiles /DE=1/LC=0/CW=" + Str( Edit_New_File ) +
					"/FTO=" + Str( File_Type_Override ) +
          "/RO=" + Str( ( File_Prompt_Flags & _FP_FLAG_RET_RO ) != 0 ) +
					"/BRL=" + Str( File_Type_BRL ) +
					"/OEM=" + Str( OEM_Type_Override ) + "/TAG=" + Str( Tag ) );
			File_Type_Override = 0;
      OEM_Type_Override = 0;

      /*if ( !Tag & !Error_Level ) {
				if ( File_Prompt_Flags & _FP_FLAG_RO_VALID ) {
					Read_Only = ( ( File_Prompt_Flags & _FP_FLAG_RET_RO ) != 0 );
				}
      } */
			Return_Int = True;
			// Restore windows redraw
//      SetWinRedraw( !WinRedrawOff );
      if ( Lock ) {
        LockWindowUpdate( 0 );
      }
		}
	}
	else {
		Return_Int = False;
	}
	Refresh = SavRefresh;

}  // LoadFile

macro SaveFile trans2
/*******************************************************************************
																MULTI-EDIT MACRO

Name: SAVEFILE

Description:  Prompts for and saves a single file from the current window.

Parameters:
							/NP=1			Bypass prompt, just save the file.
							/NM=1			No messages
							/NCO=1    No Confirm Overwrite
Returns:
							Return_Int - If 1, save was unsuccessful.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
{
  str TempString[260], old_ext[260];
	int Jx, Prompt_Bypass, ft = 0,fto = 0;

	Return_Int = false;

	TempString = File_Name;
	Old_Ext = Caps( Get_Extension( TempString ) );
	Prompt_Bypass = Parse_Int( "/NP=", MParm_Str );
	if ( Caps( File_Name ) == "?NO-FILE?" ) {
		Prompt_Bypass = false;
	}

Try_Again:
	Return_Str = TempString;
	if ( Prompt_Bypass ) {
		Return_Int = true;
	}
	else {
		// Determine the file type
		if ( Line_Terminator ==  '|13|10' ) {
			Ft = 1;
		}
		else if ( Line_Terminator == '|10|0' ) {
			Ft = 2;
		}
		else if ( Copy( Line_Terminator, 1, 1 ) == '|0' ) {
			Ft = 3;
		}

		Rm( "File_Prompt /H=" + SAVEFILEAS_HELPLINK +
				"/FTO=2/NHA=1/T=Save File As.../WM=1/FTC=" + Str( Ft ) +
				"/FLAGS=" + Str( _fp_Flag_NoIncrement | _fp_Flag_SaveAs ) );

		// Check for a change in the file type
		// and convert if necessary
		Fto = Global_Int( "!FILE_TYPE_OVERRIDE" );
		if ( ( Fto != 0 ) && ( Fto != Ft ) ) {
			if ( Fto != Ft ) {
				if ( !Eof_In_Mem ) {
					Working;
					Mark_Pos;
					Eof;
					Goto_Mark;
				}
				Ft = Fto;
				switch ( Ft ) {

					case 1 :
						Line_Terminator = '|13|10';
						break;

					case 2 :
						Line_Terminator = '|10|0';
						break;

					case 3 :
						Line_Terminator = '|0|0';
				}
			}
		}
	}
	if ( Return_Int ) {
		Rm( "SetFileName" );
		TempString = Return_Str;

		// Per many requests, we now allow unconditional saves if it has a prompt.
    if ( Prompt_Bypass && ( TempString == FExpand( File_Name ) ) && !file_changed )
//    if((tempstring == caps(file_name)) && (!file_changed))
		{
			Make_Message( "File not changed." );
			Return_Int = true;
			goto Exit;
		}
    if ( First_Save || ( TempString != FExpand( File_Name ) ) ) {
			if ( !Parse_Int( "/NCO=", MParm_Str ) ) {
      	if ( !Global_Int( "NO_CONFIRM_OVERWRITE" ) || (TempString != fexpand(File_Name)) ) {
					if ( File_Exists( TempString ) ) {
						Rm( "UserIn^Verify /H=" + savefile_HelpLink + '/T=' +
								TempString + ' exists;  Overwrite? ');
						if ( Return_Int == 0 ) {
							if ( Prompt_Bypass ) {
								goto Exit;
							}
							goto Try_Again;
						}
					}
				}
			}
			Jx = File_Changed;
			File_Name = TempString;
			File_Changed = Jx;
			if ( !Prompt_Bypass ) {
				Return_Str = File_Name;
				Rm( "History_List /M=1/HISTORY=FILE_HISTORY" );
			}
		}
		if ( !ValidatePath( Get_Path( File_Name ), "", _vp_Create ) ) {
			Prompt_Bypass = false;
			goto Try_Again;
		}
		Return_Int = true;
		if ( Old_Ext != Caps( Get_Extension( File_Name ) ) ) {
			Rm( "UserIn^Verify /BL=Filename Extension Changed/T=Auto-setup for this extension?" );
			if ( Return_Int  ) {
				Rm( "ExtSetup" );
			}
		}
		Rm( "Find_Ext /EXT=." + Get_Extension( File_Name ) );
		TempString = Parse_Str( "SMAC=", Global_Str( Return_Str ) );

		if ( Svl( Tempstring ) != 0 ) {
			Return_Int = true;
			Rm( TempString );
			if ( !Return_Int ) {
				goto Exit;
			}
		}
		if ( !Parse_Int( "/NM=", MParm_Str ) ) {
			Make_Message( "Saving \"" + File_Name + "\"..." );
		}
		Save_File;

		Redraw;

		Return_Int = true;
		if ( !Parse_Int( "/NM=", MParm_Str ) ) {
			if ( Error_Level == 0 ) {
				Make_Message( '"' + File_Name + '" Saved.' );
			}
			else {
        Make_Message( "Error " + Str( Error_Level ) + " occured saving file \"" +
						File_Name + '".' );
        Rm( "MeError" );
        Return_Int = false;
			}
		}
	}
	else {
		Return_Int = false;
	}

Exit:

}  // SaveFile

macro SAVEBLCK TRANS2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name: SAVEBLCK

Description:  This macro will save blocks as they are marked including column
							and stream marks. It will only copy the marked text.

Parameters:
							/BC=			Amount of boxes currently on screen
							/FN=			Default file name to save

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	int result,orig_window,stat, kill_count,
			t_fixed_line_length = fixed_line_length;
	str blckname, t_line_terminator[2] = line_terminator;

	messages = false;

	Kill_count = Parse_Int('/BC=',mparm_str);

	if(  Block_Stat == 0  ) {
		make_message('No block marked.');
		Return_Int = False;
		Goto Exit;
	}

/*  PROMPT USER FOR BLOCK SAVE FILE NAME  */
	blckname = Parse_Str('/FN=',MParm_Str);

	if(  blckname == ''  ) {
Try_AGAIN:
		Return_Str = BlckName;
		RM('FILE_PROMPT /NHA=1/T=Save Block As.../H=' + SAVEBLCK_HELPLINK +
			"/FLAGS=" + str(_FP_FLAG_NOINCREMENT | _FP_FLAG_SAVEAS));
		Result = Return_Int;
		if(  result  ) {
			rm('setfilename');
			RM('HISTORY_LIST /M=1/HISTORY=FILE_HISTORY');
		}
		BlckName = Return_Str;
	} else {
		result = true;
	}

		/* If escape was pressed in prompt then exit */
	if(  (result == 0)  ) {
		Goto Exit;
	}
	refresh = false;


	if(  File_Exists(Blckname)  ) {
		RM('userin^VERIFY /H=' + SAVEBLCK_HELPLINK + '/T='+ 'File exists;  Overwrite? ');
		if(  Return_Int == 0  ) {
			Goto Try_Again;
		}
	}

/*  CREATE A NEW WINDOW - SAVE PLACE  */
	orig_window = Cur_Window;
	create_window;

/*  COULD WE CREATE THE WINDOW  */
	if(  (error_level)  ) {
		RM('MEERROR');
		Return_Int = True;
		goto exit;
	}

/*  COPY AND SAVE THE COPY  */
	file_name = blckname;
	line_terminator = t_line_terminator;
	fixed_line_length = t_fixed_line_length;
	window_copy(orig_window);
	save_file;

/*  COULD WE COPY AND SAVE  */
	if(  (error_level != 0)  ) {
		Make_Message('Error occured saving block.');
	} else {
		Make_Message('Block saved.');
	}
	RM('meerror');

	delete_window;
	switch_window(orig_window);
	Refresh = True;
	Redraw;
	return_int = true;
	error_level = 0;
Exit:
}

macro Splice trans2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name: SPLICE

Description:  Loads("SPLICES") a file from disk into the current window without
							dumping the current file.  I.E. loads a file into a file.

							/BC=			Amount of boxes currently on screen

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	str Temp_String, t_line_terminator[2];
	int Temp_Refresh,Active_Window,Temp_Window,kill_count;

	Temp_Refresh = Refresh;

	Return_Int = False;
	Kill_count = Parse_Int('/BC=',mparm_str);

QAGAIN:
	Temp_String = '';
	Return_Str = Temp_String;
	RM('FILE_PROMPT /NHA=1/DD=1/T=Merge File/WM=1/H=' + MERGEFILE_HELPLINK);
	Temp_String = Return_Str;
	if(  ((XPos('*',Temp_String,1) > 0) | (XPos('?',Temp_String,1) > 0))  ) {
		RM('MEERROR^MessageBox /B=2/T=Error/M=Wildcards are not allowed for this operation.');
		Goto QAGAIN;
	}
	if(  (Return_Int)  ) {
		Refresh = False;

#ifndef Windows
		while(  box_count > kill_count  ) {
			kill_box;
		}
#endif
		Active_Window = Cur_Window;
		Create_Window;
		file_name = '!!SPLICE!!.TMP';
		Temp_Window = Cur_Window;
		Return_Int = 0;
		Error_Level = 0;
		return_str = temp_string;
		set_global_int('LOAD_COUNT', 0);
		Rm( "LdFiles /NWS=1/LC=0/MC=1/NW=1/NC=1/PRE=1/XL=1" );
		Working;
		if ( error_level != 0 ) {
			RM('MEERROR^Beeps /C=1');
			Make_Message('File not found, or error loading.');
			Error_Level = 0;
		}
		else {
			Goto_Col(1);
			Block_Begin;
			Eof;
			Block_End;
			Switch_Window(Active_Window);
			Messages = False;
			Window_Copy(Temp_Window);
			Switch_Window(Temp_Window);
			Make_Message('"' + file_name + '" inserted into file.');
		}
		Delete_Window;
		RM('SetWindowNames');
		Switch_Window(Active_Window);
		Refresh = Temp_Refresh;
		return_int = 1;
	}
}  // Splice

/*******************************************************************************
  CursorLoadFile - 9/7/95 1:17PM

 by Todd M. Johnson, copyright 1995 by American Cybernetics, Inc.

********************************************************************************/
void CursorLoadFile(  )
{
  return_str = Get_Context("[A-Za-z0-9._\\:\~]");
	if(get_path(return_str) == "")
	{
		return_str = AddTrailingSlash(Get_Path( file_name )) + return_str;
		if(File_Exists(return_str) != 1)
		{
			return_str = Truncate_Path(return_str);
		}
		else {
    	return_str = wl_XlateUrl ( return_str, 1, '.' + get_extension ( return_str));
			if(File_Exists(return_str) != 1)
			{
				return_str = Truncate_Path(return_str);
			}
		}
	}
  Rm( "LdFiles /NRL=1/LC=1/DE=1" );

} // CursorLoadFile

int Launch_HelperApp ( str fn[512], int xlate, int notify )
/********************************************************************

  Function: Attempt to look up the fileextension of the passed
            filename in the helper apps database and launch that
            app.
  Entry   : `entry`
  Exit    : If could run app returns true;

           copyright 1996 by American Cybernetics, Inc.
********************************************************************/
{

  int Result  = True, tempint,
      recnum  = 0,
      flags;
  str fnddata[2048], appToRun[2048];
  str curext;

  // Try to locate the extenstion of the URL in the helper apps section
  fnddata = get_extension(fn);
  curext  = fnddata;
  flags   = _dbf_NoDelWin | _sf_ErrorNoRec;
  tempint = DbGetRecord( _ConfigFile, 'HELPER.DB', 'EXT', fnddata, recnum, flags, '');
  switch ( tempint )
  {
    case _NoError :
      call RunApp;
      break;

    case _ErrorNoDbRecord :
      fnddata = '.' + curext;
      flags   = _dbf_NoDelWin | _sf_ErrorNoRec;
      tempint = DbGetRecord(_ConfigFile, 'HELPER.DB', 'EXT', fnddata, recnum, flags, '');
      switch ( tempint )
      {
        case _NoError :
          call RunApp;
          break;

        default:
          Result = False;
          if ( notify)
          {
            make_message('No action to perform');
            beep;
          }
      }
      break;
    default:
      Result = False;
      if ( notify)
      {
        make_message('No action to perform');
        beep;
      }
  }
  return ( Result );

RunApp:
  appToRun = parse_str('APP=', fnddata);
  if ( xlate)
  {
    fn = wl_XlateUrl (fn, 1, '.' + curext );
  }

  if ( !parse_int('LFN=', fnddata) )
  {
    fn = GetShortName (fn);
  }
  ExecProg(appToRun + ' ' + fn, '', '', '', _EP_FLAGS_DONTWAIT | _EP_FLAGS_NORMAL | _EP_FLAGS_EXEAUTO | _EP_FLAGS_EXEMASK);
  ret;
}  // LaunchHelperApp



macro FileStat TRANS2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name: FILESTAT

Description:  Allows the user to examine and change the current filename
and lock/readonly attribute.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	int  old_read_only;
	int  jx,j1, j2, j3;
	str  old_ext[3],fts[20], tstr ;

  if(  cur_file_time != 0  ) {
    jx = cur_file_time & $FFFF;
		j1 = jx >> 11;
		j2 = (jx >> 5) & $3F;
		return_str = Make_Time_Str( j1, j2, 0);
		return_str = Str_Del(return_str, length(return_str) - 4, 3);

    jx = cur_file_time >> 16;
		j1 = (jx >> 9) + 1980;
		j2 = (jx >> 5) & $0F;
		j3 = (jx & 31);
		tstr = Make_Date_Str(j1, j2, j3) + '  ' + return_str;
		return_str = 'Was last modified on ' + Make_Date_Str( j1, j2, j3 ) + ' ' + return_str;
	} else {
		return_str = 'Is a new file.';
		tstr = 'New File';
	}

	// Determine the file type
	if( line_terminator ==  '|13|10' )
	{
		fts = 'MSDOS text';
	}
	else if( line_terminator == '|10|0' )
	{
		fts = 'UNIX text';
	}
	else if( copy(line_terminator,1,1) == '|0' )
	{
		fts = 'Binary';
	}

  int dlg, bin_dlg, mdlg;
  int old_read_only = read_only;

	if ( FISettings == '' ) {
    FISettings =  "/WARN1=0/WARN2=0/REMLT=1/ADDLT=1" +
                  "/HEX=" + str(global_int("binary_mode")) +
                  "/BRL1=16/BRL2=0";
	}

  int ro_warn     = parse_int("/WARN1=", FISettings),
      bin_warn    = parse_int("/WARN2=", FISettings),
			rem_ln_term = parse_int("/REMLT=", FISettings),
			add_ln_term = parse_int("/ADDLT=", FISettings),
      hex_mode    = parse_int("/HEX=", FISettings),
			bin_rec_len = parse_int("/BRL1=", FISettings),
			ln_term_col = parse_int("/BRL2=", FISettings);

Fi_Dialog:
	DlgCreate(dlg);
	DlgAddCtrl( dlg, Dlg_Static, "&Name:", 1, 1, 0, 0, 110, 0, "");
	DlgAddCtrl( dlg, Dlg_Text, file_name, Dlg_PosOffset + 8, Dlg_PosOffset, 55, 0, 1101, 0, "/ML=128");
	DlgAddCtrl( dlg, DLG_BitmapStatic, "BT_FL_105", 1, Dlg_PosOffset + 2, 0,0, 1000, 0, "" );
	DlgAddCtrl( dlg, Dlg_BlackFrame, "", 9, 3, 40, 4, 1127, 0, "");
	DlgAddCtrl( dlg, Dlg_Static, "Drive Usage:", DLG_PosOffset | 1, Dlg_PosOffset, 0, 0, 111, 0, "");
	//DlgAddCtrl( dlg, Dlg_BlackFrame, '', Dlg_PosOffset + 26, Dlg_PosOffset, 20, Dlg_Units, 131, 0, "");
	DlgAddCtrl( dlg, Dlg_Static, str(cur_file_size) + ' Bytes', Dlg_PosOffset + 18, Dlg_PosOffset, 0, 0, 112, 0, "");
	DlgAddCtrl( dlg, Dlg_Static, "Last Modified:", Dlg_NegOffset | 18, Dlg_PosOffset + 1, 0, 0, 113, 0, "");
	DlgAddCtrl( dlg, Dlg_Static,tstr , Dlg_PosOffset + 18, Dlg_PosOffset, 0, 0, 115, 0, "");
	DlgAddCtrl( dlg, Dlg_Static, "Text in Memory:", Dlg_NegOffset | 18, Dlg_PosOffset + 1, 0, 0, 116, 0, "");
	DlgAddCtrl( dlg, Dlg_Static, str(lines_in_mem) + ' Lines', Dlg_PosOffset + 18, Dlg_PosOffset, 0, 0, 117, 0, "");
	if ( eof_in_mem ) {
		DlgAddCtrl( dlg, Dlg_Static, "The entire file is in memory", Dlg_NegOffset | 18, Dlg_PosOffset + 1, 0, 0, 118, 0, "");
	} else
		DlgAddCtrl( dlg, Dlg_Static, "Not all of the file is in memory", Dlg_NegOffset | 18, Dlg_PosOffset + 1, 0, 0, 118, 0, "");


	DlgAddCtrl( dlg, Dlg_GroupBox, "File Type", 51, DLG_Units | (DLG_Units_Per_Line + DLG_Units_HLine ), 12, 4, 2002, 0, "");
	DlgAddCtrl( dlg, DLG_RadioButton, "&DOS", Dlg_PosOffset + 1, Dlg_PosOffset + 1, 0, 0, 1203, 0, "");
	DlgSetInt ( dlg, 1203, fts == 'MSDOS text');
	DlgAddCtrl( dlg, DLG_RadioButton, "&Unix", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1204, 0, "");
	DlgSetInt ( dlg, 1204, fts == 'UNIX text');
	DlgAddCtrl( dlg, DLG_RadioButton, "&Binary", Dlg_PosOffset, Dlg_PosOffset + 1, 0, 0, 1205, 0, "");
	DlgSetInt ( dlg, 1205, fts == 'Binary');

	DlgAddCtrl( dlg, DLG_CheckBox, "L&ocked / Read Only", 10, 8, 0, 0, 1202, 0, "");
	DlgSetInt ( dlg, 1202, read_only);

	DlgAddCtrl( dlg, DLG_PushButton, "OK", 1, Dlg_PosOffset + 2, Dlg_StanBtnWidth, 0, 101, DLGF_DefButton, "/R=1");
	DlgAddCtrl( dlg, DLG_PushButton, "Cancel", Dlg_PosOffset + 12, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 102, 0, "/R=0");
	DlgAddCtrl( dlg, DLG_PushButton, "&Help", Dlg_PosOffset + 40, Dlg_PosOffset, Dlg_StanBtnWidth, 0, 103, 0, "/R=2");

	return_int = DlgExecute(dlg, 1101, "File Information", FILEINF_HELPLINK, '', 0);

	if ( return_int )
	{
		read_only = DlgGetInt(dlg, 1202);
		if(  (read_only != old_read_only)  ) {
			if ( !ro_warn ) {
				DlgCreate (mdlg);
        DlgAddCtrl( mdlg, DLG_Icon, str(IDI_HAND), 1, 1, 0, 0, 1101, 0, "");
				DlgAddCtrl (mdlg, DLG_Static,
					"Please exercise caution when changing the"
					+ "\r\nlocked / not locked attribute of a file.",
					8, 1, 45, 2, 1100,  0, "");
				DlgAddCtrl (mdlg, DLG_Static,
					"If you are on a network, this action may"
					+ "\r\nhave adverse effects on other users.",
					8, Dlg_PosOffset + 2, 45, 2, 1101,  0, "");
				DlgAddCtrl (mdlg, DLG_CheckBox,
					"Don't show this warning anymore",
					8, Dlg_PosOffset + 2, 0, 0, 1200, 0, "")
				DlgAddCtrl (mdlg, DLG_PushButton,
					"OK",
					2, Dlg_PosOffset + 1, DLG_StanBtnWidth, 0, 1, DLGF_DefButton, "/R=1");
				DlgAddCtrl (mdlg, DLG_PushButton,
					"Cancel",
					DLG_StanBtnWidth + 4, DLG_PosOffset, DLG_StanBtnWidth, 0, 2, 0, "/R=0");
				return_int = DlgExecute (mdlg, 1, "Warning", "", "", 0);
				ro_warn = DlgGetInt(mdlg, 1200);
				DlgKill (mdlg);
				if ( return_int == 0 ) {
					DlgKill(dlg);
					read_only = old_read_only;
					goto FI_Dialog;
				}
			}
		}
		cur_file_attr = (cur_file_attr & $FFFE) | (read_only != 0);
    tstr = DlgGetStr (dlg, 1101);
    if( ( tstr != file_name) && (tstr != "")  ) {

      // Set the length of the filename strings
      tstr = fexpand (tstr);
      int jx = length (file_name);
      if ( length (tstr) > jx)
      {
        jx = length (tstr);
      }
      if ( jx > 60 )
      {
        jx = 60;
      }
      jx += 5;
      // Put up reminder dialog -- JKP 3/11/97 10:42AM
      DlgCreate (mdlg);
      DlgAddCtrl( mdlg, DLG_Icon, str(IDI_HAND), 1, 1, 0, 0, 1101, 0, "");
      DlgAddCtrl (mdlg, DLG_Static, "Rename:",
        8, 1, 10, 0,
        -1,  0, "");
      DlgAddCtrl (mdlg, DLG_Text, file_name,
        Dlg_PosOffset + 10 + 1, Dlg_PosOffset, jx, 0,
        1102, DLGF_es_ReadOnly, "");
      DlgAddCtrl (mdlg, DLG_Static, "To:",
        8, Dlg_PosOffset + 1, 10, 0,
        -1, 0, "")
      DlgAddCtrl (mdlg, DLG_Text, tstr,
        Dlg_PosOffset + 10 + 1, Dlg_PosOffset, jx, 0,
        1103, DLGF_es_ReadOnly, "");
      DlgAddCtrl (mdlg, DLG_PushButton, "OK",
        8, Dlg_PosOffset + 1, DLG_StanBtnWidth, 0,
        1104, DLGF_DefButton, "/R=1");
      DlgAddCtrl (mdlg, DLG_PushButton, "Cancel",
        Dlg_PosOffset + DLG_StanBtnWidth + 1, DLG_PosOffset, DLG_StanBtnWidth, 0,
        1105, 0, "/R=0");

      return_int = DlgExecute (mdlg, 1104, "Rename file?", "", "", 0);
      DlgKill (mdlg);

      if ( return_int == 1)
      {
        old_ext   = caps (get_extension( file_name ));
        file_name = tstr;
        if(  old_ext != caps(get_extension( file_name ))  ) {
          RM('USERIN^VERIFY /BL=Filename Extension Has Changed/T=Auto-setup for this extension?');
          if(  return_int  ) {
            RM('EXTSETUP');
          }
        }
      }
		}
		if ( DlgGetInt(dlg, 1203) && (fts != 'MSDOS text'))
		{
			if ( read_only )
			{
				error_level = 1012;
        rm ('MEERROR');
				DlgKill(dlg);
				goto FI_DIALOG;
			}
			call warning;
			if ( return_int || bin_warn )
			{
				return_str = file_name;
				if ( fts != 'Binary' )
				{  // if switching from Unix to Dos text
					mark_pos;
					eof;
					goto_mark;
					Fixed_Line_Length = 0;
					Line_Terminator = '|13|10';
					file_changed = TRUE;
					save_file;
				} else {  // if switching from Binary to Dos text
					call binary_options;
					if ( return_int )
					{
						save_file;
						if (add_ln_term)
							line_terminator = '|13|10';
						fixed_line_length = ln_term_col;
						load_file(file_name);
						rm('extsetup /FTO=1');
					}
				}
			}
			Redraw;
		}
		else if ( DlgGetInt(dlg, 1204) && (fts != 'UNIX text'))
		{
			if ( read_only )
			{
				error_level = 1012;
        rm('MEERROR');
				DlgKill(dlg);
				goto FI_DIALOG;
			}
      call Warning;
			if ( return_int || bin_warn )
			{
				return_str = file_name;
				if ( fts != 'Binary' )
				{ // if switching from Dos to Unix text
					mark_pos;
					eof;
					goto_mark;
					Fixed_Line_Length = 0;
					Line_Terminator = '|10|0';
					file_changed = TRUE;
					save_file;
					//rm('ldfiles /NC=1/FTO=2');
				} else {  // if switching from Binary to Unix text
					call binary_options;
					if ( return_int )
					{
						save_file;
						if (add_ln_term)
							line_terminator = '|10|0';
						fixed_line_length = ln_term_col;
						load_file(file_name);
						rm('extsetup /FTO=2');
					}
				}
			}
			Redraw;
		}
		else if ( DlgGetInt(dlg, 1205) && (fts != 'Binary') )
		{  // if switching from DOS/UNIX to Binary
			if ( read_only )
			{
				error_level = 1012;
        rm('MEERROR');
				DlgKill(dlg);
				goto FI_DIALOG;
			}
      call Warning;
			if ( return_int || bin_warn )
			{
				call binary_options;
				if ( return_int )
				{
					save_file;
					fixed_line_length = bin_rec_len;
					if (rem_ln_term)
						Line_Terminator = '|0|0';
					Load_File(File_Name);
					if (hex_mode)
						rm("hex^HexWindow");
					Redraw;
				}
			}
		}
	}
	DlgKill(dlg);
  goto finish;

Warning:
	if ( !bin_warn )
	{
		int mdlg;
		DlgCreate (mdlg);
    DlgAddCtrl( mdlg, DLG_Icon, str(IDI_EXCLAMATION), 1, 1, 0, 0, 1101, 0, "");
		DlgAddCtrl (mdlg, DLG_Static,
			"Changing the file types results in the current"
			+ "\r\nfile being saved to disk then re-loaded.",
			8, 1, 45, 2, 1100,  0, "");
		DlgAddCtrl (mdlg, DLG_Static,
			"Changed Line color, Bookmarks, and Undo"
			+ "\r\nstatus WILL BE LOST by selecting 'Ok'.",
			8, Dlg_PosOffset + 2, 45, 2, 1101,  0, "");
		DlgAddCtrl (mdlg, DLG_CheckBox,
			"Don't show this warning anymore",
			8, Dlg_PosOffset + 2, 0, 0, 1200, 0, "")
		DlgAddCtrl (mdlg, DLG_PushButton,
			"OK",
			2, Dlg_PosOffset + 1, DLG_StanBtnWidth, 0, 1, DLGF_DefButton, "/R=1");
		DlgAddCtrl (mdlg, DLG_PushButton,
			"Cancel",
			DLG_StanBtnWidth + 4, DLG_PosOffset, DLG_StanBtnWidth, 0, 2, 0, "/R=0");
		return_int = DlgExecute (mdlg, 1, "Warning", "", "", 0);
		if ( DlgGetInt(mdlg, 1200) )
			bin_warn = 1;
		DlgKill (mdlg);
	}
	ret;

Binary_Options:
	str HookOption;
	DlgCreate(bin_dlg);
	if ( fts != 'Binary' ) {
		DlgAddCtrl( bin_dlg, DLG_GroupBox, "", 1, 1, 32, 3, 2100, 0, "");
		DlgAddCtrl( bin_dlg, DLG_CheckBox, "&Remove Line Terminators", Dlg_PosOffset + 1, Dlg_PosOffset + Dlg_Units + 8, 30, 0, _FI_LnTerm_CB, 0, "");
		DlgSetInt ( bin_dlg, _FI_LnTerm_CB, rem_ln_term);
		DlgAddCtrl( bin_dlg, DLG_CheckBox, "View in He&x Mode", Dlg_PosOffset, Dlg_PosOffset + 1, 20, 0, _FI_HexMode_CB, 0, "");
		DlgSetInt ( bin_dlg, _FI_HexMode_CB, hex_mode);
		DlgAddCtrl( bin_dlg, DLG_Static, "&Binary Record Length", 1, Dlg_PosOffset + 2, 0, 0, 1100, 0, "");
		DlgAddCtrl( bin_dlg, Dlg_Integer, "", Dlg_PosOffset + 22, Dlg_PosOffset, 8, 0, _FI_RecLen_I, 0, "/MIN=0/MAX=" + str(max_line_length));
		DlgSetInt ( bin_dlg, _FI_RecLen_I, bin_rec_len);
		HookOption = '';
	} else {
		DlgAddCtrl( bin_dlg, DLG_CheckBox, "&Add Line Terminators", 1, 1, 30, 0, _FI_LnTerm_CB, 0, "");
		DlgSetInt ( bin_dlg, _FI_LnTerm_CB, add_ln_term);
		DlgAddCtrl( bin_dlg, DLG_Static, "Line Terminators at Column", 1, Dlg_PosOffset + 1, 0, 0, 1100, 0, "");
		DlgAddCtrl( bin_dlg, Dlg_Integer, "", Dlg_PosOffset + 28, Dlg_PosOffset, 5, 0, _FI_RecLen_I, 0, "/MIN=0/MAX=" + str(max_line_length));
		DlgSetInt ( bin_dlg, _FI_RecLen_I, ln_term_col);
		HookOption = '/HOOK=BinaryOptProc';
	}
	DlgAddCtrl( bin_dlg, DLG_PushButton, "OK", 1, DLG_PosOffset + 2, DLG_StanBtnWidth, 0, 1000, DLGF_DefButton, "/R=1");
	DlgAddCtrl( bin_dlg, DLG_PushButton, "Cancel", DLG_PosOffset + DLG_StanBtnWidth + 2, DLG_PosOffset, DLG_StanBtnWidth, 0, 1001, 0, "/R=0");
	DlgAddCtrl( bin_dlg, DLG_PushButton, "&Help", 30, DLG_PosOffset, DLG_StanBtnWidth, 0, 1002, 0, "/R=2");
	return_int = DlgExecute(bin_dlg, 1000, "Binary Options", FILEINF_HELPLINK, HookOption, 0);
	if ( return_int ) {
		//Fixed_Line_Length = DlgGetInt(bin_dlg, _FI_RecLen_I);
		if ( fts != 'Binary' )
		{
			bin_rec_len = DlgGetInt(bin_dlg, _FI_RecLen_I);
			rem_ln_term = DlgGetInt (bin_dlg, _FI_LnTerm_CB);
			hex_mode = DlgGetInt(bin_dlg, _FI_HexMode_CB);
		} else {
			ln_term_col = DlgGetInt(bin_dlg, _FI_RecLen_I);
			add_ln_term = DlgGetInt(bin_dlg, _FI_LnTerm_CB);
		}
	}
	DlgKill(bin_dlg);
	ret;

Finish:
	FISettings = "/WARN1=" + str(ro_warn) + "/WARN2=" + str(bin_warn) +
							 "/REMLT=" + str(rem_ln_term) + "/ADDLT=" + str(add_ln_term) +
							 "/HEX=" + str(hex_mode) + "/BRL1=" + str(bin_rec_len) +
							 "/BRL2=" + str(ln_term_col);

	Return_Int = 100;
}


int BinaryOptProc ( int &retval, int dlg, int message, int wparam, int lparam, str parms ) No_Break
{
	int result = 0;
	if ( Dlg_Wcmd_Init == Message ) {
	} else if ( WM_COMMAND == Message ) {
    if ( (wparam & 0xffff) == _FI_LnTerm_CB ) {
			if ( isDlgButtonChecked (dlg, _FI_LnTerm_CB) ){
				EnableWindow (GetDlgItem (dlg, 1100), TRUE);
				EnableWindow (GetDlgItem (dlg, _FI_RecLen_I), TRUE);
			} else {
				EnableWindow (GetDlgItem (dlg, 1100), FALSE);
				EnableWindow (GetDlgItem (dlg, _FI_RecLen_I), FALSE);
			}
			result = 1;
		}
	}
	return(result);
}

macro RUNMAC TRANS2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name: RUNMAC

Description:  Prompt for and run a macro.

							/BC=			Amount of boxes currently on screen

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	int  kill_count ;

	Kill_count = Parse_Int('/BC=',mparm_str);

	set_global_str('!MAC_ISTR_1', global_str('MAC_RUN'));

	set_global_str('!MAC_IPARM_1', '/HISTORY=MACRO_HISTORY/L=1/C=7/W=40/T=Command line:/ML=254');
	set_global_str('!MAC_ISTR_2', 'BT_GN_102' );
	set_global_str('!MAC_IPARM_2', '/L=1/C=1/HT=2/TP=30/MD=1');
	rm('USERIN^Data_In /A=2/T=Run Macro/#=2/PRE=!MAC_/H=' + RM_HELPLINK);

	Set_Global_Str('MAC_RUN',global_str('!MAC_ISTR_1'));
	Set_Global_Str('!MAC_ISTR_1', '');
	if(  (Return_Int)  ) {
		RM(Global_Str('MAC_RUN'));
	}
	return_int = 100;
}

void Repeat( ) trans2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name:  Repeat

Description:  Performs a simple, single key command repeat function.

              (C) Copyright 1991-95 by American Cybernetics, Inc.
*******************************************************************************/

  int K1, K2;                           // Key codes to be repeated
  int Count = 0;                        // Number of repeats
  int Rpt_Cnt = 0;                      // Repeat count

  str Count_Str = Global_Str( "@Repeat_Cnt" );  // Stores the inputed string
	str TStr;

	Redraw;
  if ( Count_Str == "" ) {
    Count_Str = "1";                    // Start with a count of one
  }
	// Now read keys.  Build count_str until a non numeric key is pressed.
	// Use that key to repeat
Lp1:
	Make_Message( "Repeat command " + Count_Str + " times;  Type command, count or <ESC>.");
	Read_Key;

	if ( ( ( Key2 & 0x7F ) == 0x01 ) &&
			( ( ( Key1 >= 0x30 )			 && ( Key1 <= 0x39 ) ) ||
			  ( ( Key1 >= VK_NUMPAD0 ) && ( Key1 <= VK_NUMPAD9 ) ) ) ) {
		if ( Key1 >= VK_NUMPAD0 ) {
			K1 = ( Key1 - VK_NUMPAD0 ) + 0x30;
		}
		else {
			K1 = Key1;
		}

    if ( Count == 0 ) {
      Count_Str = Char( Key1 );
    }
    else {
      Count_Str += Char( Key1 );
		}
		++Count;
		goto Lp1;
  }
  else {
		Make_Message( "" );
    Set_Global_Str( "@Repeat_Cnt", Count_Str );

		if ( ( Key1 == VK_ESCAPE ) && ( Key2 == 0x01 ) ) {
			goto Exit;
		}


    if ( ( WCmd_Key( 0, Key1 | ( Key2 << 8 ) ) == 0 ) &&
				( Inq_Key( Key1, Key2, 0, TStr ) == 0 ) ) {

			int Kx = 0;

			struct TKeyboardState KState;

      GetKeyboardState( &KState );
			ToAscii( Key1, MapVirtualKey( Key1, 0 ), &KState.K, &Kx, 0 );
			Key1 = Kx & 0xFF;
			Key2 &= 0;
		}

    if ( !Val( Count, Count_Str ) ) {
      K1 = Key1;
			K2 = Key2;
			SetRepeat (count, (k2 << 8) | k1, !Global_Int( "@Repeat_No_Refresh" ));
		}
	}
Exit:
  Set_Global_Int( "~In_Repeat", 0 );
}  // Repeat

int CreatePath( str Path[ 260 ] = Parse_Str( "/P=", MParm_Str ) )
/******************************************************************************
															 Multi-Edit Macro
															 29-Oct-97  15:45

	Function: Creates a directory tree if it does not exist.
	Entry   : str Path		- The directory to create.										( /P= )
	Exit    : int					- True if directory existed or was created otherwise
 													false.
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = false;

	Path = RemoveTrailingSlash( Path );
	if ( Result = ( File_Exists( AddTrailingSlash( Path ) + "*.*" ) != 0 ) ) {
		return ( Result );
	}
	if ( Svl( Path ) <= 3 ) {
		return ( false );
	}
	Result = CreatePath( Get_Path( Path ) );
	if ( Result ) {
		Result = !MkDir( Path );
	}
	return ( Return_Int = Result );

}  // CreatePath

int ValidatePath(
	str Path[ 260 ] = Parse_Str( "/P=", MParm_Str ),
	str PathName		= Parse_Str( "/PN=", MParm_Str ),
	int Flags				= Parse_Int( "/F=", MParm_Str )
	)
/******************************************************************************
															 Multi-Edit Macro
															 29-Oct-97  14:13

	Function: Check if a directory exists and optionally prompt and create the
						directory tree if needed.

	Entry   : str Path      - The directory name												( /P= )
						str PathName	- The name of the directory									( /PN= )
						int Flags			- Directory creation flags.									( /F= )
							_vp_Create    - Create the directory if it does not exist
							_vp_NoPrompt	- Do not prompt before creating the directory

	Exit    : int						- true if directory exists or was created else false.
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = false;
	int Len;

	Path = TranslateCmdLine( Path, "" );
	Path = RemoveTrailingSlash( FExpand( Path ) );
	if ( Svl( Path ) ) {
		if ( !( Result = ( File_Exists( AddTrailingSlash( Path ) + "*.*" ) != 0 ) ) ) {
			if ( Flags & _vp_Create ) {
				if ( Flags & _vp_NoPrompt ) {
					Result = true;
				}
				else {
					if ( Len = Svl( PathName ) ) {
						if ( Copy( PathName, Len, 1 ) != " " ) {
							PathName += " ";
						}
					}
					// Prompt user to see if path is to be created
					Result = VerifyDlg( "The " + PathName + "directory \"" + Path +
								 	 "\" does not exist.\\nCreate it?","", "", 0, 0
									 ) == id_std_Yes;
					if ( !Result ) {
						MsgDlg( "The " + PathName + "directory \"" + Path +
								"\" still does not exist." +
								"\\nPlease create it or change it to a valid directory.",
								"Validate Path Error", "", 1 );
					}
				}
				if ( Result ) {
					Result = CreatePath( Path );
				}
			}
		}
	}
	return ( Return_Int = Result );

}  // ValidatePath
