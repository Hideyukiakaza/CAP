#include <stdio.h>
#include <stdlib.h>
int main(){volatile long n=300000000;long s=0,m=n;for(long i=0;i<m;i++)s+=i%7;printf("%ld\n",s);}
