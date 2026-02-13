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
#   Version 1.0.0
#
#   Product by Devil Doll Entertainment
#   https://github.com/HoujouSxnnyside/betterbattleorientation
#   Support: support.sxnnyside@sxnnysideproject.com
#   License: MIT
#
#==============================================================================
#  This file contains ALL BBO modules concatenated in the correct load order.
#  Paste this single script into the RPG Maker VX Ace Script Editor to
#  install the complete system at once.
#
#  Load Order:
#    1. BBO Core
#    2. BBO UI Base
#    3. BBO Layout — Sides
#    4. BBO Layout — Cinematic
#    5. BBO Motion — Lite
#    6. BBO Motion — Advanced
#    7. BBO Effects — Basic
#    8. BBO Effects — Premium
#
#  If you prefer modular installation, copy individual scripts from /src
#  instead of using this file.
#==============================================================================


#==============================================================================
# ■ BetterBattleOrientation — Core
#------------------------------------------------------------------------------
#  The required core module for the BetterBattleOrientation system.
#  This script must be installed FIRST, above all other BBO scripts.
#
#  Product by Devil Doll Entertainment
#  https://github.com/HoujouSxnnyside/betterbattleorientation
#  Support: support.sxnnyside@sxnnysideproject.com
#  License: MIT
#==============================================================================
#  This module provides:
#    - The BBO namespace and version constant.
#    - A module registration and detection system.
#    - Global toggle switches for Layout, Motion, and Effects.
#    - Safe aliasing helper methods.
#    - Compatibility checks.
#
#  Do NOT remove this script. All other BBO modules depend on it.
#==============================================================================

module BBO

  #==========================================================================
  # * ===== VERSION ==========================================================
  #--------------------------------------------------------------------------
  #  Current version of the BetterBattleOrientation system.
  #==========================================================================
  VERSION = "1.0.0"

  #==========================================================================
  # * ===== MODULE REGISTRY ==================================================
  #--------------------------------------------------------------------------
  #  Tracks which BBO modules are installed. Do not edit manually.
  #==========================================================================
  @modules = {}

  #==========================================================================
  # * ===== SYSTEM TOGGLES ===================================================
  #--------------------------------------------------------------------------
  #  Master switches to enable or disable entire subsystems at runtime.
  #  Set to true to enable, false to disable.
  #--------------------------------------------------------------------------
  #    ENABLE_LAYOUT   — Enable layout modules (actor positioning).
  #    ENABLE_MOTION   — Enable motion modules (battler movement).
  #    ENABLE_EFFECTS  — Enable effects modules (visual effects).
  #==========================================================================
  ENABLE_LAYOUT  = true
  ENABLE_MOTION  = true
  ENABLE_EFFECTS = true

  #--------------------------------------------------------------------------
  # * Register Module
  #--------------------------------------------------------------------------
  def self.register_module(name, version = VERSION)
    @modules[name] = version
  end

  #--------------------------------------------------------------------------
  # * Check If Module Is Installed
  #--------------------------------------------------------------------------
  def self.module_installed?(name)
    @modules.key?(name)
  end

  #--------------------------------------------------------------------------
  # * Get Installed Modules
  #--------------------------------------------------------------------------
  def self.installed_modules
    @modules.dup
  end

  #--------------------------------------------------------------------------
  # * Layout Enabled?
  #--------------------------------------------------------------------------
  def self.layout_enabled?
    ENABLE_LAYOUT && (@modules.keys.any? { |k| k.to_s.start_with?("layout") })
  end

  #--------------------------------------------------------------------------
  # * Motion Enabled?
  #--------------------------------------------------------------------------
  def self.motion_enabled?
    ENABLE_MOTION && (@modules.keys.any? { |k| k.to_s.start_with?("motion") })
  end

  #--------------------------------------------------------------------------
  # * Effects Enabled?
  #--------------------------------------------------------------------------
  def self.effects_enabled?
    ENABLE_EFFECTS && (@modules.keys.any? { |k| k.to_s.start_with?("effects") })
  end

  #--------------------------------------------------------------------------
  # * Safe Alias
  #--------------------------------------------------------------------------
  def self.safe_alias(klass, new_name, old_name)
    unless klass.method_defined?(new_name)
      klass.send(:alias_method, new_name, old_name)
    end
  end

  #--------------------------------------------------------------------------
  # * Linear Interpolation
  #--------------------------------------------------------------------------
  def self.lerp(a, b, t)
    a + (b - a) * [[t, 0.0].max, 1.0].min
  end

  #--------------------------------------------------------------------------
  # * Smooth Step
  #--------------------------------------------------------------------------
  def self.smooth_step(t)
    t = [[t, 0.0].max, 1.0].min
    t * t * (3.0 - 2.0 * t)
  end

  #--------------------------------------------------------------------------
  # * Register Core
  #--------------------------------------------------------------------------
  register_module(:core)

end # module BBO

class Spriteset_Battle
  BBO.safe_alias(self, :bbo_core_create_actors, :create_actors)
  def create_actors
    bbo_core_create_actors
  end
end


#==============================================================================
# ■ BetterBattleOrientation — UI Base
#------------------------------------------------------------------------------
#  Reimagines the default battle status window for lateral presentation.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================

module BBO
  module UI

    #==========================================================================
    # * ===== STATUS WINDOW SETTINGS ==========================================
    #--------------------------------------------------------------------------
    #    WINDOW_X        # Horizontal position of the status window
    #    WINDOW_Y        # Vertical position of the status window
    #    WINDOW_WIDTH    # Width of the status window in pixels
    #    WINDOW_HEIGHT   # Height of the status window in pixels
    #    VISIBLE         # Whether the status window is visible at all
    #    OPACITY         # Window background opacity (0 = transparent)
    #==========================================================================
    WINDOW_X      = 0
    WINDOW_Y      = 200
    WINDOW_WIDTH  = 180
    WINDOW_HEIGHT = 216
    VISIBLE       = true
    OPACITY       = 200

    #==========================================================================
    # * ===== ACTOR ENTRY SETTINGS =============================================
    #--------------------------------------------------------------------------
    #    ENTRY_HEIGHT    # Height of each actor entry row
    #    SHOW_HP_BAR     # Draw HP bar for each actor
    #    SHOW_MP_BAR     # Draw MP bar for each actor
    #    SHOW_TP_BAR     # Draw TP bar for each actor
    #    NAME_FONT_SIZE  # Font size for actor names
    #==========================================================================
    ENTRY_HEIGHT   = 48
    SHOW_HP_BAR    = true
    SHOW_MP_BAR    = true
    SHOW_TP_BAR    = false
    NAME_FONT_SIZE = 18

  end
end

class Window_BattleStatus < Window_BattleActor
  BBO.safe_alias(self, :bbo_ui_initialize, :initialize)
  BBO.safe_alias(self, :bbo_ui_refresh,    :refresh)

  def initialize
    bbo_ui_initialize
    self.x       = BBO::UI::WINDOW_X
    self.y       = BBO::UI::WINDOW_Y
    self.width   = BBO::UI::WINDOW_WIDTH
    self.height  = BBO::UI::WINDOW_HEIGHT
    self.opacity = BBO::UI::OPACITY
    self.visible = BBO::UI::VISIBLE
    create_contents
    refresh
  end

  def visible_line_number
    return 4
  end

  def item_height
    BBO::UI::ENTRY_HEIGHT
  end

  def draw_item(index)
    actor = $game_party.battle_members[index]
    return unless actor
    rect = item_rect(index)
    rect.x += 2
    rect.width -= 4
    contents.font.size = BBO::UI::NAME_FONT_SIZE
    draw_text(rect.x, rect.y, rect.width, 20, actor.name)
    bar_y = rect.y + 20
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

  def refresh
    contents.clear
    draw_all_items
  end
end

BBO.register_module(:ui_base)


#==============================================================================
# ■ BBO Layout — Sides
#------------------------------------------------------------------------------
#  Places actor battler sprites on the left side of the battle screen
#  in a vertical formation, creating a lateral battle presentation.
#  Install below BBO Core and BBO UI Base.
#
#  Requires: BBO Core
#==============================================================================

module BBO
  module Layout

    #==========================================================================
    # * ===== ACTOR FORMATION SETTINGS ========================================
    #--------------------------------------------------------------------------
    #    ACTOR_BASE_X      # Base horizontal position (pixels from left)
    #    ACTOR_BASE_Y      # Base vertical position of the first actor
    #    ACTOR_SPACING      # Vertical spacing between each actor
    #    MIRROR_ACTORS      # Flip actor sprites horizontally (face right)
    #==========================================================================
    ACTOR_BASE_X  = 100
    ACTOR_BASE_Y  = 160
    ACTOR_SPACING = 56
    MIRROR_ACTORS = true

  end
end

class Game_Actor < Game_Battler
  BBO.safe_alias(self, :bbo_sides_screen_x, :screen_x)
  BBO.safe_alias(self, :bbo_sides_screen_y, :screen_y)

  def screen_x
    return bbo_sides_screen_x unless BBO.layout_enabled?
    BBO::Layout::ACTOR_BASE_X
  end

  def screen_y
    return bbo_sides_screen_y unless BBO.layout_enabled?
    index = $game_party.battle_members.index(self) || 0
    BBO::Layout::ACTOR_BASE_Y + index * BBO::Layout::ACTOR_SPACING
  end
end

class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_sides_update_bitmap, :update_bitmap)

  def update_bitmap
    bbo_sides_update_bitmap
    if @battler && @battler.actor? && BBO.layout_enabled?
      self.mirror = BBO::Layout::MIRROR_ACTORS
    end
  end
end

BBO.register_module(:layout_sides)


#==============================================================================
# ■ BBO Layout — Cinematic
#------------------------------------------------------------------------------
#  Extends the Sides layout with idle breathing animation, subtle offset
#  movement, and an optional camera offset for dramatic framing.
#  Install below BBO Core and BBO Layout Sides.
#
#  Requires: BBO Core, BBO Layout Sides
#==============================================================================

module BBO
  module Cinematic

    #==========================================================================
    # * ===== BREATHING ANIMATION =============================================
    #--------------------------------------------------------------------------
    #    BREATHING_ENABLED   # Enable or disable the breathing animation
    #    BREATHING_AMPLITUDE # Maximum pixel offset for the bob (up/down)
    #    BREATHING_SPEED     # Speed of the breathing cycle (lower = slower)
    #==========================================================================
    BREATHING_ENABLED   = true
    BREATHING_AMPLITUDE = 3.0
    BREATHING_SPEED     = 0.03

    #==========================================================================
    # * ===== DEPTH OFFSET ====================================================
    #--------------------------------------------------------------------------
    #    DEPTH_OFFSET_ENABLED  # Enable or disable the depth offset
    #    DEPTH_OFFSET_PER_ACTOR # Pixels to shift each successive actor
    #==========================================================================
    DEPTH_OFFSET_ENABLED    = true
    DEPTH_OFFSET_PER_ACTOR  = 8

    #==========================================================================
    # * ===== CAMERA OFFSET ===================================================
    #--------------------------------------------------------------------------
    #    CAMERA_OFFSET_ENABLED # Enable or disable the camera offset
    #    CAMERA_OFFSET_X       # Horizontal camera shift in pixels
    #    CAMERA_OFFSET_Y       # Vertical camera shift in pixels
    #==========================================================================
    CAMERA_OFFSET_ENABLED = false
    CAMERA_OFFSET_X       = 20
    CAMERA_OFFSET_Y       = 0

  end
end

class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_cine_init,   :initialize)
  BBO.safe_alias(self, :bbo_cine_update, :update)

  def initialize(viewport, battler = nil)
    @bbo_breath_phase = rand(100) * 0.01 * Math::PI * 2
    @bbo_breath_oy    = 0.0
    bbo_cine_init(viewport, battler)
  end

  def update
    bbo_cine_update
    return unless @battler && @battler.actor? && BBO.layout_enabled?
    bbo_update_breathing if BBO::Cinematic::BREATHING_ENABLED
    bbo_update_depth     if BBO::Cinematic::DEPTH_OFFSET_ENABLED
  end

  def bbo_update_breathing
    @bbo_breath_phase += BBO::Cinematic::BREATHING_SPEED
    @bbo_breath_phase -= Math::PI * 2 if @bbo_breath_phase > Math::PI * 2
    @bbo_breath_oy = Math.sin(@bbo_breath_phase) * BBO::Cinematic::BREATHING_AMPLITUDE
    self.oy = @bbo_breath_oy.round
  end

  def bbo_update_depth
    index = $game_party.battle_members.index(@battler) || 0
    self.ox = -(index * BBO::Cinematic::DEPTH_OFFSET_PER_ACTOR)
  end
end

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

BBO.register_module(:layout_cinematic)


#==============================================================================
# ■ BBO Motion — Lite
#------------------------------------------------------------------------------
#  Provides smooth linear interpolation (lerp) movement for actor battler
#  sprites. Battlers will glide to their target positions instead of
#  snapping instantly.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================

module BBO
  module MotionLite

    #==========================================================================
    # * ===== MOVEMENT SETTINGS ===============================================
    #--------------------------------------------------------------------------
    #    LERP_SPEED      # Interpolation speed (0.01 = very slow, 1.0 = instant)
    #    SNAP_THRESHOLD  # Distance below which the sprite snaps to target
    #==========================================================================
    LERP_SPEED     = 0.12
    SNAP_THRESHOLD = 0.5

  end
end

class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_mlite_init,   :initialize)
  BBO.safe_alias(self, :bbo_mlite_update, :update)

  def initialize(viewport, battler = nil)
    @bbo_lerp_x = nil
    @bbo_lerp_y = nil
    bbo_mlite_init(viewport, battler)
  end

  def update
    bbo_mlite_update
    return unless @battler && @battler.actor? && BBO.motion_enabled?
    bbo_lerp_position
  end

  def bbo_lerp_position
    target_x = @battler.screen_x.to_f
    target_y = @battler.screen_y.to_f
    @bbo_lerp_x ||= target_x
    @bbo_lerp_y ||= target_y
    speed = BBO::MotionLite::LERP_SPEED
    snap  = BBO::MotionLite::SNAP_THRESHOLD
    @bbo_lerp_x = BBO.lerp(@bbo_lerp_x, target_x, speed)
    @bbo_lerp_y = BBO.lerp(@bbo_lerp_y, target_y, speed)
    if (target_x - @bbo_lerp_x).abs < snap
      @bbo_lerp_x = target_x
    end
    if (target_y - @bbo_lerp_y).abs < snap
      @bbo_lerp_y = target_y
    end
    self.x = @bbo_lerp_x.round
    self.y = @bbo_lerp_y.round
  end
end

BBO.register_module(:motion_lite)


#==============================================================================
# ■ BBO Motion — Advanced
#------------------------------------------------------------------------------
#  Provides step-forward attack animation, smooth return, and minor scale
#  changes on impact for actor battler sprites.
#  Install below BBO Core (and optionally below BBO Motion Lite).
#
#  Requires: BBO Core
#==============================================================================

module BBO
  module MotionAdvanced

    #==========================================================================
    # * ===== STEP FORWARD SETTINGS ===========================================
    #--------------------------------------------------------------------------
    #    STEP_DISTANCE    # How far the actor steps forward (pixels)
    #    STEP_SPEED       # Easing speed for the step (0.01–1.0)
    #    RETURN_SPEED     # Easing speed for returning to home position
    #    STEP_FRAMES      # Number of frames to hold the forward position
    #==========================================================================
    STEP_DISTANCE = 48
    STEP_SPEED    = 0.15
    RETURN_SPEED  = 0.10
    STEP_FRAMES   = 12

    #==========================================================================
    # * ===== IMPACT SCALE SETTINGS ===========================================
    #--------------------------------------------------------------------------
    #    SCALE_ENABLED     # Enable or disable the scale pulse
    #    SCALE_AMOUNT      # How much to scale up on impact (1.0 = normal)
    #    SCALE_RETURN_SPEED # Speed to return to normal scale
    #==========================================================================
    SCALE_ENABLED      = true
    SCALE_AMOUNT       = 1.12
    SCALE_RETURN_SPEED = 0.08

  end
end

class Game_Battler < Game_BattlerBase
  attr_accessor :bbo_stepping_forward
  attr_accessor :bbo_step_phase

  BBO.safe_alias(self, :bbo_madv_init_members, :init_members)

  def init_members
    bbo_madv_init_members
    @bbo_stepping_forward = false
    @bbo_step_phase = :idle
  end
end

class Scene_Battle < Scene_Base
  BBO.safe_alias(self, :bbo_madv_use_item, :use_item)

  def use_item
    if BBO.motion_enabled? && @subject.actor?
      @subject.bbo_stepping_forward = true
      @subject.bbo_step_phase = :forward
    end
    bbo_madv_use_item
  end
end

class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_madv_init,   :initialize)
  BBO.safe_alias(self, :bbo_madv_update, :update)

  def initialize(viewport, battler = nil)
    @bbo_step_offset_x = 0.0
    @bbo_step_target_x = 0.0
    @bbo_hold_counter  = 0
    @bbo_impact_scale  = 1.0
    bbo_madv_init(viewport, battler)
  end

  def update
    bbo_madv_update
    return unless @battler && @battler.actor? && BBO.motion_enabled?
    bbo_update_step_motion
    bbo_update_impact_scale if BBO::MotionAdvanced::SCALE_ENABLED
  end

  def bbo_update_step_motion
    case @battler.bbo_step_phase
    when :forward
      @bbo_step_target_x = BBO::MotionAdvanced::STEP_DISTANCE.to_f
      @bbo_step_offset_x = BBO.lerp(@bbo_step_offset_x, @bbo_step_target_x,
                                     BBO::MotionAdvanced::STEP_SPEED)
      if (@bbo_step_target_x - @bbo_step_offset_x).abs < 1.0
        @bbo_step_offset_x = @bbo_step_target_x
        @battler.bbo_step_phase = :hold
        @bbo_hold_counter = BBO::MotionAdvanced::STEP_FRAMES
        @bbo_impact_scale = BBO::MotionAdvanced::SCALE_AMOUNT
      end
    when :hold
      @bbo_hold_counter -= 1
      if @bbo_hold_counter <= 0
        @battler.bbo_step_phase = :return
      end
    when :return
      @bbo_step_offset_x = BBO.lerp(@bbo_step_offset_x, 0.0,
                                     BBO::MotionAdvanced::RETURN_SPEED)
      if @bbo_step_offset_x.abs < 0.5
        @bbo_step_offset_x = 0.0
        @battler.bbo_step_phase = :idle
        @battler.bbo_stepping_forward = false
      end
    end
    self.x += @bbo_step_offset_x.round if @battler.bbo_step_phase != :idle
  end

  def bbo_update_impact_scale
    return if @bbo_impact_scale == 1.0
    @bbo_impact_scale = BBO.lerp(@bbo_impact_scale, 1.0,
                                  BBO::MotionAdvanced::SCALE_RETURN_SPEED)
    if (@bbo_impact_scale - 1.0).abs < 0.005
      @bbo_impact_scale = 1.0
    end
    self.zoom_x = @bbo_impact_scale
    self.zoom_y = @bbo_impact_scale
  end
end

BBO.register_module(:motion_advanced)


#==============================================================================
# ■ BBO Effects — Basic
#------------------------------------------------------------------------------
#  Highlights the currently selected actor and dims non-active battler
#  sprites during command selection.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================

module BBO
  module EffectsBasic

    #==========================================================================
    # * ===== HIGHLIGHT SETTINGS ==============================================
    #--------------------------------------------------------------------------
    #    ACTIVE_OPACITY      # Opacity of the active (selected) actor (0–255)
    #    INACTIVE_OPACITY    # Opacity of non-active actors (0–255)
    #    FADE_SPEED          # Speed of the opacity transition (1–255)
    #    HIGHLIGHT_ENABLED   # Enable or disable the highlight effect
    #==========================================================================
    ACTIVE_OPACITY   = 255
    INACTIVE_OPACITY = 120
    FADE_SPEED       = 12
    HIGHLIGHT_ENABLED = true

  end
end

class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_efxb_init,   :initialize)
  BBO.safe_alias(self, :bbo_efxb_update, :update)

  def initialize(viewport, battler = nil)
    @bbo_target_opacity = 255
    bbo_efxb_init(viewport, battler)
  end

  def update
    bbo_efxb_update
    return unless @battler && @battler.actor? && BBO.effects_enabled?
    return unless BBO::EffectsBasic::HIGHLIGHT_ENABLED
    bbo_update_highlight
  end

  def bbo_update_highlight
    active_battler = bbo_get_active_battler
    if active_battler
      if @battler == active_battler
        @bbo_target_opacity = BBO::EffectsBasic::ACTIVE_OPACITY
      else
        @bbo_target_opacity = BBO::EffectsBasic::INACTIVE_OPACITY
      end
    else
      @bbo_target_opacity = BBO::EffectsBasic::ACTIVE_OPACITY
    end
    bbo_apply_opacity_fade
  end

  def bbo_get_active_battler
    scene = SceneManager.scene
    return nil unless scene.is_a?(Scene_Battle)
    return nil unless scene.respond_to?(:bbo_current_actor)
    scene.bbo_current_actor
  end

  def bbo_apply_opacity_fade
    speed = BBO::EffectsBasic::FADE_SPEED
    if self.opacity < @bbo_target_opacity
      self.opacity = [self.opacity + speed, @bbo_target_opacity].min
    elsif self.opacity > @bbo_target_opacity
      self.opacity = [self.opacity - speed, @bbo_target_opacity].max
    end
  end
end

class Scene_Battle < Scene_Base
  def bbo_current_actor
    return nil unless BattleManager.actor
    BattleManager.actor
  end
end

BBO.register_module(:effects_basic)


#==============================================================================
# ■ BBO Effects — Premium
#------------------------------------------------------------------------------
#  Adds a selection glow effect, minor zoom on target, and a damage
#  emphasis animation to battler sprites.
#  Install below BBO Core and (optionally) BBO Effects Basic.
#
#  Requires: BBO Core
#==============================================================================

module BBO
  module EffectsPremium

    #==========================================================================
    # * ===== SELECTION GLOW ==================================================
    #--------------------------------------------------------------------------
    #    GLOW_ENABLED      # Enable or disable the glow effect
    #    GLOW_COLOR_R      # Red component of the glow (0–255)
    #    GLOW_COLOR_G      # Green component of the glow (0–255)
    #    GLOW_COLOR_B      # Blue component of the glow (0–255)
    #    GLOW_ALPHA_MIN    # Minimum alpha of the glow pulse (0–255)
    #    GLOW_ALPHA_MAX    # Maximum alpha of the glow pulse (0–255)
    #    GLOW_PULSE_SPEED  # Speed of the glow pulse cycle
    #==========================================================================
    GLOW_ENABLED     = true
    GLOW_COLOR_R     = 200
    GLOW_COLOR_G     = 200
    GLOW_COLOR_B     = 255
    GLOW_ALPHA_MIN   = 0
    GLOW_ALPHA_MAX   = 60
    GLOW_PULSE_SPEED = 0.06

    #==========================================================================
    # * ===== TARGET ZOOM =====================================================
    #--------------------------------------------------------------------------
    #    ZOOM_ENABLED       # Enable or disable the target zoom
    #    ZOOM_SCALE         # Zoom scale when targeted (1.0 = normal)
    #    ZOOM_SPEED         # Speed of zoom in/out transition
    #==========================================================================
    ZOOM_ENABLED = true
    ZOOM_SCALE   = 1.08
    ZOOM_SPEED   = 0.10

    #==========================================================================
    # * ===== DAMAGE EMPHASIS =================================================
    #--------------------------------------------------------------------------
    #    DAMAGE_ENABLED       # Enable or disable the damage emphasis
    #    DAMAGE_FLASH_COLOR_R # Red component of the flash (0–255)
    #    DAMAGE_FLASH_COLOR_G # Green component of the flash (0–255)
    #    DAMAGE_FLASH_COLOR_B # Blue component of the flash (0–255)
    #    DAMAGE_FLASH_ALPHA   # Alpha of the flash (0–255)
    #    DAMAGE_FLASH_FRAMES  # Duration of the flash in frames
    #    DAMAGE_SHAKE_POWER   # Pixel offset of the shake
    #    DAMAGE_SHAKE_FRAMES  # Duration of the shake in frames
    #==========================================================================
    DAMAGE_ENABLED       = true
    DAMAGE_FLASH_COLOR_R = 255
    DAMAGE_FLASH_COLOR_G = 80
    DAMAGE_FLASH_COLOR_B = 80
    DAMAGE_FLASH_ALPHA   = 180
    DAMAGE_FLASH_FRAMES  = 8
    DAMAGE_SHAKE_POWER   = 4
    DAMAGE_SHAKE_FRAMES  = 8

  end
end

class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_efxp_init,   :initialize)
  BBO.safe_alias(self, :bbo_efxp_update, :update)

  def initialize(viewport, battler = nil)
    @bbo_glow_phase   = 0.0
    @bbo_zoom_current = 1.0
    @bbo_shake_offset = 0
    @bbo_shake_timer  = 0
    @bbo_flash_timer  = 0
    @bbo_was_damaged  = false
    bbo_efxp_init(viewport, battler)
  end

  def update
    bbo_efxp_update
    return unless @battler && BBO.effects_enabled?
    bbo_update_glow          if BBO::EffectsPremium::GLOW_ENABLED && @battler.actor?
    bbo_update_target_zoom   if BBO::EffectsPremium::ZOOM_ENABLED
    bbo_update_damage_effect if BBO::EffectsPremium::DAMAGE_ENABLED
  end

  def bbo_update_glow
    active = bbo_get_active_battler_premium
    if active && @battler == active
      @bbo_glow_phase += BBO::EffectsPremium::GLOW_PULSE_SPEED
      @bbo_glow_phase -= Math::PI * 2 if @bbo_glow_phase > Math::PI * 2
      alpha_range = BBO::EffectsPremium::GLOW_ALPHA_MAX - BBO::EffectsPremium::GLOW_ALPHA_MIN
      alpha = BBO::EffectsPremium::GLOW_ALPHA_MIN + ((Math.sin(@bbo_glow_phase) + 1.0) / 2.0 * alpha_range).round
      self.color.set(
        BBO::EffectsPremium::GLOW_COLOR_R,
        BBO::EffectsPremium::GLOW_COLOR_G,
        BBO::EffectsPremium::GLOW_COLOR_B,
        alpha
      )
    else
      @bbo_glow_phase = 0.0
      self.color.set(0, 0, 0, 0)
    end
  end

  def bbo_update_target_zoom
    return unless @battler.enemy? rescue return
    target_zoom = bbo_is_targeted? ? BBO::EffectsPremium::ZOOM_SCALE : 1.0
    @bbo_zoom_current = BBO.lerp(@bbo_zoom_current, target_zoom,
                                  BBO::EffectsPremium::ZOOM_SPEED)
    if (@bbo_zoom_current - target_zoom).abs < 0.003
      @bbo_zoom_current = target_zoom
    end
    self.zoom_x = @bbo_zoom_current
    self.zoom_y = @bbo_zoom_current
  end

  def bbo_is_targeted?
    scene = SceneManager.scene
    return false unless scene.is_a?(Scene_Battle)
    return false unless scene.respond_to?(:bbo_target_battler)
    scene.bbo_target_battler == @battler
  end

  def bbo_update_damage_effect
    if @battler.result && @battler.result.hp_damage != 0 && !@bbo_was_damaged
      @bbo_was_damaged = true
      @bbo_flash_timer = BBO::EffectsPremium::DAMAGE_FLASH_FRAMES
      @bbo_shake_timer = BBO::EffectsPremium::DAMAGE_SHAKE_FRAMES
    end
    if @bbo_flash_timer > 0
      alpha = BBO::EffectsPremium::DAMAGE_FLASH_ALPHA * @bbo_flash_timer / BBO::EffectsPremium::DAMAGE_FLASH_FRAMES
      self.color.set(
        BBO::EffectsPremium::DAMAGE_FLASH_COLOR_R,
        BBO::EffectsPremium::DAMAGE_FLASH_COLOR_G,
        BBO::EffectsPremium::DAMAGE_FLASH_COLOR_B,
        alpha.round
      )
      @bbo_flash_timer -= 1
    end
    if @bbo_shake_timer > 0
      power = BBO::EffectsPremium::DAMAGE_SHAKE_POWER
      @bbo_shake_offset = (rand(power * 2 + 1) - power)
      self.x += @bbo_shake_offset
      @bbo_shake_timer -= 1
    else
      @bbo_shake_offset = 0
    end
    if @battler.result && @battler.result.hp_damage == 0
      @bbo_was_damaged = false
    end
  end

  def bbo_get_active_battler_premium
    scene = SceneManager.scene
    return nil unless scene.is_a?(Scene_Battle)
    return nil unless scene.respond_to?(:bbo_current_actor)
    scene.bbo_current_actor
  end
end

class Scene_Battle < Scene_Base
  def bbo_target_battler
    return nil unless @enemy_window && @enemy_window.visible
    return nil unless @enemy_window.respond_to?(:enemy)
    @enemy_window.enemy
  end
end

BBO.register_module(:effects_premium)


#==============================================================================
# ■ BetterBattleOrientation — Full Build Complete
#------------------------------------------------------------------------------
#  All modules loaded. Version: 1.0.0
#  Product by Devil Doll Entertainment
#==============================================================================
