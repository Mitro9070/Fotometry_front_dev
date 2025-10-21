// Example use of external DLL function ShowAlert from INPUTDLG.DLL

// Call external function ShowAlert to display a modal alert box
LONG buttonPressed = CallInterfaceFunction("ShowAlert", -1, -1, "Alert box",
	"This dialog can be used to communicate information to the user " +
	"about the running script. \n\nEnter any text here you would like " +
	"to display.");

print "Button pressed: ", buttonPressed.;
