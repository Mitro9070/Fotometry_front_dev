// WebLair Url Manager

prototype wlurlmgr
{
  void WL_URLDatabase(  int url_insert,  // "/UI="
                        int parentdlg,   // "/DLGHANDLE="
                        int id          // "/ID="
                     );
  void WL_EditAnchor ( str searchanchor, str newanchor);
}

global
{
  int g_hURLMgmtDlg   '~hURLMgmtDlg';   // window handle for the URL manager dialog
}
