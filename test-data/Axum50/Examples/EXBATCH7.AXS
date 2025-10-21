/*
	This script file assume you have a large 
	set of data, on the order of several 
	thousand rows located in two columns in 
	the current data sheet, and you want 
	Axum to graph each successive 1000 
	rows on a separate graph. 
*/

//  Put the number of rows to print per graph into a variable.
LONG Rows_per_graph = 1000;

//  Get name of the current data sheet.
STRING SourceDS = currentdsname();

//  Find how many rows there.
LONG Column_Length = length(\1);

//  Initialize variables that are used in the loop.
LONG Start_Row, End_Row;
STRING Graph_Sub_Title;

//  Now loop through each set of data.
for (Start_Row = 1; Start_Row <= Column_Length; Start_Row += Rows_per_graph)
{
     //  Calculate row number for last row in this set.
     End_Row = Start_Row + Rows_per_graph - 1;
     if (End_Row > Column_Length)
        End_Row = Column_Length;

     //  Transfer only the rows we want to look at into a new data sheet.
     //  This way we can use Axum's automatic axes scaling.
     CopyRow from DataSheet = *SourceDS, {*Start_Row..*End_Row} 
             to   DataSheet = _TEMP, {1};

     //  Create a new graph.
     Create GraphSheet Name = _TEMP;

     //  Add the title.
     Graph_Sub_Title = "Rows: "+ftos(Start_Row)+" - "+ftos(End_Row);

	Create MainTitle
		Name = \\_TEMP\1\1
		Title = *SourceDS;

	Create Subtitle
		Name = \\_TEMP\1\1
		Title = *Graph_Sub_Title;

     //  Specify the plot.
     SetPlotItemSpecs Graph = _TEMP, PlotNumber = 1, 
                      PlotType = "Line", Projection = No, 
                      DataSheet = *SourceDS, 
                      xColumn = {1}, yColumn = {2};

     //  Make sure cropping is turned on.
     SetLinePlotAtt Graph = _TEMP, PlotNumber = 1, LineWidth = 3, 
                    SymbolFreq = 0, Crop = Yes;

     //  Remove our temporary data sheet, so the next RowCopy has a
     //  clean target.
     Remove DataSheet
	Name = {_TEMP};
}
