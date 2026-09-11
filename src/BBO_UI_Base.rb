#==============================================================================
# ■ BetterBattleOrientation — UI Base
#------------------------------------------------------------------------------
#  Lateral battle status window and actor command placement for VX Ace.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================
#  This module replaces the horizontal status window with a streamlined
#  vertical actor list positioned on the left side of the screen, and
#  repositions Window_ActorCommand to avoid UI overlap.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox('BBO UI Base requires BBO Core. Install BBO Core above this script.')
  exit
end

module BBO
  module UI
    #==========================================================================
    # * ===== STATUS WINDOW SETTINGS ==========================================
    #==========================================================================
    WINDOW_X        = 0
    WINDOW_Y        = 180
    WINDOW_WIDTH    = 170
    WINDOW_HEIGHT   = 236
    WINDOW_OPACITY  = 200

    #==========================================================================
    # * ===== ACTOR COMMAND WINDOW SETTINGS ===================================
    #--------------------------------------------------------------------------
    #  Positions the action command window ("Attack", "Skill", "Guard", "Item")
    #  alongside the status window to prevent overlapping.
    #==========================================================================
    COMMAND_X       = 172
    COMMAND_Y       = 240

    #==========================================================================
    # * ===== ENTRY DRAWING SETTINGS ==========================================
    #==========================================================================
    ENTRY_HEIGHT    = 52
    SHOW_HP_BAR     = true
    SHOW_MP_BAR     = true
    SHOW_TP_BAR     = false
    SHOW_ICONS      = true
    NAME_FONT_SIZE  = 16
  end # module UI
end # module BBO

#==============================================================================
# ■ Window_BattleStatus — Safe Reopening (No Superclass Mismatch)
#==============================================================================
class Window_BattleStatus < Window_Selectable
  BBO.safe_alias(self, :bbo_ui_init, :initialize)

  #--------------------------------------------------------------------------
  # * Object Initialization
  #--------------------------------------------------------------------------
  def initialize
    bbo_ui_init
    self.x       = BBO::UI::WINDOW_X
    self.y       = BBO::UI::WINDOW_Y
    self.width   = BBO::UI::WINDOW_WIDTH
    self.height  = BBO::UI::WINDOW_HEIGHT
    self.opacity = BBO::UI::WINDOW_OPACITY
    create_contents
    refresh
  end

  #--------------------------------------------------------------------------
  # * Number of Visible Rows & Columns
  #--------------------------------------------------------------------------
  def col_max
    1
  end

  def visible_line_number
    4
  end

  def item_height
    BBO::UI::ENTRY_HEIGHT
  end

  def item_max
    $game_party.battle_members.size
  end

  #--------------------------------------------------------------------------
  # * Draw Single Actor Item
  #--------------------------------------------------------------------------
  def draw_item(index)
    actor = $game_party.battle_members[index]
    return unless actor

    rect = item_rect_for_text(index)
    contents.font.size = BBO::UI::NAME_FONT_SIZE

    # Name + State Icons
    icon_w = BBO::UI::SHOW_ICONS ? 48 : 0
    name_w = rect.width - icon_w - 4
    draw_actor_name(actor, rect.x, rect.y, name_w)
    if BBO::UI::SHOW_ICONS
      draw_actor_icons(actor, rect.x + name_w, rect.y, icon_w)
    end

    # Gauges
    bar_y = rect.y + 18
    bar_w = rect.width
    if BBO::UI::SHOW_HP_BAR
      draw_actor_hp(actor, rect.x, bar_y, bar_w)
      bar_y += 14
    end
    if BBO::UI::SHOW_MP_BAR
      draw_actor_mp(actor, rect.x, bar_y, bar_w)
      bar_y += 14
    end
    if BBO::UI::SHOW_TP_BAR
      draw_actor_tp(actor, rect.x, bar_y, bar_w)
    end
  end

  #--------------------------------------------------------------------------
  # * Refresh
  #--------------------------------------------------------------------------
  def refresh
    contents.clear
    draw_all_items
  end
end

#==============================================================================
# ■ Window_ActorCommand — Reposition alongside Lateral Status Window
#==============================================================================
class Window_ActorCommand < Window_Command
  BBO.safe_alias(self, :bbo_ui_cmd_setup, :setup)

  #--------------------------------------------------------------------------
  # * Setup Position when Actor is selected
  #--------------------------------------------------------------------------
  def setup(actor)
    bbo_ui_cmd_setup(actor)
    self.x = BBO::UI::COMMAND_X
    self.y = BBO::UI::COMMAND_Y
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:ui_base)
