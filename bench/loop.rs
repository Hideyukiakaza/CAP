use std::hint::black_box as b;fn main(){let mut s=0i64;for i in 0..b(300000000i64){s+=i%7;}println!("{}",s);}
