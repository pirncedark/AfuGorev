#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

#[global_allocator]
static ALLOCATOR: afugorev_native::CountingAllocator = afugorev_native::CountingAllocator::new();

fn main() -> anyhow::Result<()> {
    ALLOCATOR.register();
    afugorev_native::run()
}
