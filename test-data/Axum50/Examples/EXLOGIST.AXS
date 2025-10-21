/*
  EXLOGIST.AXS
  This example:
    (1) Loads a datasheet (EXLOGIST.ASC) containing two
        columns of data:  x and y.
    (2) Creates a new column p, and calls an external function
        to set initial values for a logistic model
    (3) Performs nonlinear least squares for the logistic model
*/

// Load the function logisticinit
#include "_logisti.axs"   

// Load the function logistic
#include "_logist.axs"    

Import FileName = exlogist.asc, 
         FileType = ASCII, 
         DataSheet = exlogist, 
         NameRow = 1;


// Create the column p for the initial parameter values
p = addseq(4, 1, 0);

//  Compute starting values for the logistic nonlinear least 
//  squares estimation.  The external function (contained in
//  _logisti.hst) is used.

logisticinit(p, y, x);

// Call the nonlinear least squares command to do a logistic 
//  estimation.
// The external function logistic (contained in _logist.hst) is used.  

NonLinLS DataSheet = exlogist, 
         DependentVariable = y, 
         Model = {@logistic(p, x)}, 
         Parameters = {p1, p2, p3, p4}, 
         OutputDS = exlogres, 
         ObjectiveFunctionTolerance = Auto, 
         OutputIterationToScreen = Yes; 



