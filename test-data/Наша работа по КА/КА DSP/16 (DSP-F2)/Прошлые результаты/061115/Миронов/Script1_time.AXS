CurrentDS S0016;
Float dt,P;
Long i;
dT=0.5/3600;

P=0.010472;
print P*3600,P*1800,P*900.;
//P=0.0104629167;
T0=23.489722223-P;
//t0_16_B=23.48388889;
t0_16_B=23.48388889;
t0_16_V=23.55194444;
//t0_16_R=23.62083333;
t0_16_R=23.62085;


for (i=1;i<=480;i++){
t16_B[i]=t0_16_B+(i-1)*dT;
t16_V[i]=t0_16_V+(i-1)*dT;
t16_R[i]=t0_16_R+(i-1)*dT;
ph_16_B[i]=((t16_B[i]-T0)/P)-trunc((t16_B[i]-T0)/P);
ph_16_V[i]=((t16_V[i]-T0)/P)-trunc((t16_V[i]-T0)/P);
ph_16_R[i]=((t16_R[i]-T0)/P)-trunc((t16_R[i]-T0)/P);
}
phB=ph_16_B; 
B=s16B;
phV=ph_16_V;
V=s16V; 
phR=ph_16_R; 
 R=s16R;

Sort
	from DataSheet = S0016
	Columns = {phB,B}
	to DataSheet = S0016
	StartColumn = phB
	AscendingBy = {phB};
Sort
	from DataSheet = S0016
	Columns = {phV,V}
	to DataSheet = S0016
	StartColumn = phV
	AscendingBy = {phV};
Sort
	from DataSheet = S0016
	Columns = {phR,R}
	to DataSheet = S0016
	StartColumn = phR
	AscendingBy = {phR};
phB2=phB+1;phV2=phV+1;phR2=phR+1;
B_V=B-V; V_R=V-R;



