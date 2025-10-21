
#define _maxSize_Bookmark  60


#define _g_GBmGlobal		"!GBookMark_"
#define _g_BmGlobal			"!BookMark_"

#define _bm_Set					0
#define _bm_Get					1
#define _bm_Clear				2

global {
	int g_BookmarkBuf			"!BookmarkBuf";
	int g_GlobalBookmarks	"GlobalBookmarks";

	// Results Window Bookmark list globals
	int g_BookmarkWin		"~BookmarkWin";
	int g_BookmarkTab		"~BookmarkTab";
	int g_BookmarkDlg		"~BookmarkDlg";
	int g_BookmarkCur		"~BookmarkCur";
	int g_BookmarkHide	"#BookmarkHide";
}

prototype Text {
  int RandomMarkDlg( int Type, int GlobalMarks, str HelpCtx );
  int SetRandomMark( int BookMark, int GlobalMarks, str Label );
  int GetRandomMark( int BookMark, int GlobalMarks );
  int ClearRandomMark( int BookMark, int GlobalMarks );
	void BookmarksUpdate( );
}

