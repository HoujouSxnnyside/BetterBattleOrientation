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
