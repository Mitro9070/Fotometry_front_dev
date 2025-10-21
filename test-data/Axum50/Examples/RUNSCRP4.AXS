// Slave script file - to be called by RUNSCRP3.AXS using a call to
// LoadFileIntoString and ExecuteString

// Load script file containing the function "basename", for use
// later. See section on Defining and Using Functions for details.
// Make sure the file "_basenam.axs" is located in you default
// path for script files.
#include "_basenam.axs";


// Get the base name of the pathname nextDSToGraph specified for use as the name
// of the graph created.
STRING datasheet_name = basename(nextDSToGraph);

//  If no basename, give an error message and then quit.
if ( datasheet_name == "" )
{
   buttonPressed = CallInterfaceFunction("ShowAlert",
        -1, -1, "Invalid input specified",
        "ERROR:  Invalid file pathname specified for datasheet to graph!\n" +
        "        The file: " + nextDSToGraph + " was entered.\n\n" +
        "        Ending script now.");
   goto EndOfScript;
}

// Print out some status information about the next DataSheet name to graph
print "Graphing datasheet ", nextDSToGraph.;

// Open the datasheet referred to by the value of the nextDSToGraph string. You need
// to "de-reference" the variable name for nextDSToGraph when using it in an Axum
// command such as "Open" or "Create".
Open DataSheet FileName = *nextDSToGraph;

// Create a 2D Bar plot on each of the datasheet names passed into this script. In this
// example, the script is set up to create a bar plot using the first datasheet column
// for X data and the second column for Y data.
Create BarPlot
	Name = *datasheet_name
	DataSheet = *datasheet_name
	xColumn = {1}
	yColumn = {2}
	Hide = No
	BarGrouping = "Standard"
	BarWidth = 0.9
	BarOffset = 1
	BarBase = "Ymin"
	DrawErrorBars = No
	AutoErrors = "Standard deviation"
	ConfidenceLevel = 0.95
	AutoMeans = "Arithmetic"
	CapWidth = 0.15
	ResultInSheet = No
	ResultSheet = ""
	Crop = Yes
	RelativeAxisX = 1
	RelativeAxisY = 1
	RelativePlane = 1;
