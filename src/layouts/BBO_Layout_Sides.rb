#==============================================================================
# ■ BBO Layout — Sides
#------------------------------------------------------------------------------
#  Places actor battler sprites on the left side of the battle screen
#  in a vertical or stepped formation.
#  Install below BBO Core and BBO UI Base.
#
#  Requires: BBO Core
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO Layout Sides requires BBO Core. Install BBO Core above.')
  exit
end

module BBO
  module Layout
    #==========================================================================
    # * ===== ACTOR FORMATION SETTINGS ========================================
    #--------------------------------------------------------------------------
    #  Positions actor battlers on the left side of the screen.
    #    ACTOR_BASE_X    # Base X coordinate for the first actor
    #    ACTOR_BASE_Y    # Base Y coordinate for the first actor
    #    ACTOR_STEP_X    # Horizontal stagger per actor (positive = diagonal right)
    #    ACTOR_SPACING_Y # Vertical spacing between each actor
    #    MIRROR_ACTORS   # Mirror the sprite horizontally if needed
    #==========================================================================
    ACTOR_BASE_X    = 110
    ACTOR_BASE_Y    = 150
    ACTOR_STEP_X    = 16
    ACTOR_SPACING_Y = 54
    MIRROR_ACTORS   = false
  end # module Layout
end # module BBO

#==============================================================================
# ■ Game_Actor — Position Calculations
#==============================================================================
class Game_Actor < Game_Battler
  BBO.safe_alias(self, :bbo_sides_screen_x, :screen_x)
  BBO.safe_alias(self, :bbo_sides_screen_y, :screen_y)

  #--------------------------------------------------------------------------
  # * Screen X Coordinate
  #--------------------------------------------------------------------------
  def screen_x
    return bbo_sides_screen_x unless BBO.layout_enabled?

    idx = $game_party.battle_members.index(self) || 0
    BBO::Layout::ACTOR_BASE_X + (idx * BBO::Layout::ACTOR_STEP_X)
  end

  #--------------------------------------------------------------------------
  # * Screen Y Coordinate
  #--------------------------------------------------------------------------
  def screen_y
    return bbo_sides_screen_y unless BBO.layout_enabled?

    idx = $game_party.battle_members.index(self) || 0
    BBO::Layout::ACTOR_BASE_Y + (idx * BBO::Layout::ACTOR_SPACING_Y)
  end
end

#==============================================================================
# ■ Sprite_Battler — Mirror Setting
#==============================================================================
class Sprite_Battler < Sprite_Base
  BBO.safe_alias(self, :bbo_sides_update_bitmap, :update_bitmap)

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
