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
