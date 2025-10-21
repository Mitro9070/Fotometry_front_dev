
#define _wl_FM_TagNames_LowerCase   0x00000001
#define _wl_FM_TagNames_UpperCase   0x00000002
#define _wl_FM_TagNames_ProperCase  0x00000003

#define _wl_FM_Indenting            0x00000004

#define _wl_FM_Attr_formatcase      0x00000300
#define _wl_FM_Attr_LowerCase       0x00000100
#define _wl_FM_Attr_UpperCase       0x00000200
#define _wl_FM_Attr_ProperCase      0x00000300

#define _wl_FM_Wrap_Enabled         0x00010000
#define _wl_FM_Wrap_Break_Tags      0x00020000
#define _wl_FM_Wrap_Total           0x00040000

global
{
  int g_wl_Format_Flags "!WL_Format_Flags";
}


prototype wlformat
{
  int wl_FormatDialog();
  void wl_FormatHtml( int m );
}
