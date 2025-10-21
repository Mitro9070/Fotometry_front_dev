/*
  _KAPLANG.AXS
    Function to create a Kaplan-Meier graph
    [1] Creates a new datasheet called KM_RES and copies x and y
    [2] Performs Kaplan-Meier estimation
    [3] Creates a graph if requested
*/

// Load the function kaplan_meier
#include "_kaplan.axs"   


void kaplan_meier_graph(STRING dsname, FLOATCOL survive, FLOATCOL status )
{

  Create DataSheet 
     Name = km_res.axd;

  CopyCol
     from DataSheet = *dsname
     { survive }
     to DataSheet = KM_RES
     {1};

  CopyCol
     from DataSheet = *dsname
     { status }
     to DataSheet = KM_RES
     {2};


  InsertCol
     at DataSheet = KM_RES
     Column = 3
     NewColName = surviveX
     Description = "Time";

  InsertCol
     at DataSheet = KM_RES
     Column = 4
     NewColName = surviveY
     Description = "Probability";

  InsertCol
     at DataSheet = KM_RES
     Column = 5
     NewColName = censorX
     Description = "Time";

  InsertCol
     at DataSheet = KM_RES
     Column = 6
     NewColName = censorY
     Description = "Probability";

     
  kaplan_meier( survive, status, surviveX, surviveY, censorX, censorY, 0 );


	Create GraphSheet Name= KM_RES.AXG;


	Create LinePlot
		Name = \\KM_RES\1\1
		PlotNumber = 1
		DataSheet = KM_RES
		xColumn = {surviveX}
		yColumn = {surviveY}
		LineStyle = "Solid"
		LineColor = "Blue"
		LineWeight = "3"
		SymbolFreq = 0;

  Modify Axis2dY
     Name = \\KM_RES\1\Axis2dY1
     AxisMin = "0";

  Modify Axis2dX
     Name = \\KM_RES\1\Axis2dX1
     AxisMin = "0";

}

