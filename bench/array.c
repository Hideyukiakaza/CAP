#include <stdio.h>
int main(){volatile long v[8]={1,2,3,4,5,6,7,8};long s=0;for(long r=0;r<20000000;r++)for(int i=0;i<8;i++)s+=v[i];printf("%ld\n",s);}
