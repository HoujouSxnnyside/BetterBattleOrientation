# frozen_string_literal: true

require 'minitest/autorun'

# RGSS3 Environment Mock for Automated Headless Testing
module Kernel
  def msgbox(*args)
    # Silent in tests
  end
end

class Rect
  attr_accessor :x, :y, :width, :height

  def initialize(x = 0, y = 0, w = 0, h = 0)
    @x = x
    @y = y
    @width = w
    @height = h
  end

  def set(x, y, w, h)
    @x = x
    @y = y
    @width = w
    @height = h
  end
end

class Color
  attr_accessor :red, :green, :blue, :alpha

  def initialize(r = 0, g = 0, b = 0, a = 255)
    set(r, g, b, a)
  end

  def set(r, g, b, a)
    @red = r
    @green = g
    @blue = b
    @alpha = a
  end
end

class Bitmap
  attr_accessor :width, :height

  def initialize(w = 64, h = 64)
    @width = w
    @height = h
  end

  def clear; end

  def font
    @font ||= Object.new.tap do |f|
      def f.size=(s); end
      def f.size; 16; end
    end
  end
end

class Viewport
  attr_accessor :ox, :oy

  def initialize
    @ox = 0
    @oy = 0
  end
end

module Cache
  def self.character(_name)
    Bitmap.new(192, 128) # 4x2 characters, 3x4 each
  end

  def self.battler(_name, _hue)
    Bitmap.new(200, 200)
  end
end

class Window_Base
  attr_accessor :x, :y, :width, :height, :opacity, :contents

  def initialize(x = 0, y = 0, w = 100, h = 100)
    @x = x
    @y = y
    @width = w
    @height = h
    @opacity = 255
    create_contents
  end

  def create_contents
    @contents = Bitmap.new(@width, @height)
  end

  def draw_actor_name(actor, x, y, w); end
  def draw_actor_icons(actor, x, y, w); end
  def draw_actor_hp(actor, x, y, w); end
  def draw_actor_mp(actor, x, y, w); end
  def draw_actor_tp(actor, x, y, w); end
end

class Window_Selectable < Window_Base
  def item_rect_for_text(index)
    Rect.new(0, index * 52, 150, 48)
  end

  def draw_all_items
    item_max.times { |i| draw_item(i) }
  end
end

class Window_Command < Window_Selectable
  def setup(actor); end
end

class Window_BattleStatus < Window_Selectable; end
class Window_BattleActor < Window_BattleStatus; end

class Game_BattlerBase
  def actor?; false; end
  def enemy?; false; end
end

class Game_Battler < Game_BattlerBase
  attr_accessor :result

  def initialize
    super
    @result = Object.new.tap { |r| def r.hp_damage; 0; end }
  end
end

class ActorData
  attr_accessor :note

  def initialize
    @note = ''
  end
end

class Game_Actor < Game_Battler
  attr_accessor :character_name, :character_index, :name, :index, :actor

  def initialize(name = 'Hero', index = 0)
    super()
    @name = name
    @index = index
    @character_name = 'Actor1'
    @character_index = 0
    @actor = ActorData.new
  end

  def actor?; true; end
end

class Game_Enemy < Game_Battler
  attr_accessor :battler_name, :battler_hue, :screen_x, :screen_y

  def initialize(name = 'Slime')
    super()
    @battler_name = name
    @battler_hue = 0
    @screen_x = 400
    @screen_y = 200
  end

  def enemy?; true; end
end

class Game_Party
  attr_accessor :battle_members

  def initialize
    @battle_members = [Game_Actor.new('Eric', 0), Game_Actor.new('Natalie', 1)]
  end
end

class Sprite_Base
  attr_accessor :x, :y, :z, :ox, :oy, :bitmap, :visible, :opacity, :zoom_x, :zoom_y, :color, :mirror, :src_rect

  def initialize(_viewport = nil)
    @x = 0
    @y = 0
    @z = 0
    @ox = 0
    @oy = 0
    @zoom_x = 1.0
    @zoom_y = 1.0
    @opacity = 255
    @visible = true
    @color = Color.new
    @mirror = false
    @src_rect = Rect.new
  end

  def dispose; end
  def update; end
  def update_bitmap; end
  def update_position; end
  def init_visibility; end
  def setup_new_effect; end
end

class Sprite_Battler < Sprite_Base
  attr_accessor :battler

  def initialize(viewport, battler = nil)
    super(viewport)
    @battler = battler
  end
end

class Spriteset_Battle
  attr_accessor :viewport1

  def initialize
    @viewport1 = Viewport.new
  end

  def update; end
  def dispose; end
end

module BattleManager
  def self.actor; nil; end
end

module SceneManager
  def self.scene; nil; end
end

class Scene_Base; end
class Scene_Battle < Scene_Base; end

$game_party = Game_Party.new

# Load BBO build
BUILD_PATH = File.expand_path('../build/BetterBattleOrientation_FULL.rb', __dir__)
load BUILD_PATH
