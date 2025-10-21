/*
  _LOGIST.HST

  Four parameter logistic function

*/

FLOATCOL logistic(FLOATCOL p, FLOATCOL x)
{
  return ( ((p[1]-p[4])/(1 + (x/p[3])^^p[2]) + p[4]) );
}
