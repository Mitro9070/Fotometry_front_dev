macro_file VcsChk;
/******************************************************************************
														 Multi-Edit Macro File
															 10-Jul-97  02:23

	Function: Check if VCS support enabled.
	Author  : Dan Hughes

	$Header: /MeWin32/Src/VCSCHK.S 4     7/30/97 12:21a Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include Vcs.sh
#include Scc.sh
#include MewScc32.sh


macro VcsStartup( )
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  02:23

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( vcsEnable == true ) {
		Rm( "VCS^VcsRestore" );
	}
}  // VcsStartup

int VcsDisabled( )
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  02:24

	Function: Returns True if the VCS support is disabled.

	Exit    : int
							True          - VCS support disabled
							False         - VCS support enabled

	Globals : gint !vcsEnable - True if VCS support is enabled.

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	return ( vcsEnable == false );

}  // VcsDisabled

int VcsNoPkg( )
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  02:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = ( vcsEnable == false );

	str Cmd = Parse_Str( "/C=", MParm_Str );

	if ( Result == false ) {
		Result = ( ( vcsId == "" ) || ( vcsId == "NONE" ) );
		if ( Result == false ) {
			if ( vcsId == "SCC" ) {
				switch ( Caps( Cmd ) ) {
					case "DARC" :
						Result = true;
						break;

					case "LIST" :
						Result = ( g_SccCaps & scc_cap_History ) == 0;
						break;

					case "PROPERTY" :
						Result = ( g_SccCaps & scc_cap_Properties ) == 0;
						break;
				}
			}
			else {
				if ( Cmd == "PROPERTY" ) {
					Result = true;
				}
			}
		}
	}
	return ( Result );

}  // VcsNoPkg

int vcsNoIAct( )
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  02:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = ( vcsEnable == false );

	if ( Result == false ) {
		if ( vcsId != "SCC" ) {
			Result = ( _menu_CmdL == "" );
		}
	}
	return ( Result );

}  // VcsNoIAct

int VcsNoLogin( )
/******************************************************************************
															 Multi-Edit Macro
															 10-Jul-97  02:24

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = ( vcsEnable == false );

	if ( Result == false ) {
		Result = ( vcsDoLogin == false );
	}
	return ( Result );

}  // VcsNoLogin
