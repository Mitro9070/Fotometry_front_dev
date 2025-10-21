// Script one - Example of running a script file from another Axum script file
//	using LoadFileIntoString and ExecuteString functions built-in to Axum.

//	This example script imitates a DOS batch file by automating the execution
//	of other scripts in Axum, passing variables from this master script to
//	the other scripts run.
//
//	In this example, a dialog is displayed using the external function
//	GetUserStringCol to get a list of up to 3 datasheet names to load and
//	create 2D standard BAR plots from.  In this script, the datasheet names
//	are recorded and for each one entered, another script file (slave) is
//	called with the name of the next datasheet to graph. The master script
//	is much	like a batch file looping though file names. The slave script
//	loads and makes a bar graph of the datasheet passed to it through the
//	global string nextDSToGraph.

// Constant for the OK and CANCEL buttons in the GetUserStringCol dialog
LONG OK_BTN = 1;
LONG CANCEL_BTN = 2;

// Total length (number of elements) of the string column you are
// going to pass to the external function GetUserStringCol
LONG NumOfDataSheets = 3;

// Maximum length (in characters) of an element in a string column
LONG MaxLenOfStringInCol = 32;

// Initialize the column you are going to pass to the external function
STRINGCOL DataSheetsToGraph;
LONG i, j;
for (i=1; i<=NumOfDataSheets; i++)
{
	DataSheetsToGraph[i] = " ";
	for (j=1; j<MaxLenOfStringInCol; j++)
		DataSheetsToGraph[i] += " ";
}

// Call the external DLL function to put up a dialog to modify the column
LONG buttonPressed = CallInterfaceFunction("GetUserStringCol", -1, -1,
	NumOfDataSheets, "Input a String Column",
	"Enter up to " + ftos(NumOfDataSheets) + " datasheets to graph below " +
	"(Make sure you give full path names if datasheets are not in your " +
	"default data directory):",
	DataSheetsToGraph);

// Quit the script if the CANCEL button was pressed
if (buttonPressed == CANCEL_BTN)
	goto EndOfScript;

// For each datasheet specified, execute the slave script file which loads
// and graphs it. Use a global string to pass the name of the next datasheet
// to graph to the slave script file RUNSCRP4.AXS
STRING nextDSToGraph;
for (i=1; i<=NumOfDataSheets; i++)
{
	// Global string column DataSheetsToGraph contains the name of the i-th
	// datasheet to graph. It is used in the slave script file called by
	// ExecuteScriptFile.  This is how you pass variables from one script
	// to another running script.
	nextDSToGraph = DataSheetsToGraph[i];

	// Load the slave script into the string scriptToRun
	STRING scriptToRun = LoadFileIntoString("RUNSCRP4.AXS");

	// Run this slave script
	ExecuteString(scriptToRun);
}

// End of script
EndOfScript:
