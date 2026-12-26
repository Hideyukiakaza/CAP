#include <stdio.h>
int main(){volatile long n=10000000;double x=0;long m=n;for(long i=0;i<m;i++)x+=1.5;printf("%.1f\n",x);}
