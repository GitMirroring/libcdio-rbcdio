require 'mkmf'
dir_config('rubycdio')
require "rbconfig"
if Config::CONFIG["host_os"] == "cygwin"
  $libs = append_library($libs, "winmm")  
  $libs = append_library($libs, "m")  
end
$libs = append_library($libs, "cdio")
create_makefile('rubycdio')
