//CurrentDS dsp090422b;
CurrentDS dsp090430b;
FloatCol T,Mag;
tB=tB/24;tV=tV/24;tR=tR/24;
B=B-B_STAT[5];V=V-V_STAT[5];R=R-R_STAT[5];
CopyCol
        from DataSheet = DSP090430b
         {tB,B}
        to DataSheet = DSP090430b
         {T,Mag};
AppendCol
        from DataSheet = DSP090430b
         {tV,V}
        to DataSheet = DSP090430b
         {T,Mag};
AppendCol
        from DataSheet = DSP090430b
         {tR,R}
        to DataSheet = DSP090430b
         {T,Mag};

