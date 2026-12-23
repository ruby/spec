require_relative '../../spec_helper'
require 'uri'

ruby_version_is "3.4" do
  describe "URI::DEFAULT_PARSER" do
    it "is an instance of URI::RFC3986_Parser" do
      URI::DEFAULT_PARSER.should.instance_of?(URI::RFC3986_Parser)
    end
  end
end
