CurrentDS DS2;
FloatCol phi,B,V,R,B1,V1,R1,phi10,B10,V10,R10;
Float t,a;
Long i,j,k;
for (i=1;i<=720;i++) {
  t=0; 
  for (j=1;j<=10;j++) {t=t+phi[10*(i-1)+j];}   phi10[i]=t/10;
  a=0; k=0;
  for (j=1;j<=10;j++) {a=a+B1[10*(i-1)+j]; if (B1[10*(i-1)+j]==0) k=k+0; else k=k+1;}   B10[i]=a/k;
  a=0; k=0;
  for (j=1;j<=10;j++) {a=a+V1[10*(i-1)+j];  if (V1[10*(i-1)+j]==0) k=k+0; else k=k+1;}  V10[i]=a/k;
  a=0; k=0;
  for (j=1;j<=10;j++) {a=a+R1[10*(i-1)+j];  if (R1[10*(i-1)+j]==0) k=k+0; else k=k+1;}  R10[i]=a/k;
}