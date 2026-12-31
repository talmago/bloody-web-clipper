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
| `URL` | | <ul><li>Clips the page; multiple URLs are accepted.</li><li>`inspect URL` prints diagnostics without writing files.</li></ul> |
| `--` | | Ends option parsing; remaining arguments are URLs (GNU/Linux). |
| `--file FILE` | | Reads URLs from a file, one per line. |
| `--output DIR` | `clips` | Sets the directory for saved clips. |
| `--stdout` | off | Prints Markdown to stdout; images are not downloaded. |
| `--overwrite` | off | Replaces an existing clip file. |
| `--dry-run` | off | Shows the write plan without creating files. |
| `--verbose` / `--quiet` | | <ul><li>`--verbose` prints extra diagnostics.</li><li>`--quiet` suppresses `Wrote` and AI notices.</li></ul> |
| `--format` | `markdown` | Selects the output format; currently only `markdown` is supported. |
| `--timeout MS` | `20000` | Sets the HTTP request timeout in milliseconds. |
| `--user-agent UA` | `bloody-web-clipper/0.1.0` | Sets the HTTP request User-Agent. |
| `--filename TEMPLATE` | from the title | Builds the filename from `{{var}}` placeholders. |
| `--template FILE` | | Uses a custom Markdown template. |
| `--template-vars` | | Lists template variable names and exits. |
| `--content MODE` | `article` | <ul><li>`article` extracts the main article.</li><li>`full-page` includes page sections beyond the article.</li><li>`selection` clips supplied HTML or text.</li><li>`auto` chooses article, then full-page if content is insufficient.</li></ul> |
| `--selector CSS` | | Sets the content root using a tag, `#id`, `.class`, or `[attr=value]` selector. |
| `--include-selector CSS` | | Keeps matching elements; repeatable. |
| `--exclude-selector CSS` | | Removes matching elements; repeatable. |
| `--no-reader-mode` | off | Keeps site chrome in article mode. |
| `--keep-comments` | off | Keeps detectable comment sections. |
| `--keep-navigation` | off | Keeps site navigation. |
| `--links MODE` | `inline` | <ul><li>`inline` keeps links in the content.</li><li>`appendix` lists links after the content.</li><li>`none` omits links.</li></ul> |
| `--link-targets MODE` | `all` | <ul><li>`all` keeps every link target.</li><li>`external` or `internal` keeps only that kind.</li><li>`none` removes link targets.</li></ul> |
| `--link-metadata` | off | Keeps available link title, rel, and type attributes. |
| `--fetch-linked-pages` | off | Fetches allowed article links and appends their titles. |
| `--selection TEXT` | | Clips supplied HTML or text instead of the full page. |
| `--selection-file FILE` | | Reads the HTML or text selection from a file. |
| `--images MODE` | `reference` | <ul><li>`reference` keeps remote image links.</li><li>`download` saves images locally.</li><li>`none` omits images.</li></ul> |
| `--image-min-width PX` | `0` | Skips images with a smaller HTML `width` attribute. |
| `--no-image-alt` | off | Omits image alt text, captions, and credits. |
| `--videos MODE` | `reference` | <ul><li>`reference` keeps video links; `none` omits them.</li></ul> |
| `--audio MODE` | `reference` | <ul><li>`reference` keeps audio links.</li><li>`download` saves audio locally.</li><li>`none` omits audio.</li></ul> |
| `--embeds MODE` | `reference` | <ul><li>`reference` keeps embed links.</li><li>`placeholder` writes `[embed: url]`.</li><li>`none` omits embeds.</li></ul> |
| `--media-dir NAME` | `assets` | Sets the folder for downloaded media. |
| `--max-media-count N` | `20` | Limits downloaded media and linked-page fetches. |
| `--image-max-size BYTES` | `2000000` | Limits the download size of each image. |
| `--tables MODE` | `preserve` | <ul><li>`preserve` keeps tables; `none` omits them.</li></ul> |
| `--table-format FORMAT` | `markdown` | <ul><li>`markdown` renders Markdown tables; `html` renders HTML tables.</li></ul> |
| `--no-structured-data` | off | Skips JSON-LD extraction (enabled by default). |
| `--no-meta-tags` | off | Skips HTML meta, Open Graph, and Twitter tags. |
| `--microdata` | off | Fills empty fields from `itemprop` and RDFa `property` values. |
| `--no-metadata` | off | Keeps provenance in YAML while skipping extra metadata fills. |
| `--frontmatter` | `yaml` | <ul><li>`yaml` includes frontmatter; `none` omits it.</li></ul> |
| `--raw-html MODE` | `none` | <ul><li>`none` skips raw HTML; `sidecar` saves it separately.</li></ul> |
| `--save-extraction-json` | off | Writes extracted fields to a JSON sidecar. |
| `--source-snapshot` | off | Writes source HTML with URL notes. |
| `--ai` | off | Sends the clip to the selected AI provider. |
| `--ai-provider NAME` | OpenAI | Selects `openai`, `anthropic`, `deepseek`, `responses`, or a custom base URL. |
| `--ai-model MODEL` | `gpt-4o-mini` | Selects the provider's model name. |
| `--ai-task TASK` | `summary` | <ul><li>`summary` summarizes the clip.</li><li>`metadata` enriches metadata.</li><li>`extract` performs structured extraction.</li></ul> |
| `--ai-prompt FILE` | | Adds instructions from a prompt file. |
| `--ai-output PLACE` | `append` | <ul><li>`append` adds AI output to the document.</li><li>`frontmatter` stores it in YAML.</li><li>`sidecar` saves it separately.</li></ul> |
| `--ai-budget N` | `2000` | Sets the prompt size and completion token limit. |
| `--help` | | Shows command help. |
| `--version` | | Shows the program version. |

## Development

Install Blood from [blood-lang.org](https://blood-lang.org/). This repository expects version **0.0.28** (`make version`).

Run the full default development pipeline with:

```sh
make
```

This runs check, tests, and build in sequence. 

Run `make help` to list the available targets. 

You can also run individual steps:

```sh
make check
make test
make lint
make build
```

Lint settings live in `blood-lint.json`. 

Tests should use the HTML files in `tests/fixtures/` so they can run offline. 

`make clean` removes the built `./clip` binary.

To use this as a library from another Blood package:

```sh
blood pkg add github:talmago/bloody-web-clipper@v0.1.0
```

Call `clip(url, ClipOptions.defaults())`. 

The caller must provide an HTTP client (live or stub), a clock, and an environment.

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
