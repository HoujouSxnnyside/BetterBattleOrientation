# Changelog

All notable changes to **BetterBattleOrientation** are documented here.

This project follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

---

## [1.1.0] — 2026-09-11

### Added

- Native actor battler sprite pipeline in `Spriteset_Battle` using map character sprites (`Graphics/Characters/`).
- Idle stepping walking animation cycles for hero battler sprites.
- Support for dedicated battler graphics via database note tags (`<bbo_battler: filename>`).
- Automated headless RGSS3 test suite validating coordinate stability and action lifecycles.
- Task runner abstraction layer (`Justfile`) with automated quality gates and CI integration.

### Fixed

- Resolved fatal `TypeError: superclass mismatch` in `Window_BattleStatus` inheritance.
- Eliminated cumulative offset bugs (`self.x += offset`) in motion and damage shake routines to prevent sprite coordinate drift.
- Fixed UI overlap between `Window_ActorCommand` and the lateral status window.
- Updated `BBO.safe_alias` to reliably alias private Ruby methods like `initialize`.
- Centered enemy target zoom anchor origins.

---

## [1.0.0] — 2026-02-13

### Added

- Initial modular architecture with Core, UI, Layout, Motion, and Effects modules.
- Stepped lateral battle layout for RPG Maker VX Ace.
- Smooth linear interpolation (lerp) movement smoothing.
- Step-forward attack action animation and impact scaling.
- Active actor selection highlight and dimming.
- Target selection glow tint and enemy focus zoom.
- Consolidated single-file distribution script.

---

[Unreleased]: https://github.com/devil-doll-entertainment/betterbattleorientation/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/devil-doll-entertainment/betterbattleorientation/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/devil-doll-entertainment/betterbattleorientation/releases/tag/v1.0.0
