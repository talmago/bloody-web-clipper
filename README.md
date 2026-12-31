# Bloody Web Clipper

Turn a URL into a clean Markdown file you can keep, search, and edit.

Bloody Web Clipper is a standalone web clipper inspired by the [Obsidian Web Clipper](https://obsidian.md/clipper) browser extension. 

It fetches web pages, extracts their main article content and metadata, and saves them as portable Markdown files with YAML frontmatter.

The project is written in [Blood](https://blood-lang.org/). Blood is still pre-alpha, and its TLS stack is unaudited. **Treat this as experimental software.**

## Features

- 📝 Save web content as clean Markdown with YAML frontmatter
- 📄 Extract article content from web pages
- 🎯 Choose between article, full-page, selection, and automatic extraction
- 🖼️ Preserve links, images, media, embeds, and tables
- 🏷️ Extract page metadata and structured data, including JSON-LD and Schema.org
- 🧩 Customize output with CSS selectors and Markdown templates
- 🤖 Generate AI summaries and enrich extracted content (opt-in)

## Quick start

### Build & Installation

Build the project using `make`:

```sh
make
```

This produces the `clip` executable in the project directory. Run it with `./clip`, or add it to your `PATH` to invoke it as `clip`.

### Command Line Usage

#### Clip a web page

Pass a public page URL to extract its article content and save it as Markdown. By default, clips are saved in `./clips/`.

```sh
./clip -- https://example.com
```

#### Print Markdown to stdout

Use `--stdout` to print the extracted Markdown directly to the terminal instead of saving a file.

```sh
./clip --stdout https://example.com
```

You can inspect a page's extraction results and planned output without writing files:

```sh
./clip inspect https://example.com
```

#### Download images

Images are preserved as references to their original URLs by default. Use `--images download` to download them alongside the Markdown file in an `assets/` directory.

```sh
./clip --images download --output ~/Clips https://example.com
```

#### Clip multiple URLs

Use `--file` to read URLs from a text file, with one URL per line. Blank lines and lines beginning with `#` are ignored.

```sh
./clip --file urls.txt
```

#### Generate AI summaries

AI features are opt-in. Enable them with `--ai` and select a task with `--ai-task`. Set the appropriate provider API key in your environment:

- `OPENAI_API_KEY`
- `ANTHROPIC_API_KEY`
- `DEEPSEEK_API_KEY`

For example, to generate a summary:

```sh
./clip --ai --ai-task summary https://example.com
```

### Publisher-specific selectors

The following CSS selectors can help target article content and exclude unrelated page elements on common publishing websites. They are starting points and may need adjustment as website layouts change.

| Website | Command line options |
| --- | --- |
| ZeroHedge | `--selector .zh-node-body --exclude-selector .zh-comments-block` |
| The New York Times | `--selector 'section[name=articleBody]'` |
| The Guardian | `--selector .article-body-commercial-selector --exclude-selector .element--supporting` |
| AP News | `--selector .RichTextStoryBody --exclude-selector .Enhancement` |
| NPR | `--selector .storytext --exclude-selector .ad --exclude-selector .related-items` |
| CNN | `--selector .article__content --exclude-selector .ad --exclude-selector .related-content` |
| Substack | `--selector .markup --exclude-selector .subscription-widget-wrap` |

**Notes:**
- Selectors are suggestions, not guaranteed rules; website layouts can change.
- Exclusion selectors are optional and can be repeated.
- Use `--stdout` to check the extracted content before saving it.

### Options

| Option | Default | Description |
| --- | --- | --- |
| `--` | | End of options (GNU/Linux). Remaining arguments are URLs. |
| `URL` | | Page to clip. You can pass more than one. `inspect URL` prints diagnostics and writes nothing. |
| `--file FILE` | | A file of URLs, one per line. |
| `--output DIR` | `clips` | Where to write clips. |
| `--stdout` | off | Print Markdown. Does not download images. |
| `--overwrite` | off | Replace a clip that already exists. |
| `--dry-run` | off | Show what would be written; do not write files. |
| `--verbose` / `--quiet` | | Extra diagnostics, or silence `Wrote` and AI notices. |
| `--format` | `markdown` | Output format (`markdown` only). |
| `--timeout MS` | `20000` | HTTP timeout in milliseconds. |
| `--user-agent UA` | `bloody-web-clipper/0.1.0` | Request User-Agent. |
| `--filename TEMPLATE` | from the title | Filename using `{{var}}` placeholders. |
| `--template FILE` | | Custom Markdown template. |
| `--template-vars` | | List template variable names and exit. |
| `--content MODE` | `article` | `article`, `full-page`, `selection`, or `auto`. |
| `--selector CSS` | | Start from this element: tag, `#id`, `.class`, or `[attr=value]`. |
| `--include-selector CSS` | | Keep matching elements. Repeatable. |
| `--exclude-selector CSS` | | Drop matching elements. Repeatable. |
| `--no-reader-mode` | off | Keep site chrome in article mode. |
| `--keep-comments` | off | Keep comment sections when we can spot them. |
| `--keep-navigation` | off | Keep site navigation. |
| `--links MODE` | `inline` | `inline`, `appendix`, or `none`. |
| `--link-targets MODE` | `all` | `all`, `external`, `internal`, or `none`. |
| `--link-metadata` | off | Keep link title, rel, and type when the page has them. |
| `--fetch-linked-pages` | off | Fetch allowed article links and append titles. |
| `--selection TEXT` | | Clip this HTML or text instead of the whole page. |
| `--selection-file FILE` | | Read that selection from a file. |
| `--images MODE` | `reference` | `reference`, `download`, or `none`. |
| `--image-min-width PX` | `0` | Skip images whose HTML `width` is smaller. |
| `--no-image-alt` | off | Drop alt text (it is kept by default). |
| `--videos MODE` | `reference` | `reference` or `none`. |
| `--audio MODE` | `reference` | `reference`, `download`, or `none`. |
| `--embeds MODE` | `reference` | `reference`, `placeholder`, or `none`. |
| `--media-dir NAME` | `assets` | Folder name for downloaded images. |
| `--max-media-count N` | `20` | Max number of images to download. |
| `--image-max-size BYTES` | `2000000` | Max size of one downloaded image. |
| `--tables MODE` | `preserve` | `preserve` or `none`. |
| `--table-format FORMAT` | `markdown` | `markdown` or `html`. |
| `--no-structured-data` | off | Skip JSON-LD (it is used by default). |
| `--no-meta-tags` | off | Skip HTML meta / Open Graph / Twitter tags. |
| `--microdata` | off | Fill empty fields from `itemprop` / RDFa `property`. |
| `--no-metadata` | off | Keep provenance in YAML; skip extra metadata fills. |
| `--frontmatter` | `yaml` | `yaml` or `none`. |
| `--raw-html MODE` | `none` | `none` or `sidecar`. |
| `--save-extraction-json` | off | Write a JSON sidecar of found fields. |
| `--source-snapshot` | off | Write source HTML plus URL notes. |
| `--ai` | off | Send the clip to an AI provider. |
| `--ai-provider NAME` | OpenAI | `openai`, `anthropic`, `deepseek`, `responses`, or a base URL. |
| `--ai-model MODEL` | `gpt-4o-mini` | Model name. |
| `--ai-task TASK` | `summary` | `summary`, `metadata`, or `extract`. |
| `--ai-prompt FILE` | | Extra instructions from a file. |
| `--ai-output PLACE` | `append` | `append`, `frontmatter`, or `sidecar`. |
| `--ai-budget N` | `2000` | Max prompt size / completion tokens. |
| `--help` | | Show help. |
| `--version` | | Show version. |

## Development

Install Blood from [blood-lang.org](https://blood-lang.org/). This repository expects version **0.0.28** (`make version`).

Run the full default development pipeline with:

```sh
make
```

This runs check, tests, and build in sequence. Run `make help` to list the available targets. You can also run individual steps:

```sh
make check
make test
make lint
make build
```

Lint settings live in `blood-lint.json`. Tests should use the HTML files in `tests/fixtures/` so they can run offline. `make clean` removes the built `./clip` binary.

To use this as a library from another Blood package:

```sh
blood pkg add github:owner/bloody-web-clipper@v0.1.0
```

Call `clip(url, ClipOptions.defaults())`. The caller must provide an HTTP client (live or stub), a clock, and an environment.

If you are a coding agent, start with [AGENTS.md](AGENTS.md) and [`.agents/skills/blood/SKILL.md`](.agents/skills/blood/SKILL.md).

## Architecture

Bloody Web Clipper is built around a reusable Blood library. The `clip` command-line interface is a thin wrapper: it parses command-line arguments into clipping options and delegates the actual work to the library.

The clipping pipeline follows a simple flow:

```mermaid
flowchart TD
    URL[Input URL] --> Fetch[Fetch web page]
    Fetch --> Extract[Extract article content]
    Extract --> Enrich[Enrich extracted content]
    Enrich --> Transform[Transform and render]
    Transform --> Output[Markdown + YAML frontmatter]

    subgraph Enrichment
        Metadata[Metadata and structured data]
        Media[Images, audio and video]
        Tables[Tables and embeds]
    end

    Enrich --- Metadata
    Enrich --- Media
    Enrich --- Tables

    Transform --- Templates[Templates]
    Transform --- AI[Optional AI processing]
```

The library handles fetching, article extraction, metadata, media, tables, and Markdown generation. AI processing is optional and disabled by default.

Fetching is restricted to public HTTP and HTTPS destinations. Requests to private addresses are rejected.

**Extraction note:** The current implementation uses HTML tag scanning for content extraction. It is not a full HTML5 parser and does not implement Mozilla Readability.

For the detailed design, implementation decisions, and error handling, see [ARCHITECTURE.md](ARCHITECTURE.md).

## Project structure

```text
.
├── package.blood
├── blood-lint.json
├── src/
│   ├── web_clipper.blood      # public API
│   ├── cli.blood              # clip command
│   ├── http.blood             # fetching, URL checks, response types
│   ├── html.blood             # HTML tags, traversal, and selectors
│   ├── article.blood          # article and selection extraction
│   ├── media.blood
│   ├── tables.blood
│   ├── metadata.blood         # JSON-LD and metadata extraction
│   ├── markdown.blood
│   ├── template.blood
│   └── ai.blood
└── tests/
    ├── *_tests.blood
    └── fixtures/
```

## Security

See [SECURITY.md](SECURITY.md). Treat every URL and HTML page as untrusted. Only public HTTP and HTTPS are fetched. API keys come from the environment, never from command-line flags. AI is off unless you pass `--ai`.

## License

[MIT](LICENSE).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Keep changes focused. The public API belongs in `src/web_clipper.blood`; keep the CLI thin. Run check, test, lint, and build before you open a change.
