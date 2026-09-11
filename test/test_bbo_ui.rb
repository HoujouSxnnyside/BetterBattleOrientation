# frozen_string_literal: true

require_relative 'test_helper'

class TestBBOUI < Minitest::Test
  def test_window_battle_status_dimensions
    win = Window_BattleStatus.new
    assert_equal BBO::UI::WINDOW_X, win.x
    assert_equal BBO::UI::WINDOW_Y, win.y
    assert_equal BBO::UI::WINDOW_WIDTH, win.width
    assert_equal BBO::UI::WINDOW_HEIGHT, win.height
    assert_equal 1, win.col_max
    assert_equal 4, win.visible_line_number
  end

  def test_window_actor_command_position
    cmd = Window_ActorCommand.new
    actor = $game_party.battle_members[0]
    cmd.setup(actor)
    assert_equal BBO::UI::COMMAND_X, cmd.x
    assert_equal BBO::UI::COMMAND_Y, cmd.y
  end
end
