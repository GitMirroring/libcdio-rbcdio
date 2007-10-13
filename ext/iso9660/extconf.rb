require 'mkmf'
dir_config('rubyiso9660')
require "rbconfig"
if Config::CONFIG["host_os"] == "cygwin"
  $libs = append_library($libs, "winmm")  
  $libs = append_library($libs, "m")  
end
local_libs = `pkg-config libiso9660 --libs`
if local_libs
  $LOCAL_LIBS = local_libs.chomp 
else 
  $libs = append_library($libs, "cdio")
  $libs = append_library($libs, "iso9660")
end
create_makefile('rubyiso9660')
