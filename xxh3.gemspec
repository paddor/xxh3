# frozen_string_literal: true

require_relative "lib/xxh3/version"

Gem::Specification.new do |spec|
  spec.name    = "xxh3"
  spec.version = XXH3::VERSION
  spec.authors = ["Patrik Wenger"]
  spec.email   = ["paddor@gmail.com"]

  spec.summary     = "XXH3 64-bit and 128-bit hashing for Ruby (Rust extension)"
  spec.description = <<~DESC
    Ruby bindings (via Rust/magnus) for XXH3 — the modern XXH family from
    Yann Collet. Exposes both the 64-bit (XXH3_64bits) and the 128-bit
    (XXH3_128bits) variants through a Digest::Base-compatible API. Backed by
    the pure-Rust `xxhash-rust` crate, so there's no system-library runtime
    dependency.
  DESC
  spec.homepage = "https://github.com/paddor/xxh3"
  spec.license  = "MIT"

  spec.required_ruby_version     = ">= 4.0.0"
  spec.required_rubygems_version = ">= 3.3.11"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir[
    "lib/**/*.rb",
    "ext/**/*.{rs,rb}",
    "**/Cargo.toml",
    "Cargo.lock",
    "LICENSE",
    "README.md",
    "CHANGELOG.md"
  ]

  spec.require_paths = ["lib"]
  spec.extensions    = ["ext/xxh3/extconf.rb"]

  spec.add_dependency "rb_sys", "~> 0.9"

  spec.add_development_dependency "rake",          "~> 13.0"
  spec.add_development_dependency "rake-compiler", "~> 1.2"
  spec.add_development_dependency "minitest",      "~> 5.0"
end
