
#define _HexEventMac	"_HexEvent"
#define _HexEventSav	"!HexEventSav_"
#define _HexEventMod	"!HexEventMod_"

prototype HEX {
	int HexEnabled( );
/******************************************************************************
	Function: Return TRUE when hex mode is enabled for the current window.
	Exit    : int
 							True 		- Hex mode enabled
							False		- Hex mode not enabled
********************************************************************( ldh )***/

	void HexSetEvent( int Set, int Wid2, int WinZoomed );
/******************************************************************************
	Function: Set and clear the event macro for hex mode
	Entry   : int Set					- True to set event, False to clear event macro
						int Wid2				- The window id of the other hex window
						int WinZoomed		- True to specify window is maximized
********************************************************************( ldh )***/

	void Hex( );
/******************************************************************************
	Function: Toggles hex mode for the current window.
********************************************************************( ldh )***/
}
