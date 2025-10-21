/* basename(), accepts full DOS path to a file, and returns only the
 *             base file name (removes path and extension).
 *             Overloaded to work with both STRINGs and STRINGCOLs.
 *             The STRINGCOL version calls the STRING version.
 */



STRING basename( STRING fullpath )
{
     LONG z;
     STRING tempstring = fullpath;

     //  Remove extenstion, if any.
     z = strindex( ".", tempstring);
     if (z != 0)
          tempstring = substr(tempstring, 0, z - 1);
     
     //  Remove path.
     do      // infinite loop.
     {
          // See if tempstring contains a backslash. Note use
          // of double backslash in string literal.
          z = strindex( "\\", tempstring );

          if (z == 0)  // If no more backslashes,
               break;  // exit loop.

          // Remove the portion before the backslash.
          tempstring = substr(tempstring, z + 1, length(tempstring));
     }
     while(1);

     return tempstring;
}



STRINGCOL basename( STRINGCOL fullpath )
{
     LONG i, col_len = length(fullpath);
     STRINGCOL tempstring[col_len];

     //  For each cell in the column, call the STRING version
     //  of basename()
     for (i=1; i<=col_len; i++)
     {
        tempstring[i] = basename(fullpath[i]);
     }

     return tempstring;

}
