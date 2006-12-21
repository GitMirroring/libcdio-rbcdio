require 'mkmf'
dir_config('rubyiso9660')
require "rbconfig"
if Config::CONFIG["host_os"] == "cygwin"
  $libs = append_library($libs, "winmm")  
  $libs = append_library($libs, "m")  
end
$libs = append_library($libs, "cdio")
$libs = append_library($libs, "iso9660")
create_makefile('rubyiso9660')
