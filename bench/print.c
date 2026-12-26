#include <stdio.h>
#include <unistd.h>
int main(){char b[32];for(long i=0;i<2000000;i++){int n=snprintf(b,32,"HI %ld\n",i);if(write(1,b,n)<0)return 1;}}
