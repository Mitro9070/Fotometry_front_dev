/*
     _PARSE.HST

     Collection of functions to break up a STRING into a STRINGCOL of
     sub strings. User can specify what character is used to break
     up the STRING.
*/

  
// Function to break up a STRING 'strToParse' into a STRINGCOL of sub strings
// using 'strToBreakOn' as the STRING to break on.
STRINGCOL BreakString(STRING strToParse, STRING strToBreakOn)
{
     LONG i = 1;              // Current row of the resulting STRINGCOL

     LONG end;                // Records last position of 'strToBreakOn' in 
                              // STRING 'strToParse'

     LONG start=1;            // The starting character of 'strToParse'

     STRING tempString;       // Temporary STRING used to hold remainder
                              // of 'strToParse' that needs to be parsed.

     STRING outString;        // The current sub string in 'strToParse' that
                              // was just parsed.

     STRINGCOL result;        // Temporary STRINGCOL to store the column
                              // of sub strings from the STRING 'strToParse'
     
     // Set the temporary string equal to the string to parse, initially
     tempString = strToParse;     

     // While we have not run out of characters to break up strings on...
     do
     {
          // Find the first occurence of 'strToBreakOn' in 'tempString'
          end = strindex(strToBreakOn, tempString);

          // If the 'strToBreakOn' was found...
          if(end != 0)
          { 
               // Get the first sub string from 'tempString'
               outString = substr(tempString, start, end-1);
               
               // Set the i-th row of 'result' equal to this sub string
               result[i] = outString;

               // Increment the index to the result STRINGCOL 'result'
               ++i;

               // Set 'tempString' equal to the original string starting
               // just after the last sub string found
               tempString = substr(tempString, end + 1);
          }
     } while (end != 0);

     // The above loop doesn't get the very last sub string into the 'result'
     // STRINGCOL.  So do it now.
     result[i] = tempString;

     // Return the resulting STRINGCOL list of sub strings.
     return result;
}

