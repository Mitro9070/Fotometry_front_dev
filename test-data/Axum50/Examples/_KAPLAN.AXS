void kaplan_meier(FLOATCOL Survival_Time, FLOATCOL Censorship_Code,
                  FLOATCOL Survival_X_Out, FLOATCOL Survival_Y_Out,
                  FLOATCOL Censored_X_Out, FLOATCOL Censored_Y_Out,
                  LONG Tie_convention)

/*  This function calculates the Kaplan - Meier survival curve.
 *
 *  Survival_Time:    Column of survival times for the subjects.
 *  Censorship_Code:  Column of censorship codes for the
 *                    corresponding survival times
 *                    (1 = non-censored, 0 = censored).
 *  Survival_X_Out:   Output column for X data for survival curve.
 *                    This column must be declared before calling
 *                    this function!
 *  Survival_Y_Out:   Output column for Y data for survival curve.
 *                    This column must be declared before calling
 *                    this function!
 *  Censored_X_Out:   Output column for X data for scatter plot of
 *                    censored observations. This column must be
 *                    declared before calling this function!
 *  Censored_Y_Out:   Output column for Y data for scatter plot of
 *                    censored observations. This column must be
 *                    declared before calling this function!
 *  Tie_Convention:   How to deal with ties between a censored and 
 *                    a non-censored observation.
 *                    0 = American convention (non-censored first).
 *                    1 = English convension (censored first).
 *
 *
 *  Notes:
 *  1.  Many thanks to Dr. Larry Muenz for his invaluable assistance.
 *  2.  This history file allows for survival times of zero. If you
 *      have survival times of zero, the survival curve will not
 *      start at y = 1.
 *  3.  If the longest survival time is censored, the last segment
 *      of the survival curve will be horizontal, and non-zero.
 */

{

DATASHEET _Kaplan;
CurrentDS _Kaplan;

//  Copy input columns to temporary columns.
FLOATCOL _Survival_Time = Survival_Time;
FLOATCOL _Censorship = Censorship_Code;



//  Sort data in increasing order.  

if (Tie_Convention == 0)
{
     // In case of ties, use U.S. convention (censored data last).
     Sort Columns = {_Survival_Time, _Censorship}, 
       AscendingBy = {_Survival_Time}, DescendingBy = {_Censorship};
}

else
{
     // In case of ties, use English convention (censored first).
     Sort Columns = {_Survival_Time, _Censorship};
}

// Create tools.
FLOATCOL _index = addseq(length(_Survival_Time));
LONG N = length(_Survival_Time);

//  Calculate survival and std.err., taking steps to avoid
//  divide-by-zero errors.
FLOATCOL _list = (N - _index + 1 - _Censorship) / (N - _index + 1);
FLOATCOL _Cumulative_Survival = 10^^cumsum(log(
                           (_list>0)*_list + (_list==0)));
FLOATCOL _Cumulative_Survival = replace(_Cumulative_Survival,_list==0,0);
FLOATCOL _divisor = (N - _index) * (N - _index + 1);
FLOATCOL _Standard_Error = _Cumulative_Survival 
                     * sqrt(cumsum(_Censorship /
                     ((_divisor >0)*_divisor + (_divisor==0))));
_Standard_Error = replace(_Standard_Error, _divisor==0, 0);


//  If no zero survival times, insert a 1 at the top of the Y column
//  to denote full survival at time = 0.
FLOATCOL zeroes[length(_Survival_Time)] = 0;
zeroes = replace(zeroes, _Survival_Time==0, 1);
Survival_X_Out = shiftcells(_Survival_Time,1,sum(zeroes) == 0,0);
Survival_Y_Out = shiftcells(_Cumulative_Survival, 1, sum(zeroes)==0, 1);


//  Now convert to "step chart" form:
Survival_X_Out = shiftcells(replicate(Survival_X_Out, -2), 1, -1);
Survival_Y_Out = replicate(Survival_Y_Out, -2);

//  Delete last cell of column, which is just a second zero.
Survival_Y_Out = shiftcells(Survival_Y_Out, length(Survival_Y_Out), -1);

//  Create data of censored observations for plotting as a
//  scatter plot.
Censored_X_Out = _Survival_Time[find(_Censorship == 0)];
Censored_Y_Out = _Cumulative_Survival[find(_Censorship == 0)]; 


} // End of function.
 
