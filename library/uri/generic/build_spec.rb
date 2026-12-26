require_relative '../../../spec_helper'
require 'uri'

describe "URI::Generic.build" do
  it "creates a URI from a Hash of components" do
    uri = URI::Generic.build(scheme: "http", host: "example.com", path: "/path", query: "query=val")
    uri.should.instance_of?(URI::Generic)
    uri.to_s.should == "http://example.com/path?query=val"
  end

  it "creates a URI from an Array with a value for each component" do
    uri = URI::Generic.build(["http", "user:pass", "example.com", 8080, nil, "/path", nil, "query=val", "fragment"])
    uri.should.instance_of?(URI::Generic)
    uri.to_s.should == "http://user:pass@example.com:8080/path?query=val#fragment"
  end

  it "raises ArgumentError when given an Array of another size" do
    -> { URI::Generic.build(["http", "example.com"]) }.should.raise(ArgumentError, /expected Array of or Hash of components/)
  end

  it "raises ArgumentError when given neither an Array nor a Hash" do
    -> { URI::Generic.build("http://example.com") }.should.raise(ArgumentError, /expected Array of or Hash of components/)
  end

  it "raises URI::InvalidComponentError when a component is not valid" do
    -> { URI::Generic.build(host: "a b") }.should.raise(URI::InvalidComponentError)
  end

  it "uses URI::DEFAULT_PARSER" do
    URI::Generic.build(host: "example.com").parser.should.equal?(URI::DEFAULT_PARSER)
  end

  ruby_version_is ""..."3.4" do
    it "raises URI::InvalidComponentError when the host has an underscore" do
      -> { URI::Generic.build(host: "a_b") }.should.raise(URI::InvalidComponentError)
    end
  end

  ruby_version_is "3.4" do
    it "accepts a host with an underscore" do
      URI::Generic.build(host: "a_b").host.should == "a_b"
    end
  end
end
