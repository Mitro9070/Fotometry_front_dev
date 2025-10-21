// Example use of the external DLL function ModifyStringCol

// Total length (number of elements) of the string column you are
// going to pass to the ModifyStringCol function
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

// Call the DLL function ModifyStringCol to modify ColumnToModify
LONG result = CallDLLFunction("DATA2DLL.DLL", "ModifyStringCol", 1, "i=(p,i)",
	ColumnToModify, LengthOfCol);

// Print out the modified column
print ColumnToModify.;