// Keystroke Macro Support
// Copyright American Cybernetics 1998


global
{
  str g_KeyBuf        "@KeyBuf";
  int g_KeyTempCount  "!KMtrans_Count";
}

prototype Keymac {
	void Keymac_Load 	(	int load_mode,  // 0 = load, 1 = save, 2 = unload all
											int k_int,   		// Key1 ored with key2
											str desc,   		// Description
											int mode,   		// editor mode
											int state,  		//  flags for caps, num, insert state
											int flags,
											int delay,
										 	int no_error   	// Show error box = 0
					);

}