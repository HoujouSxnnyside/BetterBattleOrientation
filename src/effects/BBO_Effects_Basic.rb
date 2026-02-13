#==============================================================================
# ■ BBO Effects — Basic
#------------------------------------------------------------------------------
#  Highlights the currently selected actor and dims non-active battler
#  sprites during command selection.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================
#  When the player is choosing a command for an actor, that actor's sprite
#  is drawn at full opacity while all other party members are dimmed.
#  This provides a clear visual cue for which character is active.
#
#  All values are configurable. Remove this script to disable the effect.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox("BBO Effects Basic requires BBO Core. Install BBO Core above.")
  exit
end

module BBO
  module EffectsBasic

    #==========================================================================
    # * ===== HIGHLIGHT SETTINGS ==============================================
    #--------------------------------------------------------------------------
    #  Controls the visual highlight applied to the active battler and the
    #  dimming applied to non-active battlers.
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

  end # module EffectsBasic
end # module BBO

#==============================================================================
# ■ Sprite_Battler — BBO Effects Basic Patch
#------------------------------------------------------------------------------
#  Manages opacity transitions for the active/inactive highlight effect.
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_efxb_init,   :initialize)
  BBO.safe_alias(self, :bbo_efxb_update, :update)

  #--------------------------------------------------------------------------
  # * Object Initialization (BBO Effects Basic)
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_target_opacity = 255
    bbo_efxb_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update (BBO Effects Basic)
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

  #--------------------------------------------------------------------------
  # * Get Active Battler
  #--------------------------------------------------------------------------
  #  Returns the battler currently being commanded, or nil.
  #--------------------------------------------------------------------------
  def bbo_get_active_battler
    scene = SceneManager.scene
    return nil unless scene.is_a?(Scene_Battle)
    return nil unless scene.respond_to?(:bbo_current_actor)
    scene.bbo_current_actor
  end

  #--------------------------------------------------------------------------
  # * Apply Opacity Fade
  #--------------------------------------------------------------------------
  def bbo_apply_opacity_fade
    speed = BBO::EffectsBasic::FADE_SPEED
    if self.opacity < @bbo_target_opacity
      self.opacity = [self.opacity + speed, @bbo_target_opacity].min
    elsif self.opacity > @bbo_target_opacity
      self.opacity = [self.opacity - speed, @bbo_target_opacity].max
    end
  end
end

#==============================================================================
# ■ Scene_Battle — BBO Effects Basic Patch
#------------------------------------------------------------------------------
#  Exposes the currently active actor for effects modules.
#==============================================================================
class Scene_Battle < Scene_Base
  #--------------------------------------------------------------------------
  # * Get Current Actor (BBO)
  #--------------------------------------------------------------------------
  #  Returns the actor currently inputting commands, or nil.
  #--------------------------------------------------------------------------
  def bbo_current_actor
    return nil unless BattleManager.actor
    BattleManager.actor
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:effects_basic)
