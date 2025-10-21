//CurrentDS ALL_DSP090422;
CurrentDS ALL_DSP0904;
FloatCol T,Mag,phi0,mag0,phi,mag1,mag2,dmag,P,Teta;
Float P0,dP,T0,smag;
Long i,j,N;
N=21600;
smag=0.589178; dP=0.00001; T0=1; 
P0=0.18717;

ClearCol
	DataSheet = ALL_DSP0904
	 {phi..teta};
  phi0=(T-T0)/P0-trunc((T-T0)/P0);
  mag0=mag;
  Sort
	from DataSheet = ALL_DSP0904
	Columns = {phi0,mag0}
	to DataSheet = ALL_DSP0904
	StartColumn = phi0
	AscendingBy = {phi};
for (i=1;i<=3500;i++) {
  print i.;
  ClearCol
	DataSheet = ALL_DSP0904
	 {phi..dmag};
  P[i]=P0+i*dP;
  phi=(T-T0)/P[i]-trunc((T-T0)/P[i]);
  mag1=mag;
  Sort
	from DataSheet = ALL_DSP0904
	Columns = {phi,mag1}
	to DataSheet = ALL_DSP0904
	StartColumn = phi
	AscendingBy = {phi};
  ClearCol
	DataSheet = ALL_DSP0904
	 {dmag};
  CopyBlock
	from DataSheet = ALL_DSP0904
	Columns = {mag1}
	Rows = {2..21600}
	to DataSheet = ALL_DSP0904
	StartColumn = mag2
	StartRow = 1;
  mag2[N]=mag1[N];
  dmag=(mag1-mag2)^^2;
  Teta[i]=sum(dmag);
  Teta[i]=Teta[i]/smag/N;
}