/*
	The example script file EXBATCH1.AXS
	for importing the data and printing the
	graph can be expanded. For example, here
	is the same script file as in EXBATCH1,
	expanded to perform some error checking,
	and to use the base file name (that is,
	without path or extension) as the main
	title for the graph.
*/

// Load script file containing the function "basename", for use
// later. See section on Defining and Using Functions for details.
// Make sure the file "_basenam.axs" is located in your default
// path for script files.
#include "_basenam.axs";


// Number of the OK and CANCEL button in the dialog
LONG OK_BTN = 1;
LONG CANCEL_BTN = 2;

// Button pressed in input dialog
LONG buttonPressed;


// Initialize string to contain file pathname to import. Make it
// 30 characters long.  This is necessary before passing the
// string to the external function GetUserString.
STRING File_Name;
LONG i;
for (i=1; i<=30; i++)
        File_Name += " ";

// Get the filename to import from the GetUserString dialog box.
// File_Name will contain the full path to the file to import,
// including the path and extension. If no file pathname is
// entered in the dialog box, give an error message using the
// external function ShowAlert and then quit.

// Limit the string input to 30 characters (third parameter), and
// center the dialog (the -1 in the first two parameters to
// GetUserString).
buttonPressed = CallInterfaceFunction("GetUserString",
        -1, -1, 30, "Input a String",
        "Enter a file pathname to import:", File_Name);

// Import the file into a data sheet called DATA only if the CANCEL
// button was not pressed. If CANCEL was pressed exit script.
if (buttonPressed == CANCEL_BTN)
        goto EndOfScript;


// If no string was input, then show an error dialog with ShowAlert
// and exit the script.
if ( File_name == "" )
{
   buttonPressed = CallInterfaceFunction("ShowAlert",
        -1, -1, "Invalid input specified",
        "ERROR:  File_Name variable not set for import!\n" +
        "        Ending script now.");
   goto EndOfScript;
}

//  Extract the base filename (remove path and extension).  If no
//  basename, give an error message and then quit.
STRING base_file_name = basename(File_name);
if ( base_file_name == "" )
{
   buttonPressed = CallInterfaceFunction("ShowAlert",
        -1, -1, "Invalid input specified",
        "ERROR:  Invalid file pathname specified for file import!\n" +
        "        The file: " + File_name + " was entered.\n\n" +
        "        Ending script now.");
   goto EndOfScript;
}

//  Import the file into a data sheet called DATA.
Import FileName = *File_name
	FileType = ASCII
	DataSheet = DATA;

//  Load the existing graph file (which uses the data sheet DATA).
Open GraphSheet	FileName = MYGRAPH.AXG;

//  Change the title, without changing title location, font, etc.
Modify MainTitle
	Name = \\MYGRAPH\\1\1
	Title = *base_file_name;

//  Print the graph;
Print GraphSheet Name = MYGRAPH;

//  Give line label for the target of the "goto" statements above. 
EndOfScript:
