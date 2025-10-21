

prototype ResWin {
  int RwCreate();
  int RwAddDlg( str Name, int Flags, str Parms );
  void RwRemoveDlg( int Id );
  void RwShow( int Sm, int TabNum );
  void RwRestore( );
  void RwStatus( int Remove );
}

#define _rws_Select     -1
#define _rws_Show       1
#define _rws_Hide       0
#define _rws_Toggle     2
#define _rws_Activate   4

// Results window action constants
#define _rwa_None				0
#define _rwa_AddTab			1
#define _rwa_DelTab			2
#define _rwa_SelTab     3

global
{
  int g_RWDlg           "~RWDlg";
  int g_RWTabIdCount    "~RWTabIdCOunt";
  int g_InChildsize     "~RWInChildSize";
  int g_RWShow          "RWShow";
  int g_RWCurrentTab    "RWCurrentTab";
  int g_RWMaximized      "RWMaximized";

  int g_RWCollapseTab   "~RWCollapseTab";
}
