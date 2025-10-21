// Example use of external DLL function ModifyString

// Maximum length of an Axum string
LONG MaxLenOfString = 255;

// Initialize the string to pass to the function ModifyString
STRING axumString = " ";
LONG i;
for (i=1; i<=MaxLenOfString; i++)
	axumString += " ";

// Call the external ModifyString function to modify the axum string
LONG result = CallDLLFunction("DATA2DLL.DLL", "ModifyString", 1, "i=(p, i)",
	axumString, MaxLenOfString);

// Print out the modified string
print axumString.;