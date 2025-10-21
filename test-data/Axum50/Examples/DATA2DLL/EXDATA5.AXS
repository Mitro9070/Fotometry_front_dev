// Example use of the external DLL function ModifyFloatCol

// Total length (number of elements) of the float column you are
// going to pass to the ModifyFloatCol function
LONG LengthOfCol = 3;

// Initialize the column you are going to pass to the external function
FLOATCOL ColumnToModify;
LONG i;
for (i=1; i<=LengthOfCol; i++)
	ColumnToModify[i] = 0;

// Call the external DLL function ModifyFloatCol to modify ColumnToModify
LONG result = CallDLLFunction("DATA2DLL.DLL", "ModifyFloatCol", 1, "i=(p,i)",
	ColumnToModify, LengthOfCol);

// Print out the modified column
print ColumnToModify.;