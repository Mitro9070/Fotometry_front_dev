// Example use of external DLL function GetDLLName from DLLSHELL.DLL

// Maximum length of an Axum string
LONG MaxLenOfString = 255;

// Initialize the string to pass to the function ModifyString
STRING retDllName = " ";
LONG i;
for (i=1; i<=MaxLenOfString; i++)
	retDllName += " ";

// Call the DLL specified by dllName and modify the string retDllName
CallDLLFunction("DLLSHELL.DLL", "GetDllName", 1, "v=(p)", retDllName);

// Print out the name of DLL you're calling
print retDllName.;