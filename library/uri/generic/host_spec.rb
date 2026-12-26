require_relative '../../../spec_helper'
require 'uri'

describe "URI::Generic#host" do
  # https://hackerone.com/reports/156615
  it "returns empty string when host is empty" do
    URI.parse('http:////foo.com').host.should == ''
  end
end

describe "URI::Generic#host=" do
  it "sets the host" do
    uri = URI::Generic.build(scheme: "http", host: "example.com")
    uri.host = "ruby-lang.org"
    uri.host.should == "ruby-lang.org"
    uri.to_s.should == "http://ruby-lang.org"
  end

  ruby_version_is ""..."3.4" do
    it "raises URI::InvalidComponentError when the host has an underscore" do
      uri = URI::Generic.build(host: "example.com")
      -> { uri.host = "a_b" }.should.raise(URI::InvalidComponentError)
    end
  end

  ruby_version_is "3.4" do
    it "accepts a host with an underscore" do
      uri = URI::Generic.build(host: "example.com")
      uri.host = "a_b"
      uri.host.should == "a_b"
    end
  end
end
