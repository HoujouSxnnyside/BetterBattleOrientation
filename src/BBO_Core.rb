#==============================================================================
# ■ BetterBattleOrientation — Core
#------------------------------------------------------------------------------
#  The required core module for the BetterBattleOrientation system.
#  This script must be installed FIRST, above all other BBO scripts.
#
#  Product by Devil Doll Entertainment
#  https://github.com/HoujouSxnnyside/betterbattleorientation
#  Support: support.sxnnyside@sxnnysideproject.com
#  License: MIT
#==============================================================================
#  This module provides:
#    - The BBO namespace and version constant.
#    - A module registration and detection system.
#    - Global toggle switches for Layout, Motion, and Effects.
#    - Safe aliasing helper methods.
#    - Compatibility checks.
#
#  Do NOT remove this script. All other BBO modules depend on it.
#==============================================================================

module BBO

  #==========================================================================
  # * ===== VERSION ==========================================================
  #--------------------------------------------------------------------------
  #  Current version of the BetterBattleOrientation system.
  #==========================================================================
  VERSION = "1.0.0"

  #==========================================================================
  # * ===== MODULE REGISTRY ==================================================
  #--------------------------------------------------------------------------
  #  Tracks which BBO modules are installed. Do not edit manually.
  #==========================================================================
  @modules = {}

  #==========================================================================
  # * ===== SYSTEM TOGGLES ===================================================
  #--------------------------------------------------------------------------
  #  Master switches to enable or disable entire subsystems at runtime.
  #  Set to true to enable, false to disable.
  #--------------------------------------------------------------------------
  #    ENABLE_LAYOUT   — Enable layout modules (actor positioning).
  #    ENABLE_MOTION   — Enable motion modules (battler movement).
  #    ENABLE_EFFECTS  — Enable effects modules (visual effects).
  #==========================================================================
  ENABLE_LAYOUT  = true
  ENABLE_MOTION  = true
  ENABLE_EFFECTS = true

  #--------------------------------------------------------------------------
  # * Register Module
  #--------------------------------------------------------------------------
  #  Called by each BBO module to register itself with the core.
  #    name    : Symbol identifying the module (e.g. :layout_sides)
  #    version : Version string of the module
  #--------------------------------------------------------------------------
  def self.register_module(name, version = VERSION)
    @modules[name] = version
  end

  #--------------------------------------------------------------------------
  # * Check If Module Is Installed
  #--------------------------------------------------------------------------
  #  Returns true if the given module name has been registered.
  #    name : Symbol identifying the module
  #--------------------------------------------------------------------------
  def self.module_installed?(name)
    @modules.key?(name)
  end

  #--------------------------------------------------------------------------
  # * Get Installed Modules
  #--------------------------------------------------------------------------
  #  Returns a hash of all registered modules and their versions.
  #--------------------------------------------------------------------------
  def self.installed_modules
    @modules.dup
  end

  #--------------------------------------------------------------------------
  # * Layout Enabled?
  #--------------------------------------------------------------------------
  #  Returns true if layout modules should be active.
  #--------------------------------------------------------------------------
  def self.layout_enabled?
    ENABLE_LAYOUT && (@modules.keys.any? { |k| k.to_s.start_with?("layout") })
  end

  #--------------------------------------------------------------------------
  # * Motion Enabled?
  #--------------------------------------------------------------------------
  #  Returns true if motion modules should be active.
  #--------------------------------------------------------------------------
  def self.motion_enabled?
    ENABLE_MOTION && (@modules.keys.any? { |k| k.to_s.start_with?("motion") })
  end

  #--------------------------------------------------------------------------
  # * Effects Enabled?
  #--------------------------------------------------------------------------
  #  Returns true if effects modules should be active.
  #--------------------------------------------------------------------------
  def self.effects_enabled?
    ENABLE_EFFECTS && (@modules.keys.any? { |k| k.to_s.start_with?("effects") })
  end

  #--------------------------------------------------------------------------
  # * Safe Alias
  #--------------------------------------------------------------------------
  #  Creates an alias only if the new name does not already exist.
  #  Prevents double-aliasing when scripts are reloaded.
  #    klass    : The class to alias a method in
  #    new_name : Symbol for the alias name
  #    old_name : Symbol for the original method name
  #--------------------------------------------------------------------------
  def self.safe_alias(klass, new_name, old_name)
    unless klass.method_defined?(new_name)
      klass.send(:alias_method, new_name, old_name)
    end
  end

  #--------------------------------------------------------------------------
  # * Linear Interpolation
  #--------------------------------------------------------------------------
  #  Standard lerp helper used by motion and effects modules.
  #    a : Start value
  #    b : Target value
  #    t : Interpolation factor (0.0 to 1.0)
  #--------------------------------------------------------------------------
  def self.lerp(a, b, t)
    a + (b - a) * [[t, 0.0].max, 1.0].min
  end

  #--------------------------------------------------------------------------
  # * Smooth Step
  #--------------------------------------------------------------------------
  #  Ease-in-out interpolation factor.
  #    t : Raw interpolation factor (0.0 to 1.0)
  #--------------------------------------------------------------------------
  def self.smooth_step(t)
    t = [[t, 0.0].max, 1.0].min
    t * t * (3.0 - 2.0 * t)
  end

  #--------------------------------------------------------------------------
  # * Register Core
  #--------------------------------------------------------------------------
  register_module(:core)

end # module BBO

#==============================================================================
# ■ Spriteset_Battle — BBO Core Patch
#------------------------------------------------------------------------------
#  Ensures the default battle spriteset is aware of the BBO system.
#  This alias is safe and does nothing on its own; layout modules build on it.
#==============================================================================
class Spriteset_Battle
  BBO.safe_alias(self, :bbo_core_create_actors, :create_actors)
  #--------------------------------------------------------------------------
  # * Create Actor Sprites (BBO Core Wrapper)
  #--------------------------------------------------------------------------
  def create_actors
    bbo_core_create_actors
  end
end
