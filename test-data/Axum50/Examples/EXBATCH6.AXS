/*
	The previous examples loaded existing 
	graphs for the plotting of the data. The 
	following example demonstrates creating 
	a new graph and adding the plot lines 
	desired. 

	This script file handles the following 
	scenario: The data files to be imported 
	contain pairs of columns, and each pair 
	should be used as the x and y data for a 
	line plot. All of the plots should be 
	placed on the same graph. The various 
	files to be graphed with this file have 
	varying numbers of columns, so the 
	program must be able to place a variable 
	number of plots on the graph.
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
STRING full_file_name;
LONG i;
for (i=1; i<=30; i++)
        full_file_name += " ";

// Get the filename to import from the GetUserString dialog box.
// full_file_name will contain the full path to the file to import,
// including the path and extension. If no file pathname is
// entered in the dialog box, give an error message using the
// external function ShowAlert and then quit.

// Limit the string input to 30 characters (third parameter), and
// center the dialog (the -1 in the first two parameters to
// GetUserString).
buttonPressed = CallInterfaceFunction("GetUserString",
        -1, -1, 30, "Input a String",
        "Enter a file pathname to import:", full_file_name);

// Import the file into a data sheet called DATA only if the CANCEL
// button was not pressed. If CANCEL was pressed exit script.
if (buttonPressed == CANCEL_BTN)
        goto EndOfScript;


if ( full_file_name == "" )
{
   buttonPressed = CallInterfaceFunction("ShowAlert",
        -1, -1, "Invalid input specified",
        "ERROR:  full_file_name variable not set for import!\n" +
        "        Ending script now.");
   goto EndOfScript;
}

//  Extract the base filename (remove path and extension).  If no
//  basename, quit with error message.
STRING base_file_name = basename(full_file_name);


if ( base_file_name == "" )
{
   buttonPressed = CallInterfaceFunction("ShowAlert",
        -1, -1, "Invalid input specified",
        "ERROR:  Invalid file pathname specified for file import!\n" +
        "        The file: " + full_file_name + "\n" +
        "        was entered.\n\n" +
        "        Ending script now.");
   goto EndOfScript;
}


//  Import the file into a data sheet using the same base name.
Import FileName = *full_file_name, 
	FileType = ASCII
	DataSheet = *base_file_name;


//  Find out how many columns are in the data sheet.
//  Note that this method will only work if all the columns in the
//  data sheet are numeric (FLOATCOL).
TransposeRow from DataSheet = *base_file_name, {1}
             to   DataSheet = __TEMP, {1};
LONG Number_of_Columns = length(__TEMP\1);
Remove DataSheet
	Name = {__TEMP};


//  Create the graph, using the same base file name as the data
//  file.  
Create GraphSheet Name = *base_file_name;

SetTitleSpecs Graph = *base_file_name, 
              Title = *base_file_name, 
              TitleX = @Auto, TitleY = @Auto, 
              FontNumber = 2;

SetFontSelections Graph = *base_file_name, 
                  FontChoice = "Axum", 
                  Font1 = "Simplex", 
                  Font2 = "Swiss";


//  Declare a few variables for use in the loop.
LONG i, x_Column_Number, y_Column_Number;


//  Begin loop to create enough line plots on the graph to
//  display each pair of columns.  (If there are an odd number
//  of columns, the last one is ignored.)
for(i=1;i<=(Number_of_Columns/2);i++)
{
     //  Determine which pair of columns to use for this plot.
     x_Column_Number = i * 2 - 1;
     y_Column_Number = i * 2;

     //  Add the plot.
     SetPlotItemSpecs Graph = *base_file_name, 
                      PlotNumber = *i, 
                      PlotType = "Line", 
                      DataSheet = *base_file_name, 
                      xColumn = {*x_Column_Number}, 
                      yColumn = {*y_Column_Number};

     //  Set some of the plot attributes.  The sub-commands for
     //  Line Color and Line Type have been left off, so Axum will
     //  use the Auto-Rotation to select different types for each
     //  plot (depending on the selections in the Graph Setup menu).
     SetLinePlotAtt Graph = *base_file_name, 
                    PlotNumber = *i, 
                    SymbolFreq = 0, 
                    LineWidth = 1, 
                    Crop = Yes;

}


//  Print the graph;
Print GraphSheet Name = *base_file_name;

//  Give line label for the target of the "goto" statements above. 
EndOfScript:
