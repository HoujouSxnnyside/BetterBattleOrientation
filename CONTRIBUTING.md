# Contributing to BetterBattleOrientation

Thank you for your interest in contributing to BetterBattleOrientation!

## How to Contribute

### Reporting Bugs

1. Check existing issues to avoid duplicates.
2. Open a new issue with a clear title and description.
3. Include steps to reproduce the bug.
4. Mention which modules you have installed and in what order.

### Suggesting Features

1. Open an issue with the tag `[Feature Request]`.
2. Describe the feature and how it fits the modular architecture.
3. Explain whether it should be a new module or an enhancement.

### Submitting Code

1. Fork the repository.
2. Create a new branch from `main` for your changes.
3. Follow the existing code style and VX Ace documentation conventions.
4. Make sure your code:
   - Uses safe aliasing (never overwrite base methods directly).
   - Stays within the `BBO` namespace.
   - Includes a full VX Ace-style header block.
   - Works independently if it is a new module.
5. Test your changes in RPG Maker VX Ace.
6. Submit a pull request with a clear description.

## Code Style

- Follow the VX Ace script documentation format (see existing scripts).
- Do **not** use Ruby YARD or RDoc style documentation.
- Keep configuration sections clearly marked and beginner-friendly.
- Use two-space indentation.
- Keep lines under 80 characters where practical.

## Module Guidelines

- Every new module must work without other optional modules installed.
- Every new module must check for `BBO::Core` before executing.
- Register all new modules using `BBO.register_module`.
- Alias base methods safely using unique prefixed method names.

## Code of Conduct

By participating in this project, you agree to abide by the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Questions?

Reach out at **support.sxnnyside@sxnnysideproject.com**.
