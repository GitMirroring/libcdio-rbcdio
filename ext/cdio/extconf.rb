require 'mkmf'
dir_config('rubycdio')
require "rbconfig"

config_file = File.join(File.dirname(__FILE__), 'config_options')               
load config_file if File.exist?(config_file)                                    

if Config::CONFIG["host_os"] == "cygwin"
  $libs = append_library($libs, "winmm")  
  $libs = append_library($libs, "m")  
end
local_libs = `pkg-config libcdio --libs`
if local_libs
  $LOCAL_LIBS = local_libs.chomp 
else 
  $libs = append_library($libs, "cdio")
end
destdir='/usr/local/lib'
DESTDIR='/usr/local/lib'
CONFIG["prefix"] = '/usr/local'
create_makefile('rubycdio')
