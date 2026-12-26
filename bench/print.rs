use std::io::Write;use std::os::fd::FromRawFd;fn main(){let mut o=unsafe{std::fs::File::from_raw_fd(1)};for i in 0..2000000u64{o.write_all(format!("HI {}\n",i).as_bytes()).unwrap();}}
