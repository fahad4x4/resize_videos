#!/usr/bin/env bash
# Resize every video in the current folder, keeping the same names inside resized/.
# Author: Fahad ALGhathbar (فهد الغثبر) — MIT Licence
# Repository: https://github.com/fahad4x4/resize_videos

set -euo pipefail

VERSION="1.1.0"
PROG=${0##*/}

PERCENT=50
CRF=""
OUTDIR="resized"
FORCE=0
DRY_RUN=0
QUIET=0

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_OK=$'\033[0;32m'; C_WARN=$'\033[1;33m'; C_ERR=$'\033[0;31m'; C_N=$'\033[0m'
else
    C_OK=""; C_WARN=""; C_ERR=""; C_N=""
fi

note() { if (( QUIET == 0 )); then printf '%s\n' "$*"; fi; return 0; }
ok()   { if (( QUIET == 0 )); then printf '%s%s%s\n' "$C_OK" "$*" "$C_N"; fi; return 0; }
warn() { printf '%s%s%s\n' "$C_WARN" "$*" "$C_N" >&2; }
die()  { printf '%s%s%s\n' "$C_ERR" "$*" "$C_N" >&2; exit 1; }

usage() {
    cat <<EOF
${PROG} ${VERSION} — shrink the videos in this folder into $OUTDIR/

Usage: ${PROG} [options]

Options:
  -h, --help          show this help and exit
  -V, --version       show the version and exit
  -p, --percent N     scale to N% of the original size (default: 50)
  -c, --crf N         H.264 quality, lower is better and bigger (e.g. 23)
  -o, --out DIR       output folder (default: resized)
  -f, --force         overwrite files that already exist in the output folder
  -n, --dry-run       show what would be converted, change nothing
  -q, --quiet         print warnings and errors only

Audio is copied without re-encoding; if the audio codec cannot be stored in MP4
the file is retried with AAC. Files already in the output folder are skipped
unless --force is given.

Exit codes:
  0  every video was converted (or skipped)
  1  at least one video failed
  2  ffmpeg finished but reported a warning
EOF
}

while (( $# )); do
    case $1 in
        -h|--help)    usage; exit 0 ;;
        -V|--version) printf '%s %s\n' "$PROG" "$VERSION"; exit 0 ;;
        -p|--percent) [[ -n "${2:-}" ]] || die "--percent needs a number"; PERCENT=$2; shift ;;
        --percent=*)  PERCENT=${1#*=} ;;
        -c|--crf)     [[ -n "${2:-}" ]] || die "--crf needs a number"; CRF=$2; shift ;;
        --crf=*)      CRF=${1#*=} ;;
        -o|--out)     [[ -n "${2:-}" ]] || die "--out needs a folder"; OUTDIR=$2; shift ;;
        --out=*)      OUTDIR=${1#*=} ;;
        -f|--force)   FORCE=1 ;;
        -n|--dry-run) DRY_RUN=1 ;;
        -q|--quiet)   QUIET=1 ;;
        *)            die "Unknown option: $1 (try: $PROG --help)" ;;
    esac
    shift
done

if ! [[ "$PERCENT" =~ ^[0-9]+$ ]] || (( PERCENT < 1 || PERCENT > 99 )); then
    die "--percent must be a whole number between 1 and 99 (got: $PERCENT)"
fi
if [[ -n "$CRF" ]]; then
    if ! [[ "$CRF" =~ ^[0-9]+$ ]] || (( CRF > 51 )); then
        die "--crf must be a whole number between 0 and 51 (got: $CRF)"
    fi
fi

command -v ffmpeg > /dev/null 2>&1 || die "ffmpeg is not installed"

shopt -s nullglob nocaseglob
files=( *.mp4 )
if (( ${#files[@]} == 0 )); then
    die "No mp4 files found in this folder"
fi

factor=$(awk -v p="$PERCENT" 'BEGIN { printf "%.4f", p / 100 }')
# Both sides are forced to an even number, which H.264 requires.
scale_filter="scale=trunc(iw*${factor}/2)*2:trunc(ih*${factor}/2)*2"
(( DRY_RUN )) || mkdir -p "$OUTDIR"

size_of() { stat -c %s -- "$1" 2>/dev/null || echo 0; }
human()   {
    awk -v b="${1:-0}" 'BEGIN {
        if (b < 1048576) printf "%.0f KB", b / 1024
        else printf "%.1f MB", b / 1048576
    }'
}

if (( QUIET )); then
    progress=(-nostats)
else
    progress=(-stats)
fi

converted=0
skipped=0
failed=0
bytes_before=0
bytes_after=0

for file in "${files[@]}"; do
    out="$OUTDIR/$file"
    if [[ -e "$out" ]] && (( FORCE == 0 )); then
        note "Skipping $file (already in $OUTDIR/, use --force to redo)"
        skipped=$(( skipped + 1 ))
        continue
    fi

    note "Resizing $file -> $out (${PERCENT}%)"
    if (( DRY_RUN )); then
        note "  would run: ffmpeg -i \"$file\" -vf \"$scale_filter\" \"$out\""
        continue
    fi

    args=(-nostdin -loglevel error "${progress[@]}" -y -i "$file" -vf "$scale_filter" -c:a copy -movflags +faststart)
    [[ -n "$CRF" ]] && args+=(-crf "$CRF")
    args+=("$out")

    if ffmpeg "${args[@]}"; then
        converted=$(( converted + 1 ))
        bytes_before=$(( bytes_before + $(size_of "$file") ))
        bytes_after=$(( bytes_after + $(size_of "$out") ))
        ok "OK: $file ($(human "$(size_of "$file")") -> $(human "$(size_of "$out")"))"
        continue
    fi

    # Audio streams such as Opus cannot be copied into MP4; retry with AAC.
    warn "Copying the audio stream failed for $file; retrying with AAC."
    args=(-nostdin -loglevel error "${progress[@]}" -y -i "$file" -vf "$scale_filter" -c:a aac -movflags +faststart)
    [[ -n "$CRF" ]] && args+=(-crf "$CRF")
    args+=("$out")

    if ffmpeg "${args[@]}"; then
        converted=$(( converted + 1 ))
        bytes_before=$(( bytes_before + $(size_of "$file") ))
        bytes_after=$(( bytes_after + $(size_of "$out") ))
        ok "OK: $file ($(human "$(size_of "$file")") -> $(human "$(size_of "$out")"))"
    else
        warn "Failed: $file"
        rm -f -- "$out"
        failed=$(( failed + 1 ))
    fi
done

note ""
if (( DRY_RUN )); then
    ok "Dry run finished: nothing was written."
    exit 0
fi

if (( converted > 0 )); then
    saved=$(awk -v a="$bytes_before" -v b="$bytes_after" 'BEGIN { if (a > 0) printf "%.0f", (1 - b / a) * 100; else print 0 }')
    note "Total: $(human "$bytes_before") -> $(human "$bytes_after") (${saved}% smaller)"
fi
note "Converted: $converted · Skipped: $skipped · Failed: $failed"

if (( failed > 0 )); then
    exit 1
fi
ok "Done in ${SECONDS}s."
