#!/usr/bin/env ruby
# frozen_string_literal: true

require 'fileutils'

ROOT_DIR   = File.expand_path('..', __dir__)
BUILD_DIR  = File.join(ROOT_DIR, 'build')
CORE_FILE  = File.join(ROOT_DIR, 'src', 'BBO_Core.rb')

# Extract version from BBO_Core.rb
core_content = File.read(CORE_FILE)
version = core_content[/VERSION\s*=\s*['"]([^'"]+)['"]/, 1] || '1.1.0'

# Ensure latest build is compiled
system('ruby', File.join(ROOT_DIR, 'bin', 'build.rb')) || exit(1)

package_name = "BetterBattleOrientation-v#{version}"
temp_dir     = File.join(BUILD_DIR, package_name)
zip_file     = File.join(BUILD_DIR, "#{package_name}.zip")

# Clean previous package artifacts
FileUtils.rm_rf(temp_dir)
FileUtils.rm_f(zip_file)
FileUtils.mkdir_p(temp_dir)

# Copy distribution items
FileUtils.cp(File.join(BUILD_DIR, 'BetterBattleOrientation_FULL.rb'), temp_dir)
FileUtils.cp(File.join(ROOT_DIR, 'README.md'), temp_dir)
FileUtils.cp(File.join(ROOT_DIR, 'LICENSE'), temp_dir)
FileUtils.cp(File.join(ROOT_DIR, 'CHANGELOG.md'), temp_dir)
FileUtils.cp_r(File.join(ROOT_DIR, 'docs'), temp_dir)

# Create ZIP archive
Dir.chdir(BUILD_DIR) do
  if system('which zip > /dev/null 2>&1')
    system('zip', '-r', "#{package_name}.zip", package_name)
  else
    puts 'Warning: zip utility not found, keeping uncompressed distribution folder.'
  end
end

FileUtils.rm_rf(temp_dir)
puts "Packaged distribution archive: #{zip_file}"
