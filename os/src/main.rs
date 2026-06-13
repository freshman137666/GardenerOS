#![no_std]
#![no_main]
#![feature(alloc_error_handler)]

use core::arch::global_asm;

extern crate alloc;

#[macro_use]
extern crate bitflags;

#[macro_use]
mod console;
mod lang_items;
mod sbi;
mod syscall;
mod trap;
mod loader;
mod config;
mod task;
mod timer;
mod sync;
mod mm;

global_asm!(include_str!("entry.asm"));
global_asm!(include_str!("link_app.S"));

fn clear_bss() {
    extern "C" {
        fn sbss();
        fn ebss();
    }
    unsafe {
        core::slice::from_raw_parts_mut(
            sbss as *const () as usize as *mut u8,
            ebss as *const () as usize - sbss as *const () as usize,
        ).fill(0);
    }
}

#[unsafe(no_mangle)]
pub fn rust_main() -> ! {
    clear_bss();
    println!("[kernel] Hello, world!");
    // 初始化堆、物理页帧、激活内核独立分页
    mm::init();
    println!("[kernel] back to world!");
    // 执行地址空间多级页表重映射完整性测试
    mm::remap_test();
    // 部署跳板异常控制流
    trap::init();
    trap::enable_timer_interrupt();
    timer::set_next_trigger();
    // 基于全新的分页模式流转调度
    task::run_first_task();
    panic!("Unreachable in rust_main!");
}
