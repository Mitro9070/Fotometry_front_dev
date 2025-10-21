_X_Data = \1;
_Y_Data = \2;
_Z_Data = \3;

/*  This History file will take a subsample of a set of gridded 3D data,
 *  for use with contour plots and 3D surface plots.  If your data has more
 *  grids than can be easily seen on a 3D surface plot, or you are running
 *  out of memory when using a contour plot, you can use this file to
 *  take only every other value (or every third value, etc.) and produce a
 *  smaller data set.
 *
 *  This file assumes data is in the "long form" (i.e. all three columns 
 *  are the same length), and returns reduced data in columns x_sample,
 *  y_sample, z_sample.
 *
 *  Specify the names or column numbers of your 3 data columns above.
 *  If desired, you may also specify the sampling rate in each dimension
 *  (below).  Leave the sampling rate set to zero to have this file
 *  determine a useable rate automatically (reducing to fewer than 100
 *  grids).  Set to 1 to leave the dimension intact.  Set to 2 to take
 *  every other point, 3 to take every third point, etc.
 */

LONG _X_Sampling_Rate = 0;
LONG _Y_Sampling_Rate = 0;


/*  Find dimensions of the grid.  */
LONG _ColumnLength = length(_Z_Data);
LONG _xgrids = length(find(_Y_Data==_Y_Data[1]));

/*  The following code is more robust in determining the number of grids,
 *  but it will increase run time.  Use (un-comment) only if getting
 *  "Column [blank] was not initialized" errors.  Comment out the statement
 *  immediately above these instructions.
 */
//FLOAT _AddConstant = mean(_Y_Data);
//LONG _xgrids = length( find( abs( (_AddConstant+abs(_Y_Data)) /
//                                  (_AddConstant+abs(_Y_Data[1]) ) - 1)
//                             < 0.000001 ));


LONG _ygrids = _ColumnLength/_xgrids;


/*  Determine proper sampling rate for each dimension.  */
_X_Sampling_Rate = (_X_Sampling_Rate != 0) * (_X_Sampling_Rate)
                 + (_X_Sampling_Rate == 0) * (trunc(_xgrids/100) + 1);
_Y_Sampling_Rate = (_Y_Sampling_Rate != 0) * (_Y_Sampling_Rate)
                 + (_Y_Sampling_Rate == 0) * (trunc(_ygrids/100) + 1);
 

/*  Create indexing column to take portion of x values.  */
_xindex = addseq(_xgrids/_X_Sampling_Rate,1,_X_Sampling_Rate,_ygrids);
_yindex = addseq(_ygrids,1,1,-_xgrids/_X_Sampling_Rate);
_xindex += (_yindex-1)*_xgrids;

_X_Data = _X_Data[_xindex];
_Y_Data = _Y_Data[_xindex];
_Z_Data = _Z_Data[_xindex];


/*  Create indexing column to take portion of y values.  */
_yindex = addseq(_ygrids/_Y_Sampling_Rate,1,_Y_Sampling_Rate,
                 -_xgrids/_X_Sampling_Rate);
_xindex = addseq(_xgrids/_X_Sampling_Rate,1,1,
                 trunc(_ygrids/_Y_Sampling_Rate));
_xindex += (_yindex-1)*trunc(_xgrids/_X_Sampling_Rate);

x_sample = _X_Data[_xindex];
y_sample = _Y_Data[_xindex];
z_sample = _Z_Data[_xindex];


/*  Remove intermediate data.  */
DeleteCol { _yindex _xindex _X_Data _Y_Data _Z_Data };
 
