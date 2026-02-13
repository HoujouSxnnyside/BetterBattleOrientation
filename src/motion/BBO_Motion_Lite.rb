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
#  When an actor's target position changes (for example, when repositioned
#  by a layout module), the sprite smoothly transitions to the new location
#  over several frames using linear interpolation.
#
#  The movement speed is configurable. Remove this script to revert to
#  instant positioning.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox("BBO Motion Lite requires BBO Core. Install BBO Core above.")
  exit
end

module BBO
  module MotionLite

    #==========================================================================
    # * ===== MOVEMENT SETTINGS ===============================================
    #--------------------------------------------------------------------------
    #  Controls the speed of smooth movement for actor battler sprites.
    #--------------------------------------------------------------------------
    #    LERP_SPEED      # Interpolation speed (0.01 = very slow, 1.0 = instant)
    #                    # Recommended range: 0.05 to 0.20
    #    SNAP_THRESHOLD  # Distance in pixels below which the sprite snaps
    #                    # to its target to prevent endless micro-movement
    #==========================================================================
    LERP_SPEED     = 0.12
    SNAP_THRESHOLD = 0.5

  end # module MotionLite
end # module BBO

#==============================================================================
# ■ Sprite_Battler — BBO Motion Lite Patch
#------------------------------------------------------------------------------
#  Adds smooth lerp movement to actor battler sprites.
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_mlite_init,   :initialize)
  BBO.safe_alias(self, :bbo_mlite_update, :update)

  #--------------------------------------------------------------------------
  # * Object Initialization (BBO Motion Lite)
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_lerp_x = nil
    @bbo_lerp_y = nil
    bbo_mlite_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update (BBO Motion Lite)
  #--------------------------------------------------------------------------
  def update
    bbo_mlite_update
    return unless @battler && @battler.actor? && BBO.motion_enabled?
    bbo_lerp_position
  end

  #--------------------------------------------------------------------------
  # * Lerp Position Toward Target
  #--------------------------------------------------------------------------
  #  Smoothly moves the sprite toward the battler's screen position.
  #--------------------------------------------------------------------------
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

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:motion_lite)
