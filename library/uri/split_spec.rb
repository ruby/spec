require_relative '../../spec_helper'
require 'uri'

describe "URI.split" do
  it "returns the components of the given URI" do
    URI.split("http://user:pass@example.com:8080/path?query=val#fragment").should ==
      ["http", "user:pass", "example.com", "8080", nil, "/path", nil, "query=val", "fragment"]
  end

  it "accepts a host with an underscore, as RFC 3986 does" do
    URI.split("http://a_b/")[2].should == "a_b"
  end
end
