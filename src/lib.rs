#![feature(coroutines, coroutine_trait)]

use std::ops::Coroutine;
use std::pin::Pin;

use wasm_bindgen::prelude::*;
use talc::*;
use std::cell::RefCell;

static mut ARENA: [u8; 10000] = [0; 10000];

#[global_allocator]
static ALLOCATOR: Talck<spin::Mutex<()>, ClaimOnOom> = Talc::new(unsafe {
    // if we're in a hosted environment, the Rust runtime may allocate before
    // main() is called, so we need to initialize the arena automatically
    ClaimOnOom::new(Span::from_array(core::ptr::addr_of!(ARENA).cast_mut()))
}).lock();

#[wasm_bindgen]
extern "C" {
    pub fn print(i: i32);
}

thread_local!(static TICK_CORO: RefCell<Pin<Box<dyn Coroutine<Yield = (), Return = ()>>>> = RefCell::new(Box::pin(
#[coroutine] || {
    let mut cnt = 0;
    loop {
        cnt += 1;
        print(cnt);
        yield;
    }
}
)));

#[wasm_bindgen]
pub fn tick() {
    TICK_CORO.with(|tick_coro| {
        let mut tick_coro = tick_coro.borrow_mut();
        Pin::new(&mut *tick_coro).resume(());
    });
}
