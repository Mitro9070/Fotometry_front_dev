CurrentDS DS2 (20);
FloatCol phi,B1,V1,R1,phi_m,B_m,V_m,R_m;
Float t,a;
Long i,j,k;
Long N=72;
Long m=20;
for (i=1;i<=N;i++) {
  t=0; 
  for (j=1;j<=m;j++) {t=t+phi[m*(i-1)+j];}   phi_m[i]=t/m;
  a=0; k=0;
  for (j=1;j<=m;j++) {a=a+B1[m*(i-1)+j]; if (B1[m*(i-1)+j]==0) k=k+0; else k=k+1;}   B_m[i]=a/k;
  a=0; k=0;
  for (j=1;j<=m;j++) {a=a+V1[m*(i-1)+j];  if (V1[m*(i-1)+j]==0) k=k+0; else k=k+1;}  V_m[i]=a/k;
  a=0; k=0;
  for (j=1;j<=m;j++) {a=a+R1[m*(i-1)+j];  if (R1[m*(i-1)+j]==0) k=k+0; else k=k+1;}  R_m[i]=a/k;
}