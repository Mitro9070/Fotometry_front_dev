FLOATCOL  DataColumn   = \1;
FLOAT     OutputType   =  1;// 1=Counts,2=Densities,3=Frequencies,4=Percents
FLOAT     BarWidth     =  .5;

/*  This History File will calculate the Gaussian (Normal) bell curve based
 *  on the mean and standard deviation of your data.  This bell curve can
 *  be plotted as a line plot over the top of a histogram to show deviations.
 *  Enter the name of your data column (or a backslash (\) followed by the
 *  column number) above.  Also enter the output type for your histogram
 *  and the bar width (interval).  The bell curve data will be placed in the 
 *  columns Gauss_x, Gauss_y.
 */


/*
 *  Find Mean and Standard Deviation.
 */
FLOAT mu    = mean(DataColumn);
FLOAT sigma = sqrt(var(DataColumn));

/*
 *  Set limits of the Gaussian curve.  Simply a multiple of the standard
 *  deviation about the mean.
 */
FLOAT min_x = -4 * sigma + mu;
FLOAT max_x =  4 * sigma + mu;

/*
 *  Create Gaussian (normal) bell curve with 200 points.
 */
Gauss_x = addseq(200, min_x, (max_x - min_x)/199);
Gauss_y = (1/sqrt(2*PI)/sigma) * exp(-0.5 * ((Gauss_x - mu)/sigma)^^2);

/*
 *  Adjust height of bell curve to match type of distribution.
 *     1 = Counts, 2 = Densities, 3 = Frequencies, 4 = Percents
 */
Gauss_y *= (OutputType == 1) * BarWidth * length(DataColumn) +
           (OutputType == 2) +
           (OutputType == 3) * BarWidth +
           (OutputType == 4) * BarWidth * 100;

/*
 *  If your data are not centered within the intervals, you might want to 
 *  shift the curve left or right to compensate. The following statement
 *  will shift the curve to the right by one-half of the bar width. To
 *  use the statement, delete the double backslash (//).
 */

//Gauss_x = Gauss_x + 0.5 * BarWidth;

/*
 *  To shift the curve to the left, use the following statement (delete
 *  the double backslash (//)):
 */

//Gauss_x = Gauss_x - 0.5 * BarWidth;

DeleteCol {DataColumn};
 
