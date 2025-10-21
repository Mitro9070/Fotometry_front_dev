#define _fcEventMac		"Fc_EProc"
#define _fcEventSav		"!FcEventSav_"
#define _fcEventMod		"!FcEventMod_"

global {
	str fc_Config_Str;
	str fc_Last_Config;

	int fc_WCmd_Next 		"~fc_wcmd_next";
	int fc_WCmd_Prev 		"~fc_wcmd_prev";
	int fc_WCmd_Help 		"~fc_wcmd_help";
	int fc_WCmd_CDif 		"~fc_WCmd_CDif";
	int g_FcSelWin	 		"!FcSelWin";
}

prototype Fc {
	int FcEnabled( );
/******************************************************************************
	Function: Return TRUE when Fc mode is enabled for the current window.
	Exit    : int
 							True 		- Fc mode enabled
							False		- Fc mode not enabled
********************************************************************( ldh )***/
}
