# Installation Guide

**BetterBattleOrientation** offers two installation workflows: **Quick Install** using the consolidated build script, or **Modular Install** to pick only the exact subsystems you need.

---

## Quick Install (Consolidated Build)

Recommended for most users. Includes all modules pre-assembled in the correct dependency order.

1. Open your game project in **RPG Maker VX Ace**.
2. Open the Script Editor (**F11**).
3. In the left panel, scroll down to the bottom of `▼ Materials` (above `▼ Main`).
4. Right-click and select **Insert**.
5. Name the slot `BetterBattleOrientation`.
6. Copy the complete contents of [`build/BetterBattleOrientation_FULL.rb`](../build/BetterBattleOrientation_FULL.rb).
7. Paste into the script editor and click **Apply** / **OK**.

---

## Modular Install (Pick & Choose)

If you wish to omit certain visual effects or motion routines, install individual scripts from [`src/`](../src/) into separate slots.

### Required Core Script

| Script | Slot Name | Purpose |
|---|---|---|
| `src/BBO_Core.rb` | `BBO Core` | **Required.** Namespace, registry, and actor sprite pipeline. |

> **Crucial:** `BBO Core` must always be installed above all other BBO scripts.

### Optional Modules

Install only the modules you want, maintaining this relative order below `BBO Core`:

| Order | Script | Slot Name | Purpose |
|:---:|---|---|---|
| 1 | `src/BBO_UI_Base.rb` | `BBO UI Base` | Lateral status window and command window positioning |
| 2 | `src/layouts/BBO_Layout_Sides.rb` | `BBO Layout Sides` | Stepped lateral actor formation |
| 3 | `src/layouts/BBO_Layout_Cinematic.rb` | `BBO Layout Cinematic` | Idle breathing bob and depth offsets |
| 4 | `src/motion/BBO_Motion_Lite.rb` | `BBO Motion Lite` | Smooth lerp movement smoothing |
| 5 | `src/motion/BBO_Motion_Advanced.rb` | `BBO Motion Advanced` | Step-forward action and impact scaling |
| 6 | `src/effects/BBO_Effects_Basic.rb` | `BBO Effects Basic` | Active actor highlight and dimming |
| 7 | `src/effects/BBO_Effects_Premium.rb` | `BBO Effects Premium` | Selection glow tint, target zoom, damage shake |

---

## Verification

To verify that installation succeeded:

1. Launch a test battle from the Database (**Troops → Battle Test**) or start a new game and trigger an encounter.
2. Party members should appear on the left side of the screen facing right.
3. If using `BBO UI Base`, the status window appears vertically on the left, and the actor command menu appears beside it without overlapping.

---

## Next Steps: Database Configuration

Once BBO is installed in your project, see [Database Setup Guide](database_setup.md) for recommendations on enemy troop positioning in the database, battleback optimization, and configuring dedicated battler note-tags.

---

## Updating & Uninstalling

- **Updating:** Replace the contents of the BBO script slot(s) with the updated version.
- **Uninstalling:** Right-click the BBO script slot(s) in the Script Editor and select **Delete**. Vanilla front-view behavior is instantly restored.

---

<p align="center">
  <strong>BetterBattleOrientation</strong> — A Devil Doll Entertainment Release<br>
  <em>&copy; 2026 Sxnnyside Project</em>
</p>
