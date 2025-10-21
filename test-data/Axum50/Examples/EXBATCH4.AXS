/*
	This example demonstrates the use of 
	loops to print multiple graphs. The script 
	file assumes that all of the graphs have 
	been created and saved in the default 
	graph directory. It also assumes that the 
	names of the graphs to be printed are 
	listed in a column called NAMES in the 
	current data sheet. This script file is 
	designed to be run from Axum's script 
	editor (not from the command line).
*/

//  Store the name of the current data sheet.
STRING SourceDS = currentdsname();

//  Find how many graphs there are to print.
LONG Number_of_Graphs = length(NAMES);


//  Loop through all the graphs.
LONG i;
for (i = 1; i <= Number_of_Graphs; i++)
{
     // Loading a graph will automatically load the associated
     // data sheet(s), and make it (or one of them) current.
     // Therefore, on the second and subsequent times through
     // the loop, we need to get back to the original data sheet
     // before we can retrieve the next name.
     CurrentDS *SourceDS;

     // Transfer contents of current row in list to a string variable,
     // so it can be used as an indirect variable.
     STRING Graph_Name = NAMES[i];

     // Load the graph.
     Open GraphSheet FileName = *Graph_Name;

     // Print the graph.
     Print GraphSheet Name = *Graph_Name;
}
