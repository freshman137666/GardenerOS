#![no_std]
#![feature(linkage)]

#[macro_use]
pub mod console;
mod syscall;

use syscall::*;

#[panic_handler]
fn panic_handler(info: &core::panic::PanicInfo) -> ! {
    println!("{}", info);
    sys_exit(-1);
    loop {}
}

#[unsafe(no_mangle)]
#[linkage = "weak"]
fn main() -> i32 {
    panic!("Cannot find main!");
}

#[unsafe(no_mangle)]
#[linkage = "weak"]
pub extern "C" fn _start() -> ! {
    sys_exit(main());
    loop {}
}

pub fn write(fd: usize, buf: &[u8]) -> isize { 
    sys_write(fd, buf) 
}

pub fn exit(exit_code: i32) -> ! { 
    sys_exit(exit_code);
    loop {}
}

pub fn yield_() -> isize { sys_yield() }
pub fn get_time() -> isize { sys_get_time() }
