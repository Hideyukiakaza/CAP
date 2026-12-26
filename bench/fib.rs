fn f(n:i64)->i64{if n<2{n}else{f(n-1)+f(n-2)}}fn main(){println!("{}",f(std::hint::black_box(35)));}
