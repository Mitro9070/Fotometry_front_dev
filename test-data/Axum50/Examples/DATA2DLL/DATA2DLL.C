/////////////////////////////////////////////////////////////////////////////////
// EXAMPLE DLL FOR PASSING AND MODIFYING AXUM DATA TYPES
//
// This DLL has the following functions to pass and modify Axum's data:
//
// ModifyString		- Takes in a string and length of string and passes back
//					  a modified string to Axum.
// ModifyLong		- Takes in a long, modifies it, and passes it back to Axum.
// ReturnLong		- Takes in nothing and passes back a long to Axum.
// ModifyFloat		- Takes in a double and passes back a modified double to Axum.
// ModifyStringCol	- Takes in an AXUM STRINGCOL and the length of the STRINGCOL
//					  and passes back a modified STRINGCOL to Axum.
// ModifyFloatCol	- Takes in an AXUM FLOATCOL and the length of the FLOATCOL
//					  and passes back a modified FLOATCOL to Axum.


//////////////////////////////////////////////////////////////////////////////////
// INCLUDES - REQUIRED
#include <windows.h>
#include <string.h>


//////////////////////////////////////////////////////////////////////////////////
// DllMain --Optional, if you do not have this function, the default version is used.

BOOL WINAPI DllMain (HANDLE hModule, DWORD fdwReason, LPVOID lpReserved) { 

   switch (fdwReason)
   {
      case DLL_PROCESS_ATTACH:
         /* Return TRUE to keep the
            DLL loaded or return FALSE to fail loading the DLL.

            You will get one DLL_PROCESS_ATTACH for each process that
            loads the DLL. This is different from LibMain which gets
            called only once when the DLL is loaded. The only time this
            is critical is when you are using shared data sections.
            If you are using shared data sections for statically
            allocated data, you will need to be careful to initialize it
            only once. Check your code carefully.

            Certain one-time initializations may now need to be done for
            each process that attaches. You may also not need code from
            your original LibMain because the operating system may now
            be doing it for you.
         */
         break;

      case DLL_THREAD_ATTACH:
         /* Called each time a thread is created in a process that has
            already loaded (attached to) this DLL. Does not get called
            for each thread that exists in the process before it loaded
            the DLL.

            Do thread-specific initialization here.
         */
         break;

      case DLL_THREAD_DETACH:
         // Same as above, but called when a thread in the process exits.
         // Do thread-specific cleanup here.
         
         break;

      case DLL_PROCESS_DETACH:
         //Do clean up here
         break;
   }

   /* The return value is only used for DLL_PROCESS_ATTACH; all other
      conditions are ignored.  */
   return TRUE;   // successful DLL_PROCESS_ATTACH

}

//////////////////////////////////////////////////////////////////////////////////
// FUNCTIONS IN DLL - CALLABLE FROM ANY AXUM SCRIPT USING CallDLLFunction
//
//   Use these functions as the basis of your own external DLL functions that
//   modify Axum data and pass back to your Axum script.

// Function to modify a string in Axum
int __declspec(dllexport) ModifyString (LPSTR axumString, int lengthOfString)
{
   // Set up the modification you'd like to make to the passed in string
   char outBuf[] = "MODIFIED STRING";

   // Copy the modified string outBuf into the axumString up to the number
   // of characters in the original string, no more.
   strncpy(axumString, outBuf, lengthOfString);
   
   return(1);
}


// Function to modify a long in Axum
int __declspec(dllexport) ModifyLong (long *axumLong)
{
   // Modify the long as needed
   *axumLong = 123456789;
   
   return(1);
}


// Function to return a long in Axum
long __declspec(dllexport) ReturnLong (void)
{
   // Set up the value to return
   long outLong = 123456789;
   
   return(outLong);
}


// Function to modify a single float in Axum
int __declspec(dllexport) ModifyFloat (double *axumFloat)
{
   // Modify the double passed in
   *axumFloat = 123.45F;
   
   return(1);
}


// Function to modify an Axum string column
int __declspec(dllexport) ModifyStringCol (char far *axumStringCol, int stringColLen)
{
	// Maximum length of a string in a string column
	#define STRINGCOL_STRING_SIZE 32
	
	// Structure of a string from a string column in Axum
	typedef struct STRINGCOLtag
	{
		char str[STRINGCOL_STRING_SIZE];
	} STRINGCOL;
	
	int i;
	
	// Get an array of pointers to strings in the string column passed in
	STRINGCOL *strcolPtr;
	strcolPtr = (STRINGCOL *)axumStringCol;
		
	// For the length of the string column specified by stringColLen do
	// something to each element in the string column
	for (i=0; i<stringColLen; i++)
	{
		// Copy only up to STRINGCOL_STRING_SIZE worth of strings into a
		// string column.
		strncpy(strcolPtr[i].str, "Modified", STRINGCOL_STRING_SIZE);
	}
	
	return(1);
}


// Function to modify an Axum float column
int __declspec(dllexport) ModifyFloatCol (double *axumFloatCol, int floatColLen)
{
	int i;
	
	// For the length of the float column specified by floatColLen do
	// something to each element in the column
	for (i=0; i<floatColLen; i++)
	{
		// Modify the necessary elements of the float column. In this
		// example, we simply add 1.0 to each element.
		axumFloatCol[i] = axumFloatCol[i] + 1.0F;
	}
	
	return(1);
}
