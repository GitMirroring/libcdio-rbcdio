#!/usr/bin/env ruby
# $Id: drivers.rb,v 1.10 2006/12/16 14:29:06 rocky Exp $
#
# Program to read CD blocks. See read-cd from the libcdio distribution
# for a more complete program.

#
#    Copyright (C) 2006 Rocky Bernstein <rocky@panix.com>
#
#    This program is free software; you can redistribute it and/or modify
#    it under the terms of the GNU General Public License as published by
#    the Free Software Foundation; either version 2 of the License, or
#    (at your option) any later version.
#
#    This program is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#    You should have received a copy of the GNU General Public License
#    along with this program; if not, write to the Free Software
#    Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
#
mypath = File.dirname(__FILE__)
if(File::exists?(mypath + "/../lib/cdio.rb"))
  $: << File.dirname(__FILE__) + '/../ext/cdio'
  $: << File.dirname(__FILE__) + '/../lib'
else
  require 'rubygems'
  require_gem "rbcdio"
end
require "cdio"

def print_drive_class(msg, bitmask, any)
    cd_drives = Rubycdio::get_devices_with_cap(bitmask, any)

    puts "%s..." % msg
    for drive in cd_drives
	puts "Drive %s" % drive
    end
    puts "-----"
end

cd_drives = Cdio::devices(Rubycdio::DRIVER_DEVICE)
if not cd_drives
    puts "No CD-ROM drives found"
  exit
end
for drive in cd_drives
    puts "Drive %s" % drive
end

puts "-----"

print_drive_class("All CD-ROM drives (again)", Rubycdio::FS_MATCH_ALL, false);
print_drive_class("All CD-DA drives...", Rubycdio::FS_AUDIO, false);
print_drive_class("All drives with ISO 9660...", Rubycdio::FS_ISO_9660, false);
print_drive_class("VCD drives...", 
                  (Rubycdio::FS_ANAL_SVCD|Rubycdio::FS_ANAL_CVD|
                   Rubycdio::FS_ANAL_VIDEOCD|Rubycdio::FS_UNKNOWN), true);



