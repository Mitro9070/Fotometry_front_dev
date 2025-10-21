/*
  EXPCWISE.AXS
  Use the NonLinLS command to estimate a piecewise linear model using
  the sample data sheet EXPCWISE.

  A user-defined function is used:  piecewise
  The definition of the function is in the file _pcwise.hst.
  It is included in this program with a #include
*/

// Include the code to define the function piecewise

#include "_pcwise.axs"

// Load the sample data sheet EXPCWISE
LoadDS EXPCWISE.AXD;

// Create the column p using addseq
p = addseq(6);

// Set the starting values for the parameters
p[1] = 1;
p[2] = 3;
p[3] = 4;
p[4] = 1;
p[5] = 10;
p[6]  = 20;

  
// Call the NonLinLs command
// Name the parameters b, c, d, f, T1, and T2 for the output
// Put the output in the data sheet EXPCWRES

NonLinLS DataSheet = EXPCWISE, 
         DependentVariable = y, 
         Model = {@piecewise(p, x)}, 
         Parameters = {b, c, d, f, T1, T2}, 
         OutputDS = EXPCWRES;


