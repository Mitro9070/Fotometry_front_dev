// $Header: /MeWin32/SH/remote.sh 2     10/13/97 4:12p Dan $

// Remote
#define _rf_Activate		0x0001
#define _rf_TopAsRow		0x0002
#define _rf_NoPosOnOne	0x0004

#define _rpaf_UseIni		0x0001
#define _rpaf_MenuCmd		0x0002

#define _rem_IniFile		"MeAddon.ini"

#ifdef _Mew32_
	#define _pfs_Mew			"Mew32"
	#define _mew_Exe			"Mew32.exe"
	#define _mew_Class		"MewMain32"
#else
	#define _pfs_Mew			"Mew"
	#define _mew_Exe			"Mew.exe"
	#define _mew_Class		"MewMain"
#endif

#define _pfk_AppClass		"AppClass"
#define _pfk_Path       "Path"
#define _pfk_Version		"Version"
#define _pfk_DdeService	"DdeService"

#define _pfk_MewExe			"MewExe"
#define _pfk_MewOptions "MewOptions"
#define _pkd_Enabled		"Enabled"
#define _pfk_Shutdown		"Shutdown"
#define _pfk_TrackPrj		"TrackPrj"
#define _pfk_Hotkey			"Hotkey"
#define _pfk_HotkeyStr	"HotkeyStr"

#define _mew_DdeService	"Multi-Edit"
#define _mew_Options		"/NR"


global {
  str g_SavReturn_Str;
}

prototype Remote {
	void RemReloadFile( str FName, int Line, int Col, int Top, int Flags );
  void RemReloadFileEx( str FName, str VName, int Line, int Col, int Top, int Flags );
	void RemGetFileInfo( str Gn, str Fn, int Flags );
	void RemGetActiveFile( str Gn );
	void RemActivate( );
	void RemShowMsg( );
  void RemProgActivate( str ClassName, str Program, int Flags );
  void RemRemoveFile( str fn, int flags );
}
