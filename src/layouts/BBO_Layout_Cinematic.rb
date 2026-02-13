#==============================================================================
# ■ BBO Layout — Cinematic
#------------------------------------------------------------------------------
#  Extends the Sides layout with idle breathing animation, subtle offset
#  movement, and an optional camera offset for dramatic framing.
#  Install below BBO Core and BBO Layout Sides.
#
#  Requires: BBO Core, BBO Layout Sides
#==============================================================================
#  This module adds life to the lateral formation by making actor sprites
#  gently bob up and down in an idle breathing cycle. A slight horizontal
#  offset is applied per actor to create depth. An optional camera pan
#  shifts the viewport for a more cinematic composition.
#
#  All values are fully configurable. Remove this script to revert to the
#  static Sides layout.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox("BBO Layout Cinematic requires BBO Core. Install BBO Core above.")
  exit
end

module BBO
  module Cinematic

    #==========================================================================
    # * ===== BREATHING ANIMATION =============================================
    #--------------------------------------------------------------------------
    #  Controls the idle breathing bob effect on actor battler sprites.
    #--------------------------------------------------------------------------
    #    BREATHING_ENABLED   # Enable or disable the breathing animation
    #    BREATHING_AMPLITUDE # Maximum pixel offset for the bob (up/down)
    #    BREATHING_SPEED     # Speed of the breathing cycle (lower = slower)
    #==========================================================================
    BREATHING_ENABLED   = true
    BREATHING_AMPLITUDE = 3.0
    BREATHING_SPEED     = 0.03

    #==========================================================================
    # * ===== DEPTH OFFSET ====================================================
    #--------------------------------------------------------------------------
    #  Applies a slight horizontal offset per actor index for depth feeling.
    #--------------------------------------------------------------------------
    #    DEPTH_OFFSET_ENABLED  # Enable or disable the depth offset
    #    DEPTH_OFFSET_PER_ACTOR # Pixels to shift each successive actor
    #==========================================================================
    DEPTH_OFFSET_ENABLED    = true
    DEPTH_OFFSET_PER_ACTOR  = 8

    #==========================================================================
    # * ===== CAMERA OFFSET ===================================================
    #--------------------------------------------------------------------------
    #  Shifts the battle viewport slightly for cinematic framing.
    #  This offsets the entire battleback and enemy troop display.
    #--------------------------------------------------------------------------
    #    CAMERA_OFFSET_ENABLED # Enable or disable the camera offset
    #    CAMERA_OFFSET_X       # Horizontal camera shift in pixels
    #    CAMERA_OFFSET_Y       # Vertical camera shift in pixels
    #==========================================================================
    CAMERA_OFFSET_ENABLED = false
    CAMERA_OFFSET_X       = 20
    CAMERA_OFFSET_Y       = 0

  end # module Cinematic
end # module BBO

#==============================================================================
# ■ Sprite_Battler — BBO Cinematic Patch
#------------------------------------------------------------------------------
#  Adds breathing animation and depth offset to actor battler sprites.
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_cine_init,   :initialize)
  BBO.safe_alias(self, :bbo_cine_update, :update)

  #--------------------------------------------------------------------------
  # * Object Initialization (BBO Cinematic)
  #--------------------------------------------------------------------------
  def initialize(viewport, battler = nil)
    @bbo_breath_phase = rand(100) * 0.01 * Math::PI * 2
    @bbo_breath_oy    = 0.0
    bbo_cine_init(viewport, battler)
  end

  #--------------------------------------------------------------------------
  # * Frame Update (BBO Cinematic)
  #--------------------------------------------------------------------------
  def update
    bbo_cine_update
    return unless @battler && @battler.actor? && BBO.layout_enabled?
    bbo_update_breathing if BBO::Cinematic::BREATHING_ENABLED
    bbo_update_depth     if BBO::Cinematic::DEPTH_OFFSET_ENABLED
  end

  #--------------------------------------------------------------------------
  # * Update Breathing Animation
  #--------------------------------------------------------------------------
  def bbo_update_breathing
    @bbo_breath_phase += BBO::Cinematic::BREATHING_SPEED
    @bbo_breath_phase -= Math::PI * 2 if @bbo_breath_phase > Math::PI * 2
    @bbo_breath_oy = Math.sin(@bbo_breath_phase) * BBO::Cinematic::BREATHING_AMPLITUDE
    self.oy = @bbo_breath_oy.round
  end

  #--------------------------------------------------------------------------
  # * Update Depth Offset
  #--------------------------------------------------------------------------
  def bbo_update_depth
    index = $game_party.battle_members.index(@battler) || 0
    self.ox = -(index * BBO::Cinematic::DEPTH_OFFSET_PER_ACTOR)
  end
end

#==============================================================================
# ■ Spriteset_Battle — BBO Cinematic Camera Patch
#------------------------------------------------------------------------------
#  Applies a camera offset to the battle viewport if enabled.
#==============================================================================
class Spriteset_Battle
  BBO.safe_alias(self, :bbo_cine_create_viewports, :create_viewports)

  #--------------------------------------------------------------------------
  # * Create Viewports (BBO Cinematic)
  #--------------------------------------------------------------------------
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
