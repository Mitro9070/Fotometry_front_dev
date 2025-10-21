macro_file Java;
/******************************************************************************
														 Multi-Edit Macro File
															 08-Dec-97  12:32

	Function: Language support macros for the Java languages

		Use the macros in C.S except for the following:

		JavaFindTag				- Generate language specific tags

	Author  : Dan Hughes

	$Header: /MeWin32/Src/java.s 1     12/09/97 2:37p Dan $

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/

#include MeTags.sh
#include RegExp.sh

#ifdef _Debug_
	#include MsgLog.sh
#endif

str JavaFindTag(
		int Tag			= Parse_Int( "/TAG=", MParm_Str ),
		int SrchFwd	= Parse_Int( "/F=", MParm_Str ),
		str ParmStr	= MParm_Str
		) trans2
/******************************************************************************
															 Multi-Edit Macro
															 08-Dec-97  12:32

	Function: Scans for CMAC funtions.
	Entry   : int tag       - When TRUE will scan and tag functions, else
														will return the next/previous function.     (/TAG=)
						int srchFwd   - TRUE to search for next function else search for
														previous function														(/F=)
						str parmStr   - Additional parameters

	Exit    : str ( return_str )  The found function name
	Author  : Dan Hughes

 	^(<b0>(public )@(abstract )@(class)|(interface) <a># )|(<b1><a>#<b1>[^=.(]@<a>\()

							 Copyright (C) 1997 by American Cybernectics, Inc.
 *******************************************************************( ldh )***/
{
	int SavRefresh = Refresh;
	int SrchDir 	 = _backward;
	int Found;
	int Jx;

	str	TStr;
	str	Object[ 40 ];
	str	TagId[ 100 ];
//	str FindStr = "<TagJava>";
	str FindStr;

	FindStr = "^" +
						"(<b0>(public )@(abstract )@(class)|(interface) <a># )|" +
						"(<b1><a>#<b1>[^=.(]@<a>\\()";

	Refresh = false;
	FindStr = ReTranslate( FindStr, 1 );
	if ( Tag ) {
		Tof;
		SrchDir = 0;
		while ( true ) {
			call Do_Search;
			if ( Found ) {
				TagShowProgress( C_Line );
				TagAddTag( TagId, Object, TStr );
				Eol;
			}
			else {
				break;
			}
		}
	}
	else {
		if ( SrchFwd ) {
			SrchDir = 0;
		}
		call Do_Search;
	}
	Refresh = SavRefresh;
	return ( Return_Str = TagId );


	// **** Internal routines ****

Do_Search:
	if ( Found = Find_Text( FindStr, 0, SrchDir | _regExp ) ) {
		TStr = Found_Str;
		Expand_Tabs( TStr, Jx );
		Goto_Col( C_Col + Svl( TStr ) );
		Left;
		Word_Left;
		Mark_Pos;
		TagId = Get_Word( " \t\xFF(" );
		Goto_Mark;
		Left;
		Word_Left;
		Object = Get_Word( " \t\xFF" );
		switch ( lower( Object ) ) {
			case "new" :
			case "return" :
				Eol;
				goto Do_Search;
				break;
		}
		First_Word;
		TStr = Copy( Get_Line( ), C_Col, 255 );
	}
	ret;

}  // JavaFindTag

