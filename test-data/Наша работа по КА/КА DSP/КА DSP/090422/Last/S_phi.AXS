CurrentDS ALL_DSP0904;
FloatCol T,Mag,phi,mag1;
Float P,T0;
T0=1; P=0.05;
phi=(T-T0)/P-trunc((T-T0)/P);
mag1=mag;
Sort
	from DataSheet = ALL_DSP0904
	Columns = {phi,mag1}
	to DataSheet = ALL_DSP0904
	StartColumn = phi
	AscendingBy = {phi};
Create LinePlot
	PlotNumber = 1
	DataSheet = ALL_DSP0904
	xColumn = {phi}
	yColumn = {mag1}
	RelativeAxisX = 1
	RelativeAxisY = 1
	RelativePlane = 1
	Hide = No
	Crop = Yes
	LineStyle = "None"
	LineColor = "Red"
	LineWeight = "1"
	BreakForMissings = No
	BreakAtSymbols = Yes
	SymbolStyle = "Circle, Solid"
	SymbolColor = "Blue"
	SymbolHeight = 0.1
	SymbolLineWeight = "1/2"
	SymbolFreq = 1
	Rows = {ALL}
	SortType = "None"
	SmoothingType = "None"
	NumOutputPoints = 100
	InitialSlope = "Auto"
	FinalSlope = "Auto"
	NumIterations = 0
	PcntPointsToUse = 50
	ConnectLineType = "Direct"
	UseTextAsSymbol = No
	VarySymbolText = "Specified Text"
	SymbolTextDataSheet = ALL_DSP0904
	Font = "Arial"
	Bold = No
	Italics = No
	Underline = No
