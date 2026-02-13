# Installation Guide

## Quick Install (Full Build)

1. Open your RPG Maker VX Ace project.
2. Go to **Tools → Script Editor** (or press F11).
3. Scroll down to the section above `▼ Main`.
4. Right-click and choose **Insert**.
5. Name the new slot `BetterBattleOrientation`.
6. Open `build/BetterBattleOrientation_FULL.rb` in a text editor.
7. Copy the entire contents and paste it into the script slot.
8. Click **OK** to save.

You're done. All modules are included and loaded in the correct order.

---

## Modular Install (Pick & Choose)

If you only want specific features, install scripts individually from the
`src/` folder. Each script goes into its own slot in the Script Editor.

### Required Script

| Script          | Slot Name    | Description                    |
|-----------------|--------------|--------------------------------|
| `BBO_Core.rb`   | BBO Core     | Required by all other modules  |

### Optional Scripts

Install only the ones you want, **in this order** (below BBO Core):

| Order | Script                    | Slot Name            | Description                        |
|-------|---------------------------|----------------------|------------------------------------|
| 2     | `BBO_UI_Base.rb`          | BBO UI Base          | Lateral battle status window       |
| 3     | `BBO_Layout_Sides.rb`     | BBO Layout Sides     | Actors on left side of screen      |
| 4     | `BBO_Layout_Cinematic.rb` | BBO Layout Cinematic | Breathing + depth + camera offset  |
| 5     | `BBO_Motion_Lite.rb`      | BBO Motion Lite      | Smooth lerp movement               |
| 6     | `BBO_Motion_Advanced.rb`  | BBO Motion Advanced  | Step-forward attack animation      |
| 7     | `BBO_Effects_Basic.rb`    | BBO Effects Basic    | Selection highlight + opacity dim  |
| 8     | `BBO_Effects_Premium.rb`  | BBO Effects Premium  | Glow, zoom, damage emphasis        |

### Step-by-Step

1. Open the Script Editor (F11).
2. Insert a new slot above `▼ Main`.
3. Name it according to the table above.
4. Open the `.rb` file from `src/` in a text editor.
5. Copy all contents and paste into the slot.
6. Repeat for each module you want.

**Important:** Always keep BBO Core as the topmost BBO script.

---

## Uninstalling

To remove a module, simply delete its slot from the Script Editor. The system
is designed so that removing any optional module will not break the others.

To remove the entire system, delete all BBO script slots.

---

## Updating

When updating to a new version:

1. Back up your project.
2. Delete all existing BBO script slots.
3. Re-install using the new files.
4. Re-apply any configuration changes you had made.
