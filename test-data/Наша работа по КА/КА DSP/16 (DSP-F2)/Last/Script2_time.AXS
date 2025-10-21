CurrentDS DS2;
FloatCol t16,B,V,R,phi_,B_,V_,R_,phi,B1,V1,R1;
Float dt,P;
Long i,j,k,m;
Long nl = 480; //число точек в серии
Long nn = 1; // количество серий
//dT=0.5/3600;
//P=0.0104639;
P=0.0104639;
T0=23.489722-P;
for (i=1;i<=3*nl*nn;i++){
phi_[i]=((t16[i]-T0)/P)-trunc((t16[i]-T0)/P);
}
B_=B; V_=V;R_=R;
Sort
	from DataSheet = DS2
	Columns = {phi_,B_,V_,R_}
	to DataSheet = DS2
	StartColumn = 9
	AscendingBy = {phi_};

m=10;
FloatCol phi_m,B_m,V_m,R_m,phi_m1,B_V_m,V_R_m;
ClearCol
	DataSheet = DS2
	 {13..19};
Float t,a;
for (i=1;i<=((3*nl*nn)/m);i++) {
  t=0; 
  for (j=1;j<=m;j++) {t=t+phi[m*(i-1)+j];}   phi_m[i]=t/m;
  a=0; k=0;
  for (j=1;j<=m;j++) {a=a+B1[m*(i-1)+j]; if (B1[m*(i-1)+j]==0) k=k+0; else k=k+1;}   B_m[i]=a/k;
  a=0; k=0;
  for (j=1;j<=m;j++) {a=a+V1[m*(i-1)+j];  if (V1[m*(i-1)+j]==0) k=k+0; else k=k+1;}  V_m[i]=a/k;
  a=0; k=0;
  for (j=1;j<=m;j++) {a=a+R1[m*(i-1)+j];  if (R1[m*(i-1)+j]==0) k=k+0; else k=k+1;}  R_m[i]=a/k;
}
phi_m1=phi_m+1;
B_V_m=B_m-V_m; V_R_m=V_m-R_m; 

