# frozen_string_literal: true

require_relative 'test_helper'

class TestBBOCore < Minitest::Test
  def test_version_and_registry
    assert_equal '1.1.0', BBO::VERSION
    assert BBO.module_installed?(:core)
    assert BBO.module_installed?(:ui_base)
    assert BBO.module_installed?(:layout_sides)
    assert BBO.module_installed?(:layout_cinematic)
    assert BBO.module_installed?(:motion_lite)
    assert BBO.module_installed?(:motion_advanced)
    assert BBO.module_installed?(:effects_basic)
    assert BBO.module_installed?(:effects_premium)
  end

  def test_system_toggles
    assert BBO.layout_enabled?
    assert BBO.motion_enabled?
    assert BBO.effects_enabled?
  end

  def test_math_helpers
    assert_in_delta 5.0, BBO.lerp(0.0, 10.0, 0.5), 0.001
    assert_in_delta 0.0, BBO.lerp(0.0, 10.0, -1.0), 0.001
    assert_in_delta 10.0, BBO.lerp(0.0, 10.0, 2.0), 0.001
    assert_in_delta 0.5, BBO.smooth_step(0.5), 0.001
  end

  def test_spriteset_battle_creates_actors
    spriteset = Spriteset_Battle.new
    actors = spriteset.instance_variable_get(:@actor_sprites)
    assert_equal 2, actors.size
    assert actors.all? { |s| s.is_a?(Sprite_Battler) }
    assert actors[0].battler.actor?
  end

  def test_actor_custom_battler_name
    actor = Game_Actor.new('Kael', 0)
    actor.actor.note = '<bbo_battler: ShadowKnight>'
    assert_equal 'ShadowKnight', actor.bbo_custom_battler_name
  end
end
