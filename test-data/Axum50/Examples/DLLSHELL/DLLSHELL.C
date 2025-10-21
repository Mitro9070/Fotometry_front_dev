/////////////////////////////////////////////////////////////////////////////////
// EXAMPLE SHELL DLL FOR USE WITH YOUR OWN FUNCTIONS
//
// This DLL has no functions other than a LIBMAIN and WEP which is required by
// Windows in DLLs.  Simply add your own functions below in the marked section.
// 
// REMEMBER:
//
//	Any DLL function you want to call from inside an Axum script with
//	CallDLLFunction must have "FAR PASCAL _export" as the return type,
//	(i.e. int FAR PASCAL _export MyFunc(int myParam) )


//////////////////////////////////////////////////////////////////////////////////
// INCLUDES - REQUIRED
#include <windows.h>
#include <string.h>


//////////////////////////////////////////////////////////////////////////////////
// DllMain --Optional, if you do not have this function, the default version is used.

BOOL WINAPI DllMain (HANDLE hModule, DWORD fdwReason, LPVOID lpReserved) { 

   switch (fdwReason)
   {
      case DLL_PROCESS_ATTACH:
         /* Return TRUE to keep the
            DLL loaded or return FALSE to fail loading the DLL.

            You will get one DLL_PROCESS_ATTACH for each process that
            loads the DLL. This is different from LibMain which gets
            called only once when the DLL is loaded. The only time this
            is critical is when you are using shared data sections.
            If you are using shared data sections for statically
            allocated data, you will need to be careful to initialize it
            only once. Check your code carefully.

            Certain one-time initializations may now need to be done for
            each process that attaches. You may also not need code from
            your original LibMain because the operating system may now
            be doing it for you.
         */
         break;

      case DLL_THREAD_ATTACH:
         /* Called each time a thread is created in a process that has
            already loaded (attached to) this DLL. Does not get called
            for each thread that exists in the process before it loaded
            the DLL.

            Do thread-specific initialization here.
         */
         break;

      case DLL_THREAD_DETACH:
         // Same as above, but called when a thread in the process exits.
         // Do thread-specific cleanup here.
         
         break;

      case DLL_PROCESS_DETACH:
         //Do clean up here
         break;
   }

   /* The return value is only used for DLL_PROCESS_ATTACH; all other
      conditions are ignored.  */
   return TRUE;   // successful DLL_PROCESS_ATTACH

}

///////////////////////////////////////////////////////////////////////////////////////
// ADD YOUR OWN DLL FUNCTIONS BELOW:
// -------------------------------------------------------------------------------------

// Trivial example function to return the name of this DLL into a string
__declspec(dllexport) void GetDllName (LPSTR lstrIn)
{
   char strbuf[]="DLLSHELL";
   lstrcpy (lstrIn,strbuf);
}

// -------------------------------------------------------------------------------------
