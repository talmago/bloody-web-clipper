# Agent Instructions

## Before working
- Read `ARCHITECTURE.md` before making project changes.
- Read and follow `.agents/skills/blood/SKILL.md` when working with Blood.
- Inspect the existing code and tests before modifying anything.
- Build on the existing project; do not replace the scaffold unnecessarily.

## Project structure
- Keep `src/` organized using idiomatic Blood conventions.
- Separate the CLI, public library API, and internal implementation where appropriate.
- Keep modules focused and organized by responsibility.
- Keep tests and fixtures outside `src/`.
- Avoid unnecessary abstractions, duplicated code, and empty placeholder modules.
- Update imports and tests when moving or renaming files.

## Development
- Work incrementally against `ARCHITECTURE.md`. Keep the project in Blood and use direct HTTP fetching; do not add browser-extension or captured-page input paths.
- Add tests for implemented functionality, preferring offline fixtures.
- Run the relevant Blood checks, tests, lint, and build after changes. `blood lint` uses `blood-lint.json` at the repo root.
- Update documentation when architecture or behavior changes.
- Report changed files, actual verification results, and known limitations.
- Never claim that a command or test passed unless it was actually run.
