// $HEADER: $

#define BROWSE_NAME   "!BROWSER_DDE_NAME_"
#define BROWSE_PATH   "!BROWSER_PATH_"
#define BROWSE_ACTIVE "!BROWSER_ACTIVE_"

#define INTERNET_EXPLORER   "IEXPLORE"
#define NETSCAPE_NAVIGATOR  "NETSCAPE"
#define MOSAIC              "MOSAIC"


global
{
  int g_wl_BrowserAvail "!G_WL_BROWSER_AVAIL";
}

struct NW_LISTS
{
  int w_id[128];
}

prototype Webrowse
{
    int   Webrowse_NS_Version ( int browse_index, int connect);
    str   Webrowse_Version    ( int browse_index, int connect);
    int   Webrowse_OpenURL    ( int browse_index, int connect, int nw_id, str url);
    int   Webrowse_ShowFile   ( int browse_index, int connect, int nw_id, str name);
    int   Webrowse_GetWindows ( int browse_index, int connect, struct NW_LISTS nw_ids);
    int   Webrowse_Activate   ( int browse_index, int connect, int nw_id);
    int   Webrowse_GetURL     ( int browse_index, int connect, int nw_id, str &url, str &title);
    int   Webrowse_ReloadURL  ( int browse_index, int connect, int nw_id);
    int   Webrowse_UpdateURL  ( int browse_index, int connect, int nw_id, str url, int flag);
    int   Webrowse_ToTop      ( int browse_index, int connect, int nw_id );
    void  Webrowse_Exit       ( int browse_index);
}