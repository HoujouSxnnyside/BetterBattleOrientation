#==============================================================================
# ■ BBO Layout — Cinematic
#------------------------------------------------------------------------------
#  Extends lateral layout with idle breathing bob, subtle depth offsets,
#  and optional camera offsets.
#  Install below BBO Core and BBO Layout Sides.
#
#  Requires: BBO Core, BBO Layout Sides
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO Layout Cinematic requires BBO Core. Install BBO Core above.')
  exit
end

module BBO
  module Cinematic
    #==========================================================================
    # * ===== BREATHING ANIMATION =============================================
    #==========================================================================
    BREATHING_ENABLED   = true
    BREATHING_AMPLITUDE = 2.5
    BREATHING_SPEED     = 0.04

    #==========================================================================
    # * ===== DEPTH OFFSET ====================================================
    #==========================================================================
    DEPTH_OFFSET_ENABLED   = true
    DEPTH_OFFSET_PER_ACTOR = 4

    #==========================================================================
    # * ===== CAMERA OFFSET ===================================================
    #==========================================================================
    CAMERA_OFFSET_ENABLED = false
    CAMERA_OFFSET_X       = 16
    CAMERA_OFFSET_Y       = 0
  end # module Cinematic
end # module BBO

#==============================================================================
# ■ Sprite_Battler — Cinematic Breathing & Depth Offsets
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_cine_init,   :initialize)
  BBO.safe_alias(self, :bbo_cine_update, :update)

  #--------------------------------------------------------------------------
  # * Initialize
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_breath_phase   = rand(100) * 0.01 * Math::PI * 2
    @bbo_breath_offset  = 0.0
    @bbo_depth_offset   = 0.0
    bbo_cine_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update
  #--------------------------------------------------------------------------
  def update
    bbo_cine_update
    return unless @battler && @battler.actor? && BBO.layout_enabled?

    bbo_update_breathing if BBO::Cinematic::BREATHING_ENABLED
    bbo_update_depth     if BBO::Cinematic::DEPTH_OFFSET_ENABLED
  end

  #--------------------------------------------------------------------------
  # * Update Breathing (Alters bbo_offset_y without mutating self.oy anchor)
  #--------------------------------------------------------------------------
  def bbo_update_breathing
    @bbo_breath_phase += BBO::Cinematic::BREATHING_SPEED
    @bbo_breath_phase -= Math::PI * 2 if @bbo_breath_phase > Math::PI * 2
    @bbo_breath_offset = Math.sin(@bbo_breath_phase) * BBO::Cinematic::BREATHING_AMPLITUDE
    self.bbo_offset_y = @bbo_breath_offset.round
  end

  #--------------------------------------------------------------------------
  # * Update Depth
  #--------------------------------------------------------------------------
  def bbo_update_depth
    index = $game_party.battle_members.index(@battler) || 0
    @bbo_depth_offset = -(index * BBO::Cinematic::DEPTH_OFFSET_PER_ACTOR)
    # Combine with existing offset_x
    self.bbo_offset_x = @bbo_depth_offset
  end
end

#==============================================================================
# ■ Spriteset_Battle — Camera Offset
#==============================================================================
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

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:layout_cinematic)
