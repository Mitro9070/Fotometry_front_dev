// ----------------------------------------------------------------
// File name:  inputdlg.c
//
// DLL to provide input dialogs in Axum 4.0 for Windows.
//
// Description of functions:
//
//	FindWindowByTitle	-  Function to find a window by title only.
//	FindCurrentParentWnd-  Function to find the current window's parent window.
//	OpenDialog			-  Function that brings up a dialog box.
//	CloseDialog			-  Function to close a dialog opened with OpenDialog.
//	GetDialogString		-  Function to return the string from displayed dialog.
//	GetDialogButton		-  Function to get the button number pressed in dialog.
//	CenterWndInScreen	-  Function to return the upper left x and y coord of
//						   a dialog window centered in the screen.
//	GetUserString		-  Main function to put up modal dialog and get user
//						   string input.
//	GetUserStringCol	-  Main function to put up modal dialog and get user
//						   stringcol input through a listbox and edit field.
//	ShowAlert			-  Main function to put up a modal alert box with a
//						   single OK button and no edit fields.
//	DialogProc0			-  Dialog Box Procedure (MODAL single string input)
//	DialogProc1			-  Dialog Box Procedure (MODELESS no buttons, no input)
//	DialogProc2			-  Dialog Box Procedure (MODAL two buttons, no input)
//	DialogProc3			-  Dialog Box Procedure (MODAL two buttons, combo box)
//
// -----------------------------------------------------------------


/////////////////////////////////////////////////////////////////////////////////
// INCLUDE FILES - REQUIRED
//
#include <windows.h>
#include <string.h>
#include "resource.h"


/////////////////////////////////////////////////////////////////////////////////
// GLOBAL CONSTANTS
//

// Constant used to represent no buttons pressed in a dialog
#define IDNONE -1

// Maximum length of a string in a string column
#define STRINGCOL_STRING_SIZE 32
	
// Dialog template and mode constants
#define DLG_MODAL 0
#define DLG_MODELESS 1
#define DLG_TYPE_MODAL_EDIT 0
#define DLG_TYPE_MODELESS_NOEDIT 1
#define DLG_TYPE_MODAL_NOEDIT 2
#define DLG_TYPE_MODAL_EDITLIST 3



/////////////////////////////////////////////////////////////////////////////////
// GLOBAL VARIABLES
//

// Global Variable to store this DLL's Instance handle
HANDLE DLLInstHndl;

// Global dialog handler function pointer (used to pass the address of the
// dialog Proc to use)
FARPROC dlgProcAddr = NULL;

// Number of strings permitted for GetUserStringCol dialog
int dlgResponseNumber = 0;

// Global dialog variables (used to store and send values to and from the
// calling function)
int dlgInputStrLen = 0;			// User specified length (in chars) of input string
char dlgMessageBuffer[255];		// User specified prompt string for dialog
char dlgCaptionBuffer[255];		// User specified window caption for dialog
char dlgOutputBuffer[255];		// String containing response typed in dialog
int dlgButtonPressed = IDNONE;	// Global for the number of the button returned, usually
								// equal to either IDOK, IDCANCEL, or IDNONE

// Global dialog dimension variables
int dlgUpperX = 0;
int dlgUpperY = 0;
int dialogWidth = 0;
int dialogHeight = 0;



/////////////////////////////////////////////////////////////////////////////////
// GLOBAL STRUCTURES
//

// Structure of a string from a string column in Axum
typedef struct STRINGCOLtag
{
	char str[STRINGCOL_STRING_SIZE];
} STRINGCOL;

// Array of Axum strings for GetUserStringCol routine
STRINGCOL far *strcolPtr;

// Declaring Dialog procedures 

BOOL CALLBACK DialogProc0(HWND hDlg, UINT message,	WPARAM wParam, LPARAM lParam);
BOOL CALLBACK DialogProc1(HWND hDlg, UINT message,	WPARAM wParam, LPARAM lParam);
BOOL CALLBACK DialogProc2(HWND hDlg, UINT message,	WPARAM wParam, LPARAM lParam);
BOOL CALLBACK DialogProc3(HWND hDlg, UINT message,	WPARAM wParam, LPARAM lParam);

/////////////////////////////////////////////////////////////////////////////////
// DLL ENTRY FUNCTIONS - REQUIRED (WEP and LIBMAIN)
//

// -----------------------------------------------------------------
//
// DllMain --Optional, if you do not have this function, the default version is used.
//				 For this example we use this function to obtain the handle to 
//				 the DLL's instance for later use.
//				 
//
// Purpose:  This is the DLL's entry point.  It is analogous to WinMain
//           for applications.
//
// Parameters: HANDLE   hInstance   -  The handle to the DLL's instance. 

BOOL WINAPI DllMain (HANDLE hInstance, DWORD fdwReason, LPVOID lpReserved) 
{ 

	// Set global DLL instance handle equal to param given by Windows 
	// because we need to use it later in this DLL

	DLLInstHndl = hInstance;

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
//  SUPPORT FUNCTIONS FOR THIS DLL
//
//  The functions below are support functions that are used by the main input
//  functions GetUserString and GetUserStringCol defined below. You should not
//  use these functions directly in an Axum script file unless you are an
//  experienced programmer. The functions are commented so that you should be
//  able to learn how to use them in an Axum script.  No examples of the use
//  of these functions is provided in the Axum documentation, however.

// -----------------------------------------------------------------
//
// FindWindowByTitle ()
//
// Purpose:  Finds a window by title only, no class value is necessary
//			 to specify.
//           
// Parameters:  LPSTR wndName -  A string containing the exact title
// 								 of the window to find.
//
// Return Value:  Window handle to the window or NULL if it can't be found.
// -----------------------------------------------------------------
HWND __declspec(dllexport) FindWindowByTitle(LPSTR wndName)
{
	HWND result;
	
	// Use the Windows API function FindWindow with NULL passed for the
	// window class parameter.
	result = FindWindow(NULL, wndName);
	return result;
}


// -----------------------------------------------------------------
//
// FindCurrentParentWnd ()
//
// Purpose:  Finds the parent window of the current running EXE (i.e.
//           Axum) and returns a handle to it.
//           
// Parameters:  none.
//
// Return Value:  Window handle to the window or NULL if it can't be found.
// -----------------------------------------------------------------
HWND __declspec(dllexport) FindCurrentParentWnd(void)
{
	HWND parentHWND;
	HWND childHWND;
	
	// Get a handle to the current active window
	childHWND = GetActiveWindow();
	
	// Now, find its parent window, if any.
	parentHWND = GetParent(childHWND);
	
	// If GetParent (Windows API) returns NULL, then no parent window is
	// available for the current window, so it must be the parent window.
	if (parentHWND == NULL)
		parentHWND = childHWND;
	
	return parentHWND;
}


// -----------------------------------------------------------------
//
// OpenDialog ()
//
// Purpose:  Calls the Windows API function DialogBox to open and work
//			 with a dialog box.
//           
// Parameters:  HWND  hWnd    -  A handle to the parent window of the
//                               application which will "own" this dialog.
//								 This is needed to pass onto the
//								 DialogBox call.
//
//				int dlgType   -  Parameter is used to specify type of
//								 dialog
//									= 0 means modal
//									= 1 means modeless
//
//				int templateNum	- Specifies number of dialog procedure and
//								  id of dialog to use. (i.e. 0, 1, ...)
//
//				int dlgX, dlgY  - Used to specify the upper left corner of
//								  the dialog in global screen coords.
//
//				int dX, dY		- Used to specify the width and height,
//								  respectively of the dialog.
//
//				LPSTR captionText - String containing the window caption
//									for this dialog.
//
//				LPSTR dialogText  - String containing the prompt text to
//									use inside the dialog to prompt user.
//
// Return Value:  Window handle to a modeless dialog or -1 if modal
//				  dialog type is specified.
// -----------------------------------------------------------------
HWND __declspec(dllexport) OpenDialog (HWND hWnd, int dlgType, int templateNum, int dlgX, int dlgY, int dX, int dY, LPSTR captionText, LPSTR dialogText)
{
	HWND returnValue;
	WORD dlgID = 0;
	
	//  Here we pass the Instance handle for the DLL to DialogBox.
	//  The Instance handle passed into DialogBox needs to point
	//  to the module that contains the dialog template.  In this
	//  example, the DLL contains the template, so we pass the DLL's
	//  instance handle.
	//
	//  The MAKEINTRESOURCE takes the integer value passed to it and
	//  turns it into a string.  Thus, ID_DLLDLG0, which is defined as
	//  100 in RESOURCE.H, would turn out the same as "100" here.
	//
	//  The address of the dialog handler procedure is passed directly
	//  into DialogBox.  This is because the DLL has only one data
	//  segment and thus does not need to have an instance "thunk"
	//  created.  The DS register will point to the DLL's Data Segment
	//  each time the dialog handler proc is called.  See Windows SDK
	//  documentation for more information.

	// Reset the dialog button pressed to NONE
	dlgButtonPressed = IDNONE;

	// Set the dialog position and size to that specified in params
	dlgUpperX = dlgX;
	dlgUpperY = dlgY;
	dialogWidth = dX;
	dialogHeight = dY;
	
	// If an input prompt is specified then copy it to the global
	// dialog prompt buffer.
	if (dialogText)
		lstrcpy(dlgMessageBuffer, dialogText);
	else
		lstrcpy(dlgMessageBuffer, "");	

	// If window caption text is specified then copy it to the
	// global buffer
	if (captionText)
		lstrcpy(dlgCaptionBuffer, captionText);
	else
		lstrcpy(dlgCaptionBuffer, "");	

	// Decide which dialog to put up based on templateNum specified
	// In each case, get the proc address of the dialog handler function
	// defined below and set the resource ID (dlgID) equal to the one
	// from INPUTDLG.RC depending on which templateNum is specified.
	switch(templateNum)
	{
		case DLG_TYPE_MODAL_EDIT:
			dlgProcAddr = (DLGPROC) DialogProc0;
			dlgID = ID_DLLDLG0;
			break;
			
		case DLG_TYPE_MODELESS_NOEDIT:
			dlgProcAddr = (DLGPROC) DialogProc1;
			dlgID = ID_DLLDLG1;
			break;
			
		case DLG_TYPE_MODAL_NOEDIT:
			dlgProcAddr = (DLGPROC) DialogProc2;
			dlgID = ID_DLLDLG2;
			break;
			
		case DLG_TYPE_MODAL_EDITLIST:
			dlgProcAddr = (DLGPROC) DialogProc3;
			dlgID = ID_DLLDLG3;
			break;
		
		// If no valid templateNum is specified, then use the type
		// DLG_TYPE_MODAL_EDIT
		default:
			dlgProcAddr = GetProcAddress(DLLInstHndl, "DialogProc0");
			dlgID = ID_DLLDLG0;
			break;
	}
	
	// Handle the dialog as modal or modeless depending on dlgType specified.
	// Use the Windows API function DialogBox to create and start handling the
	// the dialog as a modal dialog.  Or use CreateDialog to handle it as a
	// modeless dialog.
	switch(dlgType)
	{
		case DLG_MODAL: 
   			returnValue = (HWND) DialogBox(DLLInstHndl,
            	MAKEINTRESOURCE( dlgID ),
             	hWnd,
             	dlgProcAddr);
			break;
			
		case DLG_MODELESS:
   			returnValue = CreateDialog(DLLInstHndl,
            	MAKEINTRESOURCE( dlgID ),
             	hWnd,
             	dlgProcAddr);
			break;
			
		// If no valid dlgType is specified, then use the type DLG_MODAL
		default:
   			returnValue = (HWND) DialogBox(DLLInstHndl,
            	MAKEINTRESOURCE( dlgID ),
             	hWnd,
             	dlgProcAddr);
			break;
	}

	// Return either the dialog window handle (for modeless) or -1 for modal
	return (returnValue);
}


// -----------------------------------------------------------------
//
// CloseDialog ()
//
// Purpose:  Closes the dialog opened with OpenDialog.
//           
// Parameters:  HWND dlgWndHandle -  A handle to the dialog to close.
//
// Return Value:  TRUE or FALSE if it can't be found.
// -----------------------------------------------------------------
int __declspec(dllexport) CloseDialog(HWND dlgWndHandle)
{
    int result;
    
	// Call the Windows API function to close the dialog window
    result = DestroyWindow(dlgWndHandle);
    return(result);
}


// -----------------------------------------------------------------
//
// GetDialogString ()
//
// Purpose:  Gets the result string that the user has typed in from
//           the dialog just displayed.
//           
// Parameters:  LPSTR outputString -  A string containing the user 
//									  entered input from the dialog.
//
// Return Value:  1 = String found, 0 = String not available.
// -----------------------------------------------------------------
int __declspec(dllexport) GetDialogString(LPSTR outputString)
{
	int result;
	
	// If the length of the string entered is greater than 0 then
	// copy it into the global buffer to pass back to Axum
	if (strlen(dlgOutputBuffer)>0)
	{
		lstrcpy(outputString, dlgOutputBuffer);
		
		// Return success code
		result = 1;
	}
	
	// String could not be found, so return an empty string and
	// failure code
	else
	{
		lstrcpy(outputString, "");
		result = 0;
	}
	
	return(result);
}


// -----------------------------------------------------------------
//
// GetDialogButton ()
//
// Purpose:  Gets the number of the button which was pressed in the
//           dialog just displayed.
//           
// Parameters:  none.
//
// Return Value:  Button number or -1 if none pressed.
// -----------------------------------------------------------------
int __declspec(dllexport) GetDialogButton(void)
{
	// Return the value of the global button number assigned in the
	// dialog handler procedure
	return (dlgButtonPressed);
}


// -----------------------------------------------------------------
//
// CenterWndInScreen ()
//
// Purpose:  Centers a dialog window in the screen.
//           
// Parameters:  x = upper left hand x coordinate of the dialog box.
//				y = upper y coordinate of the dialog box.
//				hWnd = handle to window to center.
//
// Return Value:  0 for failure or 1 if successful.
// -----------------------------------------------------------------
int __declspec(dllexport) CenterWndInScreen(HWND hWnd, int *x, int *y)
{
	RECT rect;
	int ScreenWidth;
	int ScreenHeight;

	// If variables passed in to receive the upper coords of the
	// dialog position are bad, then exit now
	if (x == NULL || y == NULL)
		return (0);
		   
	// Use the Windows API call GetSystemMetrics to get the horiz
	// and vertical dimensions (in pixels) of the screen
	ScreenWidth = GetSystemMetrics(SM_CXSCREEN);
	ScreenHeight = GetSystemMetrics(SM_CYSCREEN);
   
	// Use the Windows API call to get the rectangular dimensions
	// of the dialog window
	GetWindowRect( hWnd, &rect );
	
	// Compute the new (centered) upper left hand coords of the
	// dialog window and pass them back.
	*x = (ScreenWidth - ( rect.right - rect.left ))/2;
	*y = (ScreenHeight - ( rect.bottom - rect.top ))/2;
   
	// Return success code
	return(1);
}


/////////////////////////////////////////////////////////////////////////////////
//  MAIN INPUT FUNCTIONS FOR THIS DLL
//
//  The functions below are the functions to call from an Axum script file if you
//  want to solicit input from a user during the execution of a script.

// -----------------------------------------------------------------
//
// GetUserString ()
//
// Purpose:  Gets a string from a user dialog.
//           
// Parameters:  left = upper left hand x coordinate of the dialog box.
//				top = upper y coordinate of the dialog box.
//				sizeOfInputStr = max number of chars permitted to be
//					typed into the edit field in the dialog box.
//				captionString = string to appear in dialog caption.
//				promptString = string to appear as the prompt in the dialog.
//				responseString = string entered by the user.
//
// Return Value:  Button number pressed or -1 if none available.
// -----------------------------------------------------------------
int __declspec(dllexport) GetUserString(int left, int top, int sizeOfInputStr,
	LPSTR captionString, LPSTR promptString, LPSTR responseString)
{
	// Local variables for the dialog and parent window handle
	HWND parentWnd;
	HWND dlgWnd;
	
	// Local variables for result and button pressed
	int result, buttonPressed;
	
	// If you specify an invalid number of chars to accept, then end
	if (sizeOfInputStr <=0)
		return (IDNONE);
		
	// Set the global size of input string for use in dialog handlers below
	dlgInputStrLen = sizeOfInputStr;
	
	// Get handle to the parent window for Axum
	parentWnd = FindCurrentParentWnd();
	
	// Open and process the input dialog and return a handle to it
	dlgWnd = OpenDialog (parentWnd, DLG_MODAL, DLG_TYPE_MODAL_EDIT,
		top, left, -1, -1, captionString, promptString);
		
	// Copy the string entered in the dialog into the string passed to this function
	result = GetDialogString(responseString);
	
	// Return the number of the button pressed in the dialog
	buttonPressed = GetDialogButton();
	return(buttonPressed);
}


// -----------------------------------------------------------------
//
// GetUserStringCol ()
//
// Purpose:  Gets a stringcol from a user dialog.
//           
// Parameters:  left = upper left hand x coordinate of the dialog box.
//				top = upper y coordinate of the dialog box.
//				sizeOfInputStr = max number of chars permitted to be
//					typed into the edit field in the dialog box.
//				numOfResponses = max number of strings permitted to be
//					entered into the list box.
//				captionString = string to appear in dialog caption.
//				promptString = string to appear as the prompt in the dialog.
//				responseStrCol = string array entered by the user.
//
// Return Value:  Button number pressed or -1 if none available.
// -----------------------------------------------------------------
int __declspec(dllexport) GetUserStringCol(int left, int top, int numOfResponses,
	LPSTR captionString, LPSTR promptString, char far *responseStrCol)
{
	HWND parentWnd;
	HWND dlgWnd;
	int buttonPressed;
	
	// If you specify an invalid number of responses, then end
	if (numOfResponses <= 0)
		return(IDNONE);
		
	// Set the global number of responses
	dlgResponseNumber = numOfResponses;
	
	// Get handle to the parent window for Axum
	parentWnd = FindCurrentParentWnd();
	
	// Get an array of pointers to strings in the string column passed in
	strcolPtr = (STRINGCOL far *)responseStrCol;

	// Open and process the input dialog and return a handle to it
	dlgWnd = OpenDialog (parentWnd, DLG_MODAL, DLG_TYPE_MODAL_EDITLIST,
		top, left, -1, -1, captionString, promptString);

	// Return the number of the button pressed in the dialog
	buttonPressed = GetDialogButton();
	return(buttonPressed);
}


// -----------------------------------------------------------------
//
// ShowAlert ()
//
// Purpose:  Shows an alert dialog for the user to click OK on.
//           
// Parameters:  left = upper left hand x coordinate of the dialog box.
//				top = upper y coordinate of the dialog box.
//				captionString = string to appear in dialog caption.
//				promptString = string to appear as the prompt in the dialog.
//
// Return Value:  Button number pressed or -1 if none available.
// -----------------------------------------------------------------
int __declspec(dllexport) ShowAlert(int left, int top, LPSTR captionString,
	LPSTR promptString)
{
	// Local variables for the dialog and parent window handle
	HWND parentWnd;
	HWND dlgWnd;
	
	// Local variables for result and button pressed
	int buttonPressed;
	
	// Get handle to the parent window for Axum
	parentWnd = FindCurrentParentWnd();
	
	// Open and process the input dialog and return a handle to it
	dlgWnd = OpenDialog (parentWnd, DLG_MODAL, DLG_TYPE_MODAL_NOEDIT,
		top, left, -1, -1, captionString, promptString);
		
	// Return the number of the button pressed in the dialog
	buttonPressed = GetDialogButton();
	return(buttonPressed);
}



//////////////////////////////////////////////////////////////////////////////////////////
//  DIALOG HANDLER FUNCTIONS
//
//  The functions below are used to process Windows messages and handle user input in the
//  various dialog box templates defined in INPUTDLG.RC.  These functions should NOT be
//  called directly from an Axum script file.

// -----------------------------------------------------------------
// DialogProc0 ()
//
// Purpose:  Modal dialog with OK and CANCEL button and edit field.
//           
// Return Val:  Returns TRUE if the message is processed, FALSE if
//              processing should be carried out by Windows.
// -----------------------------------------------------------------
BOOL CALLBACK DialogProc0(
    HWND hDlg,			// handle to dialog box
    UINT message,		// message
    WPARAM wParam,	// first message parameter
    LPARAM lParam 	// second message parameter
)
{
	int result;
	int dlgFlags = 0;
   
	// Process messages to this dialog
	switch (message)
	{
		// Do the following when dialog is initialized (before it is drawn)
		case WM_INITDIALOG:
			// If the upper x and y dialog box coords are -1 then center dialog
			if (dlgUpperX < 0 || dlgUpperY < 0)
				result = CenterWndInScreen(hDlg, &dlgUpperX, &dlgUpperY);
				
			// If the x and y width are -1 then do NOT change default width
      		if (dialogWidth < 0 || dialogHeight < 0)
      	 		dlgFlags = dlgFlags | SWP_NOSIZE;
      	 	
      		// Set the caption of the dialog
      		SetWindowText(hDlg, dlgCaptionBuffer);
      	 	
      		// Set the size and position of the dialog
      		SetWindowPos(hDlg, HWND_TOPMOST, dlgUpperX, dlgUpperY, dialogWidth, dialogHeight, dlgFlags);

			// Limit the input control to accept only dlgInputStrLen worth of chars
			SendDlgItemMessage(hDlg, ID_EDITCONTROL, EM_LIMITTEXT, dlgInputStrLen, 0L);
		
        	// Set focus to the first control in tab order in the dialog
        	return TRUE;
         
		// Do the following steps when this dialog is painted on the screen
		case WM_PAINT:
			// Set the prompt text to what was specified in GetUserString call
			SetDlgItemText(hDlg, ID_PROMPTTEXT1, dlgMessageBuffer);
			break;

		// Do the following when buttons are clicked in the dialog
		case WM_COMMAND:
		{
			// Deal with specific buttons (the button resource ID = wParam, see INPUTDLG.RC)
			switch (wParam)
			{
            	// If the OK button is pressed...
            	case IDOK:
            	{
               		//  Retrieve the text from the edit control
					GetDlgItemText(hDlg, ID_EDITCONTROL, dlgOutputBuffer, dlgInputStrLen);
               
					// Set this global equal to the number of the button pressed
					dlgButtonPressed = IDOK;

					// Close the dialog
					EndDialog(hDlg, TRUE);
					
					// Return TRUE to indicate success
					return TRUE;
					break;
				}

				// If the CANCEL button is pressed...
				case IDCANCEL:
				{
					//  Retrieve the text from the edit control
					GetDlgItemText(hDlg, ID_EDITCONTROL, dlgOutputBuffer, dlgInputStrLen);
               
					// Set this global equal to the number of the button pressed
					dlgButtonPressed = IDCANCEL;

					// Close the dialog
					EndDialog(hDlg, FALSE);

					// Return TRUE to indicate success
					return TRUE;
					break;
				}
               
				// If the RETURN KEY is pressed...
				default:
				{
					//  Retrieve the text from the edit control
					GetDlgItemText(hDlg, ID_EDITCONTROL, dlgOutputBuffer, dlgInputStrLen);
               
					// Set this global equal to the number of the OK button
					// since we want RETURN to mimic the OK functionality
					dlgButtonPressed = IDOK;
					break;
				}
			}
		}
	}
	return FALSE;
}


///////////////////////////////////////////////////////////////////////////////////////////
//  WARNING: THIS DIALOG PROCEDURE DOES NOT CURRENTLY WORK WITH AXUM BECUASE THIS DLL IS
//			 UNLOADED AT THE END OF THE CALLINTERFACEFUNCTION CALL IN AXUM. MODELESS DLGS
//			 REQUIRE THAT THE DLL BE IN MEMORY WHILE THE DLG IS DISPLAYED.

// -----------------------------------------------------------------
// DialogProc1 ()
//
// Purpose:  Modeless alert dialog box with no buttons. This box is
//			 designed to be put up and then closed after some event
//			 occurs in the Axum script.  You can use OpenDialog to
//			 open this dialog, then use CloseDialog to close it, using
//			 window handle returned by OpenDialog.
//           
// Return Value:  Returns TRUE if the message is processed, FALSE if
//                processing should be carried out by Windows.
// -----------------------------------------------------------------
BOOL CALLBACK DialogProc1(
    HWND hDlg,			// handle to dialog box
    UINT message,		// message
    WPARAM wParam,	// first message parameter
    LPARAM lParam 	// second message parameter
)
{
	int result;
	int dlgFlags = 0;
   
	// Process messages to this dialog
	switch (message)
	{
		// Do the following when dialog is initialized (before it is drawn)
		case WM_INITDIALOG:
			// If the upper x and y dialog box coords are -1 then center dialog
			if (dlgUpperX < 0 || dlgUpperY < 0)
				result = CenterWndInScreen(hDlg, &dlgUpperX, &dlgUpperY);
				
			// If the x and y width are -1 then do NOT change default width
      		if (dialogWidth < 0 || dialogHeight < 0)
      	 		dlgFlags = dlgFlags | SWP_NOSIZE;
      	 	
      		// Set the size and position of the dialog
      	 	SetWindowPos(hDlg, HWND_TOPMOST, dlgUpperX, dlgUpperY, dialogWidth, dialogHeight, dlgFlags);

        	// Set focus to the first control in tab order in the dialog
         	return TRUE;
         	break;
         
		// Do the following steps when this dialog is painted on the screen
		case WM_PAINT:
			// Set the prompt text to what was specified in OpenDialog call
			SetDlgItemText(hDlg, ID_PROMPTTEXT1, dlgMessageBuffer);
			break;

		// Do the following when buttons are clicked in the dialog
      	case WM_COMMAND:
      		// Since there are no buttons to respond to just break
      		break;
   	}
   	return FALSE;
}


// -----------------------------------------------------------------
// DialogProc2 ()
//
// Purpose:  	Modal dialog box with a single OK button.
//           
// Parameters:  HWND      hDlg      Handle to the Dialog Box
// Return Value:  Returns TRUE if the message is processed, FALSE if
//                processing should be carried out by Windows.
// -----------------------------------------------------------------
BOOL CALLBACK DialogProc2(
    HWND hDlg,			// handle to dialog box
    UINT message,		// message
    WPARAM wParam,	// first message parameter
    LPARAM lParam 	// second message parameter
)
{
	int result;
	int dlgFlags = 0;
   
	// Process messages to this dialog
	switch (message)
	{
		// Do the following when dialog is initialized (before it is drawn)
		case WM_INITDIALOG:
			// If the upper x and y dialog box coords are -1 then center dialog
			if (dlgUpperX < 0 || dlgUpperY < 0)
				result = CenterWndInScreen(hDlg, &dlgUpperX, &dlgUpperY);
				
			// If the x and y width are -1 then do NOT change default width
      		if (dialogWidth < 0 || dialogHeight < 0)
      	 		dlgFlags = dlgFlags | SWP_NOSIZE;
      	 	
      	 	// Set the caption of the dialog
      	 	SetWindowText(hDlg, dlgCaptionBuffer);
      	 	
      		// Set the size and position of the dialog
      	 	SetWindowPos(hDlg, HWND_TOPMOST, dlgUpperX, dlgUpperY, dialogWidth, dialogHeight, dlgFlags);

        	// Set focus to the first control in tab order in the dialog
         	return TRUE;
         	break;
         
		// Do the following steps when this dialog is painted on the screen
		case WM_PAINT:
			// Set the prompt text to what was specified in OpenDialog call
			SetDlgItemText(hDlg, ID_PROMPTTEXT1, dlgMessageBuffer);
			break;

		// Do the following when buttons are clicked in the dialog
		case WM_COMMAND:
		{
			// Deal with specific buttons (the button resource ID = wParam, see INPUTDLG.RC)
			switch (wParam)
			{
            	// If the OK button is pressed...
				case IDOK:
				{
					// Set this global equal to the number of the button pressed
					dlgButtonPressed = IDOK;

					// Close the dialog
					EndDialog(hDlg, TRUE);
					
					// Return TRUE to indicate success
					return TRUE;
					break;
				}

				// If the RETURN KEY is pressed...
            	default:
            	{
					// Set this global equal to the number of the OK button
					// since we want RETURN to mimic the OK functionality
					dlgButtonPressed = IDOK;
					break;
				}
			}
		}
	}
	return FALSE;
}


// -----------------------------------------------------------------
// DialogProc3 ()
//
// Purpose:  Modal dialog with a single edit field and a listbox,
//			 with controls for adding, replacing, deleting elements
//			 of the list and a control for clearing the list. Also
//			 has an OK and CANCEL button.
//           
// Return Value:  Returns TRUE if the message is processed, FALSE if
//                processing should be carried out by Windows.
// -----------------------------------------------------------------
BOOL CALLBACK DialogProc3(
    HWND hDlg,			// handle to dialog box
    UINT message,		// message
    WPARAM wParam,	// first message parameter
    LPARAM lParam 	// second message parameter
)
{
	static HWND hListBox, hEdit;
	HWND hPicked;
	char cBuf[STRINGCOL_STRING_SIZE];
	int i, nSel, result;
	DWORD numberOfElements;
	int totalResponses = 0;
	int dlgFlags = 0;
   
	// Process messages to this dialog
	switch (message)
	{
		// Do the following when dialog is initialized (before it is drawn)
		case WM_INITDIALOG:
			// If the upper x and y dialog box coords are -1 then center dialog
			if (dlgUpperX < 0 || dlgUpperY < 0)
				result = CenterWndInScreen(hDlg, &dlgUpperX, &dlgUpperY);
				
			// If the x and y width are -1 then do NOT change default width
      		if (dialogWidth < 0 || dialogHeight < 0)
      	 		dlgFlags = dlgFlags | SWP_NOSIZE;
      	 	
      	 	// Set the caption of the dialog
      	 	SetWindowText(hDlg, dlgCaptionBuffer);
      	 	
			// Limit the input control to accept only dlgInputStrLen worth of chars
			SendDlgItemMessage(hDlg, ID_EDITCONTROL, EM_LIMITTEXT, STRINGCOL_STRING_SIZE, 0L);
		
      		// Set the size and position of the dialog
      	 	SetWindowPos(hDlg, HWND_TOPMOST, dlgUpperX, dlgUpperY, dialogWidth, dialogHeight, dlgFlags);
      	 
      		// Get window handle to listbox control
			hListBox = GetDlgItem(hDlg, IDC_LIST1);
		
			// Clear all strings from listbox control
			SendMessage(hListBox, LB_RESETCONTENT, 0, 0L);
		
        	// Set focus to the first control in tab order in the dialog
         	return TRUE;
         	break;
         
		// Paint the prompt text on PAINT messages
		case WM_PAINT:
			SetDlgItemText(hDlg, ID_PROMPTTEXT1, dlgMessageBuffer);
			break;

		// Do the following when buttons are clicked in the dialog
		case WM_COMMAND:
		{
			switch (wParam)
			{
				// Listbox is selected...
				case IDC_LIST1:
				{
					hPicked = (HWND) LOWORD(lParam);
					switch HIWORD(lParam)
					{
						// Whenever a single-click occurs in the listbox, copy the
						// text from the list cell into the edit field.
						case LBN_SELCHANGE:
							nSel = (WORD)SendMessage (hListBox, LB_GETCURSEL, 0, 0L);
							SendMessage (hListBox, LB_GETTEXT, nSel, (DWORD)(LPSTR)cBuf);
							SetDlgItemText(hDlg, ID_EDITCONTROL, (LPSTR)cBuf);
							break;
					}
					break;
				}
			
				// The Add button is pressed...
				case IDC_ADDSTRING:
				{
					// Check to see that only dlgResponseNumber number of strings
					// are entered into the list.  If more than this, display an
					// error message box.
					totalResponses = (WORD)SendMessage(hListBox, LB_GETCOUNT, 0, 0L);
					if (totalResponses >= dlgResponseNumber)
					{
						char msgBuf[255];
						
						// Put up warning box
						wsprintf(msgBuf,
							"You cannot enter more than %d entries in this column.",
							dlgResponseNumber);
						result = MessageBox(hDlg, msgBuf, "Input Warning",
							MB_ICONEXCLAMATION | MB_OK);
							
						break;
					}

               		//  Retrieve the text from the edit control
               		GetDlgItemText(hDlg, ID_EDITCONTROL, cBuf, STRINGCOL_STRING_SIZE);
               	
               		// Select all the chars in edit field so that the next typing
               		// will replace the previously entered text in the field.
               		hEdit = GetDlgItem(hDlg, ID_EDITCONTROL);
               		SendMessage(hEdit, EM_SETSEL, 0, MAKELONG(0, lstrlen((LPSTR)cBuf)) );
               
					// Add the string just typed in to the list box.
					SendMessage(hListBox, LB_ADDSTRING, 0, (DWORD)(LPSTR)cBuf);
					break;
				}
			
				// Replace button pressed...
				case IDC_REPSTRING:
				{
					// Check to see that only dlgResponseNumber number of strings
					// are entered into the list.  If more than this, display an
					// error message box.
					totalResponses = (WORD)SendMessage(hListBox, LB_GETCOUNT, 0, 0L);
					if (totalResponses >= dlgResponseNumber)
					{
						char msgBuf[255];
						
						// Put up warning box
						wsprintf(msgBuf,
							"You cannot enter more than %d entries in this column.",
							dlgResponseNumber);
						result = MessageBox(hDlg, msgBuf, "Input Warning",
							MB_ICONEXCLAMATION | MB_OK);
							
						break;
					}

               		//  Retrieve the text from the edit control
               		GetDlgItemText(hDlg, ID_EDITCONTROL, cBuf, STRINGCOL_STRING_SIZE);

					// Get the current selection index from the listbox
					nSel = (WORD)SendMessage (hListBox, LB_GETCURSEL, 0, 0L);
					
					// Delete the string at that index
					numberOfElements = SendMessage(hListBox, LB_DELETESTRING, nSel, 0L);
					
					// Add the string just entered in the edit field into the index
					// nSel in the listbox.
					nSel = (WORD)SendMessage (hListBox, LB_INSERTSTRING, nSel, (DWORD)(LPSTR)cBuf);
					break;
				}
			
				// Delete button pressed...
				case IDC_DELSTRING:
				{
					// Get the current selection index from the listbox
					nSel = (WORD)SendMessage (hListBox, LB_GETCURSEL, 0, 0L);

					// Delete the string at that index
					numberOfElements = SendMessage(hListBox, LB_DELETESTRING, nSel, 0L);
					break;
				}
			
				// Clear list button pressed...
				case IDC_CLRSTRING:
				{
					// Clear all the entries in the list box
					SendMessage(hListBox, LB_RESETCONTENT, 0, 0L);
					break;
				}
			
            	// OK button pressed...
            	case IDOK:
            	{
						// Set global to the button just pressed
						dlgButtonPressed = IDOK;
               
						// Get the total number of entries from the list box and set
						// it equal to the global dlgResponseNumber.  It will be less
						// than or equal to the original dlgResponseNumber specified
						// by the user on the call to GetUserStringCol.
						dlgResponseNumber = (WORD)SendMessage(hListBox, LB_GETCOUNT, 0, 0L);
						
						// For each of the entries up to dlgResponseNumber, copy the
						// string into the elements in the pointer to the Axum string
						for (i=0; i<dlgResponseNumber; i++)
						{
							// Get the i-th string from the listbox into cBuf
							SendMessage (hListBox, LB_GETTEXT, i, (DWORD)(LPSTR)cBuf);
							
							strncpy(strcolPtr[i].str, cBuf, STRINGCOL_STRING_SIZE);
						}

               	// Close the dialog
               	EndDialog(hDlg, TRUE);
               	return TRUE;
               	break;
            	}

            	case IDCANCEL:
            	{
					// Set global to the button just pressed
               		dlgButtonPressed = IDCANCEL;

					// Get the total number of entries from the list box and set
					// it equal to the global dlgResponseNumber.  It will be less
					// than or equal to the original dlgResponseNumber specified
					// by the user on the call to GetUserStringCol.
					dlgResponseNumber = (WORD)SendMessage(hListBox, LB_GETCOUNT, 0, 0L);
					
					// For each of the entries up to dlgResponseNumber, copy the
					// string into the elements in the pointer to the Axum string
					for (i=0; i<dlgResponseNumber; i++)
					{
						// Get the i-th string from the listbox into cBuf
						SendMessage (hListBox, LB_GETTEXT, i, (DWORD)(LPSTR)cBuf);
						
						strncpy(strcolPtr[i].str, cBuf, STRINGCOL_STRING_SIZE);
               		}

               		// Close the dialog
               		EndDialog(hDlg, FALSE);
               		return TRUE;
               		break;
            	}
               
            	default:
            	{
               		dlgButtonPressed = IDNONE;
               		break;
            	}
         	}
      	}
   	}
   	return FALSE;
}
