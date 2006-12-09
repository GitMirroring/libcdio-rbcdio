#!/usr/bin/env ruby
# $Id: iso3.rb,v 1.4 2006/12/09 11:06:13 rocky Exp $
# A program to show using ISO9660::IFS to extract a file
# from an ISO-9660 image.
#
# If a single argument is given, it is used as the ISO 9660 image to
# use in the extraction. Otherwise a compiled in default ISO 9660
# image name (that comes with the libcdio distribution) will be used.

#  Copyright (C) 2006 Rocky Bernstein <rocky@cpan.org>
#  
#  This program is free software; you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation; either version 2 of the License, or
#  (at your option) any later version.
#  
#  This program is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.
#  
#  You should have received a copy of the GNU General Public License
#  along with this program; if not, write to the Free Software
#  Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

mypath = File.dirname(__FILE__)
if(File::exists?(mypath + "/../ext/rb_cdio.so"))
  $: << File.dirname(__FILE__) + '/../lib'
  $: << File.dirname(__FILE__) + '/../lib/cdio'
  $: << File.dirname(__FILE__) + '/../lib/iso9660'
else
  require 'rubygems'
  require_gem "rbcdio"
end

require "cdio"
require "iso9660"

# The default ISO 9660 image if none given
ISO9660_IMAGE_PATH="../data"
ISO9660_IMAGE=ISO9660_IMAGE_PATH + "/copying.iso"

# File to extract if none given.
local_filename="copying"

iso_image_fname = ISO9660_IMAGE

if ARGV.length() > 1
    iso_image_fname = ARG[0]
    if ARGV.length() > 2
        local_filename = ARGV[1]
        if ARGV.length() > 3
            puts """
usage: %s [ISO9660-image.ISO [filename]]
Extracts filename from ISO9660-image.ISO.
""" % sys.argv[0]
            exit(1)
        end
    end
end

iso = ISO9660::IFS::new(iso_image_fname)
  
if not iso.open?():
    puts "Sorry, couldn't open %s as an ISO-9660 image." % iso_image_fname
    exit(1)
end

statbuf = iso.stat(local_filename, true)

if not statbuf:
    puts "Could not get ISO-9660 file information for file %s" % local_filename
    iso.close()
    exit(2)
end

o = open(local_filename, "w", 0664)
if not o
    puts "Can't open %s for writing" % local_filename
end

# Copy the blocks from the ISO-9660 filesystem to the local filesystem. 
blocks = (statbuf['size'].to_f / Rubycdio::ISO_BLOCKSIZE).ceil()

for i in 0 .. blocks - 1
    lsn = statbuf['lsn'] + i
    size, buf = iso.seek_read(lsn)

    if size <= 0
        puts "Error reading ISO 9660 file %s at LSN %d" % [
            local_filename, lsn]
        exit(4)
    end
    
    o.write(buf)
end

o.close()

# Make sure the file size has the exact same byte size. Without the
# truncate below, the file will a multiple of ISO_BLOCKSIZE.

f = File.new(local_filename, "r+")
f.truncate(statbuf['size'])
f.close()

puts "Extraction of file '%s' from %s successful." % [
    local_filename,  iso_image_fname]

iso.close()
exit(0)
