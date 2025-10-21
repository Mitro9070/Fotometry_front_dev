CurrentDS DSP_F2_and_mat;

FloatCol LGNB=-2.5*log(NB); 
FloatCol LGNV=-2.5*log(NV); 
FloatCol LGNR=-2.5*log(NR);

FloatCol CB=LGNB-B; 
FloatCol CV=LGNV-V; 
FloatCol CR=LGNR-R;

Stats
	for DataSheet = DSP_F2_and_mat
	 {CB..CR}
	Mean
	Median
	ConfidenceInterval = 0.95
	OutputDS = DSP_F2_and_mat;

 Float  cnst_B=CB_STAT[2];
 Float  cnst_V=CV_STAT[2];
 Float  cnst_R=CR_STAT[2];

print cnst_B.;
print cnst_V.;
print cnst_R.;

/*
FloatCol LGNB1=LGNB-cnst_B; 
FloatCol LGNV1=LGNV-cnst_V; 
FloatCol LGNR1=LGNR-cnst_R;

FloatCol B_V=LGNB1-LGNV1; 
FloatCol V_R=LGNV1-LGNR1;

FloatCol LGNB1=-2.5*log(NB-NB[6])+cnst_B; 
FloatCol LGNV1=-2.5*log(NV-NV[6])+cnst_V; 
FloatCol LGNR1=-2.5*log(NR-NR[6])+cnst_R;

FloatCol B_V1=LGNB1-LGNV1; 
FloatCol V_R1=LGNV1-LGNR1;
*/