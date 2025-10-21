//+++keyword+++ "@(#)%v %n, %f, %w"
// "@(#)2 REGEXP.SH, 09-Jul-95,20:32:26, LDH"

// Public header for regular expression aliases support macros

#define _Re_Als_SStr		"<"							// Start of a RE alias
#define _Re_Als_EStr		">"							// End of a RE alias

prototype REGEXP {
	void ReEditAlias( );
/******************************************************************************
  Function: Manage the regular expression alias db list.
********************************************************************( ldh )***/

	str ReSelectAlias( );
/******************************************************************************
  Function: Return the regular expression alias selected from the db list.
********************************************************************( ldh )***/

	str ReTranslate( str RegExpr, int Style );
/******************************************************************************
  Function: Translate the regular expression aliases in RegExpr.

  Entry   : str RegExpr		- The regular express to translate ( "/R=" )
						int Style			- The regular expression style     ( "/S=" )
							0							- Use the default style
							1             - Use Unix style expressions
							2             - Use Classic style expressions

  Exit    : str 					- The translated regular expression
********************************************************************( ldh )***/
}
