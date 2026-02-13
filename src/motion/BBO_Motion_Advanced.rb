#==============================================================================
# ■ BBO Motion — Advanced
#------------------------------------------------------------------------------
#  Provides step-forward attack animation, smooth return, and minor scale
#  changes on impact for actor battler sprites.
#  Install below BBO Core (and optionally below BBO Motion Lite).
#
#  Requires: BBO Core
#==============================================================================
#  When an actor performs an attack, the sprite steps forward toward the
#  enemy side, pauses briefly for the hit, applies a minor scale pulse,
#  and then smoothly returns to the home position.
#
#  All timing, distances, and easing values are configurable.
#  Remove this script to disable step-forward animations entirely.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox("BBO Motion Advanced requires BBO Core. Install BBO Core above.")
  exit
end

module BBO
  module MotionAdvanced

    #==========================================================================
    # * ===== STEP FORWARD SETTINGS ===========================================
    #--------------------------------------------------------------------------
    #  Controls the step-forward animation when an actor attacks.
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
    #  Controls the minor scale change applied on impact.
    #--------------------------------------------------------------------------
    #    SCALE_ENABLED     # Enable or disable the scale pulse
    #    SCALE_AMOUNT      # How much to scale up on impact (1.0 = normal)
    #    SCALE_RETURN_SPEED # Speed to return to normal scale
    #==========================================================================
    SCALE_ENABLED      = true
    SCALE_AMOUNT       = 1.12
    SCALE_RETURN_SPEED = 0.08

  end # module MotionAdvanced
end # module BBO

#==============================================================================
# ■ Game_Battler — BBO Motion Advanced Patch
#------------------------------------------------------------------------------
#  Adds a flag to track when an actor should step forward.
#==============================================================================
class Game_Battler < Game_BattlerBase
  attr_accessor :bbo_stepping_forward
  attr_accessor :bbo_step_phase  # :idle, :forward, :hold, :return

  BBO.safe_alias(self, :bbo_madv_init_members, :init_members)

  #--------------------------------------------------------------------------
  # * Initialize Members (BBO Motion Advanced)
  #--------------------------------------------------------------------------
  def init_members
    bbo_madv_init_members
    @bbo_stepping_forward = false
    @bbo_step_phase = :idle
  end
end

#==============================================================================
# ■ Scene_Battle — BBO Motion Advanced Patch
#------------------------------------------------------------------------------
#  Triggers the step-forward animation when an actor uses a skill.
#==============================================================================
class Scene_Battle < Scene_Base
  BBO.safe_alias(self, :bbo_madv_use_item, :use_item)

  #--------------------------------------------------------------------------
  # * Use Skill/Item (BBO Motion Advanced)
  #--------------------------------------------------------------------------
  def use_item
    if BBO.motion_enabled? && @subject.actor?
      @subject.bbo_stepping_forward = true
      @subject.bbo_step_phase = :forward
    end
    bbo_madv_use_item
  end
end

#==============================================================================
# ■ Sprite_Battler — BBO Motion Advanced Patch
#------------------------------------------------------------------------------
#  Handles the step-forward, hold, impact scale, and return animations.
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_madv_init,   :initialize)
  BBO.safe_alias(self, :bbo_madv_update, :update)

  #--------------------------------------------------------------------------
  # * Object Initialization (BBO Motion Advanced)
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_step_offset_x = 0.0
    @bbo_step_target_x = 0.0
    @bbo_hold_counter  = 0
    @bbo_impact_scale  = 1.0
    bbo_madv_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update (BBO Motion Advanced)
  #--------------------------------------------------------------------------
  def update
    bbo_madv_update
    return unless @battler && @battler.actor? && BBO.motion_enabled?
    bbo_update_step_motion
    bbo_update_impact_scale if BBO::MotionAdvanced::SCALE_ENABLED
  end

  #--------------------------------------------------------------------------
  # * Update Step Motion
  #--------------------------------------------------------------------------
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

  #--------------------------------------------------------------------------
  # * Update Impact Scale
  #--------------------------------------------------------------------------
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

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:motion_advanced)
