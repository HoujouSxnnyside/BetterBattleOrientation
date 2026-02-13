# BetterBattleOrientation

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Engine](https://img.shields.io/badge/engine-RPG%20Maker%20VX%20Ace-green)
![License](https://img.shields.io/badge/license-MIT-brightgreen)

**A modular battle system enhancement for RPG Maker VX Ace.**

Product by **Devil Doll Entertainment**

---

## What Is This?

BetterBattleOrientation (BBO) reimagines the default front-view battle system
into a modern lateral presentation. Actors are positioned on the left side of
the screen facing enemies on the right, with smooth animations, visual effects,
and a redesigned status window — all fully modular.

Install only the pieces you need. No single monolithic script, no visual lock-in.

---

## Features

- **Lateral battle layout** — Actors placed on the left, enemies on the right.
- **Modular architecture** — Core + optional layout, motion, and effects modules.
- **Breathing idle animation** — Subtle bob effect for a more alive presentation.
- **Step-forward attack** — Actors step toward enemies when attacking.
- **Selection highlight** — Active actor is highlighted; others dim.
- **Glow & zoom effects** — Pulsing glow on selection, zoom on target.
- **Damage emphasis** — Flash and shake on hit.
- **Fully configurable** — Every value is editable in clearly documented sections.
- **Safe aliasing** — Never overwrites base methods; always aliases safely.
- **No dependencies** — Works with the default VX Ace battle system, no third-party scripts required.

---

## Modules

| Module                | Type    | Description                                |
|-----------------------|---------|--------------------------------------------|
| **BBO Core**          | Required | Namespace, registry, toggles, helpers      |
| BBO UI Base           | Optional | Vertical battle status window              |
| BBO Layout: Sides     | Optional | Actors positioned on the left side         |
| BBO Layout: Cinematic | Optional | Breathing + depth + camera offset          |
| BBO Motion: Lite      | Optional | Smooth lerp movement                       |
| BBO Motion: Advanced  | Optional | Step-forward attack, scale pulse           |
| BBO Effects: Basic    | Optional | Selection highlight, opacity dimming       |
| BBO Effects: Premium  | Optional | Glow, zoom, damage emphasis                |

See [docs/module_overview.md](docs/module_overview.md) for detailed descriptions.

---

## Installation

### Quick (Full Build)

1. Open the Script Editor in RPG Maker VX Ace (F11).
2. Insert a new slot above `▼ Main`.
3. Paste the contents of `build/BetterBattleOrientation_FULL.rb`.
4. Done.

### Modular (Pick & Choose)

Install individual scripts from `src/` in this order:

```
1. BBO_Core.rb           ← REQUIRED
2. BBO_UI_Base.rb
3. BBO_Layout_Sides.rb
4. BBO_Layout_Cinematic.rb
5. BBO_Motion_Lite.rb
6. BBO_Motion_Advanced.rb
7. BBO_Effects_Basic.rb
8. BBO_Effects_Premium.rb
```

Only BBO Core is required. All other modules are optional and independent.

See [docs/installation.md](docs/installation.md) for full instructions.

---

## Script Order

When installing modular scripts, place them in the Script Editor in this order:

```
▼ Materials
  ├── BBO Core            ← Always first
  ├── BBO UI Base
  ├── BBO Layout Sides
  ├── BBO Layout Cinematic
  ├── BBO Motion Lite
  ├── BBO Motion Advanced
  ├── BBO Effects Basic
  └── BBO Effects Premium
▼ Main
```

---

## Compatibility

- **Engine:** RPG Maker VX Ace (RGSS3 / Ruby 1.9) only.
- **Battle system:** Default front-view. No sideview dependency.
- **Third-party scripts:** Compatible with most scripts. Uses safe aliasing
  and namespace isolation. See [docs/compatibility.md](docs/compatibility.md).

---

## Configuration

Every module has a clearly marked configuration section at the top of the
script. Edit the constant values to customize behavior. For example:

```ruby
module BBO
  module Layout
    ACTOR_BASE_X  = 100    # Change horizontal position
    ACTOR_BASE_Y  = 160    # Change vertical position
    ACTOR_SPACING = 56     # Change gap between actors
    MIRROR_ACTORS = true   # Flip sprites to face right
  end
end
```

All settings are documented with comments directly in the script.

---

## Repository Structure

```
BetterBattleOrientation/
├── README.md
├── LICENSE
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SECURITY.md
├── CODE_OF_CONDUCT.md
├── .gitignore
├── docs/
│   ├── installation.md
│   ├── module_overview.md
│   └── compatibility.md
├── src/
│   ├── BBO_Core.rb
│   ├── BBO_UI_Base.rb
│   ├── layouts/
│   │   ├── BBO_Layout_Sides.rb
│   │   └── BBO_Layout_Cinematic.rb
│   ├── motion/
│   │   ├── BBO_Motion_Lite.rb
│   │   └── BBO_Motion_Advanced.rb
│   └── effects/
│       ├── BBO_Effects_Basic.rb
│       └── BBO_Effects_Premium.rb
└── build/
    └── BetterBattleOrientation_FULL.rb
```

---

## Credits

- **Developed by:** Devil Doll Entertainment
- **Repository:** [github.com/HoujouSxnnyside/betterbattleorientation](https://github.com/HoujouSxnnyside/betterbattleorientation)
- **Engine:** KADOKAWA / Enterbrain — RPG Maker VX Ace

---

## Support

For questions, bug reports, or feature requests:

- **Email:** support.sxnnyside@sxnnysideproject.com
- **Issues:** [GitHub Issues](https://github.com/HoujouSxnnyside/betterbattleorientation/issues)

For security vulnerabilities, see [SECURITY.md](SECURITY.md).

---

## License

This project is licensed under the [MIT License](LICENSE).

Copyright (c) 2026 Devil Doll Entertainment.
