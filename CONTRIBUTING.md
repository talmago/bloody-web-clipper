# Contributing

Blood is pre-alpha. Match the installed toolchain (`blood --version`) and do not invent package syntax.

Follow [AGENTS.md](AGENTS.md) when using coding agents.

## Workflow

1. Branch from the default branch with one concern.
2. Prefer offline HTML fixtures under `tests/fixtures/`.
3. Run the default development pipeline:

```sh
make
```

`make` runs `blood check`, `blood test`, and the `clip` build in sequence. Run `make lint` separately when you want lint checks; it reads [blood-lint.json](blood-lint.json) at the package root. Do not broaden that list without a concrete reason.

## Rules

- Keep the public library API in `src/web_clipper.blood` and the CLI thin.
- Use concise responsibility-based Blood file names (`html.blood`, `metadata.blood`, `article.blood`); keep tests outside `src/` as `*_tests.blood`.
- Do not bypass paywalls, authentication, CAPTCHAs, or access controls.
- Do not disable TLS verification or interpolate untrusted URLs into shell commands.
- API keys come from the environment, never from CLI flags or logs.
- AI stays off unless `--ai` is passed.
