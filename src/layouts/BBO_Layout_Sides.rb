#==============================================================================
# ■ BBO Layout — Sides
#------------------------------------------------------------------------------
#  Places actor battler sprites on the left side of the battle screen
#  in a vertical formation, creating a lateral battle presentation.
#  Install below BBO Core and BBO UI Base.
#
#  Requires: BBO Core
#==============================================================================
#  Actors are arranged vertically starting from a configurable base position.
#  Spacing between actors is also configurable. If this module is removed,
#  the system falls back to the default VX Ace front-view positions.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox("BBO Layout Sides requires BBO Core. Install BBO Core above.")
  exit
end

module BBO
  module Layout

    #==========================================================================
    # * ===== ACTOR FORMATION SETTINGS ========================================
    #--------------------------------------------------------------------------
    #  Controls the positioning of actor battler sprites on the left side.
    #--------------------------------------------------------------------------
    #    ACTOR_BASE_X      # Base horizontal position (pixels from left)
    #    ACTOR_BASE_Y      # Base vertical position of the first actor
    #    ACTOR_SPACING      # Vertical spacing between each actor
    #    MIRROR_ACTORS      # Flip actor sprites horizontally (face right)
    #==========================================================================
    ACTOR_BASE_X  = 100
    ACTOR_BASE_Y  = 160
    ACTOR_SPACING = 56
    MIRROR_ACTORS = true

  end # module Layout
end # module BBO

#==============================================================================
# ■ Game_Actor — BBO Layout Sides Patch
#------------------------------------------------------------------------------
#  Provides screen position overrides for actor battler sprites.
#==============================================================================
class Game_Actor < Game_Battler
  BBO.safe_alias(self, :bbo_sides_screen_x, :screen_x)
  BBO.safe_alias(self, :bbo_sides_screen_y, :screen_y)

  #--------------------------------------------------------------------------
  # * Get Screen X-Coordinate (BBO Sides)
  #--------------------------------------------------------------------------
  def screen_x
    return bbo_sides_screen_x unless BBO.layout_enabled?
    BBO::Layout::ACTOR_BASE_X
  end

  #--------------------------------------------------------------------------
  # * Get Screen Y-Coordinate (BBO Sides)
  #--------------------------------------------------------------------------
  def screen_y
    return bbo_sides_screen_y unless BBO.layout_enabled?
    index = $game_party.battle_members.index(self) || 0
    BBO::Layout::ACTOR_BASE_Y + index * BBO::Layout::ACTOR_SPACING
  end
end

#==============================================================================
# ■ Sprite_Battler — BBO Layout Sides Patch
#------------------------------------------------------------------------------
#  Mirrors actor sprites so they face towards enemies on the right.
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_sides_update_bitmap, :update_bitmap)

  #--------------------------------------------------------------------------
  # * Update Bitmap (BBO Sides)
  #--------------------------------------------------------------------------
  def update_bitmap
    bbo_sides_update_bitmap
    if @battler && @battler.actor? && BBO.layout_enabled?
      self.mirror = BBO::Layout::MIRROR_ACTORS
    end
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:layout_sides)
