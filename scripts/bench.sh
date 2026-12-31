#!/usr/bin/env bash
set -Eeuo pipefail

# Compare cURL (fetch only) with Bloody Web Clipper (fetch + extraction + render).
# Requires: bash, curl, GNU time, awk, sort, grep, mktemp

usage() {
    echo "Usage: $0 <URL> [iterations]"
    echo "Example: $0 https://example.com 5"
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage
    exit 1
fi

URL="$1"
ITERATIONS="${2:-5}"
CLIP="${CLIP:-./clip}"

if ! [[ "$ITERATIONS" =~ ^[1-9][0-9]*$ ]]; then
    echo "Error: iterations must be a positive integer." >&2
    exit 1
fi

for cmd in curl awk sort grep mktemp; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "Error: $cmd is required." >&2
        exit 1
    }
done

TIME_BIN=""

for candidate in gtime /usr/bin/time; do
    if command -v "$candidate" >/dev/null 2>&1 &&
       "$candidate" --version 2>&1 | grep -q GNU; then
        TIME_BIN="$(command -v "$candidate")"
        break
    fi
done

if [[ -z "$TIME_BIN" ]]; then
    echo "Error: GNU time is required." >&2
    echo "Install with: sudo apt install time"
    echo "Or on macOS: brew install gnu-time" >&2
    exit 1
fi

if [[ ! -x "$CLIP" ]]; then
    echo "Error: cannot execute $CLIP" >&2
    echo "Build the project first with: make" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

CURL_TIMES="$TMP_DIR/curl-times"
CURL_MEMORY="$TMP_DIR/curl-memory"
CLIP_TIMES="$TMP_DIR/clip-times"
CLIP_MEMORY="$TMP_DIR/clip-memory"
CURL_SIZES="$TMP_DIR/curl-sizes"

: > "$CURL_TIMES"
: > "$CURL_MEMORY"
: > "$CLIP_TIMES"
: > "$CLIP_MEMORY"
: > "$CURL_SIZES"

median() {
    sort -n "$1" | awk '
        { values[NR] = $1 }
        END {
            if (NR == 0) exit 1
            if (NR % 2) {
                print values[(NR + 1) / 2]
            } else {
                printf "%.3f\n", (values[NR / 2] + values[NR / 2 + 1]) / 2
            }
        }
    '
}

echo "Benchmarking: $URL"
echo "Iterations:   $ITERATIONS"
echo

for ((i = 1; i <= ITERATIONS; i++)); do
    printf 'Run %d/%d: ' "$i" "$ITERATIONS"

    # cURL: fetch only
    if "$TIME_BIN" -f '%e %M' \
        -o "$TMP_DIR/curl-time" \
        curl -sS -L --fail \
            --connect-timeout 15 \
            --max-time 90 \
            -o "$TMP_DIR/curl-body" \
            -w '%{http_code} %{url_effective} %{size_download}\n' \
            "$URL" \
        > "$TMP_DIR/curl-info" \
        2> "$TMP_DIR/curl-stderr"; then

        read -r elapsed memory < "$TMP_DIR/curl-time"
        read -r status final_url size < "$TMP_DIR/curl-info"

        [[ -n "${elapsed:-}" && -n "${memory:-}" ]] || {
            echo "Error: missing cURL timing data." >&2
            exit 1
        }

        echo "$elapsed" >> "$CURL_TIMES"
        echo "$memory" >> "$CURL_MEMORY"
        echo "$size" >> "$CURL_SIZES"

        printf 'curl %ss / %s KB | HTTP %s / %s bytes\n' \
            "$elapsed" "$memory" "$status" "$size"

        if [[ "$i" -eq 1 ]]; then
            echo "  Final URL: $final_url"
        fi
    else
        echo "cURL failed."
        cat "$TMP_DIR/curl-stderr" >&2
        exit 1
    fi

    # Bloody Web Clipper: fetch + extract + render
    if "$TIME_BIN" -f '%e %M' \
        -o "$TMP_DIR/clip-time" \
        "$CLIP" --stdout -- "$URL" \
        > /dev/null \
        2> "$TMP_DIR/clip-stderr"; then

        read -r elapsed memory < "$TMP_DIR/clip-time"

        [[ -n "${elapsed:-}" && -n "${memory:-}" ]] || {
            echo "Error: missing clip timing data." >&2
            exit 1
        }

        echo "$elapsed" >> "$CLIP_TIMES"
        echo "$memory" >> "$CLIP_MEMORY"

        printf 'clip %ss / %s KB\n' "$elapsed" "$memory"
    else
        echo "Bloody Web Clipper failed."
        cat "$TMP_DIR/clip-stderr" >&2
        exit 1
    fi
done

echo
echo "=============================================="
echo "              MEDIAN RESULTS"
echo "=============================================="

printf "%-24s %12s %14s\n" "Metric" "cURL" "clip"
printf "%-24s %12s %14s\n" "------------------------" "------------" "--------------"

CURL_LATENCY="$(median "$CURL_TIMES")"
CLIP_LATENCY="$(median "$CLIP_TIMES")"
CURL_RSS="$(median "$CURL_MEMORY")"
CLIP_RSS="$(median "$CLIP_MEMORY")"
CURL_SIZE="$(median "$CURL_SIZES")"

printf "%-24s %11ss %13ss\n" "Wall-clock time" "$CURL_LATENCY" "$CLIP_LATENCY"
printf "%-24s %11s KB %13s KB\n" "Peak memory (RSS)" "$CURL_RSS" "$CLIP_RSS"
printf "%-24s %11s bytes\n" "Downloaded response" "$CURL_SIZE"

echo "=============================================="
echo
echo "Notes:"
echo "- cURL measures downloading the page only."
echo "- clip measures downloading, extracting, and rendering Markdown."
echo "- RSS is GNU time's maximum resident set size."
echo "- cURL follows redirects and has a 90-second total timeout."
echo "- Downloaded size is cURL's response body size, not clip's."