use magnus::{function, method, prelude::*, r_string::RString, Error, Ruby};
use std::cell::RefCell;
use xxhash_rust::xxh3::{xxh3_128, xxh3_64, Xxh3};

// All of the hot-path `unsafe { ... as_slice() }` calls below borrow the
// RString bytes directly and hand them to a pure-compute xxhash-rust
// function. The SAFETY invariant in every case is the same: between
// `as_slice` and the return of the hashing function we never call back
// into Ruby, allocate Ruby objects, or otherwise give the GC a chance
// to run — so the borrowed slice stays valid. Skipping the defensive
// `.to_vec()` is where we win a full input-sized memcpy vs the old
// version; for a 1 MiB input that's on the order of 85 µs.

// ---------- streaming 64-bit hasher ----------

#[magnus::wrap(class = "XXH3::Hasher64", free_immediately, size)]
struct Hasher64 {
    inner: RefCell<Xxh3>,
}

fn h64_new() -> Hasher64 {
    Hasher64 { inner: RefCell::new(Xxh3::new()) }
}


fn h64_update(rb_self: &Hasher64, data: RString) {
    unsafe { rb_self.inner.borrow_mut().update(data.as_slice()) };
}


fn h64_finish(ruby: &Ruby, rb_self: &Hasher64) -> RString {
    let h: u64 = rb_self.inner.borrow().digest();
    ruby.str_from_slice(&h.to_be_bytes())
}


fn h64_reset(rb_self: &Hasher64) {
    rb_self.inner.borrow_mut().reset();
}


// ---------- streaming 128-bit hasher ----------

// `xxhash-rust` uses a single `Xxh3` streaming struct that can emit
// either a 64-bit digest (`digest()`) or a 128-bit digest (`digest128()`)
// from the same state. We wrap it in a second Ruby class so the 128-bit
// hasher has a distinct identity and can't accidentally produce a u64.

#[magnus::wrap(class = "XXH3::Hasher128", free_immediately, size)]
struct Hasher128 {
    inner: RefCell<Xxh3>,
}

fn h128_new() -> Hasher128 {
    Hasher128 { inner: RefCell::new(Xxh3::new()) }
}


fn h128_update(rb_self: &Hasher128, data: RString) {
    unsafe { rb_self.inner.borrow_mut().update(data.as_slice()) };
}


fn h128_finish(ruby: &Ruby, rb_self: &Hasher128) -> RString {
    let h: u128 = rb_self.inner.borrow().digest128();
    ruby.str_from_slice(&h.to_be_bytes())
}


fn h128_reset(rb_self: &Hasher128) {
    rb_self.inner.borrow_mut().reset();
}


// ---------- one-shot module functions ----------

fn xxh3_digest(ruby: &Ruby, data: RString) -> RString {
    let h: u64 = unsafe { xxh3_64(data.as_slice()) };
    ruby.str_from_slice(&h.to_be_bytes())
}


fn xxh128_digest(ruby: &Ruby, data: RString) -> RString {
    let h: u128 = unsafe { xxh3_128(data.as_slice()) };
    ruby.str_from_slice(&h.to_be_bytes())
}


// Integer-returning variants skip the 8/16-byte Ruby String allocation
// on the output side — callers that only need a Hash key or a bucket
// index don't need the binary digest, and this saves the Ruby GC from
// minting a short-lived String on every call.

fn xxh3_int(data: RString) -> u64 {
    unsafe { xxh3_64(data.as_slice()) }
}


fn xxh128_int(data: RString) -> u128 {
    unsafe { xxh3_128(data.as_slice()) }
}


#[magnus::init]
fn init(ruby: &Ruby) -> Result<(), Error> {
    let module = ruby.define_module("XXH3")?;

    module.define_module_function("xxh3_digest",   function!(xxh3_digest,   1))?;
    module.define_module_function("xxh128_digest", function!(xxh128_digest, 1))?;
    module.define_module_function("xxh3_int",      function!(xxh3_int,      1))?;
    module.define_module_function("xxh128_int",    function!(xxh128_int,    1))?;

    let h64 = module.define_class("Hasher64", ruby.class_object())?;
    h64.define_singleton_method("new",    function!(h64_new,    0))?;
    h64.define_method("update",           method!(h64_update,   1))?;
    h64.define_method("finish",           method!(h64_finish,   0))?;
    h64.define_method("reset",            method!(h64_reset,    0))?;

    let h128 = module.define_class("Hasher128", ruby.class_object())?;
    h128.define_singleton_method("new",   function!(h128_new,   0))?;
    h128.define_method("update",          method!(h128_update,  1))?;
    h128.define_method("finish",          method!(h128_finish,  0))?;
    h128.define_method("reset",           method!(h128_reset,   0))?;

    Ok(())
}


#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn streaming_matches_one_shot_64() {
        let data = b"the quick brown fox jumps over the lazy dog";
        let one  = xxh3_64(data);
        let mut h = Xxh3::new();
        h.update(&data[..10]);
        h.update(&data[10..]);
        assert_eq!(one, h.digest());
    }


    #[test]
    fn streaming_matches_one_shot_128() {
        let data = b"the quick brown fox jumps over the lazy dog";
        let one  = xxh3_128(data);
        let mut h = Xxh3::new();
        h.update(&data[..10]);
        h.update(&data[10..]);
        assert_eq!(one, h.digest128());
    }
}
