//
// Dll Imports for MewDialogs Dll
//
//
#ifndef dlg_NoSize
	#define dlg_NoSize          0x00000001
	#define dlg_NoCenter        0x00000002
	#define dlg_ScreenCenter    0x00000004
	#define dlg_NoParDisable    0x00000008
	#define dlg_Template        0x00000010
	#define dlg_Modeless        0x00010000
	#define dlg_TabSubDlg			0x00020000
  #define dlg_NoShow        0x00040000
#endif

import dWord   Create_Mew_Dlg(
		AsciiZ 	Title,
		AsciiZ	HelpStr,
		HWnd		Frame_Handle,
		DWord 	Flags
		) MewLib32 "Create_Mew_Dlg";        // 102

import dWord   Create_Mew_DlgEx(
		AsciiZ 	Title,
    DWord   exStyle,
		DWord 	Style,
		int			X,
		int			Y,
		HWnd 		Parent,
		DWord 	Flags
		) MewLib32 "Create_Mew_DlgEx";      // 108

import dWord   Create_Mew_Ctrl(
		AsciiZ	ClassName,
		AsciiZ 	WindowName,
		DWord 	Style,
		int 		X,
		int 		Y,
		int 		Width,
		int 		Height,
		HWnd 		WndParent,
		HMenu		Menu,
		THandle	Instance,
		Byte 		Mode
		) MewLib32 "Create_Mew_Ctrl";       // 103

import dWord   Create_Mew_Ctrl_Ex(
		AsciiZ	ClassName,
		AsciiZ 	WindowName,
    DWord 	Style,
		DWord 	Ex_Style,
		int 		X,
		int 		Y,
		int 		Width,
		int 		Height,
		HWnd 		WndParent,
		HMenu		Menu,
		THandle	Instance,
		Byte 		mode
		) MewLib32 "Create_Mew_Ctrl_Ex";    // 114

import dWord   CreateMewCtrlInt(
		AsciiZ	ClassName,
		DWord 	WindowName,
		DWord 	Style,
		int 		X,
		int 		Y,
		int 		Width,
		int 		Height,
		HWnd 		WndParent,
		HMenu		Menu,
		THandle	Instance,
		Byte 		mode
    ) MEWLIB32 "Create_Mew_Ctrl";           // 103


import void 	Get_Mew_Dlg_Metrics(
		HWnd 		Dlg,
		*Word 	LH,
		*Word 	FH,
		*Word 	FW,
		*Word 	DF
		) MewLib32 "Get_Mew_Dlg_Metrics";   // 104

import void		Destroy_Mew_Dlg( HWnd Window )
		MewLib32 "Destroy_Mew_Dlg"; 				// 105

import void Auto_Size_Mew_Dlg( HWnd Dlg, Word XPad, Word YPad )
		MewLib32 "Auto_Size_Mew_Dlg"; 			// 106

import void	Center_Mew_Dlg( HWnd Dlg, Bool ScreenCenter )
		MewLib32 "Center_Mew_Dlg"; 					// 110

import HFont 	GetDialogFont( )
		MewLib32 "Get_Mew_Dlg_Font"; 				// 112

import void 	SetDialogFont(
		AsciiZ	Name,
		int 		CharSize,
		int 		CharWeight,
		int 		CharSet
		) MewLib32 "SetDialogFont"; 				// 113