CurrentDS DSP1210;
Float h=26;
Float m=13;
Float s=01;
Float T=h+m/60+s/3600;
Print T.;
dt=0.5/3600; Print dt;
FillNumCol
	DataSheet = DSP1210
	 {TR04}
	using  "addseq"
	with Args = {-1, T, 0.0001388888889, 0};

