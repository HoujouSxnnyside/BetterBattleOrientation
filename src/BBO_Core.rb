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
