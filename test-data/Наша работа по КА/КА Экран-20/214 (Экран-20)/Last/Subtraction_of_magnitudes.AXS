//substraction of magnitudes
float k=-2.5/ln(10); 
float m12=11.02;
float m2=11.69;
float dm=m12-m2;
float dm1=k*ln(exp(dm/k)-1);
float m1=m2+dm1;
print m1,"  ",m2,"  ",m12;

