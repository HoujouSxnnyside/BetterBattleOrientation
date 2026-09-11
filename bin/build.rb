#!/usr/bin/env ruby
# frozen_string_literal: true

require 'fileutils'

ROOT_DIR = File.expand_path('..', __dir__)
SRC_DIR  = File.join(ROOT_DIR, 'src')
BUILD_DIR = File.join(ROOT_DIR, 'build')
TARGET_FILE = File.join(BUILD_DIR, 'BetterBattleOrientation_FULL.rb')

MODULE_FILES = [
  'BBO_Core.rb',
  'BBO_UI_Base.rb',
  File.join('layouts', 'BBO_Layout_Sides.rb'),
  File.join('layouts', 'BBO_Layout_Cinematic.rb'),
  File.join('motion', 'BBO_Motion_Lite.rb'),
  File.join('motion', 'BBO_Motion_Advanced.rb'),
  File.join('effects', 'BBO_Effects_Basic.rb'),
  File.join('effects', 'BBO_Effects_Premium.rb')
].freeze

HEADER = <<~HEADER
  #==============================================================================
  #
  #   ██████╗ ██████╗  ██████╗ 
  #   ██╔══██╗██╔══██╗██╔═══██╗
  #   ██████╔╝██████╔╝██║   ██║
  #   ██╔══██╗██╔══██╗██║   ██║
  #   ██████╔╝██████╔╝╚██████╔╝
  #   ╚═════╝ ╚═════╝  ╚═════╝ 
  #
  #   BetterBattleOrientation — FULL BUILD
  #   Version 1.1.0
  #
  #   Product by Devil Doll Entertainment
  #   https://github.com/devil-doll-entertainment/betterbattleorientation
  #   Support: support.sxnnyside@sxnnysideproject.com
  #   License: MIT
  #
  #==============================================================================
  #  This file contains ALL BBO modules concatenated in the correct load order.
  #  Paste this single script into the RPG Maker VX Ace Script Editor (F11)
  #  under "▼ Materials" and above "▼ Main".
  #
  #  Included Modules:
  #    1. BBO Core              (Actor Sprites Engine & Registry)
  #    2. BBO UI Base           (Vertical Status Window & Command Placement)
  #    3. BBO Layout Sides      (Formation & Position Calculations)
  #    4. BBO Layout Cinematic  (Idle Breathing Bob & Depth Offsets)
  #    5. BBO Motion Lite       (Smooth Movement Interpolation)
  #    6. BBO Motion Advanced   (Step-Forward Action & Scale Pulse)
  #    7. BBO Effects Basic     (Selected Actor Highlight & Dimming)
  #    8. BBO Effects Premium   (Selection Glow, Target Zoom & Damage Shake)
  #==============================================================================

HEADER

def build
  FileUtils.mkdir_p(BUILD_DIR)
  output = String.new(HEADER)

  MODULE_FILES.each do |rel_path|
    full_path = File.join(SRC_DIR, rel_path)
    raise "Missing module file: #{full_path}" unless File.exist?(full_path)

    content = File.read(full_path)
    output << "\n# #{'=' * 76}\n"
    output << "# >> MODULE: #{File.basename(rel_path)}\n"
    output << "# #{'=' * 76}\n\n"
    output << content
    output << "\n" unless output.end_with?("\n")
  end

  File.write(TARGET_FILE, output)
  puts "Built #{TARGET_FILE} (#{output.lines.count} lines)."

  # Validate syntax
  system("ruby", "-c", TARGET_FILE) || raise("Syntax error in generated build!")
  puts "Build syntax verification: OK"
end

build if __FILE__ == $PROGRAM_NAME
