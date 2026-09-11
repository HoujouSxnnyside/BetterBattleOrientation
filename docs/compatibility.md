# Compatibility Guide

**BetterBattleOrientation** is engineered for maximum compatibility with the standard **RPG Maker VX Ace** engine and community scripts.

---

## Engine & Runtime

- **Target Engine:** RPG Maker VX Ace (RGSS3).
- **Target Ruby:** Ruby 1.9 embedded runtime.
- **Incompatible Engines:** Not compatible with RPG Maker XP, VX, MV, MZ, or Unite.

---

## Default Front-View Combat

BBO natively converts the default front-view combat into a lateral presentation without replacing core battle managers.

- It works directly on top of `Scene_Battle` and `Spriteset_Battle`.
- Requires no sideview dependencies or external asset libraries.
- Actor sprites default to standard character walksets (`Graphics/Characters/`).

---

## Third-Party Script Compatibility

BBO adheres to non-invasive scripting practices:

1. **Strict Aliasing:** All engine overrides use `BBO.safe_alias`. Original methods are always invoked.
2. **Namespace Isolation:** All constants and helpers reside in the `BBO` module. Zero global variables (`$bbo_*`) are created.
3. **Dedicated Instance Variables:** All state variables use the `@bbo_` prefix to prevent collision with other scripts.

### High Compatibility

- **Menu & HUD Scripts:** Compatible with scripts that do not completely overwrite `Window_BattleStatus`.
- **Combat Mechanics Scripts:** Fully compatible with custom damage formulas, CTB/ATB systems (Yanfly, Symphony, Victor Engine where sideview is disabled), AI scripts, and custom skill engines.

### Known Incompatibilities & Conflicts

- **Third-Party Sideview Battler Engines:** Scripts that already inject their own actor sprites into `Spriteset_Battle` (e.g. YEA - Battle Engine sideview add-on, Victor Animated Battle, or Holder Animated Battlers) will conflict with BBO's actor sprite lifecycle. If using third-party sideview systems, disable `ENABLE_LAYOUT` and `ENABLE_MOTION` in `BBO_Core.rb`.
- **Complete `Window_BattleStatus` Overwrites:** If another script completely replaces `Window_BattleStatus` without aliasing, install BBO *below* the conflicting script, or omit `BBO_UI_Base.rb`.

---

## Performance & Optimization

- **Zero Allocation in Update Loops:** Interpolation and breathing calculations use primitive arithmetic without creating new `Bitmap` or `Rect` allocations per frame.
- **Stable 60 FPS Target:** Tested and verified with 0 frame drops on standard RGSS3 projects.

---

<p align="center">
  <strong>BetterBattleOrientation</strong> — A Devil Doll Entertainment Release<br>
  <em>&copy; 2026 Sxnnyside Project</em>
</p>
