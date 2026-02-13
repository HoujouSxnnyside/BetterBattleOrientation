#==============================================================================
# ■ BBO Effects — Premium
#------------------------------------------------------------------------------
#  Adds a selection glow effect, minor zoom on target, and a damage
#  emphasis animation to battler sprites.
#  Install below BBO Core and (optionally) BBO Effects Basic.
#
#  Requires: BBO Core
#==============================================================================
#  This module enhances visual feedback during battle:
#    - A pulsing glow tint is applied to the selected actor.
#    - A minor zoom-in is applied to the targeted enemy.
#    - A brief flash and shake emphasise damage when a battler is hit.
#
#  All effects are independently toggleable and configurable.
#  Remove this script to disable these premium visual effects.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox("BBO Effects Premium requires BBO Core. Install BBO Core above.")
  exit
end

module BBO
  module EffectsPremium

    #==========================================================================
    # * ===== SELECTION GLOW ==================================================
    #--------------------------------------------------------------------------
    #  A pulsing color tint applied to the currently selected actor sprite.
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
    #  A minor zoom applied to the targeted enemy when selected.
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
    #  A brief flash and offset shake when a battler takes damage.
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

  end # module EffectsPremium
end # module BBO

#==============================================================================
# ■ Sprite_Battler — BBO Effects Premium Patch
#------------------------------------------------------------------------------
#  Handles glow, target zoom, and damage emphasis animations.
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_efxp_init,   :initialize)
  BBO.safe_alias(self, :bbo_efxp_update, :update)

  #--------------------------------------------------------------------------
  # * Object Initialization (BBO Effects Premium)
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_glow_phase   = 0.0
    @bbo_zoom_current = 1.0
    @bbo_shake_offset = 0
    @bbo_shake_timer  = 0
    @bbo_flash_timer  = 0
    @bbo_was_damaged  = false
    bbo_efxp_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update (BBO Effects Premium)
  #--------------------------------------------------------------------------
  def update
    bbo_efxp_update
    return unless @battler && BBO.effects_enabled?
    bbo_update_glow          if BBO::EffectsPremium::GLOW_ENABLED && @battler.actor?
    bbo_update_target_zoom   if BBO::EffectsPremium::ZOOM_ENABLED
    bbo_update_damage_effect if BBO::EffectsPremium::DAMAGE_ENABLED
  end

  #--------------------------------------------------------------------------
  # * Update Glow Effect
  #--------------------------------------------------------------------------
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

  #--------------------------------------------------------------------------
  # * Update Target Zoom
  #--------------------------------------------------------------------------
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

  #--------------------------------------------------------------------------
  # * Check If This Battler Is Currently Targeted
  #--------------------------------------------------------------------------
  def bbo_is_targeted?
    scene = SceneManager.scene
    return false unless scene.is_a?(Scene_Battle)
    return false unless scene.respond_to?(:bbo_target_battler)
    scene.bbo_target_battler == @battler
  end

  #--------------------------------------------------------------------------
  # * Update Damage Emphasis Effect
  #--------------------------------------------------------------------------
  def bbo_update_damage_effect
    # Detect new damage
    if @battler.result && @battler.result.hp_damage != 0 && !@bbo_was_damaged
      @bbo_was_damaged = true
      @bbo_flash_timer = BBO::EffectsPremium::DAMAGE_FLASH_FRAMES
      @bbo_shake_timer = BBO::EffectsPremium::DAMAGE_SHAKE_FRAMES
    end
    # Flash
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
    # Shake
    if @bbo_shake_timer > 0
      power = BBO::EffectsPremium::DAMAGE_SHAKE_POWER
      @bbo_shake_offset = (rand(power * 2 + 1) - power)
      self.x += @bbo_shake_offset
      @bbo_shake_timer -= 1
    else
      @bbo_shake_offset = 0
    end
    # Reset damage flag once result is cleared
    if @battler.result && @battler.result.hp_damage == 0
      @bbo_was_damaged = false
    end
  end

  #--------------------------------------------------------------------------
  # * Get Active Battler (Premium helper)
  #--------------------------------------------------------------------------
  def bbo_get_active_battler_premium
    scene = SceneManager.scene
    return nil unless scene.is_a?(Scene_Battle)
    return nil unless scene.respond_to?(:bbo_current_actor)
    scene.bbo_current_actor
  end
end

#==============================================================================
# ■ Scene_Battle — BBO Effects Premium Patch
#------------------------------------------------------------------------------
#  Exposes the current target battler for the zoom effect.
#==============================================================================
class Scene_Battle < Scene_Base
  #--------------------------------------------------------------------------
  # * Get Current Target Battler (BBO)
  #--------------------------------------------------------------------------
  #  Returns the enemy currently targeted by the player, or nil.
  #--------------------------------------------------------------------------
  def bbo_target_battler
    return nil unless @enemy_window && @enemy_window.visible
    return nil unless @enemy_window.respond_to?(:enemy)
    @enemy_window.enemy
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:effects_premium)
