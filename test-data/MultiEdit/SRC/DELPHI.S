macro_file DELPHI;
#include winexec.sh
#include borland.sh

/*******************************************************************************
														MULTI-EDIT MACRO FILE

Name: DELPHI

Description:	Language support for DELPHI.  Also includes DELPHI integration
							package.

							Mostly, this macro file does nothing but call the
							PASCAL support macros with Delphi paramaters.

DELMTCH - Construct matching
DEL_IND - Smart indent
DELSETX - Sets up the template expansion data global string.


							 (C) Copyright 1995 by American Cybernetics, Inc.
***************************************************************************** **/

macro DELMTCH TRANS2
{
	rm("PASCAL^PASMTCH /DELPHI=1" + mparm_str);
}

macro DEL_IND
{
	rm("PASCAL^PAS_IND /DELPHI=1" + mparm_str);
}

macro DELSETX
{
	if ( !Global_Int("@DA_AB_MATCH")  ) {
		#IFDEF windows
		key_to_window( ascii(")"), 'pascal^pas_close_paren /DELPHI=1' );
		#ELSE
		key_to_window( <)>, 'pascal^pas_close_paren /DELPHI=1' );
		#ENDIF
	}
}

void DelphiGetConfig(  ) trans2
{
  // this is a dummy routine
}

void Delphi_FormToText( )
/********************************************************************
                              Multi-Edit Macro
                               8/6/96 10:08AM

  Function: Converts a Delphi 2.0 .DFM file to the the text equivalent.
            This function should be used as the post load macro for the
            extension DFM.

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{
  if (Caps(get_extension(file_name)) == "DFM")
  {
    if (Caps (get_extension (truncate_extension (file_name))) == "")
    {
      if ( Global_Int ("!GDFM_" + file_name) == 0)
      {
        working;
        Make_Message("Converting \"" + truncate_path(file_name) + "\"...");
        int rc = ExecProg ("\"" + AddTrailingSlash(Delphi2Path) + "convert.exe\" " + GetShortName(file_name),
                    Get_Path (file_name), "", "",
                    _EP_FLAGS_NOBYPASS |
                    _EP_FLAGS_HIDE |
                    _EP_FLAGS_SKIPEXEC |
                    _EP_FLAGS_EXEDOS   );
        if ( rc == _Exec_Success)
        {
          str fx1 [1024]  = file_name;
          str fx2 [ 1024] = truncate_extension (fx1);

          if ( rename_file (GetShortName(fx2) + ".txt", fx2 + ".txt." + get_extension (fx1)) == 0)
          {
            load_file (fx2 + ".txt." + get_extension (fx1));
            Set_Global_Int ("!GDFM_" + file_name, 1);
            rm ("EXTSETUP");
            Set_Global_Int ("!GDFM_" + file_name, 0);
            Make_Message("\"" + truncate_path(file_name) + "\" converted to text.");
            return();
          }
        }
      }
      Make_Message("Error occurred converting \"" + truncate_path(file_name) + "\"");
    }
  }

}


void Delphi_TextToForm(  )
/********************************************************************
                              Multi-Edit Macro
                               8/6/96 10:05AM

  Function: Converts a Delphi 2.0 DFM from text to DFM binary format
            This should be used as the pre-save macro for DFM files.

                Copyright 1996 by American Cybernetics, Inc.
************************************************************( jkp)***/
{

  if (Caps(get_extension(file_name)) == "DFM")
  {
    if ( Caps (get_extension (truncate_extension (file_name))) == "TXT")
    {
      save_file;
      if (rename_file (file_name, truncate_extension (file_name)) == 0)
      {
        int rc = ExecProg ("\"" + AddTrailingSlash(Delphi2Path) + "convert.exe\" " +
                    truncate_extension (file_name),
                    Get_Path (file_name), "", "",
                    _EP_FLAGS_NOBYPASS |
                    _EP_FLAGS_HIDE |
                    _EP_FLAGS_SKIPEXEC |
                    _EP_FLAGS_EXEDOS   );


        if ( rename_file (truncate_extension (file_name), file_name) == 0)
        {

          if ( rc == _Exec_Success)
          {
            return_int = 1;
          }
          else
          {
            return_int = 0;
          }
        }
        else
        {
          return_int = 0;
        }
      }
      else
      {
        return_int = 0;
      }
    }
  }
}  // texttoform


