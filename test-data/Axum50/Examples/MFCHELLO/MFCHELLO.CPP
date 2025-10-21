// MfcHello.cpp : Defines the initialization routines for the DLL.
//

#include "stdafx.h"
#include "MfcHello.h"

#ifdef _DEBUG
#define new DEBUG_NEW
#undef THIS_FILE
static char THIS_FILE[] = __FILE__;
#endif

/////////////////////////////////////////////////////////////////////////////
// CMfcHelloApp

BEGIN_MESSAGE_MAP(CMfcHelloApp, CWinApp)
	//{{AFX_MSG_MAP(CMfcHelloApp)
		// NOTE - the ClassWizard will add and remove mapping macros here.
		//    DO NOT EDIT what you see in these blocks of generated code!
	//}}AFX_MSG_MAP
END_MESSAGE_MAP()

/////////////////////////////////////////////////////////////////////////////
// CMfcHelloApp construction

CMfcHelloApp::CMfcHelloApp()
{
	// TODO: add construction code here,
	// Place all significant initialization in InitInstance
}

/////////////////////////////////////////////////////////////////////////////
// The one and only CMfcHelloApp object

CMfcHelloApp theApp;


//****************************************************************************
// Hello() is the only one function manually added to this project (MfcHello). 
// The rest was created by AppWizard(VC++4.1).

// Steps to create MfcHello.dll.
//
// 1. Run AppWizard to produce MfcHello project.  Select new from the Developer 
//    Studio's File menu, and then choose Project Workspace. 
//	  Choose MFC AppWizard(dll), and enter MfcHello for project name.
//	  Click Create... 
//    The dialog box "MFC AppWizard -Step 1 of 1" should appear.
//
// 2. Select Regular DLL with MFC statically linked. Click on Finish button.
//
// 3. Add the function Hello as shown bellow.
//
// 4. Build 
//
// 5. Copy the resultant dll file to appropriate directory where Axum can load it.
//
// This function may be called from Axum script with the following command line
//	  CallDLLFunction("MfcHello.DLL", "Hello", 1, "i=(v)");
//
// 

// Function to display a message box that says "Hello"
extern "C" void __declspec(dllexport) Hello (void)
{
   AfxMessageBox("Hello!");
}
//****************************************************************************
