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
