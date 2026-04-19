# frozen_string_literal: true

require_relative "test_helper"

describe XXH3::Digest64 do
  # XXH3_64bits("") with the default secret is specified as
  # 0x2d06800538d394c2 by the reference implementation (upstream
  # `xxhash` repo, `tests/sanity/vectors.h`).
  EMPTY_HEX_64 = "2d06800538d394c2"


  it "returns an 8-byte binary digest" do
    d = XXH3::Digest64.digest("abc")
    assert_equal Encoding::BINARY, d.encoding
    assert_equal 8, d.bytesize
  end


  it "matches the reference vector for the empty input" do
    assert_equal EMPTY_HEX_64, XXH3::Digest64.hexdigest("")
  end


  it "produces stable 16-hex-char output" do
    assert_match(/\A\h{16}\z/, XXH3::Digest64.hexdigest("abc"))
  end


  it "agrees with the one-shot module helper" do
    data = "hello, xxh3"
    assert_equal XXH3.xxh3_digest(data), XXH3::Digest64.digest(data)
  end


  it "streams chunks identically to a one-shot" do
    data = "the quick brown fox jumps over the lazy dog"
    one_shot = XXH3::Digest64.hexdigest(data)
    streamed = XXH3::Digest64.new
    streamed.update(data[0, 10])
    streamed.update(data[10..])
    assert_equal one_shot, streamed.hexdigest
  end


  it "supports << as an alias for #update" do
    h = XXH3::Digest64.new
    h << "foo" << "bar"
    assert_equal XXH3::Digest64.hexdigest("foobar"), h.hexdigest
  end


  it "resets between messages" do
    h = XXH3::Digest64.new
    h.update("first")
    h.reset
    h.update("abc")
    assert_equal XXH3::Digest64.hexdigest("abc"), h.hexdigest
  end


  it "preserves state across repeated #hexdigest calls on a live hasher" do
    # Digest::Class#digest without args clones the instance and finalizes
    # the clone, leaving the original state intact — so repeated calls
    # on the same hasher return the same digest.
    h = XXH3::Digest64.new
    h.update("abc")
    first  = h.hexdigest
    second = h.hexdigest
    assert_equal first, second
  end


  it "reports digest_length = 8 and block_length = 64" do
    h = XXH3::Digest64.new
    assert_equal 8,  h.digest_length
    assert_equal 64, h.block_length
  end


  it "handles large inputs without truncation" do
    big = "x" * 1_000_000
    one = XXH3::Digest64.hexdigest(big)
    stream = XXH3::Digest64.new
    big.each_char.each_slice(4096) { |chunk| stream.update(chunk.join) }
    assert_equal one, stream.hexdigest
  end
end
