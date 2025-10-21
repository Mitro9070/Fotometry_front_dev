STRINGCOL dosdir(STRING dos_path)
{
     DATASHEET __LTEMP;

     LONG _StartRow = 4;
     LONG _LastRow = 1;

     //  Compose file name for temporary file. Store in the Project
     //  directory.
     STRING Temp_File = getaxumpath("PROJECT") + "_dosdir_.tmp";

     //  Compose DOS command for getting directory placed in a file.
     STRING dos_command = "dir " + dos_path + " > " + Temp_File;

     //  Execute DOS command.
     dos *dos_command;

	// Pause
	pause(5.0);

     //  Import the file containing the directory listing.
     Import FileName = *Temp_File, FileType = ASCII,
          DataSheet = _dosdir_, StartCol = 1, EndCol = 3, 
          NameRow = 0, StartRow = *_StartRow, EndRow = END, 
          Delimiters = { ,\t}, ColNames = {*,*,*}, Format = {%s %s %f };

	// Delete the last row
	LONG lastRow = length(_dosdir_\1);
	DeleteRow DataSheet = _dosdir_, {*lastRow};

     //  Delete the file containing the directory listing.
     DeleteFile *Temp_File;

     //  Declare and initialize a column in the hidden datasheet for
     //  this scope.
     STRINGCOL __LTEMP\_dirlist[1];

     //  Get all filenames that have an extension, and aren't dir names.
     LONG Rownum;
     LONG filenum = 1;
     for (Rownum = 1; Rownum <= length(_dosdir_\1); Rownum++)
     {    // Check for directory name, dirname with extension, stray text.
          if ( (_dosdir_\3[Rownum] != MISSING)  &&
               (strlen(_dosdir_\2[Rownum]) < 4) )
          {
               __LTEMP\_dirlist[filenum] = 
                         _dosdir_\1[Rownum] + "." + _dosdir_\2[Rownum];
               filenum++;
          }
          //  Now check for filenames without extensions.
          else if ( (stof(_dosdir_\2[Rownum]) != MISSING) &&
                    (_dosdir_\3[Rownum] == MISSING) )
          {
               __LTEMP\_dirlist[filenum] = _dosdir_\1[Rownum];
               filenum++;
          }
     }
     RemoveDS {_dosdir_};
     return __LTEMP\_dirlist;
}
