void _u_meanx( LONG numOutputPoints, FLOATCOL xCol, FLOATCOL yCol, 
  FLOATCOL zCol, FLOATCOL wCol, LONG panelNum )
{
  FLOAT xmean ;
  FLOAT ymin;
  FLOAT ymax;
    	
  xmean = mean( xCol );
  ymin  = min( yCol );
  ymax =  max( yCol );
	
  xCol = addseq( 2, xmean, 0 );
  yCol = addseq( 2, ymin, (ymax - ymin));

	
}
