CurrentDS S21132;
Float dt,P,T0;
Long i;
dT=0.5/3600;

P=0.01317; //P=0.0131416 - may be best value
print P*3600,P*1800,P*900,P*7200.;
//P=0.01317457143;
T0=28.13375-P;
t0_21132_B=28.12722222;
//t0_21132_V=28.195;
t0_21132_V=28.19487;
//t0_21132_R=28.26222222;
t0_21132_R=28.26218;

for (i=1;i<=480;i++){
t21132_B[i]=t0_21132_B+(i-1)*dT;
t21132_V[i]=t0_21132_V+(i-1)*dT;
t21132_R[i]=t0_21132_R+(i-1)*dT;
ph_21132_B[i]=((t21132_B[i]-T0)/P)-trunc((t21132_B[i]-T0)/P);
ph_21132_V[i]=((t21132_V[i]-T0)/P)-trunc((t21132_V[i]-T0)/P);
ph_21132_R[i]=((t21132_R[i]-T0)/P)-trunc((t21132_R[i]-T0)/P);
};
phB=ph_21132_B; 
B=s21132_B;
phV=ph_21132_V; 
V=s21132_V;
phR=ph_21132_R; 
R=s21132_R;

Sort
	from DataSheet = S21132
	Columns = {phB,B}
	to DataSheet = S21132
	StartColumn = phB
	AscendingBy = {phB};
Sort
	from DataSheet = S21132
	Columns = {phV,V}
	to DataSheet = S21132
	StartColumn = phV
	AscendingBy = {phV};
Sort
	from DataSheet = S21132
	Columns = {phR,R}
	to DataSheet = S21132
	StartColumn = phR
	AscendingBy = {phR};
phB2=phB+1;phV2=phV+1;phR2=phR+1;
B_V=B-V; V_R=V-R;



