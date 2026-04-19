# frozen_string_literal: true

# Throughput microbench: XXH3_64 / XXH3_128 (this gem) vs
# stdlib MD5 / SHA1 / SHA256 / SHA512 at a range of input sizes.
#
# Usage:
#   bundle exec ruby --yjit bench/bench.rb

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "xxh3"
require "digest"
require "xxhash"       # XXH32 / XXH64 (C ext wrapping upstream libxxhash)
require "murmurhash3"  # MurmurHash3 x86/32 and x64/128

SIZES = [
  16, 64, 256, 1024, 4096, 16_384, 65_536, 262_144, 1_048_576,
  4 * 1_048_576, 16 * 1_048_576, 64 * 1_048_576
].freeze

MIN_SECONDS  = 0.5
INITIAL_ITER = 1024

def pick_iterations(target_seconds, payload, &block)
  iter = INITIAL_ITER
  loop do
    t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    iter.times { block.call(payload) }
    dt = Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0
    return [iter, dt] if dt >= target_seconds

    iter = (iter * (target_seconds / [dt, 0.001].max) * 1.2).to_i.clamp(iter * 2, iter * 64)
  end
end


def measure(label, payload)
  iter, dt = pick_iterations(MIN_SECONDS, payload) { |p| yield p }
  ns_per   = (dt / iter) * 1e9
  gb_per_s = (payload.bytesize * iter) / dt / 1e9
  [label, iter, ns_per, gb_per_s]
end


ALGOS = {
  # this gem
  "XXH3_64       "  => ->(p) { XXH3.xxh3_digest(p) },
  "XXH3_128      "  => ->(p) { XXH3.xxh128_digest(p) },

  # other non-cryptographic hashes (for a fair in-family comparison)
  "XXH64 (xxhash)"  => ->(p) { XXhash.xxh64(p) },
  "XXH32 (xxhash)"  => ->(p) { XXhash.xxh32(p) },
  "Murmur3 x64/128" => ->(p) { MurmurHash3::V128.str_hash(p) },
  "Murmur3 x86/32"  => ->(p) { MurmurHash3::V32.str_hash(p) },

  # cryptographic (baseline)
  "Digest::SHA1  "  => ->(p) { Digest::SHA1.digest(p) },
}.freeze

puts "Ruby:    #{RUBY_DESCRIPTION}"
puts "YJIT:    #{defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled? ? "on" : "off"}"
puts "xxh3:    #{XXH3::VERSION}"
puts

SIZES.each do |n|
  payload = ("x" * n).b
  puts format("=== input size: %s (%d bytes) ===", n < 1024 ? "#{n} B" : "#{n / 1024} KiB", n)
  puts format("%-16s  %12s  %14s  %10s", "algorithm", "iterations", "ns/op", "GB/s")

  rows = ALGOS.map do |label, fn|
    # warm up briefly so the first row isn't penalized
    100.times { fn.call(payload) }
    measure(label, payload) { |p| fn.call(p) }
  end

  xxh64 = rows.find { |r| r[0].start_with?("XXH3_64") }
  rows.each do |label, iter, ns_per, gb_per_s|
    rel = xxh64 && xxh64 != [label, iter, ns_per, gb_per_s] ? format(" (%.1fx vs XXH3_64)", gb_per_s / xxh64[3]) : ""
    puts format("%-16s  %12d  %12.1f ns  %8.2f%s", label, iter, ns_per, gb_per_s, rel)
  end
  puts
end
