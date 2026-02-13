# Module Overview

BetterBattleOrientation is built as a modular system. Only the **Core** is
required — everything else is optional and can be mixed and matched.

---

## Core (Required)

### BBO Core — `BBO_Core.rb`

The foundation of the entire system. Provides:

- The `BBO` namespace and version constant.
- Module registration and detection (`BBO.register_module`, `BBO.module_installed?`).
- Master toggle switches (`ENABLE_LAYOUT`, `ENABLE_MOTION`, `ENABLE_EFFECTS`).
- Safe aliasing helper (`BBO.safe_alias`) to prevent double-alias errors.
- Math helpers (`BBO.lerp`, `BBO.smooth_step`).

**This script must always be installed first.**

---

## UI

### BBO UI Base — `BBO_UI_Base.rb`

Replaces the default horizontal battle status window with a compact vertical
list on the left side of the screen. Configurable position, size, opacity,
and which bars to display (HP, MP, TP).

---

## Layout Modules

Layout modules control where actor battler sprites appear on screen.

### BBO Layout: Sides — `BBO_Layout_Sides.rb`

Places actors in a vertical column on the left side of the battle screen.
Actors face right (mirrored). Configurable base position and spacing.

**Key settings:**
- `ACTOR_BASE_X` — Horizontal position
- `ACTOR_BASE_Y` — Vertical start position
- `ACTOR_SPACING` — Gap between actors
- `MIRROR_ACTORS` — Flip sprites to face enemies

### BBO Layout: Cinematic — `BBO_Layout_Cinematic.rb`

Builds on top of the Sides layout by adding:

- **Breathing animation** — Actors gently bob up and down in an idle cycle.
- **Depth offset** — Each successive actor is shifted slightly for depth.
- **Camera offset** — Optional viewport shift for cinematic framing.

Requires Layout Sides to be installed above it for best results, but will
not crash without it.

---

## Motion Modules

Motion modules add movement animations to actor battler sprites.

### BBO Motion: Lite — `BBO_Motion_Lite.rb`

Adds smooth interpolated movement so battler sprites glide to their target
positions instead of snapping instantly. Uses linear interpolation (lerp).

**Key settings:**
- `LERP_SPEED` — How fast sprites move (0.01 = slow, 1.0 = instant)
- `SNAP_THRESHOLD` — Distance at which the sprite snaps to the target

### BBO Motion: Advanced — `BBO_Motion_Advanced.rb`

Adds a step-forward animation when an actor attacks:

1. Actor sprite steps forward toward the enemy side.
2. Holds position briefly (configurable frames).
3. Minor scale pulse on impact.
4. Smooth return to home position.

**Key settings:**
- `STEP_DISTANCE` — How far the actor moves forward
- `STEP_SPEED` / `RETURN_SPEED` — Easing speeds
- `SCALE_AMOUNT` — Impact zoom scale

---

## Effects Modules

Effects modules add visual feedback to battler sprites.

### BBO Effects: Basic — `BBO_Effects_Basic.rb`

During command selection, the active actor is drawn at full opacity while
all other party members are dimmed. Provides a clear visual cue.

**Key settings:**
- `ACTIVE_OPACITY` — Opacity of the selected actor
- `INACTIVE_OPACITY` — Opacity of non-selected actors
- `FADE_SPEED` — Transition speed

### BBO Effects: Premium — `BBO_Effects_Premium.rb`

Adds three visual effects:

- **Selection glow** — A pulsing color tint on the active actor sprite.
- **Target zoom** — A minor zoom on the targeted enemy.
- **Damage emphasis** — A flash and shake when a battler takes damage.

Each effect can be toggled on or off independently.

---

## Module Dependencies

```
BBO Core (required)
├── BBO UI Base
├── Layout
│   ├── BBO Layout: Sides
│   └── BBO Layout: Cinematic (best with Sides)
├── Motion
│   ├── BBO Motion: Lite
│   └── BBO Motion: Advanced
└── Effects
    ├── BBO Effects: Basic
    └── BBO Effects: Premium
```

All optional modules only depend on BBO Core. They do not depend on each
other (though Cinematic works best when Sides is also installed).
