/*
	This is another enhancement of EXBATCH1,
	adding the looping constructs of EXBATCH4.
	This script file allows you to use
	wildcards (e.g. *.DAT) in the input 
	file name to specify a list of data files to 
	import and graph.
*/

// Load script files containing functions used later.
#include "_dosdir.axs"
#include "_basenam.axs"

// Number of the OK and CANCEL button in the dialog
LONG OK_BTN = 1;
LONG CANCEL_BTN = 2;

// Button pressed in input dialog
LONG buttonPressed;


// Initialize string to contain file path wildcard to import.
// Make it 30 characters long.  This is necessary before
// passing the string to the external function GetUserString.
STRING File_Spec;
LONG i;
for (i=1; i<=30; i++)
        File_Spec += " ";

// Get the filespec to import from the GetUserString dialog box.
// File_Name will contain the full path wildcard to the files to
// consider, including the path and extension. If no file pathspec
// is entered in the dialog box, give an error message using the
// external function ShowAlert and then quit.

// Limit the string input to 30 characters (third parameter), and
// center the dialog (the -1 in the first two parameters to
// GetUserString).
buttonPressed = CallInterfaceFunction("GetUserString",
        -1, -1, 30, "Input a String",
        "Enter a file path specification (DOS wildcard) to import:",
        File_Spec);

// If CANCEL was pressed exit script.
if (buttonPressed == CANCEL_BTN)
        goto EndOfScript;


// Require wildcards in the file specification to make it possible
// to extract the path later. Use strindex() to check if File_Spec
// contains neither "*" nor "?". If the character is not found,
// strindex() returns a zero, and the ! (not) turns it to a one.
if( !strindex("*", File_Spec) and !strindex("?", File_Spec) )
{
   buttonPressed = CallInterfaceFunction("ShowAlert",
        -1, -1, "Invalid input specified",
        "ERROR:  This history file only works on multiple files.\n" +
        "        Please use wildcards (e.g. \"C:\\DATA\\EX*.*\")." +
        "        Ending script now.");
   goto EndOfScript;
}

Create DataSheet
        Name = _TEMP_;

CurrentDS _TEMP_;

//  Get list of all file names that match the filespec given.
STRINGCOL Names = dosdir(File_Spec);

//  Check to make sure we have at least one file.
LONG Number_of_Files = length(_TEMP_\Names);
if (Number_of_Files < 1)
{
   buttonPressed = CallInterfaceFunction("ShowAlert",
        -1, -1, "No files to import",
        "ERROR:  There were no files matching the wildcard\n" +
        "       " + File_Spec + " you entered.\n\n" +
        "        Ending script now.");
   goto EndOfScript;
}

//  Now extract the path from the File_Spec. Requiring wildcards
//  allows us to use the basename function to find where in the
//  string the path ends.
LONG pathlength = strindex(basename(File_Spec), File_Spec) - 1;
STRING File_Path = substr(File_Spec, 1, pathlength);

LONG i;
STRING File_Name;
for( i=1; i<=Number_of_Files; i++)
{
  //  Create the full path to the current file.
  File_Name = File_Path + _Temp_\Names[i];

  // Import the file into a data sheet called DATA.
  Import FileName = *File_Name
	FileType = ASCII
	DataSheet = DATA;

  // Load template graph MYGRAPH. Assumes MYGRAPH will get its data
  // from the data sheet DATA.
  Open GraphSheet FileName = MYGRAPH.AXG;

  // Print the graph.
  Print GraphSheet Name = MYGRAPH;
}

//  Give line label for the target of the "goto" statements above. 
EndOfScript:
