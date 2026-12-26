#include <stdio.h>
typedef struct{long x,y;}P;int main(){volatile long n=3000000;long s=0,m=n;for(long i=0;i<m;i++){volatile P p={i,2};s+=p.x+p.y;}printf("%ld\n",s);}
