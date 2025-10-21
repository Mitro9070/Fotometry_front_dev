;_Groups  = \1
;_Dep_Var = \2
;
/*  Calculates statistics for a column of data that is categorized
 *  by an index or Groups column.  The groups column must be numeric.
 *
 *  Enter the Column names, or a backslash (\) followed by the column
 *  number, to the right of the equals sign in the first two lines of
 *  this History file.  Press <F10> to execute.  Returns data in
 *  columns named _Groups, _Mean, _Std_Dev, _Min, _Max, _Std_Err,
 *  _95Conf, and _N.  _N contains the number of observations in
 *  each group.  The column names begin with underscores because
 *  the best descriptive names are reserved words in Axum.  This also
 *  avoids over-writing any existing data columns.
 */



/*  Cannot handle missing values.  Remove them.  */
PackCol {_Groups, _Dep_Var};

/*  Sort groups so contiguous.    */
FLOAT maxdep = max(_Dep_Var);
FLOAT range = maxdep - min(_Dep_Var);
_Sortcol = _Groups * 10^^(ceil(log(maxdep))) + _Dep_Var;

LONG Column_Length = length(_Groups);
_index = addseq(Column_Length);
sort2fvec(_Sortcol,_index);
_Groups  = _Groups[_index];
_Dep_Var = _Dep_Var[_index];

DeleteCol {_Sortcol};



/*  Get row number for location of each change in Group column.  */
_index = addseq(Column_Length - 1, 1, 1);
FLOATCOL _Group_Change[Column_Length] = 0;
_Group_Change[Column_Length] = Column_Length; // Last cell is always
                                              // the end of a group.
_Group_Change[_index] = _index * 
                       (_Groups[_index] != _Groups[_index+1]);

/*  Create new Groups column, starting at 1 and incrementing by 1
 *  for each group.
 */
FLOATCOL _Group_Index[Column_Length] = 0;
_Group_Index[_index + 1] = (_Groups[_index + 1] != _Groups[_index]);
_Group_Index[1] = 1;
_Group_Index = cumsum(_Group_Index);

/*  Calculate cumulative sum  */
_Sum_Dep_Var = cumsum(_Dep_Var);

/*  Condense to only rows where group number changes.  */
_Group_Change = realtomiss(_Group_Change, 0);
_Group_Change2 = _Group_Change;  // Save for later.
PackCol {_Group_Change, _Sum_Dep_Var, _Groups};

/*  Now have cumulative number; find how many entries in each group.  */
Column_Length = length(_Group_Change);
_index = addseq(Column_Length - 1, 2, 1);
FLOATCOL _Num_of_rows[Column_Length] = _Group_Change[1];
_Num_of_rows[_index] = _Group_Change[_index] - _Group_Change[_index - 1];




/******  Calculate Mean.  ******/
_Sum_Dep_Var[_index] = _Sum_Dep_Var[_index] - _Sum_Dep_Var[_index - 1];
_Mean = _Sum_Dep_Var / _Num_of_rows;


/*****  Calculate Standard Deviation! ******/
_Residuals = _Dep_Var - _Mean[_Group_Index];
_Sum_of_Square_Residuals = cumsum(_Residuals * _Residuals);
PackCol {_Group_Change2, _Sum_of_Square_Residuals};
_Sum_of_Square_Residuals[_index] = _Sum_of_Square_Residuals[_index]
                                 - _Sum_of_Square_Residuals[_index-1];

_Std_Dev = sqrt(_Sum_of_Square_Residuals / (_Num_of_rows - 1));


/*****  Calculate Median !!!!!  *****/
_Evenlength = (_Num_of_rows % 2) == 0;
_index = addseq(Column_Length);
FLOATCOL _Median[Column_Length];
_Median[_index] = (_Dep_Var[ceil(_Num_of_rows[_index]/2) + 
                     (_index!=1)*(_Group_Change[_index-1*(_index!=1)])]
               + _Evenlength[_index] *
                  _Dep_Var[_Num_of_rows[_index]/2 + 1 +
                     (_index!=1)*(_Group_Change[_index-1*(_index!=1)])])
               / (1 + _Evenlength[_index]);
DeleteCol {_Evenlength};


/*****  CALCULATE MIN AND MAX!  *****/
sort2fvec(_Dep_Var, _Group_Index);
Column_Length = length(_Group_Index);
_index = addseq(length(_Group_Index));
FLOATCOL _Min[length(_Mean)], _Max[length(_Mean)];

/*  Starting from bottom, keep replacing for each group until reach
 *  top.  Last replacement will be the maximum.   */
_Max[_Group_Index[_index]] = _Dep_Var[_index];

/*  Starting from top, keep replacing for each group until reach
 *  bottom. Last replacement will be the minimum.   */
_Min[_Group_Index[Column_Length - _index + 1]] 
                          = _Dep_Var[Column_Length - _index + 1];




/***** Calculate Standard Error and 95% Confidence Interval *****/
_Std_Err = _Std_Dev / sqrt(_Num_of_rows);
_95Conf  = _Std_Err * 1.96;



/*  Rename this column.  Actually copy to new one so placed at
 *  far right of datasheet.
 */
_N = _Num_of_rows;


DeleteCol {_Dep_Var  _Group_Change _Group_Change2 _Group_Index _Num_of_rows
           _Sum_Dep_Var _index _Residuals _Sum_of_Square_Residuals};
 