# bloody-web-clipper — Architecture

**Status:** Single Blood package (`package.blood` at the repo root, sources in `src/`). The `clip` CLI and reusable library implement fetching, tag-walk extraction, media, tables, JSON-LD, templates, batch `--file`, selection, optional multi-provider AI, inspect, dry-run, and optional sidecars. Extraction is a limited tag walk (not a HTML5 parser or Readability engine). HTTPS uses Blood's unaudited TLS stack; it is not production-grade.

**Language:** Blood  
**Interface:** CLI  
**Output:** Markdown + YAML frontmatter

## 1. Purpose

`bloody-web-clipper` is a standalone, local-first web clipping tool.

Its core workflow:

**URL in → fetch → extract → transform → Markdown out.**

It accepts a user-supplied URL, fetches the page through permitted public access, extracts useful content and metadata, applies configurable transformations, and produces durable local Markdown.

The project provides:

- A reusable Blood library containing the clipping functionality.
- One CLI application exposing the library's capabilities through command-line options.

The library must be independently usable and testable. The CLI is a thin interface over the library.

The project is inspired by Obsidian Web Clipper but does not depend on Obsidian or its file conventions.

## 2. Design Principles

- **Local-first:** No hosted service or database required.
- **Markdown-first:** Markdown is the canonical output.
- **Composable:** Features can be enabled, disabled, and configured independently.
- **Predictable:** Explicit options and deterministic output wherever practical.
- **Extensible:** New extraction and transformation capabilities should not require redesigning the core.
- **AI-optional:** AI is disabled by default and never required for ordinary clipping.
- **Provenance:** Preserve source URLs, attribution, and available publication metadata.
- **Reuse:** Prefer mature libraries and tools over implementing complex functionality from scratch.
- **Agent-friendly:** Keep the codebase, interfaces, documentation, and tests understandable to both developers and coding agents.

Do not introduce research workflows, knowledge graphs, article discovery, relevance scoring, or autonomous research agents. These belong to a possible future project.

## 3. Core Processing Pipeline

A clip operation follows this pipeline:

1. **Input:** Accept a URL and clipping options.
2. **Fetch:** Retrieve the permitted public resource.
3. **Extract:** Identify and extract the requested content.
4. **Normalize:** Convert extracted content into a consistent internal representation.
5. **Enrich:** Collect metadata, structured data, links, and media references. Optionally fetch linked documents.
6. **Transform:** Apply selectors, templates, and optional AI processing.
7. **Render:** Generate Markdown and YAML frontmatter.
8. **Write:** Save the Markdown and any requested assets or sidecars.

Keep these stages logically separate, but do not create abstractions without an actual implementation need.

```mermaid
flowchart LR
  Input[URL and CLI options] --> Fetch[Public HTTP fetch]
  Fetch --> Extract[HTML tag walk]
  Extract --> Page[Normalized Page]
  Page --> Enrich[Metadata, links, and media]
  Enrich --> Transform[Template and optional AI]
  Transform --> Render[Markdown and YAML]
  Render --> Output[Files or stdout]
```

## 4. Library Capabilities

The reusable Blood library owns the following capabilities.

### 4.1 Fetching

Support:

- HTTP and HTTPS.
- Redirect handling.
- Response headers and content-type detection.
- Configurable request timeout and user-agent.
- Clear errors for network failures, access denial, and unsupported content.
- Safe handling of untrusted URLs and responses.

Use Blood's `http` client (`allow_private_ips: false`, TLS via `tls.Unaudited`). Never disable TLS verification.

### 4.2 Content Extraction

Support these extraction modes:

- `article`: Main readable article content.
- `full-page`: Page content, including non-article sections.
- `selection`: User-provided HTML or text selection.
- `auto`: Choose the most appropriate extraction mode (article, then full-page on insufficient content).

Extraction supports:

- Main content and title detection.
- Reader-style chrome stripping in article mode (not Mozilla Readability).
- CSS selectors for custom extraction (subset: `tag`, `#id`, `.class`, `[attr=value]`).
- Inclusion and exclusion selectors. An explicit selector sets the content root; exclusion selectors remove matching content inside that root.
- Preservation of useful headings, paragraphs, lists, quotations, and code blocks.
- Optional retention of comments and navigation.

The extractor is a limited tag walk. It is not an HTML5 parser and not a Readability engine. It skips `script`, `style`, and `noscript` as raw-text elements so characters such as `<` in CSS do not hide the rest of the document. Selectors override the default root; they are not a reason to write a custom parser.

### 4.3 Metadata

Extract available information from:

- HTML title and description.
- Open Graph and Twitter metadata.
- Canonical URL.
- Author and publisher.
- Publication and modification dates.
- Language.
- JSON-LD and Schema.org (on by default; `--no-structured-data` skips it).
- Optional microdata / RDFa (`itemprop` / `property` on the tag walk; off by default).

Only include metadata that was actually found.

Preserve the originally submitted URL separately from redirect and canonical URLs.

`--no-meta-tags` skips HTML meta / OG / Twitter tags while still using `<title>` and canonical `<link>`. `--no-metadata` omits extra metadata from YAML (keeps provenance URLs, title, `clipped_at`, and `content_type`) and skips JSON-LD and microdata fills.

### 4.4 Links

Support:

- Inline links.
- Link appendix.
- No links.
- All, external-only, internal-only, or no link targets.
- Optional link metadata, including available title, rel, and type attributes.
- Optional fetch of linked documents (`--fetch-linked-pages`): GET each unique allowed `http(s)` href (same SSRF rules, capped by `--max-media-count`), take the HTML title, and append a `## Linked pages` section. Per-link failures are skipped.

Fetching linked pages is opt-in, not part of normal clipping.

Preserve original link destinations.

### 4.5 Media

Support:

- Images as remote references, downloaded local assets, or omitted.
- Image alt text, captions, and credits (`<figcaption>`).
- Optional image width filter (`--image-min-width`; uses the `width` attribute only; images without `width` are kept).
- Optional image size and count limits.
- Video and audio references. Audio may be downloaded. Video file download is out of scope.
- Embedded content as references, placeholders (`[embed: url]`), or omitted.

Use relative asset paths in generated Markdown when assets are downloaded.

Do not download media automatically unless requested.

Charts and infographics should be preserved as images. Do not invent or infer data from them.

### 4.6 Tables and Structured Content

- Preserve tables where possible.
- Support Markdown or HTML table rendering.
- Preserve code blocks, lists, quotations, and semantic headings.
- Avoid transformations that silently discard meaningful content.
- Provide readable HTML fallbacks when Markdown cannot faithfully represent a table.

### 4.7 Templates

Allow optional user-provided templates to control:

- Filename generation.
- Frontmatter fields.
- Markdown layout.
- Metadata inclusion.
- Content placement.

Templates are simple `{{var}}` substitution: deterministic and non-executable.

There is no mandatory configuration file. CLI options and optional template files are sufficient for ordinary use.

### 4.8 Highlights and Selection

The CLI accepts:

```text
--selection-file FILE
--selection TEXT
```

Do not attempt to infer browser selections from URL-only input.

### 4.9 Optional AI

AI features:

- Metadata enrichment (fills an empty description only; never overwrites existing fields).
- Summaries.
- Structured extraction.
- Custom prompt-based transformations.

Requirements:

- Disabled by default.
- Explicitly enabled by the user (`--ai`).
- Configurable provider and model.
- User-provided prompts.
- Configurable output placement (`append`, `frontmatter`, `sidecar`).
- Preserve original extracted content.
- Explain on stderr (unless `--quiet`) what content is sent and to which provider host. Do not log API keys.
- Make usage and potential cost clear (billed by the provider).
- Keep generated content distinguishable from source-derived content (`## AI {task}`, `ai_summary` / `ai.md`).

AI must never be invoked implicitly.

## 5. CLI Interface

The executable is `clip`.

```bash
clip [OPTION]... [--] [URL]...
clip [OPTION]... --file urls.txt
clip [OPTION]... [--] inspect [URL]...
clip --help
clip --version
```

A literal `--` ends option parsing (GNU/Linux). Operands after `--` are URLs even if they start with `-`. On a TTY, success lines are green and errors are red (`NO_COLOR` disables color; `FORCE_COLOR` forces it). Errors on stderr look like:

```text
error: not found
code: NotFound
url: https://example.org/missing
```

When `--ai` is on, stderr also prints provider-agnostic `AI usage: key=value ...` from the API `usage` object when present.

`clip inspect <URL>` fetches and extracts using the same options, prints diagnostics, and writes nothing. If Blood's CLI derive does not support subcommands, `inspect` is the first positional argument.

`clip <URL>` fetches a public HTTP(S) page with Blood's `http` client (`allow_private_ips: false`, TLS via `tls.Unaudited`). Extraction is a limited tag walk.

### 5.1 Output Options

| Option | Purpose | Default |
|---|---|---|
| `--output DIR` | Output directory | `./clips` |
| `--filename TEMPLATE` | Filename pattern | Sanitized title |
| `--format` | Output format (`markdown` only) | `markdown` |
| `--overwrite` | Replace existing clip | Off |
| `--dry-run` | Show plan without writing | Off |
| `--stdout` | Write Markdown to stdout | Off |
| `--verbose` / `--quiet` | Control diagnostics | Normal |
| `--timeout MS` | Request timeout | `20000` |
| `--user-agent UA` | HTTP User-Agent | `bloody-web-clipper/0.1.0` |

### 5.2 Extraction Options

| Option | Purpose | Default |
|---|---|---|
| `--content` | `article`, `full-page`, `selection`, `auto` | `article` |
| `--selector CSS` | Explicit content root | Automatic |
| `--include-selector CSS` | Include matching elements; repeatable | None |
| `--exclude-selector CSS` | Exclude matching elements; repeatable | None |
| `--no-reader-mode` | Disable chrome stripping in article mode | Off (reader-style on) |
| `--keep-comments` | Retain detectable comments | Off |
| `--keep-navigation` | Retain site navigation | Off |
| `--selection TEXT` | User-provided HTML or text | None |
| `--selection-file FILE` | Read selection from a file | None |

### 5.3 Link Options

| Option | Purpose | Default |
|---|---|---|
| `--links` | `inline`, `appendix`, `none` | `inline` |
| `--link-targets` | `all`, `external`, `internal`, `none` | `all` |
| `--link-metadata` | Preserve available link metadata | Off |
| `--fetch-linked-pages` | Fetch linked documents | Off |

### 5.4 Media Options

| Option | Purpose | Default |
|---|---|---|
| `--images` | `reference`, `download`, `none` | `reference` |
| `--image-min-width PX` | Ignore smaller images (`width` attribute) | 0 |
| `--image-max-size BYTES` | Maximum image download size | `2000000` |
| `--no-image-alt` | Omit image alt text, captions, and credits | Off (keep by default) |
| `--videos` | `reference`, `none` | `reference` |
| `--audio` | `reference`, `download`, `none` | `reference` |
| `--embeds` | `reference`, `placeholder`, `none` | `reference` |
| `--media-dir NAME` | Assets directory | `assets` |
| `--max-media-count N` | Maximum downloaded media items (also linked-page cap) | `20` |

### 5.5 Content and Metadata Options

| Option | Purpose | Default |
|---|---|---|
| `--tables` | `preserve`, `none` | `preserve` |
| `--table-format` | `markdown`, `html` | `markdown` |
| `--no-structured-data` | Skip JSON-LD / Schema.org | Off (extract by default) |
| `--no-meta-tags` | Skip HTML meta / OG / Twitter | Off (extract by default) |
| `--microdata` | Extract microdata / RDFa on the tag walk | Off |
| `--no-metadata` | Omit extra metadata from YAML; skip JSON-LD and microdata | Off (metadata on) |
| `--frontmatter` | `yaml`, `none` | `yaml` |
| `--template FILE` | Custom Markdown template | Built-in template |
| `--template-vars` | List available template variables | N/A |
| `--raw-html` | `none`, `sidecar` | `none` |
| `--save-extraction-json` | Save normalized extraction data | Off |
| `--source-snapshot` | Save source HTML plus URL notes | Off |

### 5.6 AI Options

```text
--ai
--ai-provider PROVIDER
--ai-model MODEL
--ai-task metadata|summary|extract
--ai-prompt FILE
--ai-output append|frontmatter|sidecar
--ai-budget VALUE
```

### 5.7 CLI Behavior

- Defaults produce a useful Markdown article without requiring configuration.
- Repeated selector options are supported.
- Existing files must not be overwritten unless explicitly requested.
- Batch processing reports individual URL failures without silently losing results.
- Errors distinguish network, access, extraction, and output failures.
- API credentials must not be exposed in command-line history or logs.
- The CLI exposes library capabilities rather than implementing them independently.
- `--quiet` wins over `--verbose`. `--stdout` forces `--images download` to `reference`.

## 6. Normalized Page Model

The library normalizes extracted content into `Page` for the renderer.

Fields include:

- Submitted URL, final URL, canonical URL.
- Title and description.
- Publisher and authors.
- Publication and modification timestamps.
- Language.
- Markdown body (not a separate block tree).
- Article links (for optional linked-page fetch).
- Images, audio URLs, captions.
- Tables (already rendered into the body).
- Useful metadata and structured data (`schema_type`).
- Extraction notes (for example `auto` fallback to full-page).
- Raw HTML (when a sidecar is requested).
- Clip timestamp.
- Optional AI text and task.

Keep this model as small as practical.

## 7. Markdown and OKF-style Output

Markdown is the canonical output format.

Aim for portable Markdown with YAML frontmatter and traceable source provenance. Treat this as OKF-inspired output; do not claim formal OKF specification compliance.

Example:

```yaml
---
title: "Article title"
source_url: "https://publisher.example/article"
final_url: "https://publisher.example/article"
canonical_url: "https://publisher.example/article"
publisher: "Publisher"
author:
  - "Author Name"
published_at: "2026-12-30T10:00:00Z"
clipped_at: "2026-12-30T16:00:00Z"
language: "en"
content_type: "article"
---
```

Only include metadata that was actually found.

Preserve the submitted URL even when redirects or canonical metadata identify a different URL.

The Markdown body should contain the extracted content, preserving its meaningful structure.

The renderer is responsible for:

- Preserving headings, paragraphs, lists, quotations, code, and other meaningful structure where practical.
- Keeping inline links in context by default.
- Supporting an appendix of article-body links or removing destinations when requested.
- Preserving image URLs, alternative text, captions, and credits.
- Using relative paths for downloaded assets.
- Preserving accessible tables and providing readable fallbacks.
- Correctly escaping Markdown and YAML content.
- Generating safe, stable filesystem names.
- Preventing accidental overwrites.

Do not use Obsidian-specific syntax.

Additional optional outputs:

- Downloaded media assets.
- Normalized extraction metadata in JSON.
- Raw HTML snapshot and source URL notes.
- AI-generated additions.

Suggested output:

```text
clips/
  article-title/
    article.md
    assets/
      image-001.jpg
```

Without downloaded assets, clips are `{slug}.md` in the output directory. Sidecars use `{slug}.html`, `{slug}.source.txt`, `{slug}.extract.json`, and `{slug}.ai.md`. With assets, those files live beside `article.md` in `{slug}/`.

Offline renderer tests should cover:

- Headings, paragraphs, and lists.
- Links and link modes.
- Images, captions, and attribution.
- Tables.
- Missing metadata.
- YAML escaping.
- Unsafe filenames.
- Overwrite behavior.
- Source provenance.
- Ensuring missing values are not invented.

Raw HTML snapshots are opt-in and subject to applicable rights and terms.

## 8. Access Restrictions and Failures

Never bypass paywalls, authentication, CAPTCHAs, robots restrictions, or other access controls. JavaScript/bot interstitials (for example Cloudflare "Just a moment…") are reported as `AccessDenied`; clip does not run page scripts or maintain browser sessions.

Distinguish these outcomes (`Error` variants):

- `PaywallOrLoginRequired`
- `AccessDenied`
- `InsufficientContent`
- `NotFound`
- `NetworkError`
- `ExtractionFailed`

Do not present a preview or partial extraction as a complete article. When `auto` falls back to full-page, record that in `extraction_notes` and surface it from `inspect` and `--verbose`.

## 9. Security and Reliability

Treat URLs, HTML, metadata, and extracted content as untrusted.

- Restrict fetching to HTTP and HTTPS.
- Reject localhost, private, loopback, link-local, multicast, and reserved destinations (Blood `http` client, `allow_private_ips: false`).
- Validate resolved IP addresses and redirect destinations to prevent SSRF (delegated to Blood `http`).
- Bound redirects, response size, media size, media count, and runtime.
- Never execute fetched scripts.
- Never send cookies or credentials by default.
- Never disable TLS certificate verification.
- Skip `script` / `style` / `noscript` during the tag walk (not a general HTML sanitizer).
- Do not interpolate untrusted URLs or filenames into shell commands.
- Sanitize output filenames and paths.
- Clearly identify partial extraction (`extraction_notes`) and failed extraction.
- Use Blood's HTTPS transport (`tls.Unaudited`) until a sufficiently audited stack is available.

Raw HTML snapshots should be opt-in.

## 10. Blood Implementation

Use Blood as the primary implementation language.

Expose clipping functionality through a reusable library (`src/web_clipper.blood`) and one CLI executable named `clip` (`src/cli.blood`) in the same package. Do not ship a second binary named after the package. Keep `package.blood` at the repository root.

Logical responsibilities include:

- CLI argument parsing and orchestration.
- Page fetching.
- Content extraction.
- Normalized page representation.
- Link handling.
- Media handling.
- Metadata extraction.
- Markdown and frontmatter rendering.
- Templates.
- Optional AI integration.

These are responsibilities, not a requirement to create a separate module for each one.

Follow the installed Blood toolchain and its development conventions. Use the `blood` development skill. Inspect available APIs and dependencies before relying on them.

The root `Makefile` provides `check`, `test`, `lint`, `build`, and sequential `verify` targets for local development.

Prefer mature, maintained libraries and tools for HTTP, HTML processing, content extraction, and Markdown conversion. This package uses Blood `http`, `tls`, and `html` (entity decoding). It does not vendor a Readability engine.

Do not invent package manifest syntax or APIs. Initialize and extend the project using the installed Blood toolchain and its supported conventions.

## 11. Browser and access controls

The project has no browser integration. Sites that serve a JS/bot interstitial (Cloudflare “Just a moment…”) may refuse direct fetches by `clip`; report `AccessDenied` and do not attempt to complete or evade the challenge.

## 12. Current behavior and limits

The project is in good shape when:

- It builds with the installed Blood toolchain.
- The `clip` CLI accepts HTTP(S) URLs and `--file` batches.
- Public pages are fetched with private destinations refused.
- Main article content, title, and source URL are extracted via the tag walk.
- Readable Markdown with YAML frontmatter is generated; existing files are not overwritten without `--overwrite`.
- Network, access, and extraction failures are distinguishable.
- Core behavior is tested using offline HTML fixtures and HTTP stubs.

Known limits:

- Tag-walk extraction, not HTML5 or Readability.
- CSS selectors are a small subset (no combinators).
- Image size filtering uses the HTML `width` attribute only.
- Video files are never downloaded.
- Microdata / RDFa is a best-effort tag-walk of `itemprop` / `property`, not a full graph.
- TLS is unaudited (`tls.Unaudited`).
- Cloudflare and similar checks are not completed or bypassed by `clip`.

No AI, database, or mandatory configuration file is required for ordinary clipping.
