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


# ============================================================================
# >> MODULE: BBO_Core.rb
# ============================================================================

#==============================================================================
# ■ BetterBattleOrientation — Core
#------------------------------------------------------------------------------
#  The required core module for the BetterBattleOrientation system.
#  This script must be installed FIRST, above all other BBO scripts.
#
#  Product by Devil Doll Entertainment
#  https://github.com/devil-doll-entertainment/betterbattleorientation
#  Support: support.sxnnyside@sxnnysideproject.com
#  License: MIT
#==============================================================================
#  This module provides:
#    - The BBO namespace, version, and central configuration.
#    - Native RGSS3 Actor Battler sprite management in Spriteset_Battle.
#    - Dynamic sprite rendering for actors from Graphics/Characters/ (or Battlers).
#    - Module registry and global subsystem toggles.
#    - Safe aliasing and mathematical interpolation helpers.
#==============================================================================

module BBO
  #==========================================================================
  # * ===== VERSION & REGISTRY ==============================================
  #==========================================================================
  VERSION = '1.1.0'
  @modules = {}

  #==========================================================================
  # * ===== SYSTEM TOGGLES ==================================================
  #--------------------------------------------------------------------------
  #  Master switches to enable or disable entire subsystems at runtime.
  #==========================================================================
  ENABLE_LAYOUT  = true
  ENABLE_MOTION  = true
  ENABLE_EFFECTS = true

  #==========================================================================
  # * ===== ACTOR SPRITE GRAPHICS SETTINGS ==================================
  #--------------------------------------------------------------------------
  #  Configures how actor battler sprites are loaded and animated in battle.
  #--------------------------------------------------------------------------
  #  ACTOR_GRAPHIC_TYPE:
  #    :character -> Loads actor's walking sprite from Graphics/Characters.
  #                  Compatible with default VX Ace projects with no extra art.
  #    :battler   -> Looks for dedicated battler graphics in Graphics/Battlers
  #                  using the <bbo_battler: filename> note tag on the actor.
  #                  Falls back to :character if note tag is not present.
  #
  #  ACTOR_FACING_DIRECTION:
  #    6 -> Faces Right (default lateral orientation toward enemies).
  #    4 -> Faces Left.
  #    2 -> Faces Down.
  #    8 -> Faces Up.
  #
  #  ANIMATE_IDLE_WALK:
  #    true  -> Cycles through 3-frame walking animation while idle.
  #    false -> Uses standing neutral frame (frame index 1).
  #
  #  IDLE_ANIM_SPEED:
  #    Frames between stepping animation updates (lower = faster).
  #==========================================================================
  ACTOR_GRAPHIC_TYPE     = :character
  ACTOR_FACING_DIRECTION = 6
  ANIMATE_IDLE_WALK      = true
  IDLE_ANIM_SPEED        = 18

  #--------------------------------------------------------------------------
  # * Module Management
  #--------------------------------------------------------------------------
  def self.register_module(name, version = VERSION)
    @modules[name] = version
  end

  def self.module_installed?(name)
    @modules.key?(name)
  end

  def self.installed_modules
    @modules.dup
  end

  def self.layout_enabled?
    ENABLE_LAYOUT && @modules.keys.any? { |k| k.to_s.start_with?('layout') }
  end

  def self.motion_enabled?
    ENABLE_MOTION && @modules.keys.any? { |k| k.to_s.start_with?('motion') }
  end

  def self.effects_enabled?
    ENABLE_EFFECTS && @modules.keys.any? { |k| k.to_s.start_with?('effects') }
  end

  #--------------------------------------------------------------------------
  # * Safe Aliasing Helper
  #--------------------------------------------------------------------------
  def self.safe_alias(klass, new_name, old_name)
    exists = klass.method_defined?(old_name) || klass.private_method_defined?(old_name)
    already = klass.method_defined?(new_name) || klass.private_method_defined?(new_name)
    if exists && !already
      klass.send(:alias_method, new_name, old_name)
    end
  end

  #--------------------------------------------------------------------------
  # * Math Helpers
  #--------------------------------------------------------------------------
  def self.lerp(a, b, t)
    a + ((b - a) * [[t, 0.0].max, 1.0].min)
  end

  def self.smooth_step(t)
    t = [[t, 0.0].max, 1.0].min
    t * t * (3.0 - (2.0 * t))
  end

  register_module(:core)
end # module BBO

#==============================================================================
# ■ Game_Actor — Battler Graphic Note-tag & Positions
#==============================================================================
class Game_Actor < Game_Battler
  #--------------------------------------------------------------------------
  # * Custom Battler Image Name from Note Tag <bbo_battler: filename>
  #--------------------------------------------------------------------------
  def bbo_custom_battler_name
    return @bbo_custom_battler_name if @bbo_custom_battler_name

    @bbo_custom_battler_name = if actor.note =~ /<bbo_battler:\s*([^>]+)>/i
                                 ::Regexp.last_match(1).strip
                               else
                                 ''
                               end
    @bbo_custom_battler_name
  end

  #--------------------------------------------------------------------------
  # * Default Screen X for Actor (Base position before layout overrides)
  #--------------------------------------------------------------------------
  def screen_x
    return 100 if BBO.layout_enabled?

    0
  end

  #--------------------------------------------------------------------------
  # * Default Screen Y for Actor (Base position before layout overrides)
  #--------------------------------------------------------------------------
  def screen_y
    return 180 + ((index || 0) * 56) if BBO.layout_enabled?

    0
  end

  def screen_z
    100 + (index || 0)
  end
end

#==============================================================================
# ■ Sprite_Battler — Extended to Support Actor Sprites in VX Ace
#==============================================================================
class Sprite_Battler < Sprite_Base
  attr_accessor :bbo_offset_x, :bbo_offset_y

  BBO.safe_alias(self, :bbo_core_sb_init, :initialize)
  BBO.safe_alias(self, :bbo_core_sb_update, :update)
  BBO.safe_alias(self, :bbo_core_sb_update_bitmap, :update_bitmap)
  BBO.safe_alias(self, :bbo_core_sb_update_position, :update_position)

  #--------------------------------------------------------------------------
  # * Initialize
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_offset_x = 0.0
    @bbo_offset_y = 0.0
    @bbo_char_pattern = 1
    @bbo_char_count = 0
    @bbo_char_name = nil
    @bbo_char_index = nil
    bbo_core_sb_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update
  #--------------------------------------------------------------------------
  def update
    bbo_core_sb_update
    if @battler && @battler.actor? && bitmap && BBO::ANIMATE_IDLE_WALK
      bbo_update_actor_animation
    end
  end

  #--------------------------------------------------------------------------
  # * Update Bitmap for Actors & Enemies
  #--------------------------------------------------------------------------
  def update_bitmap
    if @battler && @battler.actor?
      bbo_update_actor_bitmap
    else
      bbo_core_sb_update_bitmap
    end
  end

  #--------------------------------------------------------------------------
  # * Update Actor Bitmap (From Characters or Battlers)
  #--------------------------------------------------------------------------
  def bbo_update_actor_bitmap
    custom_name = @battler.bbo_custom_battler_name
    if BBO::ACTOR_GRAPHIC_TYPE == :battler && !custom_name.empty?
      if @battler_name != custom_name
        @battler_name = custom_name
        self.bitmap = Cache.battler(@battler_name, 0)
        init_visibility
        self.ox = bitmap.width / 2
        self.oy = bitmap.height
      end
    else
      char_name  = @battler.character_name
      char_index = @battler.character_index
      if @bbo_char_name != char_name || @bbo_char_index != char_index
        @bbo_char_name  = char_name
        @bbo_char_index = char_index
        self.bitmap = Cache.character(@bbo_char_name)
        bbo_set_actor_src_rect
        init_visibility
      end
    end
  end

  #--------------------------------------------------------------------------
  # * Calculate Character Sheet Dimensions & Frame
  #--------------------------------------------------------------------------
  def bbo_set_actor_src_rect
    return unless bitmap

    sign = @bbo_char_name[/^[!$]./]
    if sign && sign.include?('$')
      cw = bitmap.width / 3
      ch = bitmap.height / 4
      sx = @bbo_char_pattern * cw
      sy = (bbo_direction_row - 1) * ch
    else
      cw = bitmap.width / 12
      ch = bitmap.height / 8
      idx = @bbo_char_index || 0
      sx = ((idx % 4 * 3) + @bbo_char_pattern) * cw
      sy = ((idx / 4 * 4) + (bbo_direction_row - 1)) * ch
    end
    src_rect.set(sx, sy, cw, ch)
    self.ox = cw / 2
    self.oy = ch
  end

  #--------------------------------------------------------------------------
  # * Map Facing Direction to Character Sheet Row (1 to 4)
  #   Down: 1 (row 0), Left: 2, Right: 3, Up: 4
  #--------------------------------------------------------------------------
  def bbo_direction_row
    case BBO::ACTOR_FACING_DIRECTION
    when 2 then 1 # Down
    when 4 then 2 # Left
    when 8 then 4 # Up
    else 3 # Right (default)
    end
  end

  #--------------------------------------------------------------------------
  # * Update Idle Walking Stepping Animation
  #--------------------------------------------------------------------------
  def bbo_update_actor_animation
    @bbo_char_count += 1
    if @bbo_char_count >= BBO::IDLE_ANIM_SPEED
      @bbo_char_count = 0
      @bbo_char_pattern = (@bbo_char_pattern + 1) % 4
      pattern = @bbo_char_pattern == 3 ? 1 : @bbo_char_pattern
      bbo_set_actor_pattern(pattern)
    end
  end

  def bbo_set_actor_pattern(pattern)
    @bbo_char_pattern = pattern
    bbo_set_actor_src_rect
  end

  #--------------------------------------------------------------------------
  # * Update Position (Safe absolute coordinates + BBO offsets)
  #--------------------------------------------------------------------------
  def update_position
    if @battler && @battler.actor?
      self.x = @battler.screen_x + @bbo_offset_x.round
      self.y = @battler.screen_y + @bbo_offset_y.round
      self.z = @battler.screen_z
    else
      bbo_core_sb_update_position
      self.x += @bbo_offset_x.round if @bbo_offset_x
      self.y += @bbo_offset_y.round if @bbo_offset_y
    end
  end
end

#==============================================================================
# ■ Spriteset_Battle — Native Actor Battlers Pipeline
#==============================================================================
class Spriteset_Battle
  BBO.safe_alias(self, :bbo_core_init, :initialize)
  BBO.safe_alias(self, :bbo_core_update, :update)
  BBO.safe_alias(self, :bbo_core_dispose, :dispose)

  #--------------------------------------------------------------------------
  # * Initialize (Hooks Actor Sprites creation into Spriteset_Battle)
  #--------------------------------------------------------------------------
  def initialize
    @actor_sprites = []
    bbo_core_init
    bbo_create_actors
  end

  #--------------------------------------------------------------------------
  # * Create Actor Battler Sprites
  #--------------------------------------------------------------------------
  def bbo_create_actors
    dispose_actors if @actor_sprites && !@actor_sprites.empty?
    @actor_sprites = []
    $game_party.battle_members.each do |actor|
      @actor_sprites << Sprite_Battler.new(@viewport1, actor)
    end
  end

  #--------------------------------------------------------------------------
  # * Update Actor Battler Sprites
  #--------------------------------------------------------------------------
  def update_actors
    if @actor_sprites.size != $game_party.battle_members.size
      bbo_create_actors
    end
    @actor_sprites.each(&:update)
  end

  #--------------------------------------------------------------------------
  # * Dispose Actor Battler Sprites
  #--------------------------------------------------------------------------
  def dispose_actors
    return unless @actor_sprites

    @actor_sprites.each(&:dispose)
    @actor_sprites.clear
  end

  #--------------------------------------------------------------------------
  # * Frame Update Hook
  #--------------------------------------------------------------------------
  def update
    bbo_core_update
    update_actors
  end

  #--------------------------------------------------------------------------
  # * Dispose Hook
  #--------------------------------------------------------------------------
  def dispose
    dispose_actors
    bbo_core_dispose
  end
end

# ============================================================================
# >> MODULE: BBO_UI_Base.rb
# ============================================================================

#==============================================================================
# ■ BetterBattleOrientation — UI Base
#------------------------------------------------------------------------------
#  Lateral battle status window and actor command placement for VX Ace.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================
#  This module replaces the horizontal status window with a streamlined
#  vertical actor list positioned on the left side of the screen, and
#  repositions Window_ActorCommand to avoid UI overlap.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO UI Base requires BBO Core. Install BBO Core above this script.')
  exit
end

module BBO
  module UI
    #==========================================================================
    # * ===== STATUS WINDOW SETTINGS ==========================================
    #==========================================================================
    WINDOW_X        = 0
    WINDOW_Y        = 180
    WINDOW_WIDTH    = 170
    WINDOW_HEIGHT   = 236
    WINDOW_OPACITY  = 200

    #==========================================================================
    # * ===== ACTOR COMMAND WINDOW SETTINGS ===================================
    #--------------------------------------------------------------------------
    #  Positions the action command window ("Attack", "Skill", "Guard", "Item")
    #  alongside the status window to prevent overlapping.
    #==========================================================================
    COMMAND_X       = 172
    COMMAND_Y       = 240

    #==========================================================================
    # * ===== ENTRY DRAWING SETTINGS ==========================================
    #==========================================================================
    ENTRY_HEIGHT    = 52
    SHOW_HP_BAR     = true
    SHOW_MP_BAR     = true
    SHOW_TP_BAR     = false
    SHOW_ICONS      = true
    NAME_FONT_SIZE  = 16
  end # module UI
end # module BBO

#==============================================================================
# ■ Window_BattleStatus — Safe Reopening (No Superclass Mismatch)
#==============================================================================
class Window_BattleStatus < Window_Selectable
  BBO.safe_alias(self, :bbo_ui_init, :initialize)

  #--------------------------------------------------------------------------
  # * Object Initialization
  #--------------------------------------------------------------------------
  def initialize
    bbo_ui_init
    self.x       = BBO::UI::WINDOW_X
    self.y       = BBO::UI::WINDOW_Y
    self.width   = BBO::UI::WINDOW_WIDTH
    self.height  = BBO::UI::WINDOW_HEIGHT
    self.opacity = BBO::UI::WINDOW_OPACITY
    create_contents
    refresh
  end

  #--------------------------------------------------------------------------
  # * Number of Visible Rows & Columns
  #--------------------------------------------------------------------------
  def col_max
    1
  end

  def visible_line_number
    4
  end

  def item_height
    BBO::UI::ENTRY_HEIGHT
  end

  def item_max
    $game_party.battle_members.size
  end

  #--------------------------------------------------------------------------
  # * Draw Single Actor Item
  #--------------------------------------------------------------------------
  def draw_item(index)
    actor = $game_party.battle_members[index]
    return unless actor

    rect = item_rect_for_text(index)
    contents.font.size = BBO::UI::NAME_FONT_SIZE

    # Name + State Icons
    icon_w = BBO::UI::SHOW_ICONS ? 48 : 0
    name_w = rect.width - icon_w - 4
    draw_actor_name(actor, rect.x, rect.y, name_w)
    if BBO::UI::SHOW_ICONS
      draw_actor_icons(actor, rect.x + name_w, rect.y, icon_w)
    end

    # Gauges
    bar_y = rect.y + 18
    bar_w = rect.width
    if BBO::UI::SHOW_HP_BAR
      draw_actor_hp(actor, rect.x, bar_y, bar_w)
      bar_y += 14
    end
    if BBO::UI::SHOW_MP_BAR
      draw_actor_mp(actor, rect.x, bar_y, bar_w)
      bar_y += 14
    end
    if BBO::UI::SHOW_TP_BAR
      draw_actor_tp(actor, rect.x, bar_y, bar_w)
    end
  end

  #--------------------------------------------------------------------------
  # * Refresh
  #--------------------------------------------------------------------------
  def refresh
    contents.clear
    draw_all_items
  end
end

#==============================================================================
# ■ Window_ActorCommand — Reposition alongside Lateral Status Window
#==============================================================================
class Window_ActorCommand < Window_Command
  BBO.safe_alias(self, :bbo_ui_cmd_setup, :setup)

  #--------------------------------------------------------------------------
  # * Setup Position when Actor is selected
  #--------------------------------------------------------------------------
  def setup(actor)
    bbo_ui_cmd_setup(actor)
    self.x = BBO::UI::COMMAND_X
    self.y = BBO::UI::COMMAND_Y
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:ui_base)

# ============================================================================
# >> MODULE: BBO_Layout_Sides.rb
# ============================================================================

#==============================================================================
# ■ BBO Layout — Sides
#------------------------------------------------------------------------------
#  Places actor battler sprites on the left side of the battle screen
#  in a vertical or stepped formation.
#  Install below BBO Core and BBO UI Base.
#
#  Requires: BBO Core
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO Layout Sides requires BBO Core. Install BBO Core above.')
  exit
end

module BBO
  module Layout
    #==========================================================================
    # * ===== ACTOR FORMATION SETTINGS ========================================
    #--------------------------------------------------------------------------
    #  Positions actor battlers on the left side of the screen.
    #    ACTOR_BASE_X    # Base X coordinate for the first actor
    #    ACTOR_BASE_Y    # Base Y coordinate for the first actor
    #    ACTOR_STEP_X    # Horizontal stagger per actor (positive = diagonal right)
    #    ACTOR_SPACING_Y # Vertical spacing between each actor
    #    MIRROR_ACTORS   # Mirror the sprite horizontally if needed
    #==========================================================================
    ACTOR_BASE_X    = 110
    ACTOR_BASE_Y    = 150
    ACTOR_STEP_X    = 16
    ACTOR_SPACING_Y = 54
    MIRROR_ACTORS   = false
  end # module Layout
end # module BBO

#==============================================================================
# ■ Game_Actor — Position Calculations
#==============================================================================
class Game_Actor < Game_Battler
  BBO.safe_alias(self, :bbo_sides_screen_x, :screen_x)
  BBO.safe_alias(self, :bbo_sides_screen_y, :screen_y)

  #--------------------------------------------------------------------------
  # * Screen X Coordinate
  #--------------------------------------------------------------------------
  def screen_x
    return bbo_sides_screen_x unless BBO.layout_enabled?

    idx = $game_party.battle_members.index(self) || 0
    BBO::Layout::ACTOR_BASE_X + (idx * BBO::Layout::ACTOR_STEP_X)
  end

  #--------------------------------------------------------------------------
  # * Screen Y Coordinate
  #--------------------------------------------------------------------------
  def screen_y
    return bbo_sides_screen_y unless BBO.layout_enabled?

    idx = $game_party.battle_members.index(self) || 0
    BBO::Layout::ACTOR_BASE_Y + (idx * BBO::Layout::ACTOR_SPACING_Y)
  end
end

#==============================================================================
# ■ Sprite_Battler — Mirror Setting
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_sides_update_bitmap, :update_bitmap)

  def update_bitmap
    bbo_sides_update_bitmap
    if @battler && @battler.actor? && BBO.layout_enabled?
      self.mirror = BBO::Layout::MIRROR_ACTORS
    end
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:layout_sides)

# ============================================================================
# >> MODULE: BBO_Layout_Cinematic.rb
# ============================================================================

#==============================================================================
# ■ BBO Layout — Cinematic
#------------------------------------------------------------------------------
#  Extends lateral layout with idle breathing bob, subtle depth offsets,
#  and optional camera offsets.
#  Install below BBO Core and BBO Layout Sides.
#
#  Requires: BBO Core, BBO Layout Sides
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO Layout Cinematic requires BBO Core. Install BBO Core above.')
  exit
end

module BBO
  module Cinematic
    #==========================================================================
    # * ===== BREATHING ANIMATION =============================================
    #==========================================================================
    BREATHING_ENABLED   = true
    BREATHING_AMPLITUDE = 2.5
    BREATHING_SPEED     = 0.04

    #==========================================================================
    # * ===== DEPTH OFFSET ====================================================
    #==========================================================================
    DEPTH_OFFSET_ENABLED   = true
    DEPTH_OFFSET_PER_ACTOR = 4

    #==========================================================================
    # * ===== CAMERA OFFSET ===================================================
    #==========================================================================
    CAMERA_OFFSET_ENABLED = false
    CAMERA_OFFSET_X       = 16
    CAMERA_OFFSET_Y       = 0
  end # module Cinematic
end # module BBO

#==============================================================================
# ■ Sprite_Battler — Cinematic Breathing & Depth Offsets
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_cine_init,   :initialize)
  BBO.safe_alias(self, :bbo_cine_update, :update)

  #--------------------------------------------------------------------------
  # * Initialize
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_breath_phase   = rand(100) * 0.01 * Math::PI * 2
    @bbo_breath_offset  = 0.0
    @bbo_depth_offset   = 0.0
    bbo_cine_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update
  #--------------------------------------------------------------------------
  def update
    bbo_cine_update
    return unless @battler && @battler.actor? && BBO.layout_enabled?

    bbo_update_breathing if BBO::Cinematic::BREATHING_ENABLED
    bbo_update_depth     if BBO::Cinematic::DEPTH_OFFSET_ENABLED
  end

  #--------------------------------------------------------------------------
  # * Update Breathing (Alters bbo_offset_y without mutating self.oy anchor)
  #--------------------------------------------------------------------------
  def bbo_update_breathing
    @bbo_breath_phase += BBO::Cinematic::BREATHING_SPEED
    @bbo_breath_phase -= Math::PI * 2 if @bbo_breath_phase > Math::PI * 2
    @bbo_breath_offset = Math.sin(@bbo_breath_phase) * BBO::Cinematic::BREATHING_AMPLITUDE
    self.bbo_offset_y = @bbo_breath_offset.round
  end

  #--------------------------------------------------------------------------
  # * Update Depth
  #--------------------------------------------------------------------------
  def bbo_update_depth
    index = $game_party.battle_members.index(@battler) || 0
    @bbo_depth_offset = -(index * BBO::Cinematic::DEPTH_OFFSET_PER_ACTOR)
    # Combine with existing offset_x
    self.bbo_offset_x = @bbo_depth_offset
  end
end

#==============================================================================
# ■ Spriteset_Battle — Camera Offset
#==============================================================================
class Spriteset_Battle
  BBO.safe_alias(self, :bbo_cine_create_viewports, :create_viewports)

  def create_viewports
    bbo_cine_create_viewports
    if BBO::Cinematic::CAMERA_OFFSET_ENABLED
      @viewport1.ox = BBO::Cinematic::CAMERA_OFFSET_X
      @viewport1.oy = BBO::Cinematic::CAMERA_OFFSET_Y
    end
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:layout_cinematic)

# ============================================================================
# >> MODULE: BBO_Motion_Lite.rb
# ============================================================================

#==============================================================================
# ■ BBO Motion — Lite
#------------------------------------------------------------------------------
#  Provides smooth linear interpolation (lerp) movement for actor battler
#  sprites. Battlers smoothly glide to their formation positions.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO Motion Lite requires BBO Core. Install BBO Core above.')
  exit
end

module BBO
  module MotionLite
    #==========================================================================
    # * ===== MOVEMENT SETTINGS ===============================================
    #==========================================================================
    LERP_SPEED     = 0.15
    SNAP_THRESHOLD = 0.5
  end # module MotionLite
end # module BBO

#==============================================================================
# ■ Sprite_Battler — Lerp Position Interpolation
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_mlite_init,            :initialize)
  BBO.safe_alias(self, :bbo_mlite_update_position, :update_position)

  #--------------------------------------------------------------------------
  # * Initialize
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_cur_x = nil
    @bbo_cur_y = nil
    bbo_mlite_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Update Position with Smooth Lerp
  #--------------------------------------------------------------------------
  def update_position
    if @battler && @battler.actor? && BBO.motion_enabled?
      target_x = (@battler.screen_x + @bbo_offset_x).to_f
      target_y = (@battler.screen_y + @bbo_offset_y).to_f

      @bbo_cur_x ||= target_x
      @bbo_cur_y ||= target_y

      speed = BBO::MotionLite::LERP_SPEED
      snap  = BBO::MotionLite::SNAP_THRESHOLD

      @bbo_cur_x = BBO.lerp(@bbo_cur_x, target_x, speed)
      @bbo_cur_y = BBO.lerp(@bbo_cur_y, target_y, speed)

      @bbo_cur_x = target_x if (target_x - @bbo_cur_x).abs < snap
      @bbo_cur_y = target_y if (target_y - @bbo_cur_y).abs < snap

      self.x = @bbo_cur_x.round
      self.y = @bbo_cur_y.round
      self.z = @battler.screen_z
    else
      bbo_mlite_update_position
    end
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:motion_lite)

# ============================================================================
# >> MODULE: BBO_Motion_Advanced.rb
# ============================================================================

#==============================================================================
# ■ BBO Motion — Advanced
#------------------------------------------------------------------------------
#  Provides step-forward attack animation, smooth return, and minor scale
#  pulse on impact for actor battler sprites.
#  Install below BBO Core (and optionally below BBO Motion Lite).
#
#  Requires: BBO Core
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO Motion Advanced requires BBO Core. Install BBO Core above.')
  exit
end

module BBO
  module MotionAdvanced
    #==========================================================================
    # * ===== STEP FORWARD SETTINGS ===========================================
    #==========================================================================
    STEP_DISTANCE = 44
    STEP_SPEED    = 0.25
    RETURN_SPEED  = 0.20
    STEP_FRAMES   = 12

    #==========================================================================
    # * ===== IMPACT SCALE SETTINGS ===========================================
    #==========================================================================
    SCALE_ENABLED      = true
    SCALE_AMOUNT       = 1.10
    SCALE_RETURN_SPEED = 0.08
  end # module MotionAdvanced
end # module BBO

#==============================================================================
# ■ Game_Battler — Action Phase Tracking
#==============================================================================
class Game_Battler < Game_BattlerBase
  attr_accessor :bbo_step_phase, :bbo_step_x # :idle, :forward, :hold, :return

  BBO.safe_alias(self, :bbo_madv_gb_init, :init_members)

  def init_members
    bbo_madv_gb_init
    @bbo_step_phase = :idle
    @bbo_step_x     = 0.0
  end
end

#==============================================================================
# ■ Scene_Battle — Step Trigger on Action
#==============================================================================
class Scene_Battle < Scene_Base
  BBO.safe_alias(self, :bbo_madv_use_item, :use_item)

  def use_item
    if BBO.motion_enabled? && @subject && @subject.actor?
      @subject.bbo_step_phase = :forward
    end
    bbo_madv_use_item
  end
end

#==============================================================================
# ■ Sprite_Battler — Step-Forward & Scale Pulse
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_madv_sb_init,   :initialize)
  BBO.safe_alias(self, :bbo_madv_sb_update, :update)

  #--------------------------------------------------------------------------
  # * Initialize
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_step_cur_x   = 0.0
    @bbo_hold_timer   = 0
    @bbo_impact_scale = 1.0
    bbo_madv_sb_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update
  #--------------------------------------------------------------------------
  def update
    bbo_madv_sb_update
    return unless @battler && @battler.actor? && BBO.motion_enabled?

    bbo_update_step_motion
    bbo_update_impact_scale if BBO::MotionAdvanced::SCALE_ENABLED
  end

  #--------------------------------------------------------------------------
  # * Update Step-Forward Motion (Calculates safe relative offset)
  #--------------------------------------------------------------------------
  def bbo_update_step_motion
    case @battler.bbo_step_phase
    when :forward
      target_x = BBO::MotionAdvanced::STEP_DISTANCE.to_f
      @bbo_step_cur_x = BBO.lerp(@bbo_step_cur_x, target_x, BBO::MotionAdvanced::STEP_SPEED)
      if (target_x - @bbo_step_cur_x).abs < 1.0
        @bbo_step_cur_x = target_x
        @battler.bbo_step_phase = :hold
        @bbo_hold_timer = BBO::MotionAdvanced::STEP_FRAMES
        @bbo_impact_scale = BBO::MotionAdvanced::SCALE_AMOUNT
      end
    when :hold
      @bbo_hold_timer -= 1
      if @bbo_hold_timer <= 0
        @battler.bbo_step_phase = :return
      end
    when :return
      @bbo_step_cur_x = BBO.lerp(@bbo_step_cur_x, 0.0, BBO::MotionAdvanced::RETURN_SPEED)
      if @bbo_step_cur_x.abs < 0.5
        @bbo_step_cur_x = 0.0
        @battler.bbo_step_phase = :idle
      end
    else
      @bbo_step_cur_x = 0.0
    end

    # Apply as non-accumulative offset to battler step_x
    @battler.bbo_step_x = @bbo_step_cur_x
    self.bbo_offset_x = @bbo_step_cur_x
  end

  #--------------------------------------------------------------------------
  # * Update Impact Scale
  #--------------------------------------------------------------------------
  def bbo_update_impact_scale
    return if (@bbo_impact_scale - 1.0).abs < 0.001

    @bbo_impact_scale = BBO.lerp(@bbo_impact_scale, 1.0, BBO::MotionAdvanced::SCALE_RETURN_SPEED)
    if (@bbo_impact_scale - 1.0).abs < 0.005
      @bbo_impact_scale = 1.0
    end
    self.zoom_x = @bbo_impact_scale
    self.zoom_y = @bbo_impact_scale
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:motion_advanced)

# ============================================================================
# >> MODULE: BBO_Effects_Basic.rb
# ============================================================================

#==============================================================================
# ■ BBO Effects — Basic
#------------------------------------------------------------------------------
#  Highlights the currently commanded actor and dims non-active actor
#  battler sprites during command selection.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO Effects Basic requires BBO Core. Install BBO Core above.')
  exit
end

module BBO
  module EffectsBasic
    #==========================================================================
    # * ===== HIGHLIGHT SETTINGS ==============================================
    #==========================================================================
    ACTIVE_OPACITY    = 255
    INACTIVE_OPACITY  = 130
    FADE_SPEED        = 14
    HIGHLIGHT_ENABLED = true
  end # module EffectsBasic
end # module BBO

#==============================================================================
# ■ Sprite_Battler — Highlight Active Actor
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_efxb_init,   :initialize)
  BBO.safe_alias(self, :bbo_efxb_update, :update)

  #--------------------------------------------------------------------------
  # * Initialize
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_target_opacity = 255
    bbo_efxb_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update
  #--------------------------------------------------------------------------
  def update
    bbo_efxb_update
    return unless @battler && @battler.actor? && BBO.effects_enabled?
    return unless BBO::EffectsBasic::HIGHLIGHT_ENABLED

    bbo_update_highlight
  end

  #--------------------------------------------------------------------------
  # * Update Highlight Opacity
  #--------------------------------------------------------------------------
  def bbo_update_highlight
    active_actor = BattleManager.actor
    @bbo_target_opacity = if active_actor
                            if @battler == active_actor
                              BBO::EffectsBasic::ACTIVE_OPACITY
                            else
                              BBO::EffectsBasic::INACTIVE_OPACITY
                            end
                          else
                            BBO::EffectsBasic::ACTIVE_OPACITY
                          end
    bbo_apply_opacity_fade
  end

  #--------------------------------------------------------------------------
  # * Apply Opacity Fade
  #--------------------------------------------------------------------------
  def bbo_apply_opacity_fade
    speed = BBO::EffectsBasic::FADE_SPEED
    if opacity < @bbo_target_opacity
      self.opacity = [opacity + speed, @bbo_target_opacity].min
    elsif opacity > @bbo_target_opacity
      self.opacity = [opacity - speed, @bbo_target_opacity].max
    end
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:effects_basic)

# ============================================================================
# >> MODULE: BBO_Effects_Premium.rb
# ============================================================================

#==============================================================================
# ■ BBO Effects — Premium
#------------------------------------------------------------------------------
#  Selection glow tint, target enemy zoom, and damage emphasis shake/flash.
#  Install below BBO Core and (optionally) BBO Effects Basic.
#
#  Requires: BBO Core
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO Effects Premium requires BBO Core. Install BBO Core above.')
  exit
end

module BBO
  module EffectsPremium
    #==========================================================================
    # * ===== SELECTION GLOW ==================================================
    #==========================================================================
    GLOW_ENABLED     = true
    GLOW_COLOR_R     = 180
    GLOW_COLOR_G     = 210
    GLOW_COLOR_B     = 255
    GLOW_ALPHA_MIN   = 0
    GLOW_ALPHA_MAX   = 75
    GLOW_PULSE_SPEED = 0.08

    #==========================================================================
    # * ===== TARGET ZOOM =====================================================
    #==========================================================================
    ZOOM_ENABLED     = true
    ZOOM_SCALE       = 1.08
    ZOOM_SPEED       = 0.15

    #==========================================================================
    # * ===== DAMAGE EMPHASIS =================================================
    #==========================================================================
    DAMAGE_ENABLED       = true
    DAMAGE_FLASH_COLOR_R = 255
    DAMAGE_FLASH_COLOR_G = 80
    DAMAGE_FLASH_COLOR_B = 80
    DAMAGE_FLASH_ALPHA   = 180
    DAMAGE_FLASH_FRAMES  = 8
    DAMAGE_SHAKE_POWER   = 4
    DAMAGE_SHAKE_FRAMES  = 8
  end # module EffectsPremium
end # module BBO

#==============================================================================
# ■ Sprite_Battler — Glow, Target Zoom & Safe Damage Shake
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_efxp_init,            :initialize)
  BBO.safe_alias(self, :bbo_efxp_update,          :update)
  BBO.safe_alias(self, :bbo_efxp_setup_new_effect, :setup_new_effect)

  #--------------------------------------------------------------------------
  # * Initialize
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_glow_phase       = 0.0
    @bbo_zoom_cur         = 1.0
    @bbo_damage_shake_ox  = 0
    @bbo_shake_timer      = 0
    @bbo_flash_timer      = 0
    bbo_efxp_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Hook into Engine Damage Effects
  #--------------------------------------------------------------------------
  def setup_new_effect
    bbo_efxp_setup_new_effect
    if @battler && BBO.effects_enabled? && BBO::EffectsPremium::DAMAGE_ENABLED && @battler.result && @battler.result.hp_damage != 0
      @bbo_flash_timer = BBO::EffectsPremium::DAMAGE_FLASH_FRAMES
      @bbo_shake_timer = BBO::EffectsPremium::DAMAGE_SHAKE_FRAMES
    end
  end

  #--------------------------------------------------------------------------
  # * Frame Update
  #--------------------------------------------------------------------------
  def update
    bbo_efxp_update
    return unless @battler && BBO.effects_enabled?

    bbo_update_glow          if BBO::EffectsPremium::GLOW_ENABLED && @battler.actor?
    bbo_update_target_zoom   if BBO::EffectsPremium::ZOOM_ENABLED && @battler.enemy?
    bbo_update_damage_effect if BBO::EffectsPremium::DAMAGE_ENABLED
  end

  #--------------------------------------------------------------------------
  # * Update Glow Pulse
  #--------------------------------------------------------------------------
  def bbo_update_glow
    active_actor = BattleManager.actor
    if active_actor && @battler == active_actor
      @bbo_glow_phase += BBO::EffectsPremium::GLOW_PULSE_SPEED
      @bbo_glow_phase -= Math::PI * 2 if @bbo_glow_phase > Math::PI * 2
      range = BBO::EffectsPremium::GLOW_ALPHA_MAX - BBO::EffectsPremium::GLOW_ALPHA_MIN
      alpha = BBO::EffectsPremium::GLOW_ALPHA_MIN + ((Math.sin(@bbo_glow_phase) + 1.0) / 2.0 * range).round
      color.set(
        BBO::EffectsPremium::GLOW_COLOR_R,
        BBO::EffectsPremium::GLOW_COLOR_G,
        BBO::EffectsPremium::GLOW_COLOR_B,
        alpha
      )
    else
      @bbo_glow_phase = 0.0
      color.set(0, 0, 0, 0)
    end
  end

  #--------------------------------------------------------------------------
  # * Update Target Zoom on Selected Enemy
  #--------------------------------------------------------------------------
  def bbo_update_target_zoom
    scene = SceneManager.scene
    targeted = scene.is_a?(Scene_Battle) && scene.respond_to?(:bbo_target_enemy) && scene.bbo_target_enemy == @battler
    target_scale = targeted ? BBO::EffectsPremium::ZOOM_SCALE : 1.0

    @bbo_zoom_cur = BBO.lerp(@bbo_zoom_cur, target_scale, BBO::EffectsPremium::ZOOM_SPEED)
    if (@bbo_zoom_cur - target_scale).abs < 0.002
      @bbo_zoom_cur = target_scale
    end
    self.zoom_x = @bbo_zoom_cur
    self.zoom_y = @bbo_zoom_cur
  end

  #--------------------------------------------------------------------------
  # * Update Damage Flash & Non-Accumulative Shake
  #--------------------------------------------------------------------------
  def bbo_update_damage_effect
    # Flash
    if @bbo_flash_timer > 0
      ratio = @bbo_flash_timer.to_f / BBO::EffectsPremium::DAMAGE_FLASH_FRAMES
      alpha = (BBO::EffectsPremium::DAMAGE_FLASH_ALPHA * ratio).round
      color.set(
        BBO::EffectsPremium::DAMAGE_FLASH_COLOR_R,
        BBO::EffectsPremium::DAMAGE_FLASH_COLOR_G,
        BBO::EffectsPremium::DAMAGE_FLASH_COLOR_B,
        alpha
      )
      @bbo_flash_timer -= 1
    end

    # Shake (Safe offset application that always restores position)
    if @bbo_shake_timer > 0
      pwr = BBO::EffectsPremium::DAMAGE_SHAKE_POWER
      @bbo_damage_shake_ox = (rand((pwr * 2) + 1) - pwr)
      self.x += @bbo_damage_shake_ox
      @bbo_shake_timer -= 1
    elsif @bbo_damage_shake_ox != 0
      @bbo_damage_shake_ox = 0
    end
  end
end

#==============================================================================
# ■ Scene_Battle — Target Enemy Helper
#==============================================================================
class Scene_Battle < Scene_Base
  def bbo_target_enemy
    return nil unless @enemy_window && @enemy_window.visible && @enemy_window.active

    @enemy_window.enemy
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:effects_premium)
