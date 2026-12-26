#include <stdio.h>
long f(long n){return n<2?n:f(n-1)+f(n-2);}int main(){volatile long n=35;printf("%ld\n",f(n));}
