# frozen_string_literal: true

require_relative "test_helper"
require "digest/xxh3"

describe "Digest::XXH3 / Digest::XXH128 aliases" do
  it "installs Digest::XXH3 pointing at XXH3::Digest64" do
    assert_equal XXH3::Digest64, Digest::XXH3
  end


  it "installs Digest::XXH128 pointing at XXH3::Digest128" do
    assert_equal XXH3::Digest128, Digest::XXH128
  end


  it "works through the Digest:: namespace for class-level digest" do
    assert_equal XXH3::Digest64.hexdigest("abc"),
                 Digest::XXH3.hexdigest("abc")
    assert_equal XXH3::Digest128.hexdigest("abc"),
                 Digest::XXH128.hexdigest("abc")
  end


  it "subclasses inherit from Digest::Class" do
    assert_includes Digest::XXH3.ancestors,   Digest::Class
    assert_includes Digest::XXH128.ancestors, Digest::Class
  end


  it "instances respond to the expected Digest API" do
    h = Digest::XXH128.new
    assert_respond_to h, :update
    assert_respond_to h, :<<
    assert_respond_to h, :reset
    assert_respond_to h, :digest
    assert_respond_to h, :hexdigest
    assert_respond_to h, :finish
    assert_respond_to h, :digest_length
    assert_respond_to h, :block_length
  end
end
