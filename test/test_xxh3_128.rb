# frozen_string_literal: true

require_relative "test_helper"

describe XXH3::Digest128 do
  # XXH3_128bits("") with the default secret is specified as
  # 0x99aa06d3014798d86001c324468d497f by the reference implementation.
  EMPTY_HEX_128 = "99aa06d3014798d86001c324468d497f"


  it "returns a 16-byte binary digest" do
    d = XXH3::Digest128.digest("abc")
    assert_equal Encoding::BINARY, d.encoding
    assert_equal 16, d.bytesize
  end


  it "matches the reference vector for the empty input" do
    assert_equal EMPTY_HEX_128, XXH3::Digest128.hexdigest("")
  end


  it "produces stable 32-hex-char output" do
    assert_match(/\A\h{32}\z/, XXH3::Digest128.hexdigest("abc"))
  end


  it "agrees with the one-shot module helper" do
    data = "hello, xxh3"
    assert_equal XXH3.xxh128_digest(data), XXH3::Digest128.digest(data)
  end


  it "streams chunks identically to a one-shot" do
    data = "the quick brown fox jumps over the lazy dog"
    one_shot = XXH3::Digest128.hexdigest(data)
    streamed = XXH3::Digest128.new
    streamed.update(data[0, 10])
    streamed.update(data[10..])
    assert_equal one_shot, streamed.hexdigest
  end


  it "supports << as an alias for #update" do
    h = XXH3::Digest128.new
    h << "foo" << "bar"
    assert_equal XXH3::Digest128.hexdigest("foobar"), h.hexdigest
  end


  it "resets between messages" do
    h = XXH3::Digest128.new
    h.update("first")
    h.reset
    h.update("abc")
    assert_equal XXH3::Digest128.hexdigest("abc"), h.hexdigest
  end


  it "reports digest_length = 16 and block_length = 64" do
    h = XXH3::Digest128.new
    assert_equal 16, h.digest_length
    assert_equal 64, h.block_length
  end


  it "differs from the 64-bit digest for the same input" do
    refute_equal XXH3::Digest64.hexdigest("abc"),
                 XXH3::Digest128.hexdigest("abc")[0, 16]
  end


  it "handles large inputs without truncation" do
    big = "x" * 1_000_000
    one = XXH3::Digest128.hexdigest(big)
    stream = XXH3::Digest128.new
    big.each_char.each_slice(4096) { |chunk| stream.update(chunk.join) }
    assert_equal one, stream.hexdigest
  end
end
