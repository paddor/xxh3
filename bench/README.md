# Benchmark

`bench/bench.rb` measures one-shot throughput of `XXH3.xxh3_digest` and
`XXH3.xxh128_digest` against other Ruby hash bindings across a range of
input sizes.

Compared algorithms:

- **XXH3_64 / XXH3_128** — this gem (Rust, `xxhash-rust` crate).
- **XXH64 / XXH32** — `xxhash` gem (C extension around upstream libxxhash).
- **Murmur3 x64/128, Murmur3 x86/32** — `murmurhash3` gem.
- **SHA1** — `digest` stdlib, as a cryptographic baseline.

## Running

```sh
bundle install
bundle exec rake compile
bundle exec ruby --yjit bench/bench.rb
```

Each row targets ≥0.5 s of wall time via an adaptive iteration picker,
preceded by 100 warmup calls so the first row isn't penalized.

## Results

Ruby 4.0.2 + YJIT, `xxh3` 0.1.0, x86_64-linux. `GB/s` is input-size
throughput; the `vs XXH3_64` column is the ratio of that row to XXH3_64
at the same input size.

```
=== input size: 16 B ===
algorithm           iterations           ns/op        GB/s
XXH3_64                3357210         206.6 ns      0.08
XXH3_128               2633732         243.6 ns      0.07 (0.8x vs XXH3_64)
XXH64 (xxhash)         3437044         173.0 ns      0.09 (1.2x vs XXH3_64)
XXH32 (xxhash)         3456049         182.0 ns      0.09 (1.1x vs XXH3_64)
Murmur3 x64/128        2327932         264.7 ns      0.06 (0.8x vs XXH3_64)
Murmur3 x86/32         3647963         165.6 ns      0.10 (1.2x vs XXH3_64)
Digest::SHA1            499595        1432.4 ns      0.01 (0.1x vs XXH3_64)

=== input size: 64 B ===
algorithm           iterations           ns/op        GB/s
XXH3_64                2965750         206.6 ns      0.31
XXH3_128               2792269         220.0 ns      0.29 (0.9x vs XXH3_64)
XXH64 (xxhash)         2770923         191.9 ns      0.33 (1.1x vs XXH3_64)
XXH32 (xxhash)         3796500         137.7 ns      0.46 (1.5x vs XXH3_64)
Murmur3 x64/128        2730936         208.4 ns      0.31 (1.0x vs XXH3_64)
Murmur3 x86/32         4194304         125.8 ns      0.51 (1.6x vs XXH3_64)
Digest::SHA1            433443        1328.1 ns      0.05 (0.2x vs XXH3_64)

=== input size: 256 B ===
algorithm           iterations           ns/op        GB/s
XXH3_64                3191366         188.8 ns      1.36
XXH3_128               2955819         201.0 ns      1.27 (0.9x vs XXH3_64)
XXH64 (xxhash)         4194304         140.0 ns      1.83 (1.3x vs XXH3_64)
XXH32 (xxhash)         3987540         150.8 ns      1.70 (1.3x vs XXH3_64)
Murmur3 x64/128        2627467         226.4 ns      1.13 (0.8x vs XXH3_64)
Murmur3 x86/32         3261718         185.9 ns      1.38 (1.0x vs XXH3_64)
Digest::SHA1            351859        1789.9 ns      0.14 (0.1x vs XXH3_64)

=== input size: 1 KiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                3891970         238.3 ns      4.30
XXH3_128               2486699         234.0 ns      4.38 (1.0x vs XXH3_64)
XXH64 (xxhash)         3120323         184.9 ns      5.54 (1.3x vs XXH3_64)
XXH32 (xxhash)         2437738         268.9 ns      3.81 (0.9x vs XXH3_64)
Murmur3 x64/128        1379966         382.2 ns      2.68 (0.6x vs XXH3_64)
Murmur3 x86/32         1308694         441.6 ns      2.32 (0.5x vs XXH3_64)
Digest::SHA1            191346        3298.8 ns      0.31 (0.1x vs XXH3_64)

=== input size: 4 KiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                1651367         393.0 ns     10.42
XXH3_128               1501557         406.4 ns     10.08 (1.0x vs XXH3_64)
XXH64 (xxhash)         2027182         460.9 ns      8.89 (0.9x vs XXH3_64)
XXH32 (xxhash)          904520         656.0 ns      6.24 (0.6x vs XXH3_64)
Murmur3 x64/128         808559         783.0 ns      5.23 (0.5x vs XXH3_64)
Murmur3 x86/32          626364        1436.6 ns      2.85 (0.3x vs XXH3_64)
Digest::SHA1             65536        8041.3 ns      0.51 (0.0x vs XXH3_64)

=== input size: 16 KiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                 564223         909.4 ns     18.02
XXH3_128                662562         971.3 ns     16.87 (0.9x vs XXH3_64)
XXH64 (xxhash)          482682        1248.3 ns     13.13 (0.7x vs XXH3_64)
XXH32 (xxhash)          242514        2251.6 ns      7.28 (0.4x vs XXH3_64)
Murmur3 x64/128         260602        2367.0 ns      6.92 (0.4x vs XXH3_64)
Murmur3 x86/32          131072        5755.6 ns      2.85 (0.2x vs XXH3_64)
Digest::SHA1             21543       30532.8 ns      0.54 (0.0x vs XXH3_64)

=== input size: 64 KiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                 171727        3426.7 ns     19.13
XXH3_128                172140        3488.4 ns     18.79 (1.0x vs XXH3_64)
XXH64 (xxhash)          134217        4561.4 ns     14.37 (0.8x vs XXH3_64)
XXH32 (xxhash)           64822        8610.2 ns      7.61 (0.4x vs XXH3_64)
Murmur3 x64/128          65536        8694.5 ns      7.54 (0.4x vs XXH3_64)
Murmur3 x86/32           28158       21455.9 ns      3.05 (0.2x vs XXH3_64)
Digest::SHA1              5540      107735.7 ns      0.61 (0.0x vs XXH3_64)

=== input size: 256 KiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                  47473       12588.2 ns     20.82
XXH3_128                 47519       12477.3 ns     21.01 (1.0x vs XXH3_64)
XXH64 (xxhash)           33347       18244.5 ns     14.37 (0.7x vs XXH3_64)
XXH32 (xxhash)           16643       34921.9 ns      7.51 (0.4x vs XXH3_64)
Murmur3 x64/128          17591       37526.4 ns      6.99 (0.3x vs XXH3_64)
Murmur3 x86/32            6731       85902.5 ns      3.05 (0.1x vs XXH3_64)
Digest::SHA1              2048      432568.9 ns      0.61 (0.0x vs XXH3_64)

=== input size: 1 MiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                  11700       51056.3 ns     20.54
XXH3_128                 11417       51407.4 ns     20.40 (1.0x vs XXH3_64)
XXH64 (xxhash)            8557       70035.0 ns     14.97 (0.7x vs XXH3_64)
XXH32 (xxhash)            4290      139642.6 ns      7.51 (0.4x vs XXH3_64)
Murmur3 x64/128           4411      138806.7 ns      7.55 (0.4x vs XXH3_64)
Murmur3 x86/32            2048      340972.9 ns      3.08 (0.1x vs XXH3_64)
Digest::SHA1              1024     1743585.3 ns      0.60 (0.0x vs XXH3_64)

=== input size: 4 MiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                   4708      211673.5 ns     19.81
XXH3_128                  2961      227339.4 ns     18.45 (0.9x vs XXH3_64)
XXH64 (xxhash)            2048      315021.5 ns     13.31 (0.7x vs XXH3_64)
XXH32 (xxhash)            1024      668565.4 ns      6.27 (0.3x vs XXH3_64)
Murmur3 x64/128           1024      595302.8 ns      7.05 (0.4x vs XXH3_64)
Murmur3 x86/32            1024     1466932.7 ns      2.86 (0.1x vs XXH3_64)
Digest::SHA1              1024     7519341.5 ns      0.56 (0.0x vs XXH3_64)

=== input size: 16 MiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                   1024     1625809.0 ns     10.32
XXH3_128                  1024     1617780.3 ns     10.37 (1.0x vs XXH3_64)
XXH64 (xxhash)            1024     1913872.5 ns      8.77 (0.8x vs XXH3_64)
XXH32 (xxhash)            1024     3279265.3 ns      5.12 (0.5x vs XXH3_64)
Murmur3 x64/128           1024     3251933.9 ns      5.16 (0.5x vs XXH3_64)
Murmur3 x86/32            1024     6809403.2 ns      2.46 (0.2x vs XXH3_64)
Digest::SHA1              1024    28051806.8 ns      0.60 (0.1x vs XXH3_64)

=== input size: 64 MiB ===
algorithm           iterations           ns/op        GB/s
XXH3_64                   1024     6558703.7 ns     10.23
XXH3_128                  1024     6689900.8 ns     10.03 (1.0x vs XXH3_64)
XXH64 (xxhash)            1024     7642315.8 ns      8.78 (0.9x vs XXH3_64)
XXH32 (xxhash)            1024    12551345.3 ns      5.35 (0.5x vs XXH3_64)
Murmur3 x64/128           1024    12429543.9 ns      5.40 (0.5x vs XXH3_64)
Murmur3 x86/32            1024    23789180.7 ns      2.82 (0.3x vs XXH3_64)
Digest::SHA1              1024   113368312.9 ns      0.59 (0.1x vs XXH3_64)
```

## Notes

- Peak one-shot throughput is ~20 GB/s at 256 KiB–1 MiB, matching the
  roughly-1-byte-per-cycle claim from the upstream algorithm.
- XXH3_64 beats XXH64 from 4 KiB onwards (up to 1.4× at 1 MiB).
- Below ~1 KiB, raw XXH64 wins slightly — the gap is fixed Ruby→Rust
  call overhead (magnus dispatch + `RString` → slice), not hashing work.
  Callers that only need a `Hash` key or a bucket index can skip the
  output `String` allocation with `XXH3.xxh3_int` / `xxh128_int`.
- Throughput falls off past ~4 MiB because the input no longer fits in
  L2; the 64 MiB row is DRAM-bandwidth-bound, not ALU-bound.
- SHA1 is included only as a familiar baseline: ~0.6 GB/s flat at every
  size — ~34× slower than XXH3_64 on a 1 MiB input.
