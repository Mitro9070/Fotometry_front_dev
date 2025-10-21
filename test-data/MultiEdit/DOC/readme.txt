Multi-Edit for Windows Version 8.0b

April 10, 1998

TECH SUPPORT
	We are here to help you!

            Internet:       Email: tech@multiedit.com
                            WWW:   http://www.multiedit.com
            Fax:            (602) 966-1654 Attention Tech Support
            PHONE:          (602) 968-1945 7am-4pm Mountain Standard

       In addition, Outside the U.S. and Canada
            Internet:       Email: tech@softexport.com
            Fax:            +353 1-2942197
            PHONE:          +353 1-2942121

UPDATING KEYMAPS AND CONFIG FILES
        Version 8.0 will automatically handle updating most keymaps and
        configurations, even on the network version.  However, there are cases
        where the modifications you have made can confuse the converter.  If
        your Keystrokes, Toolbars, or Menus, do not seem to be working then
        you may want to start from a default keymap.


FTP EXTENSIONS
        Many of the internet extensions in Multi-Edit, including the FTP
        support, require the Microsoft WININET extensions to function.  These
        extensions will already be on your system if you have installed
        Internet Explorer Version 3.0 or greater, most recent Microsoft
        applications, or you are running Windows 98. If you have trouble with
        the internet extensions in Multi-Edit, the first thing to do is make
        sure that the WININET extensions are installed.  If you do not want to
        install Internet Explorer, you can download the basic extensions from
        the American Cybernetics web site at www.multiedit.com in the support
        section.

COMMON CONTROLS
        Multi-Edit for Windows relies heavily on the Microsoft common
        controls. There are many versions of this control available.  If you
        are experiencing trouble with the window Tab Bar or other dialog
        controls in Multi-Edit you may need to update the Microsoft Common
        Control DLL "ComCtl32.dll" please go to our web site at
        www.multiedit.com in the support section and download a update for the
        common controls. This will update you to a 4.71 or later version of
        the control.

REVISION HISTORY
8.0b
        Network Support
                Network support was updated to use the Registry for all
                configuration variables.

        Single Window mode
                Fixed a problem where deleting a window with only two files
                loaded would close one of the split windows.

        Split Window
                Changed the behaviour of splitting a window that was already
                split but shown maximized.  The new behaviour will cause the
                window to be restored and then split.

        Language support
                Updated all language files that support properties to allow
                specific help to be shown for each.

                Updated the generic construct match macro, LangDoMatch, to
                allow including "ignore" construct patterns as well as middle
                construct patterns.  The Ada and VBasic macros were updated to
                use this new support.

8.0a
        Weblair Common Code
                The Common Code dialog has been turned into a tab on the
                results pane.  Several bugs in the Common Code feature have
                been fixed.

        Autosave
                Fixed bug with checking of Archive bit when swithing apps with
                attribute checking on.  No longer looks at this bit.

        Search
                Fixed a bug where the file search results would sometimes be
                written into a source file.

        MeTags
                Fixed a bug where selecting a tag in a hidden window would not
                always show the window.

        Compiler Types
                Updated ARM C Compiler to catch Serious error messages

                Added Perl Compiler and XBase++ Compiler compiler/program type
                records.

        SCC Interface
                Added support in the Associate Directories dialog to allow
                selecting a Visual SourceSafe database.

                To use, in the SCC SourceSafe Configure dialog select the
                Database... button to select the database then select the
                Browse button to choose the project.

        Single Window mode
                Fixed a problem where deleting a window would sometimes close
                one of the split windows.

        Printing
                Fixed a problem with left margin being forced to 0.

        Project Manager
                Fixed problem with Common Code directory not being saved.
