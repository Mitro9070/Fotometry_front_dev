/*
	This is an example of using the external 
	function GetUserString to get the name 
	of a data file for Axum to import. To 
	execute this script, you would run Axum, 
	load the script EXBATCH1.AXS from 
	your examples directory, and run the 
	script.  The variable File_Name is set 
	to the full path and name of the data file, 
	including extension.  The importing and 
	graphing is done automatically. This 
	example assumes that a graph called 
	MYGRAPH has been previously created 
	and saved in your default graph 
	directory, with all the desired plot types 
	and other specifications, and that the 
	graph looks for its data in the data sheet 
	called DATA.
*/

// Number of the OK and CANCEL button in the dialog
LONG OK_BTN = 1;
LONG CANCEL_BTN = 2;

// Button pressed in input dialog
LONG buttonPressed;

// Initialize string to contain file pathname to
// import. Make it 30 characters long.  This is
// necessary before passing the string to the
// external function GetUserString.
STRING File_Name;
LONG i;
for (i=1; i<=30; i++)
        File_Name += " ";


// Get the file pathname to import from an input
// dialog using GetUserString. Limit the string
// input to 30 characters (third parameter), and
// center the dialog (the -1 in the first two
// parameters to GetUserString).
buttonPressed = CallInterfaceFunction("GetUserString",
        -1, -1, 30, "Input a String",
        "Enter a file pathname to import:", File_Name);

// Import the file into a data sheet called DATA
// only if the CANCEL button was not pressed. If
// CANCEL was pressed exit script.
if (buttonPressed == CANCEL_BTN)
        goto EndOfScript;

// Import file specified by user in the dialog
Import FileName = *File_Name
	FileType = ASCII
	DataSheet = DATA;

// Load template graph MYGRAPH. Assumes MYGRAPH
// will get its data from the data sheet DATA.
Open GraphSheet	FileName = MYGRAPH.AXG;

// Print the graph.
Print GraphSheet Name = MYGRAPH;

// Place to jump to with the goto statement above to
// end the script. This means the user pressed
// the CANCEL button in the dialog.
EndOfScript:
