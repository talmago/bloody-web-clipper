# Security

Treat URLs, HTML, metadata, and extracted content as untrusted.

- Fetching is HTTP/HTTPS only. Credentials in URLs are rejected.
- Private, loopback, link-local, and similar destinations are refused (`allow_private_ips: false`).
- TLS uses Blood's unaudited `tls.Unaudited` stack and is **not production-grade**.
- The extractor is a limited tag walk, not a HTML5 parser. Scripts are not executed.
- Image downloads use the same SSRF checks as page fetches and are size-capped.
- Optional AI sends extracted text to the configured provider only when `--ai` is set. Keys are read from the provider environment variable (`OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, or `DEEPSEEK_API_KEY`). The CLI prints the provider host (never the key) unless `--quiet`.
