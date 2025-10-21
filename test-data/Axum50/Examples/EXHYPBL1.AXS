/* EXHYPBL1.axs
   Use the NonLinLS command to do a hyperbolic nonlinear least squares
   estimate on the data in the sample data sheet EXHYPER.

   A user-defined function is used:  hyperbolic
*/

 
//   Define the function hyperbolic.  It takes two arguments:
//    1)  A column of parameters, p
//    2)  A column of independent values, x
//   It returns a column of predicted values
  
FLOATCOL hyperbolic(FLOATCOL p, FLOATCOL x)
{
  return ( p[1]*x / (p[2] + x) );
}

// Load the sample data sheet EXHYPER
// It contains two columns:  x and y

LoadDS EXHYPER.AXD;

// Insert a third column for the parameters

InsertCol at Column = 3, NewColName = p;

// Initialize both of the parameters to 1

p[1] = 1;
p[2] = 1;

// Call the NonLinLS command using the model defined above

NonLinLS DependentVariable = y, 
         Model = {@hyperbolic(p, x)};
