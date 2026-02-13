#==============================================================================
# ■ BetterBattleOrientation — UI Base
#------------------------------------------------------------------------------
#  Reimagines the default battle status window for lateral presentation.
#  Install below BBO Core.
#
#  Requires: BBO Core
#==============================================================================
#  This module replaces the default horizontal party status display with a
#  vertical actor list positioned on the left side of the screen. It serves
#  as the UI foundation that all layout modules build upon.
#
#  The default Window_BattleStatus is aliased safely — the original drawing
#  logic is preserved and can be restored by removing this script.
#==============================================================================

unless BBO.module_installed?(:core)
  msgbox("BBO UI Base requires BBO Core. Install BBO Core above this script.")
  exit
end

module BBO
  module UI

    #==========================================================================
    # * ===== STATUS WINDOW SETTINGS ==========================================
    #--------------------------------------------------------------------------
    #  Controls the appearance and position of the battle status window.
    #--------------------------------------------------------------------------
    #    WINDOW_X        # Horizontal position of the status window
    #    WINDOW_Y        # Vertical position of the status window
    #    WINDOW_WIDTH    # Width of the status window in pixels
    #    WINDOW_HEIGHT   # Height of the status window in pixels
    #    VISIBLE         # Whether the status window is visible at all
    #    OPACITY         # Window background opacity (0 = transparent)
    #==========================================================================
    WINDOW_X      = 0
    WINDOW_Y      = 200
    WINDOW_WIDTH  = 180
    WINDOW_HEIGHT = 216
    VISIBLE       = true
    OPACITY       = 200

    #==========================================================================
    # * ===== ACTOR ENTRY SETTINGS =============================================
    #--------------------------------------------------------------------------
    #  Controls how each actor's info is drawn inside the status window.
    #--------------------------------------------------------------------------
    #    ENTRY_HEIGHT    # Height of each actor entry row
    #    SHOW_HP_BAR     # Draw HP bar for each actor
    #    SHOW_MP_BAR     # Draw MP bar for each actor
    #    SHOW_TP_BAR     # Draw TP bar for each actor
    #    NAME_FONT_SIZE  # Font size for actor names
    #==========================================================================
    ENTRY_HEIGHT   = 48
    SHOW_HP_BAR    = true
    SHOW_MP_BAR    = true
    SHOW_TP_BAR    = false
    NAME_FONT_SIZE = 18

  end # module UI
end # module BBO

#==============================================================================
# ■ Window_BattleStatus — BBO UI Base Override
#------------------------------------------------------------------------------
#  Redefines the battle status window layout for lateral presentation.
#==============================================================================
class Window_BattleStatus < Window_BattleActor
  BBO.safe_alias(self, :bbo_ui_initialize, :initialize)
  BBO.safe_alias(self, :bbo_ui_refresh,    :refresh)

  #--------------------------------------------------------------------------
  # * Object Initialization (BBO UI Base)
  #--------------------------------------------------------------------------
  def initialize
    bbo_ui_initialize
    self.x       = BBO::UI::WINDOW_X
    self.y       = BBO::UI::WINDOW_Y
    self.width   = BBO::UI::WINDOW_WIDTH
    self.height  = BBO::UI::WINDOW_HEIGHT
    self.opacity = BBO::UI::OPACITY
    self.visible = BBO::UI::VISIBLE
    create_contents
    refresh
  end

  #--------------------------------------------------------------------------
  # * Get Number of Visible Lines
  #--------------------------------------------------------------------------
  def visible_line_number
    return 4
  end

  #--------------------------------------------------------------------------
  # * Get Item Height
  #--------------------------------------------------------------------------
  def item_height
    BBO::UI::ENTRY_HEIGHT
  end

  #--------------------------------------------------------------------------
  # * Draw Item
  #--------------------------------------------------------------------------
  #  Draws one actor entry: name, HP bar, and (optionally) MP / TP bars.
  #    index : Index of the party member (0-based)
  #--------------------------------------------------------------------------
  def draw_item(index)
    actor = $game_party.battle_members[index]
    return unless actor
    rect = item_rect(index)
    rect.x += 2
    rect.width -= 4
    contents.font.size = BBO::UI::NAME_FONT_SIZE
    draw_text(rect.x, rect.y, rect.width, 20, actor.name)
    bar_y = rect.y + 20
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
  # * Refresh (BBO UI Base)
  #--------------------------------------------------------------------------
  def refresh
    contents.clear
    draw_all_items
  end
end

#==============================================================================
# ■ Register Module
#==============================================================================
BBO.register_module(:ui_base)
