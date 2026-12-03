# Changelog

## Unreleased

- Drop the unused `rb-sys` build dependency, which cargo 1.100 warns
  about.

## 0.1.0 (2026-04-19)

Initial release.

- `XXH3.xxh3_digest(bytes)` — one-shot 64-bit XXH3 digest.
- `XXH3.xxh128_digest(bytes)` — one-shot 128-bit XXH3 digest.
- `XXH3::Digest64` / `XXH3::Digest128` — streaming hashers with a
  `Digest::Class`-compatible API (`#update`/`#<<`/`#reset`/`#digest`/
  `#hexdigest`/`#finish`).
- `require "digest/xxh3"` installs `Digest::XXH3` (64-bit) and
  `Digest::XXH128` (128-bit) aliases — mirrors the convention from
  Shopify/blake3-rb.
- Backed by the pure-Rust
  [`xxhash-rust`](https://crates.io/crates/xxhash-rust) crate (no
  system-library runtime dependency).
