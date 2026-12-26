require_relative '../../../spec_helper'
require 'uri'

describe "URI::HTTP.build" do
  it "creates a URI::HTTP from a Hash of components" do
    uri = URI::HTTP.build(host: "example.com", path: "/path", query: "query=val")
    uri.should.instance_of?(URI::HTTP)
    uri.to_s.should == "http://example.com/path?query=val"
  end

  it "creates a URI::HTTP from an Array of userinfo, host, port, path, query and fragment" do
    uri = URI::HTTP.build(["user:pass", "example.com", 8080, "/path", "query=val", "fragment"])
    uri.should.instance_of?(URI::HTTP)
    uri.to_s.should == "http://user:pass@example.com:8080/path?query=val#fragment"
  end

  ruby_version_is ""..."3.4" do
    it "raises URI::InvalidComponentError when the host has an underscore" do
      -> { URI::HTTP.build(host: "a_b") }.should.raise(URI::InvalidComponentError)
    end
  end

  ruby_version_is "3.4" do
    it "accepts a host with an underscore" do
      URI::HTTP.build(host: "a_b").host.should == "a_b"
    end
  end
end
