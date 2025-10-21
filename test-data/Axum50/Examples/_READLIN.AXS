STRING ReadLine(STRING file_spec, LONG line_num)
{

/*   This function imports a single line from an ASCII file, 
 *   and returns the entire line in string variable.  Returns an
 *   empty string if the read fails.
 *   This function uses Axum's Import function to put the desired
 *   line into a row in a data sheet, and then concatenates the row
 *   into a single string. Due to the use of the Import command,
 *   this function will not retain any particular spacing of the
 *   text in the file, and will remove any quotation marks ("). The
 *   maximum length for any word is 31 characters.
 */

LONG i;
STRING Line_Text = "";  // Initialize empty return string.

// If line number is illegal, exit here.
if(line_num <=0)
     return ""; 

//  Create target datasheet, so later we can check how the import went 
//  without triggering error messages.  (If the import fails, it won't
//  create the target datasheet. If we then try to refer to a non-existent
//  datasheet, it causes an error message.) Must create as a global
//  datasheet, because Import will ALWAYS create a global datasheet,
//  and we want the Import to overwrite the one we create here.
CreateDS __tmp0__;

//  Import a single line from file.  Use "Preview" mode, so everything
//  is imported as character data.
Import FileName = *file_spec, FileType = ASCII, 
       DataSheet = __tmp0__, StartCol = 1, EndCol = END, NameRow = 0,
       StartRow = *line_num, EndRow = *line_num, Delimiters = { \t}
       Preview;

//  Check to see if anything got imported. If nothing, quit now.
if ( length(\\__tmp0__\1) != 1 )
{
     RemoveDS {__tmp0__};      // Remove global datasheet.
     return "";                // Return from function with empty string.
}

//  Convert the row of text into a column.
TransposeRow from DataSheet = __tmp0__, {1} to DataSheet = __tmp1__, {a};
LONG line_length = length(\\__tmp1__\a);

// Combine all but last cell into one string, with a space after each word.
for(i=1; i < line_length; ++i)
     Line_Text += \\__tmp1__\a[i] + " ";

// Add last word (with no trailing space).
Line_Text += \\__tmp1__\a[i];

//  Commands (Import, TransposeRow) always create global datasheets,
//  so must remove them manually before exiting the function.
RemoveDS {__tmp0__ __tmp1__};

//  End of function, return the string containing the line of text.
return Line_Text;
}
