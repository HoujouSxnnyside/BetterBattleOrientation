# BetterBattleOrientation

![Version](https://img.shields.io/badge/version-1.1.0-blue)
![License](https://img.shields.io/badge/License-MIT-green)
[![CI](https://github.com/devil-doll-entertainment/betterbattleorientation/workflows/CI/badge.svg)](https://github.com/devil-doll-entertainment/betterbattleorientation/actions)

<p align="center">
  <strong>Zero Dependencies ✦ Native Character Sprites ✦ Lateral Battle Presentation</strong><br>
  <em>A modular lateral battle system enhancement for RPG Maker VX Ace.</em>
</p>

<p align="center">
  <a href="#about">About</a> ✦
  <a href="#features">Features</a> ✦
  <a href="#installation">Installation</a> ✦
  <a href="#usage">Usage</a> ✦
  <a href="#architecture">Architecture</a> ✦
  <a href="#contributing">Contributing</a>
</p>

---

## About

**BetterBattleOrientation** transforms the default front-view battle system of RPG Maker VX Ace into a modern lateral presentation.

Default front-view combat in RPG Maker VX Ace leaves party members invisible on screen, while traditional sideview battle engines introduce heavy script bloat, mandatory custom spritesheet requirements, and brittle compatibility headaches. BetterBattleOrientation bridges this gap by rendering heroes directly using their standard map walking sprites without requiring third-party plugins or dedicated art packs.

It dynamically manages actor battlers in `Spriteset_Battle`, aligns characters in a stepped lateral formation, and applies subtle idle breathing and action movements with a dedicated non-overlapping UI.

### Philosophy

> _"Modular presentation, zero external art lock-in, and authentic RGSS3 integration."_

This is a Devil Doll Entertainment release, part of the Sxnnyside Project ecosystem.

## Features

- **Native Actor Battlers**: Renders party members directly from standard map sprites (`Graphics/Characters/`) with idle walking cycles.
- **Dedicated Battler Support**: Optional `<bbo_battler: filename>` note-tags for custom static battler art in `Graphics/Battlers/`.
- **Stepped Lateral Layout**: Places heroes on the left in a staggered diagonal formation facing enemies on the right.
- **Dedicated Lateral UI**: Vertical battle status window with relocated non-overlapping command windows.
- **Idle Breathing & Depth**: Subtle vertical breathing bob and depth offsets for dynamic visual composition.
- **Step-Forward Action**: Actors step forward during skill execution with impact scale pulse and smooth return.
- **Visual Feedback**: Selection highlight with dimming, pulsing glow tint, enemy target zoom, and safe damage shake.
- **Modular RGSS3 Architecture**: Fully decoupled modules with zero third-party dependencies and safe aliasing.

## Installation

### Prerequisites

- **RPG Maker VX Ace** (RGSS3 / Ruby 1.9 runtime)

### For RPG Maker VX Ace Projects

1. Open your project in **RPG Maker VX Ace**.
2. Press **F11** to open the Script Editor.
3. Add a new script slot under `▼ Materials` and above `▼ Main`.
4. Copy and paste the contents of `build/BetterBattleOrientation_FULL.rb`.
5. Apply and save your project.

For modular installation (picking only specific features), see [docs/installation.md](docs/installation.md).

### From Source (Development)

```bash
git clone https://github.com/devil-doll-entertainment/betterbattleorientation.git
cd betterbattleorientation

just install
just check
```

## Usage

### Default Behavior

Once installed, BetterBattleOrientation operates automatically during all standard battles without extra configuration. Actors will appear on the left in formation using their database map character sprite.

### Optional Configuration

Every module features a clearly marked configuration block at the top of the script. For example, to adjust formation coordinates:

```ruby
module BBO
  module Layout
    ACTOR_BASE_X    = 110  # Horizontal position of lead actor
    ACTOR_BASE_Y    = 150  # Vertical position of lead actor
    ACTOR_STEP_X    = 16   # Diagonal horizontal step per actor
    ACTOR_SPACING_Y = 54   # Vertical spacing between actors
  end
end
```

To assign a custom static battler image to an actor instead of their map sprite, add this tag to the actor's **Note** box in the database:

```text
<bbo_battler: WarriorBattler>
```

For complete instructions on configuring troops, positioning enemies, and setting up battlebacks, see [docs/database_setup.md](docs/database_setup.md).

## Architecture

```
betterbattleorientation/
├── build/       # Consolidated distribution script (BetterBattleOrientation_FULL.rb)
├── docs/        # Guides: installation, database setup, module overview, compatibility
├── src/         # Modular source files (Core, UI, Layouts, Motion, Effects)
├── test/        # Automated headless RGSS3 test suite
└── Justfile     # Language-independent task runner surface
```

For a detailed breakdown of each module, see [docs/module_overview.md](docs/module_overview.md). For database configuration, see [docs/database_setup.md](docs/database_setup.md).

## Contributing

Contributions are accepted. See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

Before contributing, read the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  <strong>BetterBattleOrientation</strong> — A Devil Doll Entertainment Release<br>
  <em>&copy; 2026 Sxnnyside Project</em>
</p>
