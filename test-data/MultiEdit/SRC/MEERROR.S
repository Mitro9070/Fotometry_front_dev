macro_file MeError;

	#include Win32.Sh
	#include Messages.Sh
  #include errors.sh
/*******************************************************************************
													 MULTI-EDIT MACRO FILE MEERROR
MEERROR			- Main error handing
MESSAGEBOX	- Puts a message box on the screen
BEEPS				- Provides sound support for error messages, etc.
ERRMSG			- Returns verbose error messages from error_level

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

macro MeError FROM ALL TRANS2 {
/*******************************************************************************
																MULTI-EDIT MACRO

Name: MEERROR

Description:	Multi-Edit's main error handling.

Parameters: /EM=str  Error message override.
							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	str  estr[20] ;
	if(  error_level != 0  ) {
		Return_Str = parse_str('/EM=', mparm_str);
		if(  return_str == ''  ) {
			RM('ERRMSG');
		}
		if(  return_int == 1  ) {
			estr = 'Warning';
		} else {
			estr = 'Error';
		}
		RM('MessageBox /B=2/T=' + estr + ' #' + str(error_level) + '/M=' + return_str );
		ERROR_LEVEL = 0;
	}
}

macro MESSAGEBOX FROM ALL TRANS2 {
/********************************MULTI-EDIT MACRO******************************

Name: MessageBox

Description: Puts a message box on the screen (using ERROR_COLOR).  Waits
	for the user to press a key.

Parameters:	/T=str		box title
						/M=str		message
						/B=n			beep count.
						/Y=n      The starting row position, the box will automatically
												be centered in the screen.
						/NW=n			Do NOT wait for a key, and don't kill the box.
						/K1=      Key code of the key required to kill the message box.
						/K2=      Extended code of the key required to kill the message box.

Mods:
						14 Apr 94 - AJH
						Added parameters K1 and K2 which allow user to specify the key code
						and the extended code required to kill the box.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	RM('BEEPS /C=' + parse_str('/B=',mparm_str));
//  messagebox( frame_handle, parse_str("/M=", mparm_str), parse_str("/T=", mparm_str ), mb_IconExclamation );
  messagebox( 0, parse_str("/M=", mparm_str), parse_str("/T=", mparm_str ), mb_IconExclamation | mb_taskmodal );
}

macro Beeps FROM ALL TRANS {
/********************************MULTI-EDIT MACRO******************************

Name: BEEPS

Description:  Beeps count number of times, at a given frequency and
							duration.  A step value may be passed to create staircase
							effects.

Parameters:
							/C=n		Count (# of beeps)
							/D=n		Duration in 100ths of a second (default = 60);
							/F=n		Frequency (default = 520)
							/P=n		Pause (time between beeps, default = 40)
							/S=n		Step frequency (for staircase effect, positive goes
														up, negative goes down, default = 0)

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/
	if (global_int("@NO_BEEPS")) // special global integer to disable beeps
		goto EXIT;

	int
		frequency = parse_int('/F=', mparm_str ),
		duration = parse_int('/D=', mparm_str ),
		pause = parse_int('/P=', mparm_str ),
		step = parse_int('/S=', mparm_str ),
		count = parse_int('/C=', mparm_str)
	;

	if (frequency == 0) {
		frequency = 520;
	}
	if (duration == 0) {
		duration = 60;
	}
	if (pause == 0) {
		pause = 40;
	}

	while(  count > 0  ) {
		--count;
		MessageBeep(-1);
	}
EXIT:
}


str ErrWindows( int e ) TRANS
{
  switch ( e ) {
    case ERROR_INVALID_FUNCTION: return("Incorrect function."); break;
    case ERROR_FILE_NOT_FOUND: return("File not found."); break;

    case ERROR_BAD_PATHNAME:
    case ERROR_PATH_NOT_FOUND: return("Path not found."); break;

    case ERROR_TOO_MANY_OPEN_FILES: return("Too many open files."); break;
    case ERROR_ACCESS_DENIED: return("Access denied."); break;
    case ERROR_INVALID_HANDLE: return("Invalid handle."); break;
    case ERROR_ARENA_TRASHED: return("Storage control blocks destroyed."); break;

    case ERROR_OUTOFMEMORY:
    case ERROR_NOT_ENOUGH_MEMORY: return("Insufficient memory."); break;

    case ERROR_INVALID_BLOCK: return("Invalid control block."); break;
    case ERROR_BAD_ENVIRONMENT: return("Invalid environment."); break;
    case ERROR_BAD_FORMAT: return("Bad file format."); break;
    case ERROR_INVALID_ACCESS: return("Invalid access code."); break;
    case ERROR_INVALID_DATA: return("Invalid data."); break;

    case ERROR_INVALID_DRIVE: return("The system cannot find the drive specified."); break;
    case ERROR_CURRENT_DIRECTORY: return("The directory cannot be removed."); break;

    case ERROR_NOT_SAME_DEVICE: return("Cannot move the file to a different disk drive."); break;
    case ERROR_NO_MORE_FILES: return("No more files."); break;
    case ERROR_WRITE_PROTECT: return("Media is write protected."); break;
    case ERROR_BAD_UNIT: return("Invalid device."); break;
    case ERROR_NOT_READY: return("Device not ready."); break;
    case ERROR_BAD_COMMAND: return("Invalid command."); break;
    case ERROR_CRC: return("Data error (cyclic redundancy check)"); break;
    case ERROR_BAD_LENGTH: return("Command length is incorrect."); break;

    case ERROR_NEGATIVE_SEEK:
    case ERROR_SEEK_ON_DEVICE:
    case ERROR_SEEK: return("Invalid seek."); break;

    case ERROR_NOT_DOS_DISK: return("Invalid media."); break;
    case ERROR_SECTOR_NOT_FOUND: return("Sector not found."); break;
    case ERROR_OUT_OF_PAPER: return("Printer is out of paper."); break;
    case ERROR_WRITE_FAULT: return("Cannot write to the specified device."); break;
    case ERROR_READ_FAULT: return("Cannot read from the specified device."); break;
    case ERROR_GEN_FAILURE: return("General failure."); break;
    case ERROR_LOCK_VIOLATION:
    case ERROR_SHARING_VIOLATION: return("Sharing violation: File is being used exclusively by another process."); break;

    case ERROR_SHARING_BUFFER_EXCEEDED: return("Too many files opened for sharing."); break;
    case ERROR_HANDLE_EOF: return("End of file."); break;
    case ERROR_HANDLE_DISK_FULL: return("Disk is full."); break;

    case ERROR_BAD_NETPATH: return("Network path was not found."); break;
    case ERROR_NETWORK_BUSY: return("Network is busy."); break;
    case ERROR_DEV_NOT_EXIST: return("Specified network resource or device is no longer available."); break;
    case ERROR_PRINTQ_FULL: return("Printer queue is full."); break;

    case ERROR_NOT_SUPPORTED:
    case ERROR_REM_NOT_LIST:
    case ERROR_DUP_NAME:
    case ERROR_TOO_MANY_CMDS:
    case ERROR_ADAP_HDW_ERR:

    case ERROR_BAD_NET_RESP:
    case ERROR_UNEXP_NET_ERR:
    case ERROR_BAD_REM_ADAP:

    case ERROR_NO_SPOOL_SPACE:
    case ERROR_PRINT_CANCELLED:
    case ERROR_NETNAME_DELETED:
    case ERROR_NETWORK_ACCESS_DENIED:
    case ERROR_BAD_DEV_TYPE:
    case ERROR_BAD_NET_NAME:

    case ERROR_TOO_MANY_NAMES:
    case ERROR_TOO_MANY_SESS:

    case ERROR_SHARING_PAUSED:
    case ERROR_REQ_NOT_ACCEP:
    case ERROR_REDIR_PAUSED: return("Network error."); break;

    case ERROR_FILE_EXISTS: return("The file exists."); break;
    case ERROR_CANNOT_MAKE: return("The directory or file cannot be created."); break;
    case ERROR_FAIL_I24: return("Fail on INT 24"); break;
    case ERROR_OUT_OF_STRUCTURES: return("Storage to process this request is not available."); break;
    case ERROR_ALREADY_ASSIGNED: return("The local device name is already in use."); break;
    case ERROR_INVALID_PASSWORD: return("The specified network password is not correct."); break;
    case ERROR_INVALID_PARAMETER: return("The parameter is incorrect."); break;
    case ERROR_NET_WRITE_FAULT: return("A write fault occurred on the network."); break;
    case ERROR_NO_PROC_SLOTS: return("The system cannot start another process at this time."); break;
    case ERROR_TOO_MANY_SEMAPHORES: return("Cannot create another system semaphore."); break;
    case ERROR_EXCL_SEM_ALREADY_OWNED: return("The exclusive semaphore is owned by another process."); break;
    case ERROR_SEM_IS_SET: return("The semaphore is set and cannot be closed."); break;
    case ERROR_TOO_MANY_SEM_REQUESTS: return("The semaphore cannot be set again."); break;
    case ERROR_INVALID_AT_INTERRUPT_TIME: return("Cannot request exclusive semaphores at interrupt time."); break;
    case ERROR_SEM_OWNER_DIED: return("The previous ownership of this semaphore has ended."); break;
    case ERROR_SEM_USER_LIMIT: return("Insert the diskette for drive %1."); break;
    case ERROR_DISK_CHANGE: return("Program stopped because alternate diskette was not inserted."); break;

    case ERROR_DRIVE_LOCKED: return("Disk is in use or locked by another process."); break;

    case ERROR_OPEN_FAILED: return("Cannot open the device or file specified."); break;
    case ERROR_BUFFER_OVERFLOW: return("File name is too long."); break;
    case ERROR_DISK_FULL: return("Disk full."); break;

    case ERROR_NO_MORE_SEARCH_HANDLES: return("Out of file handles."); break;
    case ERROR_INVALID_TARGET_HANDLE: return("Target internal file identifier is incorrect."); break;
    case ERROR_INVALID_NAME: return("Invalid file name."); break;


    case ERROR_TOO_MANY_TCBS: return("Cannot create another thread."); break;
    case ERROR_BUSY: return("The requested resource is in use."); break;
    case ERROR_ALREADY_EXISTS: return("File already exists."); break;
    case ERROR_BAD_EXE_FORMAT: return("%1 is not a valid Windows NT application."); break;
    case ERROR_DIRECTORY: return("Directory name is invalid."); break;

    case ERROR_FILE_INVALID: return("Opened file is no longer valid."); break;

    case ERROR_BADDB:
    case ERROR_BADKEY:
    case ERROR_CANTOPEN:
    case ERROR_CANTREAD:
    case ERROR_CANTWRITE:
    case ERROR_REGISTRY_RECOVERED:
    case ERROR_REGISTRY_CORRUPT:
    case ERROR_REGISTRY_IO_FAILED:
    case ERROR_NOT_REGISTRY_FILE:
    case ERROR_NO_LOG_SPACE:
    case ERROR_KEY_HAS_CHILDREN:
    case ERROR_CHILD_MUST_BE_VOLATILE:
    case ERROR_KEY_DELETED: return("Registry error"); break;

    default: return("System error."); break;
  }

}

macro ErrMsg FROM ALL TRANS {
/*******************************************************************************
																MULTI-EDIT MACRO

Name: ERRMSG

Description:	Returns a message string (in RETURN_STR) corresponding to the
						value in ERROR_LEVEL.

							 (C) Copyright 1991 by American Cybernetics, Inc.
*******************************************************************************/

	Return_Str = '';

	return_int = 0;

	if(  ERROR_LEVEL == 0  ) {
    return();
	}

	if(error_level < 1000)
	{
		error_level = error_level + 3000;
	}

  if((error_level >= 3000) && (error_level < 5000))
  {
    return_str = ErrWindows(error_level - 3000);
  }
  else
	/*  Multi-Edit errors  */
	switch ( Error_Level )
	{
		case 1001 :
			Return_Str = 'No Windows Left';
			break;

		case 1002 :
			Return_Str = 'Insufficient Memory to complete operation';
			break;

		case 1003 :
			Return_Str = 'Maximum line length reached';
			break;

		case 1004 :
			Return_Str = 'Operation Not Yet Supported';
			break;

		case 1006 :
			Return_Str = 'Invalid Numeric Input';
			break;

		case 1010 :
			Return_Str = 'Invalid Search String';
			break;

		case 1011 :
			Return_Str = 'Input file NOT FOUND.  Save operation aborted.';
			break;

		case 1012 :
			Return_Str = 'File is marked read-only.';
			break;

		case 1015 :
			Return_Str = 'Operation aborted by user.';
			break;

		case 1016 :
			Return_Str = 'No Memory left for UNDO buffer.';
			return_int = 1;
			break;

		case 1017 :
			Return_Str = 'Error saving backup file.';
			break;

		case 5001 :
			Return_Str = 'Macro or Macro file "' + Truncate_Path(error_str) + '" NOT Found in '
			+ ME_Path + ' nor ' + ME_Path + 'MAC\';
			break;

		case 5005 :
			Return_Str = 'Macro being loaded is an incompatible version';
			break;

		case 5006 :
			Return_Str = 'Macros may not be debugged when loaded in EMS';
			break;

	}

DO_ERROR:
}