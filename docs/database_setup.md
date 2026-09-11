# Database Setup & Configuration Guide

This guide details best practices for configuring **Actors**, **Troops**, and **Battlebacks** in the RPG Maker VX Ace Database (F9) to achieve optimal visual composition with **BetterBattleOrientation**.

---

## 1. Visual Composition Overview

Default RPG Maker VX Ace projects render battles at a standard resolution of **544 × 416 pixels**. BetterBattleOrientation divides this viewport into two primary visual zones:

```
+-------------------------------------------------------------+
| (0, 0)                                                      |
|                                                             |
|   [HEROES ZONE]                     [ENEMIES ZONE]          |
|   X: 80 - 180                       X: 280 - 500            |
|   Y: 150 - 340                      Y: 160 - 350            |
|                                                             |
|   [UI STATUS]     [COMMANDS]                                |
|   X: 0, Y: 180    X: 172, Y: 240                            |
+-------------------------------------------------------------+
```

---

## 2. Enemy Troop Placement (Troops Tab)

In the database under **Troops (Grupos de Enemigos)**:

1. **Keep Enemies to the Right:** Position enemies primarily between **X: 280 and 500**. Placing enemies to the left of `X: 240` may cause them to visually overlap with the hero party formation or the status window.
2. **Recommended Coordinates by Encounter Size:**
   - **Single Boss Encounter:**
     - X: `380` | Y: `240`
   - **Two Medium Enemies:**
     - Enemy 1 (Front/Low): X: `340` | Y: `280`
     - Enemy 2 (Back/High): X: `430` | Y: `200`
   - **Three or Four Small Enemies:**
     - Form a backward diagonal or arc:
       - Slot 1: X: `320` | Y: `190`
       - Slot 2: X: `360` | Y: `250`
       - Slot 3: X: `410` | Y: `310`
       - Slot 4: X: `450` | Y: `230`

> **Tip:** You can use the **Change Background** button in the Troops editor to preview the exact battleback you plan to use in game.

---

## 3. Actor Battler Setup (Actors Tab)

### Option A: Standard Map Walking Sprites (Default)

By default, BetterBattleOrientation automatically detects and renders each party member's map sprite from `Graphics/Characters/`:

1. In **Actors (Actores)**, set **Graphic (Character)** to your actor's desired sprite.
2. BBO automatically extracts the sprite, faces the character to the right (Direction 6), and animates a 3-frame idle breathing/stepping cycle during combat.
3. No note tags or extra graphic files are required.

### Option B: Dedicated Static Battler Images

If you have dedicated high-resolution or custom battler art for your heroes:

1. Place the battler image inside your game project's `Graphics/Battlers/` directory (e.g., `Graphics/Battlers/HeroBattler.png`).
2. Open the **Actors (Actores)** tab in the Database.
3. In the **Note (Notas)** box on the right, add:

```text
<bbo_battler: HeroBattler>
```

4. If `BBO::ACTOR_GRAPHIC_TYPE = :battler` (configured in `BBO_Core.rb`), BBO will load `HeroBattler.png` with centered horizontal alignment and baseline vertical pinning.

---

## 4. Battlebacks

BetterBattleOrientation is compatible with all default and custom RPG Maker VX Ace battlebacks.

- Standard battlebacks (544 × 416) fill the screen without stretching.
- If `BBO::Cinematic::CAMERA_OFFSET_ENABLED` is set to `true`, the battle viewport shifts slightly (`CAMERA_OFFSET_X = 16`). Ensure custom background graphics have at least 16px of horizontal margin to prevent edge clamping.

---

## 5. Battle Testing from the Editor

When testing encounters using **Battle Test** (Troops tab → Battle Test):

- Ensure that actor equipment and skills are configured in the Battle Test dialogue.
- Party formation will automatically reflect your test party order from index 0 through 3.

---

<p align="center">
  <strong>BetterBattleOrientation</strong> — A Devil Doll Entertainment Release<br>
  <em>&copy; 2026 Sxnnyside Project</em>
</p>
