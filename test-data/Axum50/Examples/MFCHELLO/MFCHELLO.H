// MfcHello.h : main header file for the MFCHELLO DLL
//

#ifndef __AFXWIN_H__
	#error include 'stdafx.h' before including this file for PCH
#endif

#include "resource.h"		// main symbols

/////////////////////////////////////////////////////////////////////////////
// CMfcHelloApp
// See MfcHello.cpp for the implementation of this class
//

class CMfcHelloApp : public CWinApp
{
public:
	CMfcHelloApp();

// Overrides
	// ClassWizard generated virtual function overrides
	//{{AFX_VIRTUAL(CMfcHelloApp)
	//}}AFX_VIRTUAL

	//{{AFX_MSG(CMfcHelloApp)
		// NOTE - the ClassWizard will add and remove member functions here.
		//    DO NOT EDIT what you see in these blocks of generated code !
	//}}AFX_MSG
	DECLARE_MESSAGE_MAP()
};


/////////////////////////////////////////////////////////////////////////////
