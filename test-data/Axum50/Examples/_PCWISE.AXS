/*
  _PCWISE.HST

  Piecewise linear function for nonlinear curve fitting

  piecewise() is a user-defined function for computing a 3 segment, 
  piecewise linear function.  It assumes the following model:

  y = a + b*x  if x < T1
  y = c + d*x  if x >= T1 and x < T2
  y = e + f*x  if x >= T2

  It is assumed that the line segments are connected, so that
     
  a + b*T1 = c + d*T1  (or that a = c + (d-b)*T1 )

  c + d*T2 = e + f*T2  (or that e = c + (d-f)*T2 )

  Only six parameters need to be estimated:  b, c, d, f, T1, and T2.
  The parameters a and e can be computed from the above equations.
*/
  

FLOATCOL  piecewise(FLOATCOL p, FLOATCOL x )
{
//   Note that in the above model:
//   b = p[1], c = p[2], d = p[3], f = p[4], T1 = p[5], T2 = p[6]

  FLOATCOL group1, group2, group3;

  group1  = x <  p[5];               // Column with 1's if x < T1
  group2  = (x >= p[5] && x < p[6]); // Column with 1's if 
                                     //     T1 <= x < T2
  group3  = x >= p[6];               // Column with 1's if x >= T2

  // Computing the a and e from the other parameters:

  FLOAT     a = p[2] + (p[3] - p[1])*p[5];
  FLOAT     e = p[2] + (p[3] - p[4])*p[6];

  // Where x < T1,        return  a + b*x
  // Where T1 <= x < T2,  return  c + d*x
  // Where x >= T2,       return  e + f*x

  return ( group1 * (a    + p[1]*x ) +  
           group2 * (p[2] + p[3]*x ) + 
           group3 * (e    + p[4]*x ) );
}

  
