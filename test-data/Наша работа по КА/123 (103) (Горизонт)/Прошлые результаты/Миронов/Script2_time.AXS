CurrentDS S0123;
Float dt,P;
Long i;
dT=0.5/3600;
P=0.0187778;
print P*3600,P*1800,P*900,P*7200.;
//P=0.0187778;
T0=22.81027778-P;
//t0_123_B=22.8025;
t0_123_B=22.802535;
//t0_123_V=22.87;
t0_123_V=22.869945;
t0_123_R=22.9375;

for (i=1;i<=480;i++){
t123_B[i]=t0_123_B+(i-1)*dT;
t123_V[i]=t0_123_V+(i-1)*dT;
t123_R[i]=t0_123_R+(i-1)*dT;
ph_123_B[i]=((t123_B[i]-T0)/P)-trunc((t123_B[i]-T0)/P);
ph_123_V[i]=((t123_V[i]-T0)/P)-trunc((t123_V[i]-T0)/P);
ph_123_R[i]=((t123_R[i]-T0)/P)-trunc((t123_R[i]-T0)/P);
}

phB=ph_123_B; 
B=s123_B;
phV=ph_123_V; 
V=s123_V;
phR=ph_123_R; 
R=s123_R;

Sort
	from DataSheet = S0123
	Columns = {phB,B}
	to DataSheet = S0123
	StartColumn = phB
	AscendingBy = {phB};
Sort
	from DataSheet = S0123
	Columns = {phV,V}
	to DataSheet = S0123
	StartColumn = phV
	AscendingBy = {phV};
Sort
	from DataSheet = S0123
	Columns = {phR,R}
	to DataSheet = S0123
	StartColumn = phR
	AscendingBy = {phR};
phB2=phB+1;
phV2=phV+1;
phR2=phR+1;
B_V=B-V; V_R=V-R;
