struct P{x:i64,y:i64}fn main(){let mut s=0;for i in 0..std::hint::black_box(3000000i64){let p=std::hint::black_box(P{x:i,y:2});s+=p.x+p.y;}println!("{}",s);}
