void _u_mean( LONG numOutputPts, FLOATCOL xCol, FLOATCOL yCol, FLOATCOL zCol, FLOATCOL wCol, LONG panelNum)
{
	FLOAT xmean ;
	FLOAT xmin;
	FLOAT xmax;
	FLOAT ymean;
	FLOAT ymin;
	FLOAT ymax;

	xmean = mean( xCol );
            xmin    = min ( xCol );
	xmax   = max( xCol );
    	
            ymean = mean( yCol );
	ymin    = min( yCol );
            ymax   = max( yCol );

	xCol = missings( 5 );
	yCol = missings( 5 );

	xCol[1] = xmin;
	yCol[1] = ymean;

	xCol[2] = xmax;
	yCol[2] = ymean;

	xCol[3] = xmean;
	yCol[3] = ymean;
	
	xCol[4] = xmean;
	yCol[4] = ymin;
	
	xCol[5] = xmean;
	yCol[5] = ymax;
	
		
}