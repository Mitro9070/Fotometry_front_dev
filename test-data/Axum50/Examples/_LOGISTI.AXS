/*
 *  _LOGISTI.HST
 *
 *  Function to compute starting values for the logistic function
 *  for nonlinear curvefitting
 *
 *  Logistic function:  (p1 - p4)/(1 + (x/p3)^^p2) + p4
*/

VOID logisticinit(FLOATCOL p, FLOATCOL y, FLOATCOL x)
{
   FLOATCOL coefs[2] = 0.0;

   // Set p1 and p4 to just outside of the min and max of y
   p[1] = min(y) - .001;
   p[4] = max(y) + .001;
   
   // Create temporary columns to store transformations
   FLOATCOL tempy = log((p[1] - y)/(y - p[4]));
   FLOATCOL tempx = log(x);

   // Do a regression using the temporary variables
   polyreg(tempy, tempx, 1, coefs);

   // Set p2 to the estimated slope
   p[2] = coefs[2];

   // Set p3 to a transformation of the intercept and p2
   p[3] = 10^^(-coefs[1]/p[2]);
}

