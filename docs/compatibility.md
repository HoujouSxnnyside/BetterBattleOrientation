# Compatibility

## Engine

BetterBattleOrientation is designed exclusively for:

- **RPG Maker VX Ace** (RGSS3 / Ruby 1.9)

It is **not** compatible with RPG Maker MV, MZ, XP, or 2000/2003.

---

## Default Battle System

BBO is built on top of the **default VX Ace front-view battle system**. It
does not replace `Scene_Battle` or require a sideview battler system. Actor
battler graphics use the default character set or battler images configured
in the database.

---

## Third-Party Script Compatibility

BBO is designed to coexist with other scripts by following best practices:

- **No method overwriting.** All base methods are aliased safely using
  `BBO.safe_alias`. The original method is always preserved and callable.
- **Namespace isolation.** All BBO code lives inside the `BBO` module.
  No global variables (`$bbo_*`) are created.
- **No Scene_Battle replacement.** BBO patches `Scene_Battle` with small
  additions but never replaces the class wholesale.
- **Safe instance variables.** All BBO instance variables use the `@bbo_`
  prefix to avoid collisions.

### Known Compatible

- Default VX Ace battle system (fully compatible)
- Most HUD/UI scripts (as long as they don't fully replace `Window_BattleStatus`)
- Most enemy AI scripts

### Potentially Incompatible

- **Sideview battle systems** (e.g., Yanfly Ace Battle Engine with sideview,
  Victor Animated Battle) — These systems replace `Sprite_Battler` behavior
  extensively. BBO's layout and motion modules may conflict.
- **Scripts that fully replace `Window_BattleStatus`** — BBO's UI Base
  module aliases and overrides this window. If another script replaces it
  entirely, install order matters. Place BBO below the conflicting script.
- **Scripts that override `Game_Actor#screen_x` / `screen_y`** — BBO
  Layout modules alias these methods. Conflicts may arise if another script
  does the same.

### Resolving Conflicts

1. **Install order matters.** Place BBO scripts below other battle system
   scripts so BBO's aliases wrap the modified methods.
2. **Disable subsystems.** Use the master toggles in BBO Core (`ENABLE_LAYOUT`,
   `ENABLE_MOTION`, `ENABLE_EFFECTS`) to disable conflicting subsystems
   while keeping others active.
3. **Remove individual modules.** The modular design lets you remove any
   optional module without breaking the rest of the system.

---

## Performance

- All BBO modules are designed for **60 FPS** performance.
- Lerp calculations and opacity transitions use simple arithmetic
  operations that add negligible overhead per frame.
- No bitmap creation or heavy drawing happens during the update loop.
- Breathing and glow effects use sine-wave calculations, which are
  extremely lightweight.

---

## Ruby Version

BBO targets **Ruby 1.9** (the version embedded in RPG Maker VX Ace). It
does not use any Ruby 2.0+ features. All code is compatible with RGSS3.
