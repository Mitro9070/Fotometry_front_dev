CurrentDS Ekran_and_materials;
 Float  cnst_B=17.42984;
 Float  cnst_V=17.48913;
 Float  cnst_R=16.55803;

FloatCol LGNB=-2.5*log(NB)+cnst_B; 
FloatCol LGNV=-2.5*log(NV)+cnst_V; 
FloatCol LGNR=-2.5*log(NR)+cnst_R;

FloatCol B_V=LGNB-LGNV; 
FloatCol V_R=LGNV-LGNR;

FloatCol LGNB1=-2.5*log(NB-NB[6])+cnst_B; 
FloatCol LGNV1=-2.5*log(NV-NV[6])+cnst_V; 
FloatCol LGNR1=-2.5*log(NR-NR[6])+cnst_R;

FloatCol B_V1=LGNB1-LGNV1; 
FloatCol V_R1=LGNV1-LGNR1;
