require 'mkmf'
dir_config('rubyiso9660')
$libs = append_library($libs, "iso9660")
create_makefile('rubyiso9660')
