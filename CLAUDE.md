# BetterBattleOrientation (BBO)

A modular lateral battle system enhancement for RPG Maker VX Ace (RGSS3 / Ruby 1.9).

## Repository Topology

- **Topology:** Monolithic
- **Architecture:** Single deployable Ruby/RGSS3 script library distributed both modularly (`src/`) and as a single-file build (`build/BetterBattleOrientation_FULL.rb`).

## Command Surface

All common workflows are orchestrated via `just`:

| Command | Purpose |
|---------|---------|
| `just install` | Install Ruby development gems via Bundler |
| `just dev` | Fast development test execution loop |
| `just build` | Deterministically assemble `build/BetterBattleOrientation_FULL.rb` |
| `just test` | Run automated test suite under `test/` |
| `just typecheck` | Strict Ruby syntax and warning verification (`ruby -cw`) |
| `just lint` | Run RuboCop static analysis |
| `just format` | Apply deterministic formatting and autocorrects |
| `just check` | Full automated quality gate (`format`, `lint`, `typecheck`, `test`, `build`) |
| `just clean` | Remove temporary caches and build artifacts |

## Directory Structure

```
betterbattleorientation/
├── .github/workflows/ci.yml # Automated CI pipeline running `just check`
├── .ruby-version            # Pinned Ruby version (3.3.1)
├── .rubocop.yml             # RuboCop configuration tuned for RGSS3 conventions
├── bin/
│   └── build.rb             # Deterministic concatenator and syntax validator
├── build/
│   └── BetterBattleOrientation_FULL.rb # Consolidated distribution artifact
├── docs/                    # Public documentation
├── src/
│   ├── BBO_Core.rb          # Core module, sprite lifecycle, note tags, aliasing
│   ├── BBO_UI_Base.rb       # Vertical status window and actor command positioning
│   ├── layouts/
│   │   ├── BBO_Layout_Sides.rb     # Stepped lateral formation calculations
│   │   └── BBO_Layout_Cinematic.rb # Idle breathing bob and depth offsets
│   ├── motion/
│   │   ├── BBO_Motion_Lite.rb      # Lerp movement smoothing
│   │   └── BBO_Motion_Advanced.rb  # Step-forward attack action & impact scale
│   └── effects/
│       ├── BBO_Effects_Basic.rb    # Selection highlight & dimming
│       └── BBO_Effects_Premium.rb  # Glow tint, enemy target zoom, damage shake
└── test/
    ├── test_helper.rb       # Headless RGSS3 mock environment & fixtures
    ├── test_bbo_core.rb     # Unit tests for Core, registry, and sprite factory
    ├── test_bbo_ui.rb       # Tests for status window and actor commands
    └── test_bbo_motion_and_effects.rb # Drift prevention, lerp, attack, and shake tests
```

## Technical Constraints & Conventions

1. **Target Engine:** RPG Maker VX Ace (RGSS3). Ruby 1.9 runtime semantics must be respected:
   - Do NOT use Ruby 2.0+ syntax in `src/` (e.g., keyword arguments, safe navigation `&.`, `Comparable#clamp`, `Integer#positive?`).
   - Use explicit `self.property = value` for RGSS3 property setters to avoid creating local variables.
2. **Safe Aliasing:** Always use `BBO.safe_alias(klass, new_name, old_name)` to prevent double-aliasing or `NameError` on reloaded scripts.
3. **Coordinates & Offsets:** Never mutate coordinates cumulatively in per-frame loops (`self.x += offset`). Always compute positions from base coordinates: `self.x = @battler.screen_x + offset`.
4. **Actor Sprites:** Vanilla VX Ace has no actor battler sprites. BBO dynamically manages `@actor_sprites` in `Spriteset_Battle` using `Cache.character` or `<bbo_battler: name>`.

## Quality Gate

Before submitting changes, ensure:
```bash
just check
```
passes with 0 offenses, 0 test failures, and clean build generation.
