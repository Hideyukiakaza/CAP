fn main(){let a=std::hint::black_box([1i64,2,3,4,5,6,7,8]);let mut s=0;for _ in 0..20000000{for i in 0..8{s+=std::hint::black_box(&a)[i];}}println!("{}",s);}
