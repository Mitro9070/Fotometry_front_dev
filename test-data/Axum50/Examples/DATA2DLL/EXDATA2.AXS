// Example use of the external DLL function ModifyFloat

// Initialize the float before passing to the ModifyFloat function
Float axumFloat = 0;

// Call the ModifyFloat function to modify and pass back the float
LONG result = CallDLLFunction("DATA2DLL.DLL", "ModifyFloat", 1, "i=(p)", axumFloat);

// Print out the modified float
print axumFloat .;