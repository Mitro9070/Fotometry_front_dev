macro_file DdeMew;
/******************************************************************************
														 Multi-Edit Macro File
															 13-Aug-97  01:19

	Function: Dde Client support macros
	Author  : Dan Hughes

	$Header: /MeWin32/Src/DdeMew.s 3     3/09/98 10:48a Johnp $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
#ifdef _Mew32_
	#include Win32.sh
#else
	#include Windows.sh
#endif

#include Ddeml.sh
#include WinExec.sh
#include DdeMew.sh

#ifdef _Debug_
  #include MsgLog.sh
#endif

int DdeMewConnect(
	str Service,
	str Topic,
	str CmdLine,
	int ExecFlags,
	int &Started
	)
/******************************************************************************
															 Multi-Edit Macro
															 13-Aug-97  01:20

	Function: Open an DDE client connection to the DDE server Service.

	Entry   : str Service			- The name of the DDE Server to connect to.
						str Topic				- The topic to open.
						str CmdLine			- A command line to execute to start server if the
 															DDE connection fails.  If blank server is not
															started.
						int ExecFlags		- The ExecProg flags to use when running CmdLine.
						int Started			- A variable that will be "true" if server started
															otherwise "false".

	Exit    : int							- Conv handle if connection successful otherwise 0

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Conv;
	int Connect = Length( CmdLine );
  int Inst    = GetDdeInstance( );

  struct TMsg Msg;

  HSz		HService = DdeCreateStringHandle( Inst, Service, cp_WinAnsi );
  HSz   HTopic	 = DdeCreateStringHandle( Inst, Topic, cp_WinAnsi );

  HConv Conv;

  Started = false;
  Conv 		= DdeConnect( Inst, HService, HTopic, 0 );
  if ( ( Conv == 0 ) && ( Connect != 0 ) ) {

    int Rc = ExecProg( CmdLine, "", "", "", ExecFlags );

    if ( Rc != _exec_Error ) {
			Started = True;

      int End = GetTickCount( ) + waitTime;
      int Loop;

      while ( true ) {
        Conv = DdeConnect( Inst, HService, HTopic, 0 );
        Loop = GetTickCount( );
        if ( ( Conv != 0 ) || ( Loop > End ) ) {
          break;
        }
        while ( PeekMessage( &Msg, 0, 0, 0, pm_Remove ) ) {
          TranslateMessage( &Msg );
          DispatchMessage( &Msg );
        }
      }
    }
  }
  DdeFreeStringHandle( Inst, HTopic );
  DdeFreeStringHandle( Inst, HService );

	return ( Conv );

}  // DdeMewConnect

void DdeMewDisconnect( int Conv )
/******************************************************************************
															 Multi-Edit Macro
															 13-Aug-97  01:33

	Function: Disconnect from DDE server connected by handle Conv.

	Entry   : int Conv		- A DDE connection handle

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	if ( Conv ) {
		DdeDisconnect( Conv );
	}
}  // DdeMewDisconnect

void DdeMewExecute( int Conv, str Command )
/******************************************************************************
															 Multi-Edit Macro
															 13-Aug-97  01:31

	Function: Execute DDE command.

	Entry   : int Conv			- A DDE connection handle
						str Commnad		- Command to execute

	Author  : Dan Hughes

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	HDdeData	HData;
  int       Len   = Length( Command );

  if ( Conv && Len ) {
    HData = DdeClientTransactionZ( Command, Len + 1, Conv, 0, cf_Text,
            xtyp_Execute, 300000, 0 );
	}
}  // DdeMewExecute


void TlibDde( )
/******************************************************************************
                               Multi-Edit Macro
                               13-Aug-97  02:22

  Function: Sample of how to use the DDE client support macros to talk to TLIB
						for Windows DDE server.

  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Conv;
  int Started;

  Conv = DdeMewConnect( "WTLIB16", "frmMain", "E:\\TLIB\\WTLIB16.EXE -L",
         _ep_Flags_DontWait, Started );
  if ( Conv ) {
    DdeMewExecute( Conv, "CD E:\\TLIB\\" );
    DdeMewExecute( Conv, "CONFIG" );
    DdeMewDisconnect( Conv );
  }

}  // TlibDde

void MsInDde( )
/******************************************************************************
                               Multi-Edit Macro
                               13-Aug-97  02:22

  Function: Sample of how to use the DDE client support macros to talk to
						Microsoft Development Studio to show a Visual C++ help page.

  Author  : Dan Hughes

               Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
  int Conv;
  int Started;

  Conv = DdeMewConnect( "MSIN", "vcbks40.mvb", "F:\\MSDEV\\bin\\Msdev.exe",
         _ep_Flags_DontWait, Started );
  if ( Conv ) {
    DdeMewExecute( Conv, "KeywordLookup(`SetDlgItemText')" );
    DdeMewDisconnect( Conv );
  }
}  // MsInDde
