require_relative '../../spec_helper'
require 'uri'

describe "URI::Parser" do
  ruby_version_is ""..."3.4" do
    it "is URI::RFC2396_Parser" do
      URI::Parser.should.equal?(URI::RFC2396_Parser)
    end
  end

  ruby_version_is "3.4" do
    it "is URI::RFC3986_Parser" do
      URI::Parser.should.equal?(URI::RFC3986_Parser)
    end
  end
end

ruby_version_is "3.4" do
  describe "URI.parser=" do
    before :each do
      @constants = URI.constants(false)
    end

    after :each do
      URI.parser = URI::DEFAULT_PARSER
      # Going back to the default parser keeps the constants only the RFC 2396 parser defines
      (URI.constants(false) - @constants).each { |name| URI.send(:remove_const, name) }
    end

    it "sets URI::Parser to the class of the given parser" do
      URI.parser = URI::RFC2396_PARSER
      URI::Parser.should.equal?(URI::RFC2396_Parser)

      URI.parser = URI::RFC3986_PARSER
      URI::Parser.should.equal?(URI::RFC3986_Parser)
    end

    it "sets the URI component constants to the regexps of the given parser" do
      URI.parser = URI::RFC2396_PARSER
      URI::HOST.should == URI::RFC2396_PARSER.regexp[:HOST]

      URI.parser = URI::RFC3986_PARSER
      URI::HOST.should == URI::RFC3986_PARSER.regexp[:HOST]
    end

    it "defines URI::REGEXP and URI::PATTERN only for a URI::RFC2396_Parser" do
      URI.parser = URI::RFC2396_PARSER
      URI.const_defined?(:REGEXP, false).should == true
      URI::REGEXP.should.equal?(URI::RFC2396_REGEXP)
      URI.const_defined?(:PATTERN, false).should == true
      URI::PATTERN.should.equal?(URI::RFC2396_REGEXP::PATTERN)

      URI.parser = URI::RFC3986_PARSER
      URI.const_defined?(:REGEXP, false).should == false
      URI.const_defined?(:PATTERN, false).should == false
    end

    it "does not change URI::DEFAULT_PARSER" do
      URI.parser = URI::RFC2396_PARSER
      URI::DEFAULT_PARSER.should.equal?(URI::RFC3986_PARSER)
    end

    version_is URI::VERSION, ""..."1.1.0" do # ruby_version_is ""..."4.0"
      it "does not change the parser used by URI.parse and URI.split" do
        URI.parser = URI::RFC2396_PARSER

        URI.parse("http://a_b/").host.should == "a_b"
        URI.split("http://a_b/").should == ["http", nil, "a_b", nil, nil, "/", nil, nil, nil]
      end
    end

    version_is URI::VERSION, "1.1.0" do # ruby_version_is "4.0"
      it "sets URI::PARSER to the given parser" do
        URI.parser = URI::RFC2396_PARSER
        URI::PARSER.should.equal?(URI::RFC2396_PARSER)
      end

      it "changes the parser used by URI.parse and URI.split" do
        URI.parser = URI::RFC2396_PARSER

        # RFC 2396 does not allow an underscore in a host, so "a_b" is a registry
        -> { URI.parse("http://a_b/") }.should.raise(URI::InvalidURIError)
        URI.split("http://a_b/").should == ["http", nil, nil, nil, "a_b", "/", nil, nil, nil]
      end
    end
  end
end
