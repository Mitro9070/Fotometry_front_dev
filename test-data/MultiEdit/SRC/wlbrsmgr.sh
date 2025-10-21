// WebLair Browser Manager

prototype wlbrsmgr
{
  void WL_ManBrowserUpdate  ();
  void WL_SaveBrowserInfo   ();
  void WL_LoadBrowserInfo   ();
	void WL_SetupBrowser			();

  void _WL_BrowserEvent			( int connect ) ;
}

global
{
  int g_BrowserAutoUpdate   "!WL_BrowserAutoUpdate";
  int g_BrowserToTop        "!WL_BrowserToTop";

	int g_BrowseSetup					"WL_BrowseSetup";
}