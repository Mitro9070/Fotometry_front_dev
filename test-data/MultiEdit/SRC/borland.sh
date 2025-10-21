prototype borland
{
  void Borland_SetRegistry( str key1, str expertname, str dllname, str hotkey );
  void Borland_SetHotKey( str sectionname, int wcmdid, str keycodestr );
  void Borland_KillRegistry(str keyroot, str expertname );
  void Borland_Activate( str prefix, str title );
  int  Borland_GetHwnd( str title );
  int  Borland_AppDisabled( str prefix, int appnum );
  int  Borland_IsAvail();
}

global
{

  int DelphiEnabled "!DelphiEnabled";
	str DelphiPath "~DelphiPath";
	str DelphiHotKey "~DelphiHotKey";
	int DelphiAutoSave "~DelphiAutoSave";

  int BorlandSafetySave "~BorlandSafetySave";
  int Delphi2Enabled "!Delphi2Enabled";
  str Delphi2Path "~Delphi2Path";
  str Delphi2HotKey "~Delphi2HotKey";
  int BorlandTrackProjects "~BorlandTrackProjects";

  int Delphi3Enabled "!Delphi3Enabled";
  str Delphi3Path "~Delphi3Path";
  str Delphi3HotKey "~Delphi3HotKey";

  int CBuilderEnabled "!CBuilderEnabled";
  str CBuilderPath "~CBuilderPath";
  str CBuilderHotKey "~CBuilderHotKey";
}


#define _Delphi1Prefix "!Delphi"
#define _Delphi1Title "Delphi"

#define _Delphi2Prefix "!Delphi2"
#define _Delphi2Title "Delphi 2"

#define _Delphi3Prefix "!Delphi3"
#define _Delphi3Title "Delphi 3"
#define _IvoryTitle "Ivory"

#define _CBuilderPrefix "!CBuilder"
#define _CBuilderTitle  "C++Builder"

#define _mew_ini "Multi-Edit for Windows 7.1"
