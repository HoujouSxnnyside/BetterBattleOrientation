# Module Overview

**BetterBattleOrientation** is built as an independent, modular architecture. Only **BBO Core** is required; every other module is optional and can be freely enabled, disabled, or customized.

---

## Core Subsystem (Required)

### `BBO_Core.rb`

The foundation of the entire system. Provides:

- **Namespace & Registry:** Central `BBO` module tracking registered subsystems.
- **Actor Sprites Engine:** Dynamically manages actor battlers inside `Spriteset_Battle` using map character sprites (`Cache.character`) or optional dedicated battlers.
- **Idle Stepping Cycle:** Automatically animates actors with a 3-frame walking cycle in idle state.
- **Dedicated Battler Tag:** Parses `<bbo_battler: filename>` from database actor notes.
- **Safe Aliasing:** Enhanced `BBO.safe_alias` supporting private RGSS3 methods like `initialize`.
- **Master Toggles:** `ENABLE_LAYOUT`, `ENABLE_MOTION`, `ENABLE_EFFECTS`.

---

## UI Subsystem (Optional)

### `BBO_UI_Base.rb`

Replaces the default horizontal bottom status window with an ergonomic vertical list on the left side of the screen.

- **Non-Overlapping Command Placement:** Relocates `Window_ActorCommand` alongside the status window (`COMMAND_X = 172, COMMAND_Y = 240`).
- **Gauge Drawing:** Displays HP, MP, TP (optional), and state icons within a clean 170px width.
- **Safe Hierarchy:** Fully decoupled inheritance preventing superclass conflicts in RGSS3.

---

## Layout Subsystem (Optional)

### `BBO_Layout_Sides.rb`

Establishes a stepped lateral formation for hero battler sprites on the left side of the screen.

- `ACTOR_BASE_X`: Base horizontal coordinate for the front actor (default: `110`).
- `ACTOR_BASE_Y`: Base vertical coordinate for the lead actor (default: `150`).
- `ACTOR_STEP_X`: Horizontal stagger per party member (default: `16`).
- `ACTOR_SPACING_Y`: Vertical distance between actors (default: `54`).
- `MIRROR_ACTORS`: Optional horizontal flip toggle (default: `false`).

### `BBO_Layout_Cinematic.rb`

Adds atmospheric visual depth to the lateral formation:

- **Idle Breathing Bob:** Sine-wave vertical floating cycle applied without corrupting sprite anchor pins.
- **Depth Offset:** Subtle horizontal camera parallax per party slot.
- **Camera Offset:** Viewport shift for dramatic cinematic battle composition.

---

## Motion Subsystem (Optional)

### `BBO_Motion_Lite.rb`

Provides smooth linear interpolation (lerp) movement smoothing. Battlers glide into their formation slots without instant snapping.

- `LERP_SPEED`: Interpolation rate (default: `0.15`).
- `SNAP_THRESHOLD`: Distance threshold to snap to destination and eliminate micro-jitter (default: `0.5`).

### `BBO_Motion_Advanced.rb`

Provides physical combat feedback during actions:

- **Step-Forward Attack:** When an actor uses a skill or basic attack, they step forward toward the enemy side (`STEP_DISTANCE = 44`).
- **Impact Scaling:** Brief scale pulse (`1.10x`) when striking targets.
- **Smooth Return:** Automatically glides back to home position upon action completion with zero coordinate drift.

---

## Effects Subsystem (Optional)

### `BBO_Effects_Basic.rb`

Highlights the active battler during command input:

- **Selection Highlight:** The commanded actor stays at full opacity (`ACTIVE_OPACITY = 255`).
- **Non-Active Dimming:** Other heroes softly dim (`INACTIVE_OPACITY = 130`) to focus attention on the active turn.

### `BBO_Effects_Premium.rb`

Advanced visual polish for targets and damage:

- **Selection Glow:** Gentle pulsing color tint on the currently selected actor.
- **Enemy Target Zoom:** Smooth zoom-in (`1.08x`) centered on the targeted enemy.
- **Damage Emphasis:** Flash color tint and brief horizontal shake upon taking damage that safely resets without coordinate drift.

---

<p align="center">
  <strong>BetterBattleOrientation</strong> — A Devil Doll Entertainment Release<br>
  <em>&copy; 2026 Sxnnyside Project</em>
</p>
