# Performance Profiling and Optimization Plan

## 1. Background and Current Findings

The initial performance benchmark compares the `clip` executable with cURL using the same ZeroHedge article URL.

The benchmark is implemented in `scripts/bench.sh`.

### Current benchmark results

- Target: ZeroHedge article
- Iterations: 5
- Downloaded HTML size (cURL): 103,626 bytes

| Metric | cURL | clip |
|---|---:|---:|
| Median wall-clock time | 0.07 s | 0.22 s |
| Peak RSS | 4,704 KB | 19,808 KB |

### Observations

- `clip` takes approximately 3.1 times longer than cURL.
- `clip` uses approximately 4.2 times more peak memory.
- The downloaded document is approximately 101 KB.
- `clip` performance is consistent across repeated runs.
- The first run is only slightly slower than subsequent runs.

The latency is reasonable given that `clip` performs additional processing. The memory footprint is more concerning and deserves investigation.

These measurements are process-level measurements. RSS includes the Blood runtime, HTTP client, loaded libraries, downloaded content, extraction structures, and rendering allocations.

The current benchmark verifies cURL's response size and final URL, but does not independently verify that `clip` receives identical response bytes.

## 2. Objectives

Determine:

1. The baseline memory footprint and startup cost of a minimal Blood executable.
2. The memory and latency overhead of the Blood HTTP client.
3. The additional cost of HTML scanning and article extraction.
4. The additional cost of metadata extraction and Markdown rendering.
5. Whether unnecessary allocations, string copies, or retained buffers contribute to memory usage.
6. How memory and execution time scale with document size and complexity.

The primary investigation target is memory consumption. Latency is a secondary target.

## 3. Execution Plan

### Phase 1 — Establish the Blood Runtime Baseline

Build a minimal Blood executable that performs no meaningful work.

Measure:

- Process startup time.
- Peak resident memory (RSS).
- Memory after initialization, where measurable.

Compare these measurements with the existing `clip` executable.

**Expected outcome:** Establish the minimum memory and startup cost of a Blood executable.

### Phase 2 — Isolate HTTP Fetching

Create a minimal Blood benchmark executable or internal benchmark entry point that:

1. Accepts a URL.
2. Performs an HTTP GET using the same HTTP implementation as `clip`.
3. Reads the response.
4. Discards the response without HTML extraction or Markdown rendering.

Measure:

- HTTP request latency.
- Response size.
- Peak RSS.

Compare the results with cURL.

**Expected outcome:** Determine how much overhead comes from the Blood HTTP implementation and response buffering.

### Phase 3 — Isolate HTML Extraction

Use saved HTML fixtures to perform repeatable offline measurements.

Measure the following stages separately where practical:

- Loading the HTML.
- HTML scanning.
- Article content extraction.
- Metadata extraction.
- Construction of the extracted page representation.

Record execution time and memory usage.

**Expected outcome:** Identify the memory and processing cost of HTML extraction.

### Phase 4 — Isolate Markdown Rendering

Use an already-extracted page representation as input.

Measure:

- Markdown generation.
- YAML frontmatter generation.
- Template processing.
- Final output generation.

Inspect string construction and intermediate allocations.

**Expected outcome:** Determine whether Markdown rendering or output generation introduces significant overhead.

### Phase 5 — Investigate Allocations and Memory Retention

Inspect the implementation for:

- Repeated copies of the original HTML.
- Unnecessary string conversions.
- Duplicate intermediate representations.
- Buffers retained longer than necessary.
- Repeated concatenation of large strings.
- Duplicate parsing or metadata extraction.
- Unnecessary temporary collections and objects.
- Data retained after its last use.

Prioritize findings supported by measurements.

**Expected outcome:** Identify concrete implementation causes of excessive memory consumption.

### Phase 6 — Benchmark Different Document Sizes

Create controlled offline HTML fixtures with different sizes and complexity.

| Fixture | Approximate size |
|---|---:|
| Small page | 10 KB |
| Medium article | 100 KB |
| Large article | 500 KB |
| Complex page | 1–2 MB |

Include representative content such as:

- Headings and paragraphs.
- Lists and blockquotes.
- Links and images.
- Tables.
- Metadata and structured data.
- Nested HTML structures.

Measure peak RSS and execution time for each fixture.

**Expected outcome:** Understand fixed runtime overhead versus memory that grows with document size and extraction complexity.

### Phase 7 — Optimize and Verify

Only after identifying the causes:

- Reduce unnecessary allocations and copies.
- Improve buffer handling.
- Release intermediate data as soon as practical.
- Avoid duplicate extraction work.
- Reduce unnecessary string concatenation.
- Avoid retaining unused response and extraction data.

After each optimization:

1. Run the relevant offline tests.
2. Run the project checks, lint, and build.
3. Re-run the performance benchmarks.
4. Compare results against the original baseline.
5. Confirm that extraction quality and output correctness have not regressed.

**Expected outcome:** Reduce memory consumption and execution time without compromising correctness or maintainability.

## 4. Benchmarking Methodology

Use `scripts/bench.sh` as the existing end-to-end benchmark.

For subsequent measurements:

- Use the same Blood compiler and build configuration.
- Use identical input documents wherever possible.
- Separate network latency from local processing.
- Run at least 10 iterations for final comparisons.
- Report medians rather than relying on individual runs.
- Distinguish cold-start and repeated-run measurements.
- Measure peak RSS consistently using GNU time.
- Record document size and output size.
- Keep benchmark inputs and conditions consistent.
- Do not treat cURL's fetch-only workload and `clip`'s complete clipping pipeline as equivalent workloads.

Where possible, use saved HTML fixtures to eliminate network variability.

## 5. Initial Performance Goals

These are preliminary investigation targets, not guaranteed acceptance criteria.

| Metric | Current baseline | Initial target |
|---|---:|---:|
| Peak RSS | ~19.3 MB | Below 12 MB |
| End-to-end latency | ~220 ms | Below 200 ms |

Prioritize reducing memory consumption while preserving the current latency and extraction quality.

Revise these targets after establishing the runtime and HTTP baselines.

## 6. Implementation Constraints

The investigation and resulting changes must preserve the project's architecture and design principles:

- Blood remains the application and library language.
- No Node.js, Python, sidecar processes, or external helper executables.
- Native compiled libraries through Blood FFI are acceptable when integration is verified.
- Do not introduce a custom HTML parser as a shortcut.
- Preserve the reusable library and thin CLI architecture.
- Avoid speculative rewrites and premature abstractions.
- Keep profiling utilities separate from the public clipping API.
- Do not optimize at the expense of extraction correctness or output quality.
- Do not claim performance improvements without repeatable measurements.

## 7. Initial Implementation Priority

Start with Phase 1 and Phase 2 only.

Establish three measurements:

1. Minimal Blood executable: runtime baseline.
2. Blood HTTP-only execution: HTTP implementation overhead.
3. Full `clip` execution: complete application overhead.

Use `scripts/bench.sh` to preserve and reproduce the existing end-to-end cURL-versus-clip baseline.

Do not proceed with broad optimization until these measurements establish where the additional memory consumption originates.

The central question is:

**Is the approximately 19 MB footprint primarily the cost of starting the Blood runtime, or does the clipping pipeline introduce substantial additional memory overhead?**

Answering that question will determine the next profiling and optimization priorities.
