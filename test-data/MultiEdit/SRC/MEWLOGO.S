macro_file MewLogo;
/******************************************************************************
														 Multi-Edit Macro File
															 01-May-97  13:19

	Function: Multi-Edit Splash Screen/About dialog
	Author  :

	$Header: /MEWIN32/SRC/MEWLOGO.S 11    3/05/98 4:01p Johnp $

							 Copyright (C) 1998 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
#include Win32.sh
#include Messages.sh
#include MewLib32.sh
#include MewLogo.sh
#include Mew.sh
#include Mew_Dlgs.sh

#ifdef MewDemo
	#define MewLogo_Title "Demo Version " + Version + ""
#else
	#define MewLogo_Title "Version " + Version + ""
#endif

global {
  int MewLogo_Window    "~MewLogo_Window";
  int MewLogo_Bmp       "~MewLogo_Bmp";
  int MewLogo_Res       "~MewLogo_Res";
  int MewLogo_Offset    "~MewLogo_Offset";
}

void MewLogo( int M = Parse_Int( "/M=", MParm_Str ) )
/******************************************************************************
															 Multi-Edit Macro
															 01-May-97  13:17

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	struct TMsg Msg;

	switch ( M ) {
		case 0 :

			int Parm_Number = 1;

			str TStr;

			while ( Parm_Number <= Param_Count  ) {
				TStr = Caps( Param_Str( Parm_Number ) );
				if ( ( TStr == "-NOSPLASH" ) || ( TStr == "/NOSPLASH" ) ) {
			 		g_NoSplash = true;
				}
				++Parm_Number;
			}
			if ( g_NoSplash ) {
				return ( );
			}

		case 2 :

			str Title;

			int X = 0,
					Y = 0,
					KWin = 0;
			int Main_Dlg;

			if ( M != 2 ) {
        Main_Dlg = Create_Mew_DlgEx( "", 0, ws_popup, X, Y, Frame_Handle,
									 		dlg_NoSize | dlg_NoCenter | dlg_NoParDisable );
				MewLogo_Offset = 0;
			}
			else {
        Main_Dlg = Create_Mew_DlgEx( "About Multi-Edit for Windows", ws_ex_toolwindow | ws_ex_controlparent, ws_sysmenu, X, Y, Frame_Handle,
									 		dlg_NoSize | dlg_NoCenter | dlg_NoParDisable );
				MewLogo_Offset = 1;
			}

			// Get the size of the bitmap
			int tbh,
					DC;

			struct TBitmap TB;

			DC = GetDC( Frame_Handle );
      MewLogo_Bmp = LoadBitmap( App_Handle, "LOGO256X" );

			SelectObject( DC, MewLogo_Bmp );

		#ifdef _Mew32_
			GetObject( MewLogo_Bmp, 24, &TB );
		#else
			GetObject( MewLogo_Bmp, 14, &TB );
		#endif

			ReleaseDC( Frame_Handle, DC );
      MewLogo_Res = LoadResource(
											App_Handle,
											FindResourceP( App_Handle, "LOGO256X", rt_Bitmap )
											);

      DeleteObject( MewLogo_Bmp );
      MewLogo_Bmp = 0;

			// Create a dummy static frame for sizing
			int TH = Create_Mew_Ctrl(
						 	 		"STATIC",
									"",
									ws_Visible | ss_GrayFrame,
									MewLogo_Offset,
									MewLogo_Offset * 4,
									TB.BMWidth - 1 + MewLogo_Offset,
									TB.BMHeight - 1 + MewLogo_Offset,
									Main_Dlg,
									111,
									App_Handle,
									0
									);

			int line_height, font_height, font_width, dfont;

			Get_Mew_Dlg_Metrics( Main_Dlg, line_height, font_height, font_width,
					dfont );


			// Size the dialog using the dummy static frame
			Auto_Size_Mew_Dlg( Main_Dlg, 0, 0 );
			Center_Mew_Dlg( Main_Dlg, TRUE );

			// Kill the dummy static frame
			DestroyWindow( TH );

			// Initiate the window proc
			SubClass_With_Macro( Main_Dlg, "MewLogoProc", "" );

			MewLogo_Window = Main_Dlg;

			// Display the window
			ShowWindow( Main_Dlg, sw_ShowNormal );

			if ( M == 2 ) {
				call MLoop;
				BringWindowToTop( KWin );
				SetFocus( KWin );

			 KLoop:
				if ( GetMessage( &Msg, 0, 0, 0 ) ) {
          if ( ( Msg.Message == wm_Mew_DlgReturn ) &&
							( Msg.hWnd == Frame_Handle ) )
					{
						switch ( Msg.WParam & 0xffff ) {
							case 999 :
							case 1 :
							case 2 :
							case 100 :
							case 1001 :
								goto KDone;
						}
					}
					else
				  {
						switch ( msg.message ) {
							case wm_syskeydown :
							case wm_keydown :
							goto kDone;
								break;
						}


					}
					if ( !IsDialogMessage( Main_Dlg, &Msg ) ) {
						TranslateMessage( &Msg );
						DispatchMessage( &Msg );
					}
				}
				goto KLoop;

			KDone:
				Destroy_Mew_Dlg( MewLogo_Window );
				MewLogo_Window = 0;
			}
			else {
				call MLoop;
			}
			break;

		case 3 :
			if ( MewLogo_Window != 0 ) {
//        ProcessMsgQueue(10);
				SendMessage( MewLogo_Window, wm_MewLogo_Text, 0, 0 );
			}
			break;

		case 1 :
			if ( MewLogo_Window != 0 ) {
				Destroy_Mew_Dlg( MewLogo_Window );
				MewLogo_Window = 0;
			}
			break;
	}
	return ( );


MLoop:

	int Jx = 10;

	while ( Jx ) {
		--Jx;
		if ( PeekMessage( &Msg, 0, 0, 0, pm_Remove ) ) {
			TranslateMessage( &Msg );
			DispatchMessage( &Msg );
		}
		else {
			Jx = 0;
		}
	}
	ret;

}  // MewLogo


int MewLogoProc(
		int &RetVal,
		int Window,
		int Message,
		int WParam,
		int LParam,
		str Parms
		) no_break
/******************************************************************************
															 Multi-Edit Macro
															 01-May-97  00:55

	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  :

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int Result = 0;

	struct TRect 	 			TR;
	struct TPaintStruct PI;

	switch ( Message ) {

		case wm_Destroy :
      if ( MewLogo_Bmp || MewLogo_Res ) {
        if ( MewLogo_Bmp ) {
          DeleteObject( MewLogo_Bmp );
				}
        MewLogo_Res = 0;
				MewLogo_Bmp = 0;
				MewLogo_Offset = 0;
				MewLogo_Window = 0;
			}
			break;

		case wm_MewLogo_Text :
			call Set_Tr;
			InvalidateRect( Window, &TR, false );
			UpdateWindow( Window );
			break;

		case wm_rbuttondown:
		case wm_lbuttondown:
			PostMessage( frame_handle,  wm_Mew_DlgReturn,1,0);
			result=1;
			break;

		case wm_Paint :
			BeginPaint( Window, &PI );
			if ( !( ( PI.Top == 0 ) && ( PI.Bottom == 0 ) && ( PI.Left == 0 ) &&
					( PI.Right  == 0 ) ) )
			{
        if ( MewLogo_Res ) {
					DrawBitmap256( PI.hDC, MewLogo_Res, MewLogo_Offset, MewLogo_Offset * 4, 0 );
				}
				call Draw_Logo_Text;
			}
			EndPaint( Window, &PI);
			Result = 1;
			break;
	}
	return ( Result );


Set_Tr:
	TR.Left 	= 235;
	TR.Top 		= 70;
	TR.Right 	= 415;
	TR.Bottom = tr.top + 80;
	ret;


Draw_Logo_Text:
	call Set_Tr;
//	SelectObject( PI.hDC, GetDialogFont );
	SetBkMode( PI.hDC, transparent );
//	SetTextColor( PI.hDC, GetSysColor( color_BtnHighlight ) );
//	DrawText( PI.hDC, MewLogo_Title, -1, &TR, dt_Center | dt_WordBreak );
//	TR.Left = 237;
//	TR.Top 	= 14 + _top;
//	SetTextColor( PI.hDC, GetSysColor( color_BtnShadow ) );
//	DrawText( PI.hDC, MewLogo_Title, -1, &TR, dt_Center | dt_WordBreak );
//	TR.Left = 236;
//	TR.Top 	= 13 + _top;
	SetTextColor( PI.hDC, GetSysColor( color_BtnText ) );

	str TStr[ 128 ] = MewLogo_Title + "\n\r\n\r";

	if ( max_User_Count == 255 ) {
		TStr += "Unlimited License";
	}
	else {
		TStr += "Licensed users: " + str( max_User_Count );
	}
	if ( Global_Str( '@ME_SERIAL#' ) != "" ) {
		TStr += "\n\rsn: " + Global_Str( '@ME_SERIAL#' );
	}
	if ( User_Id != "" ) {
		TStr += "\n\rUser ID:  " + User_Id;
	}

	TStr += Global_Str( "!LOGO_EXTRA_TEXT" );

	DrawText( PI.hDC, TStr, -1, &TR, dt_Center | dt_WordBreak );

	tr.left = 235;
	tr.top = 205;
	tr.bottom=230;

	DrawText(PI.hDC, "Copyright 1998 by", -1, &TR, dt_Center );

	ret;

}  // MewLogoProc