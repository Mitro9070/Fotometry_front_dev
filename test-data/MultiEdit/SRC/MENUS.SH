//*******************************************************************************
// Menu Manager Interface
// 7/26/94 2:21PM  Johnp
//*******************************************************************************
Global
{

	int MainMenuHandle    "~MainMenuHandle";
	int WindowMenu        "~WinMenuHandle";
	int FileMenu          "~FileMenuHandle";
	str DefaultMenu       "&DefaultMenu";
}

#DEFINE MENU_Popup  0x0001
#DEFINE MENU_Main   0x0002
#define MENU_InsertAtTop 0x0004

Prototype Menus
{
  int  CreateMenuFromDBEx( str &db, str &name, int flags, int origmenuhandle  );
	int  CreateMenuFromDB( str db, str name, int flags );
	void LoadMenus (str name);
	void MenuEdit  (str name, str bmp, str helplink);
}