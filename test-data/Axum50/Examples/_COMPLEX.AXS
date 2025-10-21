/*
     _COMPLEX.HST

     Complex math functions which can be used on columns of
     two rows as defined below:

     COMPLEX NUMBERS CAN BE REPRESENTED IN THE FOLLOWING WAY:

     FLOATCOL a;

     where a[1] is the real component of the complex number
     and a[2] is the imaginary component.
*/

// Function to compute the product of two complex numbers a and b
FLOATCOL iMul(FLOATCOL a, FLOATCOL b)
{
     // Temporary column to store result of each component's multiplication
     FLOATCOL theResult;

     // Multiply the components
     theResult[1] = a[1] * b[1] - a[2] * b[2];
     theResult[2] = a[1] * b[2] + a[2] * b[1];

     // Return the result of the multiplication
     return theResult;
}

// Function to compute the sum of two complex numbers
FLOATCOL iAdd(FLOATCOL a, FLOATCOL b)
{
     // Temporary column to store result of each component's multiplication
     FLOATCOL theResult;

     // Add each component
     theResult[1] = a[1] + b[1];
     theResult[2] = a[2] + b[2];

     // Return the result
     return theResult;
}

// Function to compute the difference of two complex numbers (a-b)
FLOATCOL iSub(FLOATCOL a, FLOATCOL b)
{
     // Temporary column to store the results of the subtraction
     FLOATCOL theResult;

     // Subtract each component
     theResult[1] = a[1] - b[1];
     theResult[2] = a[2] - b[2];

     // Return the result
     return theResult;
}

// Function to compute the modulus of a complex number
FLOAT iMod(FLOATCOL x)
{
     // Temporary variable to store the result of the modulus
     FLOAT theResult;

     // Perform the modulus on the complex number
     theResult = sqrt(x[1]^^2 + x[2]^^2);

     // Return the result
     return theReturn;
}

// Function to compute the complex reciprocate of a complex number
FLOATCOL iInv(FLOATCOL x)
{
     // Temporary variable to store the sum of the squares of the complex
     // number components
     FLOAT temp;

     // Temporary column to store the result of inverting the complex number
     FLOATCOL theResult;

     // Perform the sum of the squares of each component
     temp = x[1]^^2 + x[2]^^2;

     // Calculate the reciprocal
     theResult[2] = -(x[2]/temp);
     theResult[1] = x[1]/temp;

     // Return the result
     return theResult;
}
