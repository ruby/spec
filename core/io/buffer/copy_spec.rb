require_relative '../../../spec_helper'

describe "IO::Buffer#copy" do
  before :each do
    @buffer = IO::Buffer.new(8)
    @source = IO::Buffer.for("test")
  end

  after :each do
    @buffer.free
    @source.free
  end

  it "copies the whole source to the start of the buffer and returns the number of bytes copied" do
    @buffer.copy(@source).should == 4
    @buffer.get_string.should == "test\0\0\0\0".b
  end

  it "copies to the given offset" do
    @buffer.copy(@source, 2).should == 4
    @buffer.get_string.should == "\0\0test\0\0".b
  end

  it "copies only the given length" do
    @buffer.copy(@source, 2, 3).should == 3
    @buffer.get_string.should == "\0\0tes\0\0\0".b
  end

  it "copies from the given source offset" do
    @buffer.copy(@source, 2, 2, 1).should == 2
    @buffer.get_string.should == "\0\0es\0\0\0\0".b
  end

  it "copies the rest of the source when length is nil" do
    @buffer.copy(@source, 0, nil, 1).should == 3
    @buffer.get_string.should == "est\0\0\0\0\0".b
  end

  it "copies nothing when length is 0" do
    @buffer.copy(@source, 0, 0).should == 0
    @buffer.get_string.should == ("\0" * 8).b
  end

  it "does not modify the source" do
    @buffer.copy(@source)
    @source.get_string.should == "test".b
  end

  it "copies correctly when the source and destination ranges overlap" do
    @buffer.set_string("abcdefgh")
    @buffer.copy(@buffer, 2, 4, 0).should == 4
    @buffer.get_string.should == "ababcdgh".b
  end

  # CRuby releases the GVL for copies of at least 1 MiB since 3.4
  it "copies large buffers" do
    string = "0123456789abcdef".b * (128 * 1024)
    source = IO::Buffer.for(string)
    buffer = IO::Buffer.new(string.bytesize)
    begin
      buffer.copy(source).should == string.bytesize
      (buffer.get_string == string).should == true
    ensure
      buffer.free
      source.free
    end
  end

  it "raises ArgumentError when the copied range does not fit in the buffer" do
    -> { @buffer.copy(@source, 5) }.should.raise(ArgumentError, "Specified offset+length is bigger than the buffer size!")
    -> { @buffer.copy(@source, 9, 0) }.should.raise(ArgumentError, "Specified offset+length is bigger than the buffer size!")
    @buffer.get_string.should == ("\0" * 8).b
  end

  it "raises ArgumentError when the length exceeds the source" do
    -> { @buffer.copy(@source, 0, 5) }.should.raise(ArgumentError, "The computed source range exceeds the size of the source buffer!")
    -> { @buffer.copy(@source, 0, 4, 1) }.should.raise(ArgumentError, "The computed source range exceeds the size of the source buffer!")
  end

  it "raises ArgumentError when the source offset is bigger than the source" do
    -> { @buffer.copy(@source, 0, nil, 5) }.should.raise(ArgumentError, "The given source offset is bigger than the source itself!")
  end

  it "raises ArgumentError when an offset or the length is negative" do
    -> { @buffer.copy(@source, -1) }.should.raise(ArgumentError, "Offset can't be negative!")
    -> { @buffer.copy(@source, 0, -1) }.should.raise(ArgumentError, "Length can't be negative!")
    -> { @buffer.copy(@source, 0, 1, -1) }.should.raise(ArgumentError, "Offset can't be negative!")
  end

  it "raises TypeError when the source is not an IO::Buffer" do
    -> { @buffer.copy("test") }.should.raise(TypeError, "wrong argument type String (expected IO::Buffer)")
  end

  it "raises IO::Buffer::AccessError when the buffer is read-only" do
    -> { @source.copy(@buffer, 0, 1) }.should.raise(IO::Buffer::AccessError, "Buffer is not writable!")
  end
end
