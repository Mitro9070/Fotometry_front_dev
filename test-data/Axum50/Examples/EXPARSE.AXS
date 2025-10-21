/*
     EXPARSE.axs

     Example history file which uses functions defined in '_PARSE.axs'
     to break up a STRING into a STRINGCOL of sub strings, using a user-
     specified STRING to break on.
*/

// Include the library file '_PARSE.axs' for functions used below
#include "_PARSE.axs"


// Declare and initialize the string to split up into sub strings
STRING stringToParse = "Data1 Data2 Data3";

// Declare and initialize the character to break 'stringToParse' on
STRING stringToBreakOn = " ";

// Declare the resulting column of sub strings returned by
// function 'BreakString'
STRINGCOL ListOfStrings;

// Break up 'stringToParse' into sub strings whenever 'stringToBreakOn'
// occurs and return the resulting STRINGCOL
ListOfStrings = BreakString(stringToParse, stringToBreakOn);


