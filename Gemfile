# frozen_string_literal: true

source "https://rubygems.org"

gemspec

group :benchmark do
  gem "xxhash",      require: false  # C-ext wrapping upstream libxxhash (XXH32/XXH64)
  gem "murmurhash3", require: false  # pure-C MurmurHash3 x86/x64 32/128
end
