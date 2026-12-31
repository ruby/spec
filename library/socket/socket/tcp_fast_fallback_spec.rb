require_relative '../spec_helper'

ruby_version_is "3.4" do
  describe "Socket.tcp_fast_fallback" do
    it "returns true by default" do
      env = { "RUBY_TCP_NO_FAST_FALLBACK" => nil }
      ruby_exe("print Socket.tcp_fast_fallback", options: "-rsocket", env: env).should == "true"
    end

    it "returns false when the RUBY_TCP_NO_FAST_FALLBACK environment variable is set to 1" do
      env = { "RUBY_TCP_NO_FAST_FALLBACK" => "1" }
      ruby_exe("print Socket.tcp_fast_fallback", options: "-rsocket", env: env).should == "false"
    end

    it "returns true when the RUBY_TCP_NO_FAST_FALLBACK environment variable is set to 0" do
      env = { "RUBY_TCP_NO_FAST_FALLBACK" => "0" }
      ruby_exe("print Socket.tcp_fast_fallback", options: "-rsocket", env: env).should == "true"
    end
  end

  describe "Socket.tcp_fast_fallback=" do
    before :each do
      @tcp_fast_fallback = Socket.tcp_fast_fallback
    end

    after :each do
      Socket.tcp_fast_fallback = @tcp_fast_fallback
    end

    it "sets the value returned by Socket.tcp_fast_fallback" do
      Socket.tcp_fast_fallback = false
      Socket.tcp_fast_fallback.should == false

      Socket.tcp_fast_fallback = true
      Socket.tcp_fast_fallback.should == true
    end
  end
end
