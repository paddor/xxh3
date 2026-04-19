# frozen_string_literal: true

require "digest"

require_relative "xxh3/xxh3"
require_relative "xxh3/version"

# XXH3 — Ruby bindings for the pure-Rust `xxhash-rust` crate.
#
# Provides both the 64-bit (`XXH3::Digest64`) and 128-bit (`XXH3::Digest128`)
# variants of Yann Collet's XXH3 hash, exposed through a standard
# `Digest::Class`-compatible API. For `Digest::XXH3` / `Digest::XXH128`
# aliases, `require "digest/xxh3"` instead.
module XXH3
  # One-shot helpers. Fastest path — no Ruby hasher object, no allocation
  # beyond the digest string. Equivalent to `Digest64.digest(data)` /
  # `Digest128.digest(data)` but skips the wrapper class.
  #
  # `xxh3_64_digest`  / `xxh3_128_digest` are implemented in Rust and
  # return binary strings (8 / 16 bytes respectively).


  class Digest64 < ::Digest::Class
    DIGEST_LENGTH = 8
    BLOCK_LENGTH  = 64


    def self.digest(data)
      XXH3.xxh3_digest(data)
    end


    def self.hexdigest(data)
      digest(data).unpack1("H*")
    end


    def initialize
      super
      @hasher = Hasher64.new
    end


    def reset
      @hasher.reset
      self
    end


    def update(data)
      @hasher.update(data)
      self
    end
    alias_method :<<, :update


    def finish
      @hasher.finish
    end


    def digest_length
      DIGEST_LENGTH
    end


    def block_length
      BLOCK_LENGTH
    end
  end


  class Digest128 < ::Digest::Class
    DIGEST_LENGTH = 16
    BLOCK_LENGTH  = 64


    def self.digest(data)
      XXH3.xxh128_digest(data)
    end


    def self.hexdigest(data)
      digest(data).unpack1("H*")
    end


    def initialize
      super
      @hasher = Hasher128.new
    end


    def reset
      @hasher.reset
      self
    end


    def update(data)
      @hasher.update(data)
      self
    end
    alias_method :<<, :update


    def finish
      @hasher.finish
    end


    def digest_length
      DIGEST_LENGTH
    end


    def block_length
      BLOCK_LENGTH
    end
  end
end
