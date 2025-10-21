/* EXHYPBL2.AXS
   Use the NonLinLS command to do a hyperbolic nonlinear least squares
   estimate on the data in the sample data sheet EXHYPER.

   The function to estimate is defined within the call to NonLinLS
*/

 
// Load the sample data sheet EXHYPER
// It contains two columns:  x and y

LoadDS EXHYPER.AXD;

// Call the NonLinLS command specifying the model explicitly

NonLinLS DependentVariable = y, 
         Model = {p1*x/(p2 + x)},
         Parameters = {p1 = 1, p2 = 1};
