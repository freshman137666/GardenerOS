mod heap_allocator;
mod address;
mod frame_allocator;
mod page_table;
mod memory_set;

use address::{VPNRange, StepByOne};
pub use address::{PhysAddr, VirtAddr, PhysPageNum, VirtPageNum};
pub use frame_allocator::{FrameTracker, frame_alloc};
pub use page_table::{PageTableEntry, PageTable, PTEFlags, translated_byte_buffer};
pub use memory_set::{MemorySet, KERNEL_SPACE, MapPermission, remap_test};

pub fn init() {
    heap_allocator::init_heap();
    frame_allocator::init_frame_allocator();
    KERNEL_SPACE.exclusive_access().activate();
}
