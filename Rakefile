require 'rubygems'
require 'rake/rdoctask'

SO_NAME = "rubcdio.so"

# ------- Default Package ----------
CDIO_VERSION = open("VERSION").read.chomp
PKG_NAME = 'rbcdio'

FILES = FileList[
  'AUTHORS',
  'COPYING',
  'ChangeLog',
  'INSTALL',
  'NEWS',
  'README',
  'Rakefile',
  'VERSION',
  'VERSION.in',
  'config.guess',
  'config.sub',
  'configure',
  'configure.ac',
  'data/**/*',
  'doc/*',
  'example/*',
  'install-sh',
  'lib/**/*.c',
  'lib/**/Makefile',
  'lib/**/extconf.rb',
  'lib/Makefile',
  'lib/cdio.rb',
  'lib/iso9660.rb',
  'missing',
  'rubycdio.m4',
  'swig/*',
  'test/*.rb',
  'test/Makefile',
  'test/Rakefile',
  'test/cdda.bin',
  'test/cdda.cue'
]

require 'rake/gempackagetask'

task :default => [:package]

# Default GEM Specification
default_spec = Gem::Specification.new do |spec|
  spec.name = PKG_NAME
  
  spec.homepage = "http://rubyforge.org/projects/rbcdio/"
  spec.summary = "Ruby to libcdio (CD Input and Control library)"
  spec.description = <<-EOF
A library for CD-ROM and CD image access. Applications wishing to be
oblivious of the OS- and device-dependent properties of a CD-ROM or of
the specific details of various CD-image formats may benefit from
using this library. A library for working with ISO-9660 filesystems
is included.
EOF

  spec.version = CDIO_VERSION

  spec.author = "Rocky Bernstein"
  spec.email = "rocky@gnu.org"
  spec.platform = Gem::Platform::RUBY
  spec.require_path = "lib" 
  spec.bindir = "bin"
  spec.executables = []
  spec.extensions = ["lib/cdio/extconf.rb", "lib/iso9660/extconf.rb"]
  spec.autorequire = "rubycdio"
  spec.files = FILES.to_a  
  spec.test_files = FileList['tests/**/*']

  spec.required_ruby_version = '>= 1.8.2'
  spec.date = DateTime.now
  spec.rubyforge_project = 'rbcdio'
  
  # rdoc
  spec.has_rdoc = true
end

# Rake task to build the default package
Rake::GemPackageTask.new(default_spec) do |pkg|
  pkg.need_zip = true
  pkg.need_tar = true
  # Turn symbolic links into copies in the tar file
  # require "debug"
  Find.find('pkg') do |path|
      pkg.package_files << path
  end
end

### Windows specification
##win_spec = default_spec.clone
##win_spec.extensions = []
##win_spec.platform = Gem::Platform::WIN32
##win_spec.files += ["lib/#{SO_NAME}"]
##
##desc "Create Windows Gem"
##task :win32_gem do
##  # Copy the win32 extension the top level directory
##  current_dir = File.expand_path(File.dirname(__FILE__))
##  source = File.join(current_dir, "ext", "win32", SO_NAME)
##  target = File.join(current_dir, "lib", SO_NAME)
##  cp(source, target)
##
##  # Create the gem, then move it to pkg
##	Gem::Builder.new(win_spec).build
##	gem_file = "#{win_spec.name}-#{win_spec.version}-#{win_spec.platform}.gem"
##  mv(gem_file, "pkg/#{gem_file}")
##
##  # Remove win extension fro top level directory	
##	rm(target)
##end


desc "Publish rubycdio to RubyForge."
task :publish do 
  require 'rake/contrib/sshpublisher'
  
  # Get ruby-debug path
  ruby_debug_path = File.expand_path(File.dirname(__FILE__))

  publisher = Rake::SshDirPublisher.new("rocky@rubyforge.org",
        "/var/www/gforge-projects/rbcdio", ruby_debug_path)
end

desc "Clear temp files"
task :clean do
  cd "ext" do
    if File.exists?("Makefile")
      sh "make clean"
      rm "Makefile"
    end
  end
end

# ---------  RDoc Documentation ------
desc "Generate rdoc documentation"
Rake::RDocTask.new("rdoc") do |rdoc|
  rdoc.rdoc_dir = 'doc'
  rdoc.title    = "rbcdio-debug"
  # Show source inline with line numbers
  rdoc.options += ("--exclude data --exclude test --exclude lib/cdio/ " +
	           "--exclude lib/iso9660/ --exclude pkg/" ).split()
  # Make the readme file the start page for the generated html
  rdoc.options << '--main' << 'README'
  rdoc.rdoc_files.include('lib/*.rb',
                           'example/*.rb',
                           'example/README',
                           'README')
end

# ---------  Regression tests ------
require 'rake/testtask'
desc "Run regression tests"
Rake::TestTask.new('test') do |t|
  t.pattern = 'test/*.rb'
  t.warning = true
end
