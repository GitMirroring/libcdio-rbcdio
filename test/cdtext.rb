#!/usr/bin/env ruby

# Unit test for cdtext.

require 'test/unit'
mypath  = File.expand_path(File.dirname(__FILE__))

%w(lib ext/cdio).each do |d|
  $: << File.join(mypath, '..', d)
end
%w(cdio rubycdio).each {|f| require f}

class CDTextTests < Test::Unit::TestCase
  
  # Test keywords
  def test_keyword
    if Rubycdio::VERSION_NUM <= 83
      assert_equal(Rubycdio.cdtext_field2str(Rubycdio::CDTEXT_PERFORMER),
                 "PERFORMER")
    else
      assert_equal(Rubycdio.cdtext_field2str(Rubycdio::CDTEXT_FIELD_PERFORMER),
                 "PERFORMER")
    end
  end
  
  # Test getting CD-Text
  def test_get_set
    tocpath = File.join(File.dirname(__FILE__), 'cdtext.toc')
    device = Cdio::Device.new(tocpath, Rubycdio::DRIVER_CDRDAO)

    if Rubycdio::VERSION_NUM <= 83
      disctext = device.track(0).cdtext()
      assert_equal(disctext.get(Rubycdio::CDTEXT_PERFORMER), 'Performer')
      assert_equal(disctext.get(Rubycdio::CDTEXT_TITLE), 'CD Title')
      assert_equal(disctext.get(Rubycdio::CDTEXT_DISCID), 'XY12345')

      track1text = device.track(1).cdtext()
      assert_equal(track1text.get(Rubycdio::CDTEXT_PERFORMER), 'Performer')
      assert_equal(track1text.get(Rubycdio::CDTEXT_TITLE), 'Track Title')
    else
      text = device.cdtext()
      assert_equal(text.get(Rubycdio::CDTEXT_FIELD_PERFORMER, 0), 'Performer')
      assert_equal(text.get(Rubycdio::CDTEXT_FIELD_TITLE, 0), 'CD Title')
      assert_equal(text.get(Rubycdio::CDTEXT_FIELD_DISCID, 0), 'XY12345')

      print text.get(Rubycdio::CDTEXT_FIELD_PERFORMER, 0)
      assert_equal(text.get(Rubycdio::CDTEXT_FIELD_PERFORMER, 1), 'Performer')
      assert_equal(text.get(Rubycdio::CDTEXT_FIELD_TITLE, 1), 'Track Title')
    end
  end
end

