// Example use of external DLL functions OpenDialog and CloseDialog from INPUTDLG.DLL
// to display a modeless dialog box while your Axum script is still running.  Use in
// conjuction with Windows API calls to load and unload INPUTDLG.DLL library.

// Load the INPUTDLG DLL - This is necessary to ensure that the DLL is not unloaded
// between calls to CallDLLFunction.
LONG DLLHandle = CallDLLFunction("KERNEL.EXE", "LoadLibrary", 1, "i=(p)", "INPUTDLG.DLL");

// Get a handle to the main Axum application window based on its title
LONG AppHandle = CallInterfaceFunction("FindWindowByTitle", "Axum - EXAMPLE5.TXT");

// Example of using external function OpenDialog to put up a modeless dialog box.  The
// parameters in the call to OpenDialog below are as follows:
//
//	Parameter 1 = Handle to parent window of this dialog.
//	Parameter 2 = Dialog type. 0 = MODAL, 1 = MODELESS.
//	Parameter 3 = Dialog template number (as defined in resource file).  1 = Template for
//				       modeless dialog with no edit field or buttons.
//	Parameter 4 = Upper x coordinate of dialog window.  -1 means center in screen.
//	Parameter 5 = Upper y coordinate of dialog window.  -1 means center in screen.
//	Parameter 6 = X width of dialog. -1 means use size from resource file where dialog is defined.
//	Parameter 7 = Y width of dialog. -1 means use size from resource file where dialog is defined.
//	Parameter 8 = Window caption for dialog box. Not used for modeless type.
//	Parameter 9 = Prompt text to place inside window.
//
LONG DialogHandle = CallInterfaceFunction("OpenDialog", AppHandle,
	1, 1, -1, -1, -1, -1, "",
	"This is a modeless dialog box.\n\nYou can use a dialog like this to " +
	"display status information about the running script.");

// Delay several seconds between displaying dialog and closing it.
print "Displaying modeless dialog...".;
LONG i;
for (i=0; i<800; i++);
print "Closed modeless dialog.".;

// Close the modeless dialog just opened
LONG result = CallInterfaceFunction("CloseDialog", DialogHandle);

// Close the INPUTDLG.DLL library - This necessary to ensure that the memory occupied
// by INPUTDLG.DLL is freed before exiting Axum.
CallDLLFunction("KERNEL.EXE", "FreeLibrary", 1, "v=(i)", DialogHandle);
