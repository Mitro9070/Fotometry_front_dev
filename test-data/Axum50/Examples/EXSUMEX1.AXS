/* EXHYPBL2.AXS
   Use the NonLinLS command to do a sum of exponentials nonlinear least squares
   estimate on the data in the sample data sheet EXHYPER.

   The function to estimate is defined within the call to NonLinLS
*/

 
// Load the sample data sheet EXSUMEXP
// It contains two columns:  x and y


LoadDS EXSUMEXP.AXD;

//  Call the NonLinLS command
//    The model is defined explicitly, so all parameters are intialized.
//    Output will be put in the data sheet NLSOUT
//    The ObjectiveFunctionTolerance condition will be turned off.
//    Residuals will be computed and placed in the output data sheet
//    The results of each iteration will be put in the ASCII file ITER.PRN

NonLinLS DataSheet = EXSUMEXP, 
    DependentVariable = y, 
    Model = {p1*exp(p2*x) + p3*exp(p4*x)}, 
    Parameters = {p1=.5, p2=-.02,p3=.02, p4=-.7}, 
    OutputDS = NLSOUT, 
    ObjectiveFunctionTolerance = 0, 
    Residuals, 
   PredictionRange = {100, Data, Data, Auto}, 
    OutputIterationFile = ITER.PRN; 
