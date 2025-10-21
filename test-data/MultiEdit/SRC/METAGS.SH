// $Header: /MEWIN32/SH/METAGS.SH 2     12/08/97 4:07p Johnp $

#define _DB_METAGS_PAGE		"MULTITAGS.CFG"
#define _DB_METAGS_HDR		"MULTITAGS.HDR"

#define EV_DIALECTS		".CLI.DBA.ARA.FXP.FXW.DBW.FXW.FIV.VIS.DB5.DBF."
#define XBASE_LANGS 	" DBASE XBASE CLIPPER EVOLVE "

#define _TAG_FNAME_GLOB		 "!MT_F_"


global {
	int g_h_tag_list 		"!mt_h_tag_list";
	int g_h_file_list  	"!mt_h_file_list";
	int g_h_view_win 		"!mt_h_view_win";
	int g_h_cur_focus 	"!mt_h_cur_focus";
	int g_h_main_dlg 		"!mt_h_main_dlg";
	int g_list_win_id 	"!mt_list_win_id";
	int g_h_path 				"!mt_h_path";
	int g_h_line 				"!mt_h_line";
	int g_h_file 				"!mt_h_file";
	int g_h_list 				"!mt_h_list";
  int g_was_maximized "!mt_was_maximized";
	int g_TagWin				"!mt_tag_win";
	int g_TagAdded			"!mt_tag_added";

  str g_tag_language 	"!mt_tag_language";
	str g_tag_config		"!mt_config";
	str g_tag_tagfile		"!mt_tagfile";
	str g_TagPath				"TagPath";
}


prototype MeTags {
	void TagAddTag( str TagId, str TagObject, str TagStr );
/******************************************************************************
	Function: Add the passed tag information to the current tag file.
	Entry   : `entry`
	Author  : Dan Hughes
********************************************************************( ldh )***/

	void TagShowProgress( int lineNo );
/******************************************************************************
	Function: `description`
	Entry   : `entry`
	Exit    : `exit`
	Author  : Dan Hughes
********************************************************************( ldh )***/
}