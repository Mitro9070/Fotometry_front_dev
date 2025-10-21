_X_Data = \1;
_Y_Data = \2;
_Z_Data = \3;


/*  History file to convert gridded 3D data from the "Short" form to the
 *  "Long" form.  Enter column names or numbers above, and press <F10> to
 *  execute.  Returns new x and y columns with names _X and _Y.
 */


/*  Find dimensions of the grid.  */
LONG _ColumnLength = length(_Z_Data);
LONG _xgrids = length(_X_Data);
LONG _ygrids = length(_Y_Data);

/*  Check for errors.  */
testif(_ColumnLength != _xgrids*_ygrids,"Data not in short form!", 1, 1);

/*  Replicate columns.  */
_X = replicate(_X_Data, _ygrids);
_Y = replicate(_Y_Data, -_xgrids);


/*  Remove intermediate data.  */
DeleteCol {_X_Data _Y_Data _Z_Data}; 
