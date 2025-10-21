CurrentDS MAG214;
Float dt,P,T0;
Long i;
dT=0.1/3600;

P=0.0174;
print P*3600,P*1800,P*900,P*7200.;
//P=0.0174;
T0=23.433440-P;
t0_214_B=23.43194444;
//t0_214_V=28.195;
t0_214_V=23.44638889;
//t0_214_R=28.26222222;
t0_214_R=23.46138889;

for (i=1;i<=480;i++){
t214_B[i]=t0_214_B+(i-1)*dT;
t214_V[i]=t0_214_V+(i-1)*dT;
t214_R[i]=t0_214_R+(i-1)*dT;
ph_214_B[i]=((t214_B[i]-T0)/P)-trunc((t214_B[i]-T0)/P);
ph_214_V[i]=((t214_V[i]-T0)/P)-trunc((t214_V[i]-T0)/P);
ph_214_R[i]=((t214_R[i]-T0)/P)-trunc((t214_R[i]-T0)/P);
};
phB=ph_214_B; 
B=s214_B1;
phV=ph_214_V; 
V=s214_V1;
phR=ph_214_R; 
R=s214_R1;

Sort
	from DataSheet = MAG214
	Columns = {phB,B}
	to DataSheet = MAG214
	StartColumn = phB
	AscendingBy = {phB};
Sort
	from DataSheet = MAG214
	Columns = {phV,V}
	to DataSheet = MAG214
	StartColumn = phV
	AscendingBy = {phV};
Sort
	from DataSheet = MAG214
	Columns = {phR,R}
	to DataSheet = MAG214
	StartColumn = phR
	AscendingBy = {phR};
phB2=phB+1;phV2=phV+1;phR2=phR+1;
B_V=B-V; V_R=V-R;



