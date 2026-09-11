# frozen_string_literal: true

require_relative 'test_helper'

class TestBBOMotionAndEffects < Minitest::Test
  def setup
    @spriteset = Spriteset_Battle.new
    @actors = @spriteset.instance_variable_get(:@actor_sprites)
    @hero_sprite = @actors[0]
    @hero_sprite.update_bitmap
  end

  def test_no_coordinate_drift_over_extended_cycles
    # Let initial lerp settle
    10.times do
      @spriteset.update
      @hero_sprite.update_position
    end

    settled_x = @hero_sprite.x
    assert_equal 110, settled_x

    # Run 120 more frames
    120.times do
      @spriteset.update
      @hero_sprite.update_position
    end

    assert_equal settled_x, @hero_sprite.x, 'Detected coordinate drift in sprite position'
  end

  def test_step_forward_attack_and_return
    actor = $game_party.battle_members[0]
    actor.bbo_step_phase = :forward

    peak_x = @hero_sprite.x
    60.times do
      @spriteset.update
      @hero_sprite.update_position
      peak_x = [@hero_sprite.x, peak_x].max
    end

    assert peak_x >= 150, "Actor did not step forward sufficiently (peak: #{peak_x})"
    assert_equal 110, @hero_sprite.x, 'Actor did not return to base coordinate after attack'
  end

  def test_damage_emphasis_shake_resets
    @hero_sprite.setup_new_effect
    # Trigger damage
    @hero_sprite.battler.result.instance_variable_set(:@hp_damage, 50)
    def (@hero_sprite.battler.result).hp_damage; 50; end

    @hero_sprite.setup_new_effect

    # Run past the flash and shake frames (8 frames)
    15.times do
      @spriteset.update
      @hero_sprite.update_position
    end

    shake_ox = @hero_sprite.instance_variable_get(:@bbo_damage_shake_ox)
    assert_equal 0, shake_ox, 'Shake offset was not reset to 0'
  end
end
