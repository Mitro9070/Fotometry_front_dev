// Example use of external DLL function FindWindowByTitle from INPUTDLG.DLL

// Call external function FindWindowByTitle to get a handle to a window
// by its title.
LONG AxumWndHandle = CallInterfaceFunction("FindWindowByTitle",
	"Axum - EXINPUT4.AXS");

// Print out the handle passed back
print "Window handle to Axum program window = ", AxumWndHandle.;