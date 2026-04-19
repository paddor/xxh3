# frozen_string_literal: true

# Opt-in alias into the `Digest::` namespace — mirrors the
# `require "digest/blake3"` pattern from Shopify/blake3-rb.
#
#   require "digest/xxh3"
#   Digest::XXH3.hexdigest("abc")     # 64-bit
#   Digest::XXH128.hexdigest("abc")   # 128-bit

require "xxh3"

module Digest
  XXH3   = ::XXH3::Digest64
  XXH128 = ::XXH3::Digest128
end
