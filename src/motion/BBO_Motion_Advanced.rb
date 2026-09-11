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
