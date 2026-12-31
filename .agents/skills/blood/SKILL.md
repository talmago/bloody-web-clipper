---
name: blood
description: Use when initializing, implementing, testing, or debugging bloody-web-clipper in Blood.
---

# Blood development

Blood is pre-alpha and changes rapidly. The installed toolchain is authoritative.

1. Run `blood --version`.
2. Read the official skill available with the installed toolchain.
3. If needed, consult the upstream skill: https://github.com/anomalyco/blood/blob/dev/skills/blood/SKILL.md
4. Verify examples, syntax, and APIs against the installed compiler.

Use the current `blood new` workflow. Do not invent manifest syntax. Follow the official skill's package discovery, API inspection, and dependency verification workflow.

Prefer mature libraries and verified native integrations through Blood FFI. Do not introduce Node.js, Python, sidecars, or helper executables. Do not write a custom HTML5 parser or a Readability-equivalent extraction engine.

Keep fetching, parsing, extraction, and rendering modular and replaceable. Never disable TLS verification or interpolate URLs into shell commands.

Implement one vertical slice at a time. Add offline tests. Run the relevant check, test, lint, and build commands.

Report the exact toolchain version, commands actually run, test results, and known limitations. Never claim unexecuted tests passed.