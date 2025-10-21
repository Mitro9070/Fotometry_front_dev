/*
	This is an example of reading text from 
	an ASCII file for use as a title on the 
	graph.  The data file is assumed to have 
	two lines of header information (to be 
	used as the title and subtitle), followed 
	by the data to be plotted. For example, 
	the data file might begin like this:

		Fission Reactor 4-B
		3 March, 1993
		Time		Output
		0.00		6.432
		0.01		6.433
		0.02		6.445

	The following script file reads the first 
	two lines of the file, and uses them as the 
	title and subtitle of the graph.
*/

// Load script file containing the function readline(). Make
// sure the file "_readlin.axs" is located in you default path
// for script files.
#include "_readlin.axs";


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
        "Enter a file pathname to use for your graph title " +
        "and sub-title:", File_Name);

// Read appropriate lines from the header, for later use as
// title and sub-title.
STRING Main_Title = readline(File_Name, 1);
STRING Sub_Title  = readline(File_Name, 2);


// Import the file into a data sheet called DATA.
Import FileName = *File_Name
	FileType = ASCII
	DataSheet = DATA
	NameRow = 3;

// Load template graph MYGRAPH. Assumes MYGRAPH will get its data
// from the data sheet DATA.
Open GraphSheet	FileName = MYGRAPH.AXG;

//  Change the title, without changing title location, font, etc.
Modify MainTitle
	Name = \\MYGRAPH\1\1
	Title = *Main_Title;

Modify Subtitle
	Name = \\MYGRAPH\1\1
	Title = *Sub_Title;

//  Print the graph.
Print GraphSheet Name = MYGRAPH;
