// Example use of external DLL function GetUserString from INPUTDLG.DLL

// Maximum length of an Axum string
LONG MaxLenOfString = 255;

// Initialize the string to pass to the function GetUserString
STRING resultString = " ";
LONG i;
for (i=1; i<=MaxLenOfString; i++)
	resultString += " ";

// Example of using external function GetUserString to get string
// input from user.
LONG buttonPressed = CallInterfaceFunction("GetUserString", -1, -1, 11,
        "Input a String", "Enter any string below:", resultString);

print "Button pressed: ", buttonPressed.;
print "String entered: ", resultString.;
