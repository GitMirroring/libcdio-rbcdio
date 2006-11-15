#!/usr/bin/env ruby
# $Id: cdiotest.rb,v 1.2 2006/11/15 00:01:53 rocky Exp $

# Unit test for cdio
#
require "test/unit"
$: << File.dirname(__FILE__) + '/../lib/'
require "cdio"

class CdioTests < Test::Unit::TestCase

    def test_ops()
        """Test running miscellaneous operations
        No assumption about the CD-ROM drives is made, so
        we're just going to run operations and see that they
        don't crash."""
        device = Device.new()
        if Rubycdio::VERSION_NUM >= 76:
            # FIXME: Broken on Darwin? 
            # device.open()
            device.ATAPI?()
            # FIXME: Broken on Darwin? 
            # device.get_media_changed()
        end
        assert_equal(true, true, "Test misc operations")
    end

    def test_device_default()
        """Test getting default device"""
        result1=get_default_device_driver(Rubycdio::DRIVER_DEVICE)
        result2=get_default_device_driver()
        assert_equal(result1, result2,
                         "get_default_device with/out parameters")
        device = Device.new()
        result2=device.get_device()
        if result1:
            assert_equal(result1[0], result2)
            # Now try getting device using driver that we got back
            begin 
              device=Device.new(driver_id=result1[1])
              result1 = device.get_device()
              assert_equal(result1, result2,
                           "get_default_device using driver name")
            rescue
            end
        end
    end

    def test_exceptions()
        """Test that various routines raise proper exceptions"""
        device = Device.new()
        # No CD or or CD image has been set yet. So these fail
        begin 
          lsn = device.get_disc_last_lsn()
        rescue IOError
          assert_equal(true, true, "get_last_lsn() IO Error")
        rescue DriverError
          assert_equal(true, true, "get_last_lsn() DriverError")
        else
           assert(false, "get_last_lsn() should raise error")
        end
        # require "debug"
        assert_equal("Uninitialized Device", device.get_disc_mode)
        begin
          track = device.get_num_tracks()
        rescue IOError
          assert_equal(true, true, "get_num_tracks() IO Error")
        rescue DriverError
          assert_equal(true, true, "get_num_tracks() DriverError")
        rescue TrackError
          assert_equal(true, true, "get_num_tracks() TrackError")
        else
           assert(false, "get_last_lsn() should raise error")
        end
##        assert_raise(DriverUninitError, device.get_driver_name)
##        assert_raise(DriverUninitError,
##                          device.get_media_changed)
        assert_raise(IOError, device.open, "***Invalid device***")
    end

    def test_have_image_drivers()
        """Test that we have image drivers"""
        result = have_driver('CDRDAO')
        assert_equal(true, result, "Have cdrdrao driver via string")
        result = have_driver(Rubycdio::DRIVER_CDRDAO)
        assert_equal(true, result, "Have cdrdrao driver via driver_id")
        result = have_driver('NRG')
        assert_equal(true, result, "Have NRG driver via string")
        result = have_driver(Rubycdio::DRIVER_NRG)
        assert_equal(true, result, "Have NRG driver via driver_id")
        result = have_driver('BIN/CUE')
        assert_equal(true, result, "Have BIN/CUE driver via string")
        result = have_driver(Rubycdio::DRIVER_BINCUE)
        assert_equal(true, result, "Have BIN/CUE driver via driver_id")
    end

    def test_tocfile()
        """Test functioning of cdrdao image routines"""
        ## TOC reading needs to be done in the directory where the
        ## TOC/BIN files reside.
        olddir=Dir.pwd()
        Dir.chdir('.')
        tocfile="cdda.toc"
        device = Device.new(tocfile, Rubycdio::DRIVER_CDRDAO)
#         ok, vendor, model, revision  = device.get_hwinfo()
#         assert_equal(true, ok, "get_hwinfo ok")
#         assert_equal('libcdio', vendor, "get_hwinfo vendor")
#         assert_equal('cdrdao', model, "get_hwinfo cdrdao")
        # Test known values of various access parameters:
        # access mode, driver name via string and via driver_id
        # and cue name
        result = device.get_arg("access-mode")
        assert_equal(result, 'image', 'get_arg("access_mode")')
        result = device.get_driver_name()
        assert_equal(result, 'CDRDAO', 'get_driver_name')
        result = device.get_driver_id()
        assert_equal(result, Rubycdio::DRIVER_CDRDAO, 'get_driver_id')
        result = device.get_arg("source")
        assert_equal(result, tocfile, 'get_arg("source")')
        result = device.get_media_changed()
        assert_equal(false, result, "tocfile: get_media_changed")
        # Test getting is_tocfile
        result = tocfile?(tocfile)
        assert_equal(true, result, "is_tocfile(tocfile)")
        result = cdio.is_nrg(tocfile)
        assert_equal(false, result, "is_nrgfile(tocfile)")
        result = cdio.is_device(tocfile)
        assert_equal(false, result, "is_device(tocfile)")
        assert_raise(cdio.DriverUnsupportedError,
                          device.set_blocksize, 2048)
        assert_raise(cdio.DriverUnsupportedError,
                          device.set_speed, 5)
        device.close()
        Dir.chdir(olddir)
    end

#     def test_read()
#         """Test functioning of read routines"""
#         cuefile="./isofs-m1.cue"
#         device = cdio.Device(source=cuefile)
#         # Read the ISO Primary Volume descriptor
#         blocks, data=device.read_sectors(16, Rubycdio::READ_MODE_M1F1)
#         assert_equal(data[1:6], 'CD001')
#         assert_equal(blocks, 1)
#         blocks, data=device.read_data_blocks(26)
#         assert_equal(data[6:32], 'GNU GENERAL PUBLIC LICENSE')
#     end

    def test_bincue()
        """Test functioning of BIN/CUE image routines"""
        cuefile="./cdda.cue"
        device = Device.new(source=cuefile)
        # Test known values of various access parameters:
        # access mode, driver name via string and via driver_id
        # and cue name
        result = device.get_arg("access-mode")
        assert_equal(result, 'image', 'get_arg("access_mode")')
        result = device.get_driver_name()
        assert_equal(result, 'BIN/CUE', 'get_driver_name')
        result = device.get_driver_id()
        assert_equal(result, Rubycdio::DRIVER_BINCUE, 'get_driver_id')
        result = device.get_arg("cue")
        assert_equal(result, cuefile, 'get_arg("cue")')
        # Test getting is_binfile and is_cuefile
        binfile = cdio.is_cuefile(cuefile)
        assert_equal(true, binfile != None, "is_cuefile(cuefile)")
        cuefile2 = cdio.is_binfile(binfile)
        # Could check that cuefile2 == cuefile, but some OS's may 
        # change the case of files
        assert_equal(true, cuefile2 != None, "is_cuefile(binfile)")
        result = cdio.is_tocfile(cuefile)
        assert_equal(false, result, "is_tocfile(tocfile)")
        ok, vendor, model, revision  = device.get_hwinfo()
        assert_equal(true, ok, "get_hwinfo ok")
        assert_equal('libcdio', vendor, "get_hwinfo vendor")
        assert_equal('CDRWIN', model, "get_hwinfo model")
        result = cdio.is_device(cuefile)
        assert_equal(false, result, "is_device(tocfile)")
        result = device.get_media_changed()
        assert_equal(false, result, "binfile: get_media_changed")
        if Rubycdio::VERSION_NUM >= 77:
            # There's a bug in libcdio 0.76 that causes these to crash
            assert_raise(DriverUnsupportedError,
                         device.set_blocksize, 2048)
            assert_raise(DriverUnsupportedError,
                         device.set_speed, 5)
        end
        device.close()
    end

    def test_cdda()
        """Test functioning CD-DA"""
        device = Device.new()
        cuefile="./cdda.cue"
        device.open(cuefile)
        result = device.get_disc_mode()
        assert_equal(result, 'CD-DA', 'get_disc_mode')
        assert_equal(device.get_mcn(), '0000010271955', 'get_mcn')
        assert_raise(cdio.DriverUnsupportedError,
                          device.get_last_session)
        # assert_raise(IOError, device.get_joliet_level)
        result = device.get_num_tracks()
        assert_equal(result, 1, 'get_num_tracks')
        disc_last_lsn = device.get_disc_last_lsn()
        assert_equal(disc_last_lsn, 302, 'get_disc_last_lsn')
        t=device.get_last_track()
        assert_equal(t.track, 1, 'get_last_track')
        assert_equal(t.get_last_lsn(), 301, '(track) get_last_lsn')
        assert_equal(device.get_track_for_lsn(t.get_last_lsn()).track,
                         t.track)
        t=device.get_first_track()
        assert_equal(t.track, 1, 'get_first_track')
        assert_equal(t.get_format(), 'audio', 'get_track_format')
        assert_equal(t.get_msf(), "00:02:00", "get_msf")
        device.close()
    end
end
