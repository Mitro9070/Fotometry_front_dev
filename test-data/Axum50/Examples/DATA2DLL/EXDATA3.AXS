// Example use of external DLL functions ReturnLong and ModifyLong

// Initialize longs
LONG axumLong1 = 0;	
LONG axumLong2 = 0;

// Return and print the first long
axumLong1 = CallDLLFunction("DATA2DLL.DLL", "ReturnLong", 1, "i=(v)");
print axumLong1.;

// Modify and print the second long
LONG result = CallDLLFunction("DATA2DLL.DLL", "ModifyLong", 1, "i=(p)", axumLong2);
print axumLong2.;