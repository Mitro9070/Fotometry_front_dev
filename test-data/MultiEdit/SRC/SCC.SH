// $Header: /MeWin32/SH/SCC.SH 4     8/14/97 3:07a Dan $

global {
	int g_SccInit					"~SccInit";
	int g_SccCmtLen				"~SccCmtLen";
	int g_SccCaps					"~SccCaps";

	str g_SccServer				"~SccServer";
	str g_SccPkg					"~SccPkg";
	str g_SccUser					"~SccUser";
	str g_SccProject			"!SccProject";
	str g_SccAuxProjPath	"!SccAuxProjPath";
	str g_SccLUT					"!SccLUT";
	str g_SccCfg					"!SccCfg";
}

prototype Scc {
	int SccConfigure( );

	int SccFileOut( str FName, str Project );
/******************************************************************************
	Function: Check if FName is still checked out of Project

	Entry   : str FName     - The work file name
						str Project		- The SCC Project

	Exit    : int
							false				- File is not check out
							true				- File is still checked out
 *******************************************************************( ldh )***/
}
