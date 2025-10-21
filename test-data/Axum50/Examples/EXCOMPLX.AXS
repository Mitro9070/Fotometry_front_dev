/*
     EXCOMPLX.HST

     EXAMPLE HISTORY FILE USING THE COMPLEX NUMBER FUNCTIONS DEFINED
     IN _COMPLEX.HST.
*/

// Include the file _COMPLEX.AXS which defines the functions used below
// for COMPLEX number math.
#include "_COMPLEX.AXS"


// Define three complex numbers as FLOATCOL
FLOATCOL a,b,c;

// Set the real and imaginary components of the complex numbers a and b to
// specific values.  Remember the real component is the first (i.e. a[1]) and
// the complex component is the second (i.e. a[2])
a[1] = 1; a[2] = 1;
b[1] = 2; b[2] = -2;

// Add the two complex numbers a and b and place the result in c
c = iAdd(a,b);

// Print the result of this addition in the OUTPUT WINDOW
Print "The result of adding a = (1+i) and b = (2-2i) is:",.c..;

// Subtract the two complex numbers, a from b and place the result in c
c = iSub(b,a);

// Print out the results
Print "The result of subtracting b = (2-2i) and a = (1+i) is:",.c..;

