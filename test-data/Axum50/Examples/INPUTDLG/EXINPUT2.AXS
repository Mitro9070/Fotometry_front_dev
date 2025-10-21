// Example use of the external DLL function GetUserStringCol from INPUTDLG.DLL

// Constant for the OK and CANCEL buttons in the GetUserStringCol dialog
LONG OK_BTN = 1;
LONG CANCEL_BTN = 2;

// Total length (number of elements) of the string column you are
// going to pass to the GetUserStringCol function
LONG LengthOfCol = 3;

// Maximum length (in characters) of an element in a string column
LONG MaxLenOfStringInCol = 32;

// Initialize the column you are going to pass to the external function
STRINGCOL ColumnToModify;
LONG i, j;
for (i=1; i<=LengthOfCol; i++)
{
	ColumnToModify[i] = " ";
	for (j=1; j<MaxLenOfStringInCol; j++)
		ColumnToModify[i] += " ";
}

// Call the external DLL function to put up a dialog to modify the column
LONG buttonPressed = CallInterfaceFunction("GetUserStringCol", -1, -1, 3,
	"Input a String Column", "Enter up to 3 strings below:",  ColumnToModify);

// Print out the column modified if the OK button was pressed
if (buttonPressed == OK_BTN)
{
	print "STRINGCOL entered: ".;
	print ColumnToModify.;
}
