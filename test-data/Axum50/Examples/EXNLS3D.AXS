/* EXNLS3D.AXS
 This history file will estimate and draw a 3d nonlinear curve fit.
 It contains the following steps:
    (1) A user defined function is written.
    (2) The data sheet with the data to use in the estimation is loaded
          and modified for nonlinear curve fitting.
    (3) Nonlinear curve fitting is performed.
    (4) Columns of x and y are created for the computation of 
          predicted values.
    (5) A column of predicted z values is computed using the user-defined
          function.
    (6) A graph is created with a surface plot and scatter plot.
    (7) Titles are specified.
    (8) The graph is viewed.
*/
       
// (1) Create a user defined function describing the model

FLOATCOL nls3dfn( FLOATCOL p, FLOATCOL x, FLOATCOL y)
{
    return ( p[1] * cos(p[2]*x*y) * cos(p[3]*x - p[4]*y) );
  
}

// (2) Load the data sheet with the x, y, and z data

LoadDS EXNLS3D.AXD, DataSheet = EXNLS3D;

// Insert a column called "p" to store the inital values

InsertCol at Column = 4, NewColName = p;

// Specify the initial values for the parameter estimates

p[1] = 1;
p[2] = 1;
p[3] = 1;
p[4] = 1;

// (3) Call the Nonlinear curve fitting command

NonLinLS DataSheet = exnls3d, 
         DependentVariable = z, 
         Model = {@nls3dfn(p, x, y)}, 
         Parameters = {a, b, c, d}, 
         OutputDS = nl3dres, 
         ObjectiveFunctionTolerance = Auto, 
         OutputIterationToScreen = Yes; 

// Make EXNLS3D the current data sheet and update the parameters

CurrentDS EXNLS3D;
p = nl3dres\z_PARMS;

// (4) Create columns of x and y over the relevant range.
//     The x and y columns are appropriate for a gridded surface.

// A sequence of 41 values, starting at -2, with increment of .1.
// The sequence is repeated 41 times.

x_pred = addseq(41, -2, 0.1,  41);

// A sequence of 41 values, starting at -2, with increment of .1.
// Each value is repeated 41 times.

y_pred = addseq(41, -2, 0.1, -41);

// Compute the predicted values using the user defined function

z_pred = nls3dfn(p, x_pred, y_pred);

//  (6)  Create a graph with a surface plot and scatter plot.

CreateGraph Graph = exnls3d;

Create SurfacePlot
	Name = \\GS1\1\2
	PlotNumber = 1
	DataSheet = EXNLS3D
	Hide = No
	Crop = No
	DrawMesh = No
	FillSurface = Yes
	LineStyle = "Dots"
	TopColor = "Blue"
	BottomColor = "Blue"
	LineWeight = "1"
	DrawBottom = No
	DrawTop = No
	HiddenLineRemoval = No
	FillColor = "Lt Magenta"
	UseColorColumn = No
	ColorDataSheet = EXNLS3D
	FillMethod = "Bands"
	BaseLineStyle = "None"
	BaseLineColor = "Black"
	BaseLineWeight = "Hairline"
	NumXDataGrids = "Auto"
	NumXOutputGrids = "DataGrid "
	XMinimum = "Auto"
	XMaximum = "Auto"
	NumYDataGrids = "Auto"
	NumYOutputGrids = "DataGrid "
	YMinimum = "Auto"
	YMaximum = "Auto"
	ZMinimum = "Auto"
	ZMaximum = "Auto"
	GridData = "Auto"
	WeightedAvg = No
	DrawBars = No
	BarXWidth = 0.9
	BarYWidth = 0.9;

Create Line3DPlot
	Name = \\GS1\1\1
	PlotNumber = 1
	DataSheet = EXNLS3D
	Hide = No
	Crop = No
	LineStyle = "None"
	LineColor = "Red"
	LineWeight = "1"
	BreakForMissings = No
	BreakAtSymbols = No
	SymbolStyle = "Circle, Empty"
	SymbolColor = "Blue"
	SymbolHeight = 0.15
	SymbolLineWeight = "1/2"
	SymbolFreq = 1
	DropLineStyle = "None"
	DropLineColor = "Black"
	DropLineWeight = "Hairline"
	BaseLineLevel = 0
	RegressionPlane = No
	NumXGrids = "Auto"
	NumYGrids = "Auto"
	PlaneLineStyle = "Solid"
	PlaneLineColor = "Black"
	PlaneLineWeight = "Hairline";

Modify Line3DPlot
	Name = \\GS1\1\1
	xColumn = {X_PRED}
	yColumn = {Y_PRED}
	zColumn = {Z_PRED};

Modify SurfacePlot
	Name = \\GS1\1\2
	xColumn = {x}
	yColumn = {y}
	zColumn = {z};

// (7)  Specify the titles for the graph

SetTitleSpecs Title = "3D Nonlinear Curve Fitting";
SetXTitleSpecs Title = "X Values";
SetYTitleSpecs Title = "Y Values";
SetZTitleSpecs Title = "Actual and Predicted Z Values";
