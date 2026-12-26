require_relative '../../../spec_helper'
require 'uri'

describe "URI::Generic#parser" do
  it "returns the parser given to URI::Generic.new" do
    [URI::RFC2396_Parser.new, URI::RFC3986_Parser.new].each do |parser|
      uri = URI::Generic.new("http", nil, "example.com", nil, nil, "/", nil, nil, nil, parser)
      uri.parser.should.equal?(parser)
    end
  end

  it "returns URI::DEFAULT_PARSER when no parser was given" do
    uri = URI::Generic.new("http", nil, "example.com", nil, nil, "/", nil, nil, nil)
    uri.parser.should.equal?(URI::DEFAULT_PARSER)
  end
end
