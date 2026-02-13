# Changelog

All notable changes to BetterBattleOrientation will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-02-13

### Added

- **BBO Core** — Central module system with version tracking, module registry,
  toggle system, safe aliasing helpers, and compatibility checks.
- **BBO UI Base** — Reimagined `Window_BattleStatus` for lateral battle
  presentation with vertical actor list and configurable layout.
- **BBO Layout: Sides** — Places actor battler sprites on the left side of the
  battle screen with configurable base position and spacing.
- **BBO Layout: Cinematic** — Extends Sides layout with idle breathing
  animation, subtle offset movement, and optional camera offset.
- **BBO Motion: Lite** — Smooth linear interpolation (lerp) movement for
  battler sprites with configurable speed.
- **BBO Motion: Advanced** — Step-forward attack animation, smooth return,
  minor scale change on impact, and configurable easing.
- **BBO Effects: Basic** — Actor highlight on selection with opacity dimming
  for non-active battlers.
- **BBO Effects: Premium** — Selection glow effect, minor zoom on target, and
  damage emphasis animation.
- Full build file combining all modules in correct load order.
- Documentation: installation guide, module overview, and compatibility notes.
- Repository files: README, LICENSE (MIT), CONTRIBUTING, CODE_OF_CONDUCT,
  SECURITY, and CHANGELOG.
